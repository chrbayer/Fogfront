import 'dart:math';

import 'area.dart';
import 'grid.dart';
import 'ground.dart';
import 'order.dart';
import 'pathfinding.dart';
import 'ruleset.dart';
import 'state.dart';

/// Where a unit can get to, as far as its owner knows.
typedef Reach = ({
  /// Fields on which it can end this turn.
  Set<int> now,

  /// Those of them from which an aircraft cannot return.
  Set<int> stranded,

  /// Further fields an aircraft can fly to in later turns and still return.
  Set<int> later,

  /// Further fields an aircraft can fly to in later turns, but not return from.
  Set<int> oneWay,
});

/// How far the fuel of an aircraft lasts, see [RoutePlanner.fuelOn].
typedef FuelPlan = ({bool arrives, bool returns});

/// Where an exploring unit goes, see [RoutePlanner.explore].
typedef Exploration = ({List<int>? path, int? target, int? via});

/// Where a unit gathers with others, see [RoutePlanner.gather].
typedef Gathering = ({List<int> path, int spot});

/// Plans routes using only what the owner of the units knows.
///
/// The engine and the interface share this code, so a previewed route is the
/// one a unit will take.
class RoutePlanner {
  RoutePlanner({
    required this.rules,
    required this.grid,
    required this.player,
    required this.terrainAt,
    required this.knownCities,
    required this.contacts,
    required this.units,
    this.groundAt = _clear,
    this.roads = const {},
    this.mines = const {},
    this.sky = const {},
  });

  static Ground _clear(int pos) => Ground.clear;

  final RuleSet rules;
  final Grid grid;
  final int player;

  /// Null for unexplored fields.
  final Terrain? Function(int pos) terrainAt;

  /// Only asked for fields whose terrain is known.
  final Ground Function(int pos) groundAt;
  final Map<int, int?> knownCities;

  /// Fields where an enemy is in sight right now. Outdated sightings do not
  /// block: the enemy has probably moved on.
  final Set<int> contacts;

  /// Where enemies are in orbit.
  final Set<int> sky;

  /// Known roads and mines.
  final Set<int> roads;
  final Set<int> mines;

  /// The player's own units.
  final List<Unit> units;

  int cargoCount(Unit host) => units.where((u) => u.host == host.id).length;

  /// Room taken up on [host].
  int loadOf(Unit host) => units
      .where((u) => u.host == host.id)
      .fold(0, (sum, u) => sum + rules[u.type].weight + loadOf(u));

  bool canHost(Unit host, Unit guest) =>
      host.owner == guest.owner &&
      guest.flight == null &&
      rules.canCarry(host.type, guest.type) &&
      cargoCount(host) < (rules[host.type].maxGuests ?? 1 << 30) &&
      loadOf(host) + rules[guest.type].weight + loadOf(guest) <=
          rules.capacity(host.type, host.hp);

  /// An own ship at sea on [pos] that [unit] could board.
  Unit? hostAt(Unit unit, int pos) => knownCities.containsKey(pos)
      ? null
      : units
            .where((h) => h.pos == pos && h.host == null && canHost(h, unit))
            .where(
              (h) => rules.canLandOn(h.type, terrainAt(pos), groundAt(pos)),
            )
            .firstOrNull;

  /// Without roads.
  bool _terrainAllows(Unit unit, int pos) => switch (terrainAt(pos)) {
    null => true,
    final t => rules.enterCost(unit.type, t, groundAt(pos)) != null,
  };

  bool _drives(Unit unit) =>
      roads.isNotEmpty && rules[unit.type].domain == Domain.land;

  /// Difficult land can only be entered and left along a road.
  bool Function(int, int)? _link(Unit unit) => !_drives(unit)
      ? null
      : (from, to) =>
            knownCities.containsKey(to) ||
            knownCities.containsKey(from) ||
            from == unit.pos && unit.host != null ||
            (roads.contains(to)
                ? roads.contains(from) || _terrainAllows(unit, to)
                : _terrainAllows(unit, from) || !roads.contains(from));

