import 'dart:math';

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
});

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
    final fuel = unit.fuel;
    if (stats.domain == Domain.air) {
      final path = _flight(unit, _bases(unit));
      final range = fuel == null
          ? 1 << 30
          : unit.movesLeft + (fuel - 1) * stats.speed;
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

  /// The way of a unit that explores and the field it is heading for.
  ///
  /// Aircraft only go where they can come back from, and otherwise home for
  /// fuel, without a target. The path is empty if [unit] waits there to be
  /// refuelled, null if there is nothing left it could get to.
  ({List<int>? path, int? target}) explore(Unit unit) {
    ({List<int>? path, int? target}) to(List<int>? path) =>
        (path: path, target: path?.last);
    final stats = rules[unit.type];
    final fuel = unit.fuel;
    if (fuel == null || stats.domain != Domain.air) {
      return to(_routeToUnexplored(unit, null));
    }
    // One step in reserve for the end of each turn, where somebody may be in
    // the way.
    int inTurns(int turns) => turns * (stats.speed - 1);
    final range = unit.movesLeft + inTurns(fuel - 1);
    final path = _routeToUnexplored(unit, range);
    if (path != null) return to(path);
    if (!isHome(unit)) return (path: routeHome(unit), target: null);
    final full = stats.speed + inTurns(stats.fuel! - 1);
    final waits = full > range && _routeToUnexplored(unit, full) != null;
    return (path: waits ? const [] : null, target: null);
  }

  /// The route to a field that borders unexplored territory: the one [unit] is
  /// already heading for, else the nearest, if possible away from where others
  /// are heading. With a [range], it must be possible
  /// to land somewhere afterwards, all within so many steps.
  List<int>? _routeToUnexplored(Unit unit, int? range) {
    final allowed = _passable(unit, avoidOwn: true);
    bool passable(int pos) => terrainAt(pos) != null && allowed(pos);
    final cost = _cost(unit), link = _link(unit);
    final there = distances(
      grid,
      [unit.pos],
      range ?? 1 << 30,
      passable,
      cost: cost,
      link: link,
    );
    final back = range == null
        ? null
        : distances(
            grid,
            [
              for (final c in knownCities.entries)
                if (c.value == player) c.key,
              for (final h in units)
                if (h.id == unit.host || hostAt(unit, h.pos) != null) h.pos,
            ],
            range,
            _passable(unit, avoidOwn: true),
          );
    bool wanted(int pos) {
      final steps = there[pos];
      if (steps == null || pos == unit.pos) return false;
      if (back != null) {
        final home = back[pos];
        if (home == null || steps + home > range!) return false;
      }
      return grid.neighbors(pos).any((n) => terrainAt(n) == null);
    }

    int? best;
    if (unit.order case Explore(:final target?) when wanted(target)) {
      best = target;
    } else {
      final claimed = [
        for (final o in units)
          if (o.order case Explore(:final target?) when o.id != unit.id) target,
      ];
      var least = 1 << 30;
      for (final MapEntry(key: pos, value: steps) in there.entries) {
        if (steps >= least || !wanted(pos)) continue;
        var near = 0;
        for (final other in claimed) {
          near = max(near, _apart - grid.distance(pos, other));
        }
        final score = steps + near;
        if (score < least) {
          least = score;
          best = pos;
        }
      }
    }
    if (best == null) return null;
    if (rules[unit.type].domain == Domain.air) return _flight(unit, [best]);
    return findPath(grid, unit.pos, best, passable, cost: cost, link: link);
  }

  /// Where [unit] can get to without fighting. Unexplored fields only count
  /// for aircraft, which can cross anything.
  Reach reach(Unit unit) {
    if (rules[unit.type].domain == Domain.orbit) return _reachInOrbit(unit);
    final flies = rules[unit.type].domain == Domain.air;
    final passable = _passable(unit, avoidOwn: true);
    final ships = {
      for (final h in units)
        if (hostAt(unit, h.pos) != null) h.pos,
    };
    final fuel = unit.fuel;
    final range = fuel == null
        ? unit.movesLeft
        : unit.movesLeft + (fuel - 1) * rules[unit.type].speed;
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
    if (fuel == null) return (now: now, stranded: const {}, later: const {});
    final home = distances(
      grid,
      [
        for (final c in knownCities.entries)
          if (c.value == player) c.key,
        ...ships,
        // It may also go back to where it is now.
        if (unit.host != null) unit.pos,
      ],
      range,
      passable,
    );
    bool returns(int pos) {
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
    );
  }

  Reach _reachInOrbit(Unit unit) {
    if (unit.flight != Flight.orbit) {
      return (now: const {}, stranded: const {}, later: const {});
    }
    final fuel = unit.fuel;
    // Coming down takes the last move.
    final range = fuel == null
        ? unit.movesLeft
        : unit.movesLeft + (fuel - 1) * rules[unit.type].speed - 1;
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