  /// Null if every step takes one move, which is much faster to search.
  int Function(int)? _cost(Unit unit) => rules.hasCosts(unit.type)
      ? (pos) => switch (terrainAt(pos)) {
          final t?
              when !knownCities.containsKey(pos) &&
                  !(roads.contains(pos) && _drives(unit)) =>
            rules.enterCost(unit.type, t, groundAt(pos)) ?? 1,
          _ => 1,
        }
      : null;

  /// Turns after the present one until [unit] is at the end of [path].
  int turnsFor(Unit unit, List<int> path) {
    final speed = rules.speed(unit.type, unit.hp), cost = _cost(unit);
    var turns = 0, left = unit.movesLeft;
    for (final pos in path) {
      final needed = cost?.call(pos) ?? 1;
      if (left <= 0 || needed > left && left < speed) {
        turns++;
        left = speed;
      }
      left -= needed;
    }
    return turns;
  }

  bool Function(int) _passable(Unit unit, {required bool avoidOwn}) {
    if (unit.flight != null) {
      final taken = {
        if (avoidOwn)
          for (final o in units)
            if (o.flight != null && o.id != unit.id) o.pos,
      };
      return (pos) => !sky.contains(pos) && !taken.contains(pos);
    }
    final occupied = {
      if (avoidOwn && rules[unit.type].domain != Domain.air)
        for (final o in units)
          if (o.host == null &&
              o.flight == null &&
              !knownCities.containsKey(o.pos) &&
              !(rules[o.type].isBuilding && canHost(o, unit)))
            o.pos,
    };
    final stops = {
      if (rules[unit.type].domain != Domain.air)
        for (final o in units)
          if (rules[o.type].isBuilding && canHost(o, unit)) o.pos,
    };
    final dreads = mines.isNotEmpty && rules.strikesMines(unit.type);
    final drives = _drives(unit);
    return (pos) {
      final terrain = terrainAt(pos);
      if (terrain == null) return true;
      if (contacts.contains(pos) || occupied.contains(pos)) return false;
      if (knownCities.containsKey(pos)) return knownCities[pos] == player;
      if (stops.contains(pos)) return true;
      if (dreads && mines.contains(pos)) return false;
      return drives && roads.contains(pos) || _terrainAllows(unit, pos);
    };
  }

  /// The route to [target] without the start field, or null if there is none.
  /// Avoids own units if possible.
  List<int>? route(Unit unit, int target) {
    final boards = hostAt(unit, target) != null;
    for (final avoidOwn in const [true, false]) {
      final passable = _passable(unit, avoidOwn: avoidOwn);
      final path = findPath(
        grid,
        unit.pos,
        target,
        (pos) => (boards && pos == target) || passable(pos),
        cost: _cost(unit),
        link: _link(unit),
      );
      if (path != null) return path;
    }
    return null;
  }

  /// How many steps [unit] can make before it runs out of fuel. Null if it
  /// needs none.
  int? rangeOf(Unit unit) => unit.fuel == null
      ? null
      : unit.movesLeft + (unit.fuel! - 1) * rules[unit.type].speed;

  /// Whether the fuel of [unit] lasts to the end of [path], and from there to
  /// the nearest place to land. Null if it needs none.
  FuelPlan? fuelOn(Unit unit, List<int> path) {
    final range = rangeOf(unit);
    if (range == null) return null;
    final stats = rules[unit.type];
    // Coming down from orbit takes the last move, and there is no way back.
    if (stats.domain == Domain.orbit) {
      return (arrives: path.length < range, returns: false);
    }
    final bases = _bases(unit).toSet();
    var left = range;
    for (final pos in path) {
      if (--left < 0) return (arrives: false, returns: false);
      if (bases.contains(pos)) left = stats.speed * stats.fuel!;
    }
    final end = path.lastOrNull ?? unit.pos;
    final home = distances(grid, bases, left, _passable(unit, avoidOwn: true));
    return (arrives: true, returns: home.containsKey(end));
  }

  /// Whether a journey of [unit] would stop right here, as the step to [next]
  /// gives up the last chance to land.
  bool isLastChance(Unit unit, int next) {
    final range = rangeOf(unit);
    if (range == null || rules[unit.type].domain != Domain.air) return false;
    int? home(int from) {
      int? best;
      for (final pos in _bases(unit)) {
        final d = grid.distance(from, pos);
        if (best == null || d < best) best = d;
      }
      return best;
    }

    final now = home(unit.pos);
    return now != null && now <= range && home(next)! > range - 1;
  }

  /// Whether [unit] is where [routeHome] leads to.
  bool isHome(Unit unit) =>
      unit.host != null || knownCities[unit.pos] == player;

  /// The route to the nearest own city or, for aircraft, carrier with room.
  /// Null if there is none within reach. Avoids own units if possible.
  List<int>? routeHome(Unit unit) {
    final stats = rules[unit.type];
    if (stats.domain == Domain.land ||
        stats.domain == Domain.orbit ||
        isHome(unit)) {
      return null;
    }
    if (stats.domain == Domain.air) {
      final path = _flight(unit, _bases(unit));
      final range = rangeOf(unit) ?? 1 << 30;
      return path != null && path.length <= range ? path : null;
    }
    for (final avoidOwn in const [true, false]) {
      final path = findNearest(
        grid,
        unit.pos,
        _passable(unit, avoidOwn: avoidOwn),
        (pos) => knownCities[pos] == player || hostAt(unit, pos) != null,
      );
      if (path != null) return path;
    }
    return null;
  }

  /// The route of an aircraft to the nearest of [goals]. Aircraft pass over
  /// own units but must not end a turn there, so this one is planned such that
  /// the present turn ends on a free field. Null if there is no route.
  List<int>? _flight(Unit unit, Iterable<int> goals) {
    final passable = _passable(unit, avoidOwn: true);
    final aims = goals.toSet();
    final direct = findNearest(grid, unit.pos, passable, aims.contains);
    if (direct == null || unit.movesLeft < 1) return direct;
    final taken = {
      for (final o in units)
        if (o.id != unit.id &&
            o.host == null &&
            o.flight == null &&
            !knownCities.containsKey(o.pos) &&
            hostAt(unit, o.pos) == null)
          o.pos,
    };
    final moves = unit.movesLeft;
    final stop = direct.length < moves ? null : direct[moves - 1];
    if (stop == null || !taken.contains(stop)) return direct;
    final left = distances(grid, aims, direct.length + moves, passable);
    final near = distances(grid, [unit.pos], moves, passable);
    int? best;
    for (final pos in near.keys) {
      if (pos == unit.pos || taken.contains(pos)) continue;
      final steps = left[pos];
      if (steps == null) continue;
      if (best == null || steps < left[best]!) best = pos;
    }
    if (best == null) return direct;
    final first = findPath(grid, unit.pos, best, passable);
    if (first == null) return direct;
    if (aims.contains(best)) return first;
    final rest = findNearest(grid, best, passable, aims.contains);
    return rest == null ? direct : [...first, ...rest];
  }

  /// Where an aircraft can land, or stay if it is on board.
  Iterable<int> _bases(Unit unit) => [
    for (final c in knownCities.entries)
      if (c.value == player) c.key,
    for (final h in units)
      if (h.id == unit.host || hostAt(unit, h.pos) != null) h.pos,
  ];

  /// Whether the order of [unit] brings it home this turn if its fuel runs
  /// out.
  bool landsAlone(Unit unit) =>
      (unit.order is GoHome || unit.order is Explore) &&
      unit.movesLeft > 0 &&
      routeHome(unit) != null;

  /// Explorers rather go up to this many steps further than to where others
  /// are heading. The best value in games with armies, ships and aircraft.
  static const _apart = 14;

  /// How far [pos] is from being well away from where others are heading.
  int _crowd(int pos, List<int> claimed) {
    var near = 0;
    for (final other in claimed) {
      near = max(near, _apart - grid.distance(pos, other));
    }
    return near;
  }

  /// Whether units of [type] go to rally areas. Aircraft have to land, others
  /// cannot move on their own.
  bool canGather(UnitType type) =>
      switch (rules[type].domain) {
        Domain.land || Domain.sea => true,
        Domain.air || Domain.orbit => false,
      } &&
      rules[type].speed > 0 &&
      !rules[type].towed;

  /// Own units [area] is for that stand in it, those in cities and on board aside.
  Iterable<Unit> gatheredIn(RallyArea area) => units.where(
    (u) =>
        u.host == null &&
        u.flight == null &&
        !knownCities.containsKey(u.pos) &&
        area.takes(rules[u.type].domain) &&
        area.covers(grid, u.pos),
  );

  /// How many troops and ships find room in [area], as far as it is known.
  ({int troops, int ships}) roomIn(RallyArea area) {
    var troops = 0, ships = 0;
    for (final pos in grid.within(area.center, area.radius)) {
      final terrain = terrainAt(pos);
      if (terrain == null || knownCities.containsKey(pos)) continue;
      if (terrain == Terrain.sea) {
        ships++;
      } else if (rules.enterCost(UnitType.army, terrain, groundAt(pos)) !=
          null) {
        troops++;
      }
    }
    return (
      troops: area.takes(Domain.land) ? troops : 0,
      ships: area.takes(Domain.sea) ? ships : 0,
    );
  }

  /// The way of [unit] to a free field in the nearest of [all]. It keeps to
  /// the field it has chosen before as long as that is free. Null if there is
  /// no room anywhere it could get to. The path is empty if it can stay.
  Gathering? gather(Unit unit, List<RallyArea> all) {
    if (!canGather(unit.type)) return null;
    final domain = rules[unit.type].domain;
    final areas = [
      for (final a in all)
        if (a.takes(domain)) a,
    ];
    if (areas.isEmpty) return null;
    bool inArea(int pos) => areas.any((a) => a.covers(grid, pos));
    final before = switch (unit.order) {
      Gather(:final spot) => spot,
      _ => null,
    };
    final settled =
        unit.host == null &&
        !knownCities.containsKey(unit.pos) &&
        inArea(unit.pos);
    if (settled && (before == null || before == unit.pos)) {
      return (path: const [], spot: unit.pos);
    }
    final taken = {
      for (final o in units)
        if (o.id != unit.id) ...[
          if (o.host == null && o.flight == null) o.pos,
          if (o.order case Gather(:final spot?)) spot,
        ],
    };
    bool free(int pos) =>
        !knownCities.containsKey(pos) && !taken.contains(pos) && inArea(pos);
    final cost = _cost(unit), link = _link(unit);
    for (final avoidOwn in const [true, false]) {
      final allowed = _passable(unit, avoidOwn: avoidOwn);
      bool passable(int pos) => terrainAt(pos) != null && allowed(pos);
      List<int>? way(int to) =>
          findPath(grid, unit.pos, to, passable, cost: cost, link: link);
      if (before != null && free(before)) {
        if (way(before) case final path?) return (path: path, spot: before);
      }
      final steps = distances(
        grid,
        [unit.pos],
        1 << 30,
        passable,
        cost: cost,
        link: link,
      );
      ({int near, int steps, int spot, int middle})? best;
      for (final area in areas) {
        ({int near, int steps, int spot, int middle})? own;
        for (final pos in grid.within(area.center, area.radius)) {
          final n = steps[pos];
          if (n == null || !free(pos) || pos == unit.pos && !settled) continue;
          // From the middle, so that nobody bars the way for those to come.
          final middle = grid.distance(area.center, pos);
          final nearer =
              own == null ||
              middle < own.middle ||
              middle == own.middle && n < own.steps;
          final least = own == null || n < own.near ? n : own.near;
          own = nearer
              ? (near: least, steps: n, spot: pos, middle: middle)
              : (
                  near: least,
                  steps: own.steps,
                  spot: own.spot,
                  middle: own.middle,
                );
        }
        if (own != null && (best == null || own.near < best.near)) best = own;
      }
      if (best != null) {
        return (path: way(best.spot) ?? const [], spot: best.spot);
      }
    }
    return null;
  }

  /// Which field each unit of [group] should go to if all are sent to [target]
  /// together: as many as fit into a ship or city there, the others next to
  /// it. Whoever cannot get near is left out.
  Map<int, int> spread(List<Unit> group, int target) {
    // Further away it would be a different place.
    const near = 4;
    final result = <int, int>{};
    final taken = {
      for (final o in units)
        if (o.host == null && o.flight == null) o.pos,
    };
    var loaded = 0, guests = 0;
    final waiting = [...group]
      ..sort((a, b) {
        final d = grid.distance(a.pos, target) - grid.distance(b.pos, target);
        return d != 0 ? d : a.id - b.id;
      });
    for (final unit in waiting) {
      if (unit.pos == target) continue;
      final ship = hostAt(unit, target);
      final weight = rules[unit.type].weight + loadOf(unit);
      final fits =
          ship != null &&
          loadOf(ship) + loaded + weight <=
              rules.capacity(ship.type, ship.hp) &&
          cargoCount(ship) + guests < (rules[ship.type].maxGuests ?? 1 << 30);
      if (fits || knownCities[target] == player) {
        if (route(unit, target) == null) continue;
        result[unit.id] = target;
        if (fits) {
          loaded += weight;
          guests++;
        }
        continue;
      }
      final allowed = _passable(unit, avoidOwn: true);
      final steps = distances(
        grid,
        [unit.pos],
        1 << 30,
        (pos) => terrainAt(pos) != null && allowed(pos),
        cost: _cost(unit),
        link: _link(unit),
      );
      int? best;
      for (final pos in grid.within(target, near)) {
        final n = steps[pos];
        if (n == null || knownCities.containsKey(pos)) continue;
        if (pos != unit.pos && taken.contains(pos)) continue;
        if (best != null) {
          final d = grid.distance(target, pos) - grid.distance(target, best);
          if (d > 0 || d == 0 && n >= steps[best]!) continue;
        }
        best = pos;
      }
      if (best == null) continue;
      taken.add(best);
      if (best != unit.pos) result[unit.id] = best;
    }
    return result;
  }

  bool _isBorder(int pos) =>
      grid.neighbors(pos).any((n) => terrainAt(n) == null);

  /// Where the others who explore are heading.
  List<int> _claimed(Unit unit) => [
    for (final o in units)
      if (o.order case Explore(:final target?) when o.id != unit.id) target,
  ];

  /// The way of a unit that explores and the field it is heading for: the one
  /// it has chosen before, else the nearest that borders unexplored territory,
  /// if possible away from where others are heading.
  ///
  /// The path is empty if an aircraft waits to be refuelled, null if there is
  /// nothing left the unit could get to. See [_scout] for `via`.
  Exploration explore(Unit unit) {
    if (unit.fuel != null && rules[unit.type].domain == Domain.air) {
      return _scout(unit);
    }
    final allowed = _passable(unit, avoidOwn: true);
    bool passable(int pos) => terrainAt(pos) != null && allowed(pos);
    final cost = _cost(unit), link = _link(unit);
    final there = distances(
      grid,
      [unit.pos],
      1 << 30,
      passable,
      cost: cost,
      link: link,
    );
    final target = _choose(unit, there, (pos) => 0);
    if (target == null) return (path: null, target: null, via: null);
    return (
      path: findPath(grid, unit.pos, target, passable, cost: cost, link: link),
      target: target,
      via: null,
    );
  }

  /// The best of the fields in [there] to explore from. [extra] is what comes
  /// on top of the steps to get there, null if the field is out of question.
  int? _choose(Unit unit, Map<int, int> there, int? Function(int) extra) {
    bool wanted(int pos) =>
        pos != unit.pos &&
        there.containsKey(pos) &&
        extra(pos) != null &&
        _isBorder(pos);
    if (unit.order case Explore(:final target?) when wanted(target)) {
      return target;
    }
    final claimed = _claimed(unit);
    int? best;
    var least = 1 << 30;
    for (final MapEntry(key: pos, value: steps) in there.entries) {
      if (steps >= least || !wanted(pos)) continue;
      final score = steps + _crowd(pos, claimed);
      if (score < least) {
        least = score;
        best = pos;
      }
    }
    return best;
  }

  /// The way of an aircraft that explores. It only goes where it can come back
  /// from. For fuel, and if it is worth it, it flies to the base from which
  /// there is most to be gained, `via`, over others if necessary.
  Exploration _scout(Unit unit) {
    final stats = rules[unit.type];
    final speed = stats.speed;
    // One step in reserve for the end of each turn, where somebody may be in
    // the way.
    final range = unit.movesLeft + (unit.fuel! - 1) * (speed - 1);
    final full = speed + (stats.fuel! - 1) * (speed - 1);
    final allowed = _passable(unit, avoidOwn: true);
    bool passable(int pos) => terrainAt(pos) != null && allowed(pos);
    final bases = _bases(unit).toSet();
    final back = distances(grid, bases, full, allowed);
    final home = isHome(unit);

    Exploration direct(int target) =>
        (path: _flight(unit, [target]), target: target, via: null);
    Exploration over(int via, int? target, int steps) => (
      path: steps > range ? const [] : _flight(unit, [via]),
      target: target,
      via: via,
    );

    // Straight there and back.
    final there = distances(grid, [unit.pos], range, passable);
    final now = _choose(unit, there, (pos) {
      final home = back[pos];
      return home == null || there[pos]! + home > range ? null : 0;
    });
    final before = unit.order;
    if (now != null && (!home || before is Explore && before.target == now)) {
      return direct(now);
    }

    // Stay with the plan to go to another base first.
    final reach = distances(grid, [unit.pos], home ? full : range, allowed);
    if (before case Explore(:final target?, :final via?)
        when via != unit.pos &&
            bases.contains(via) &&
            reach.containsKey(via) &&
            _isBorder(target)) {
      return over(via, target, reach[via]!);
    }

    final claimed = _claimed(unit);
    // Border fields as seen from [base], if better than [limit].
    ({int target, int score})? from(int base, int limit) {
      ({int target, int score})? best;
      final steps = distances(grid, [base], min(full, limit), passable);
      for (final MapEntry(key: pos, value: n) in steps.entries) {
        if (pos == base || n + (back[pos] ?? full) > full) continue;
        if (best != null && n >= best.score || !_isBorder(pos)) continue;
        final score = n + back[pos]! + _crowd(pos, claimed);
        if (score < (best?.score ?? limit)) {
          best = (target: pos, score: score);
        }
      }
      return best;
    }

    // Every landing takes the rest of the turn.
    int turns(int steps) => (steps + speed - 1) ~/ speed * speed;
    ({int via, int target, int score})? best;
    final cost = {
      for (final base in bases)
        if (base != unit.pos)
          if (reach[base] case final steps?) base: (turns(steps), base),
    };
    const endless = 1 << 30;
    final open = {...cost.keys};
    while (open.isNotEmpty) {
      final base = open.reduce((a, b) => cost[b]!.$1 < cost[a]!.$1 ? b : a);
      open.remove(base);
      final (spent, via) = cost[base]!;
      // Whatever comes now takes even longer.
      if (best != null && spent >= best.score) break;
      if (from(base, (best?.score ?? endless) - spent) case (
        :final target,
        :final score,
      )) {
        best = (via: via, target: target, score: spent + score);
      }
      // Another hop takes at least a turn.
      if (best != null && spent + speed >= best.score) continue;
      final further = distances(grid, [base], full, allowed);
      for (final next in bases) {
        if (next == base || next == unit.pos) continue;
        final steps = further[next];
        if (steps == null) continue;
        final then = spent + turns(steps);
        if (cost[next] case (final known, _) when known <= then) continue;
        cost[next] = (then, via);
        open.add(next);
      }
    }

    if (!home) {
      return best == null
          ? (path: routeHome(unit), target: null, via: null)
          : over(best.via, best.target, reach[best.via]!);
    }
    if (now != null) {
      final score = there[now]! + back[now]! + _crowd(now, claimed);
      if (best == null || score <= best.score) return direct(now);
    } else if (range < full) {
      final here = from(unit.pos, (best?.score ?? endless - 1) + 1);
      if (here != null) {
        return (path: const [], target: here.target, via: null);
      }
    }
    if (best == null) return (path: null, target: null, via: null);
    return over(best.via, best.target, reach[best.via]!);
  }

  /// Where [unit] can get to without fighting. Unexplored fields only count
  /// for aircraft, which can cross anything.
  ///
  /// With [patrol], returning means to come back to where it is now, or to
  /// land at the other end.
  Reach reach(Unit unit, {bool patrol = false}) {
    if (rules[unit.type].domain == Domain.orbit) return _reachInOrbit(unit);
    final flies = rules[unit.type].domain == Domain.air;
    final passable = _passable(unit, avoidOwn: true);
    final ships = {
      for (final h in units)
        if (hostAt(unit, h.pos) != null) h.pos,
    };
    final range = rangeOf(unit) ?? unit.movesLeft;
    final steps = distances(
      grid,
      [unit.pos],
      range,
      (pos) =>
          ships.contains(pos) ||
          (terrainAt(pos) != null || flies) && passable(pos),
      // On board the journey is over.
      through: (pos) => flies || !ships.contains(pos),
      cost: _cost(unit),
      link: _link(unit),
    )..remove(unit.pos);
    final now = {
      for (final e in steps.entries)
        if (e.value <= unit.movesLeft) e.key,
    };
    if (flies) {
      // Aircraft fly over own units, but cannot stay there.
      for (final o in units) {
        if (!knownCities.containsKey(o.pos) && !ships.contains(o.pos)) {
          now.remove(o.pos);
        }
      }
    }
    if (unit.fuel == null) {
      return (now: now, stranded: const {}, later: const {}, oneWay: const {});
    }
    final bases = {
      for (final c in knownCities.entries)
        if (c.value == player) c.key,
      ...ships,
      // It may also go back to where it is now.
      if (unit.host != null) unit.pos,
    };
    final home = distances(
      grid,
      patrol && bases.contains(unit.pos) ? [unit.pos] : bases,
      range,
      passable,
    );
    bool returns(int pos) {
      if (bases.contains(pos)) return true;
      final back = home[pos];
      return back != null && steps[pos]! + back <= range;
    }

    return (
      now: now,
      stranded: {...now.where((pos) => !returns(pos))},
      later: {
        for (final e in steps.entries)
          if (e.value > unit.movesLeft && returns(e.key)) e.key,
      },
      oneWay: {
        for (final e in steps.entries)
          if (e.value > unit.movesLeft && !returns(e.key)) e.key,
      },
    );
  }

  Reach _reachInOrbit(Unit unit) {
    if (unit.flight != Flight.orbit) {
      return (
        now: const {},
        stranded: const {},
        later: const {},
        oneWay: const {},
      );
    }
    // Coming down takes the last move.
    final fuelled = rangeOf(unit);
    final range = fuelled == null ? unit.movesLeft : fuelled - 1;
    final steps = distances(
      grid,
      [unit.pos],
      range,
      _passable(unit, avoidOwn: true),
    )..remove(unit.pos);
    return (
      now: {
        for (final e in steps.entries)
          if (e.value <= unit.movesLeft) e.key,
      },
      stranded: const {},
      later: {
        for (final e in steps.entries)
          if (e.value > unit.movesLeft) e.key,
      },
      oneWay: const {},
    );
  }

  /// The route to a field next to [ship]. Empty if [unit] is there already.
  List<int>? routeToShip(Unit unit, Unit ship) {
    bool near(int pos) => grid.distance(pos, ship.pos) <= 1;
    if (near(unit.pos)) return const [];
    for (final avoidOwn in const [true, false]) {
      final path = findNearest(
        grid,
        unit.pos,
        _passable(unit, avoidOwn: avoidOwn),
        near,
        cost: _cost(unit),
        link: _link(unit),
      );
      if (path != null) return path;
    }
    return null;
  }
}
