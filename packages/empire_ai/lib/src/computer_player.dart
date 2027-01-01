import 'package:empire_core/empire_core.dart';

import 'strategy.dart';
import 'world.dart';

enum ComputerLevel {
  /// Hesitates often and never builds warships.
  easy,
  normal,

  /// Explores its own land first and uses more of what the game offers.
  hard,
}

/// Decides for one player, one command at a time.
///
/// Remembers nothing from one turn to the next, so a computer player can take
/// over any game at any time and saved games need no extra data.
class ComputerPlayer {
  ComputerPlayer(ComputerLevel level, {Strategy? strategy})
    : _s =
          strategy ??
          switch (level) {
            ComputerLevel.easy => Strategy.easy,
            ComputerLevel.normal => Strategy.normal,
            ComputerLevel.hard => Strategy.hard,
          };

  final Strategy _s;

  /// Troops next to a capital with which it is stormed at once.
  static const _stormWith = 10;

  /// Steps from which units come to help the own capital.
  static const _reliefRange = 10;

  /// More commands than any unit needs; guards against endless loops.
  static const _maxPerUnit = 12;

  List<List<int>>? _near;
  int _turn = -1;
  final _done = <int>{};
  final _count = <int, int>{};
  final _citiesDone = <int>{};

  /// Unit id to the place it is heading for, so others choose another one.
  final _claims = <int, int>{};

  /// Armies without work on their landmass, waiting for a ship.
  final _idle = <int>{};

  /// Armies that stay in the capital.
  final _atHome = <int>{};

  /// Ships that have reached the shore they want to land on.
  final _landing = <int>{};

  late World _w;
  PlayerView get _v => _w.view;
  RuleSet get _rules => _v.rules;
  Grid get _grid => _v.grid;

  /// The next command. Call it again with a fresh view after carrying it out.
  Command next(PlayerView view) {
    final world = World(view, _near ??= neighborTable(view.grid), _s);
    _w = world;
    if (view.turn != _turn) _startTurn();
    if (_hopeless()) return const Resign();

    for (final city in view.ownCities.values) {
      if (!_citiesDone.add(city.pos)) continue;
      // Switching later would waste what has been built so far.
      if (city.production != null && city.progress > 0) continue;
      final type = _chooseProduction(city);
      if (type != city.production) return SetProduction(city.pos, type);
    }
    if (_s.airRoutes && _rules.has(UnitType.fighter)) {
      final route = _airRoute();
      if (route != null) return route;
    }
    for (final (group, decide)
        in <(bool Function(Unit), Command? Function(Unit))>[
          ((u) => _w.isTroop(u.type) && u.host == null, _army),
          ((u) => u.type == UnitType.engineer, _engineer),
          ((u) => u.type == UnitType.seaBee, _seaBee),
          ((u) => u.type == UnitType.truck, _truck),
          ((u) => _isGun(u.type), _gun),
          ((u) => _isFerry(u.type), _transport),
          ((u) => _isLift(u.type), _lift),
          ((u) => _w.isTroop(u.type) && u.host != null, _cargo),
          ((u) => u.type == UnitType.carrier, _carrier),
          (
            (u) => _isWarship(u.type),
            (u) => _supplyCapital(u, otherwise: () => _warship(u)),
          ),
          ((u) => _isAircraft(u.type) && !_isLift(u.type), _fighter),
          ((u) => _rules[u.type].domain == Domain.orbit, _orbital),
        ]) {
      for (final u in view.units.values) {
        if (!group(u) || _done.contains(u.id)) continue;
        final count = _count.update(u.id, (n) => n + 1, ifAbsent: () => 1);
        final ready = u.movesLeft > 0 || _rules[u.type].towed && !u.fired;
        final command = ready && count <= _maxPerUnit ? decide(u) : null;
        if (command != null) {
          // Nobody can do anything before leaving the trench.
          return u.isDugIn ? SetOrder(u.id, null) : command;
        }
        _done.add(u.id);
        // An order from before a human handed over would still be carried out.
        if (u.order != null &&
            !u.isDugIn &&
            !_isEscorting(u) &&
            !_isBuilding(u) &&
            !_isTransferring(u)) {
          return SetOrder(u.id, null);
        }
      }
    }
    return const EndTurn();
  }

  /// Tells that [command] was not possible, so it is not tried again.
  void rejected(Command command) {
    final unit = switch (command) {
      MoveUnit(:final unit) => unit,
      SetOrder(:final unit) => unit,
      Board(:final unit) => unit,
      BuildAirbase(:final unit) => unit,
      Fire(:final unit) => unit,
      ChangeDepth(:final unit) => unit,
      Launch(:final unit) => unit,
      Reenter(:final unit) => unit,
      Detonate(:final unit) => unit,
      _ => null,
    };
    if (unit != null) _done.add(unit);
  }

  void _startTurn() {
    _turn = _v.turn;
    _done.clear();
    _count.clear();
    _citiesDone.clear();
    _claims.clear();
    _landing.clear();
    _idle.clear();
    _atHome.clear();
    if (_s.hesitates) {
      for (final u in _v.units.values) {
        // Never hesitate in the air: that would be a crash.
        if (!_isAircraft(u.type) && (_turn * 31 + u.id * 17) % 5 < 2) {
          _done.add(u.id);
        }
      }
    }
    if (_w.capital case final capital?) {
      int steps(Unit u) => _grid.distance(u.pos, capital);
      final land = _w.landAt(capital)!;
      final near = [...land.armies]
        ..sort(
          (a, b) => steps(a) != steps(b) ? steps(a) - steps(b) : a.id - b.id,
        );
      _atHome.addAll(near.take(_w.guards).map((u) => u.id));
    }
    for (final land in _w.lands) {
      // Those closest to a target stay, the others may go elsewhere.
      int steps(Unit u) {
        final d = _w.toForeignCity[u.pos];
        return d < 0 ? _grid.size : d;
      }

      final armies = [
        for (final u in land.armies)
          if (!_w.isAttacker(u) && !_atHome.contains(u.id)) (steps(u), u.id),
      ]..sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
      final busy = land.need - land.guards - land.attackers - land.tanks;
      _idle.addAll(armies.skip(busy < 0 ? 0 : busy).map((a) => a.$2));
    }
  }

  static int _min(int a, int b) => a < b ? a : b;

  /// Without a city or any way to get one there is no point in hiding.
  bool _hopeless() =>
      _v.ownCities.isEmpty &&
      _v.units.values.every((u) => u.host == null) &&
      !_v.units.values.any((u) => _isFerry(u.type)) &&
      _w.lands.every((l) => l.armies.isEmpty || l.foreignCities == 0);

  /// Ships that take armies across the sea.
  static bool _isFerry(UnitType t) =>
      t == UnitType.transport || t == UnitType.patrolBoat;

  /// Aircraft that do.
  static bool _isLift(UnitType t) =>
      t == UnitType.helicopter || t == UnitType.airTransport;

  static bool _isSubmarine(UnitType t) =>
      t == UnitType.surfacedSub ||
      t == UnitType.submarine ||
      t == UnitType.deepSub;

  bool _isWarship(UnitType t) =>
      _rules[t].domain == Domain.sea &&
      _rules[t].hosts.isEmpty &&
      !_rules[t].engineers;

  bool _isGun(UnitType t) =>
      _rules[t].domain == Domain.land && _rules[t].fireRange > 0;

  bool _isAircraft(UnitType t) => _rules[t].domain == Domain.air;

  /// Troops for a city on [land], where [armies] are or will be.
  UnitType _troops(Landmass land, int armies, int tanks) =>
      _s.tankShare > 0 &&
          _rules.has(UnitType.tank) &&
          // Free cities are a race, for which armies are ready sooner.
          land.isContested &&
          armies >= 2 &&
          (tanks * 12 < (armies - 2 * tanks) * _s.tankShare ||
              _s.brakedTanks && _v.unitsToSpare < 0 && tanks * 3 < armies)
      ? UnitType.tank
      : UnitType.army;

  int _claimed(int unit, bool Function(int) where) =>
      _claims.entries.where((e) => e.key != unit && where(e.value)).length;

  // -------------------------------------------------------------- Production

  /// Null if there is already more than enough of everything.
  UnitType? _chooseProduction(City city) {
    final cities = _v.ownCities.length;
    int count(bool Function(UnitType) wanted, [Landmass? on]) =>
        _v.units.values
            .where(
              (u) =>
                  wanted(u.type) &&
                  (on == null || (u.host == null && _w.landAt(u.pos) == on)),
            )
            .length +
        _v.ownCities.values
            .where(
              (c) =>
                  c.pos != city.pos &&
                  c.production != null &&
                  wanted(c.production!) &&
                  (on == null || _w.landAt(c.pos) == on),
            )
            .length;

    final land = _w.landAt(city.pos)!;
    final coastal = _v.isCoastal(city.pos);
    final transports = count((t) => t == UnitType.transport);
    final tanks = count((t) => t == UnitType.tank, land);
    // One tank does the work of two armies, and takes as long to build.
    final armies = count(_w.isTroop, land) + tanks;

    if (_s.emergencies && _isThreatened(city.pos)) return UnitType.army;
    if (_s.boats &&
        coastal &&
        cities >= 2 &&
        // On its own island there is nothing left to conquer on foot.
        land.foreignCities == 0 &&
        armies >= land.need &&
        _rules.has(UnitType.patrolBoat) &&
        count(_isFerry) == 0) {
      return UnitType.patrolBoat;
    }
    if (coastal && cities >= 4 && transports == 0) {
      return UnitType.transport;
    }
    if (_wantsGun(city, land, armies, (t) => count((o) => o == t, land))
        case final gun?) {
      return gun;
    }
    final best = _s.usesSpecialties ? city.specialty : null;
    if (armies < land.need) {
      if (best == UnitType.army) return UnitType.army;
      if (best == UnitType.tank && land.foreignCities > 0) return best;
      return _troops(land, armies, tanks);
    }
    if (_wantsOil) {
      // Close enough to be worth the way.
      final open = _openResources(
        _w.distances([
          city.pos,
        ], (pos) => _w.passable(Domain.land, pos, UnitType.engineer)),
      ).length;
      final there = count((t) => t == UnitType.engineer, land);
      if (there < _min(open, 1 + cities ~/ 6)) return UnitType.engineer;
    }
    if (_s.citiesPerEngineer > 0 &&
        _rules.has(UnitType.engineer) &&
        land.isContested &&
        count((t) => t == UnitType.engineer) < cities ~/ _s.citiesPerEngineer) {
      return UnitType.engineer;
    }
    final fighters = count((t) => t == UnitType.fighter);
    if (_rules.has(UnitType.fighter) &&
        cities >= 2 &&
        fighters < _min(3, 1 + cities ~/ 5) &&
        _v.terrain.contains(null)) {
      return UnitType.fighter;
    }
    if (_s.citiesPerBomber > 0 &&
        _rules.has(UnitType.bomber) &&
        count((t) => t == UnitType.bomber) < cities ~/ _s.citiesPerBomber &&
        _v.knownCities.values.any((o) => o != null && o != _v.player)) {
      return UnitType.bomber;
    }
    if (_rules.has(UnitType.scoutSatellite)) {
      final wanted = _wantsOrbital(city, cities, count);
      if (wanted != null) return wanted;
    }
    if (_s.citiesPerLift > 0 &&
        _rules.has(UnitType.helicopter) &&
        _idle.length >= 2) {
      final lifts = count(_isLift);
      if (lifts < cities ~/ _s.citiesPerLift) {
        return lifts.isEven ? UnitType.helicopter : UnitType.airTransport;
      }
    }
    final carriers = count((t) => t == UnitType.carrier);
    if (fighters < carriers * _s.airWing) {
      return UnitType.fighter;
    }
    if (coastal) {
      final wanted = _min(1 + _idle.length ~/ 6, 1 + cities ~/ 2);
      if (transports < wanted) return UnitType.transport;
      if (_s.citiesPerPort > 0 &&
          _rules.has(UnitType.seaBee) &&
          count((t) => t == UnitType.seaBee) == 0 &&
          _own(UnitType.port).length < cities ~/ _s.citiesPerPort &&
          count(_isWarship) > 0 &&
          _portSite(city.pos) != null) {
        return UnitType.seaBee;
      }
      if (_rules.has(UnitType.carrier) &&
          _s.citiesPerCarrier > 0 &&
          carriers < cities ~/ _s.citiesPerCarrier &&
          _v.knownCities.values.any((o) => o != null && o != _v.player)) {
        return UnitType.carrier;
      }
      final warships = count(_isWarship);
      final plenty = _idle.length > 6 + cities;
      if (_s.warships && warships < cities ~/ (plenty ? 2 : 3)) {
        if (best != null && _isWarship(best)) return best;
        final diver = _rules.has(UnitType.surfacedSub)
            ? UnitType.surfacedSub
            : UnitType.submarine;
        if (_s.divers > 0 &&
            diver == UnitType.surfacedSub &&
            count(_isSubmarine) < warships ~/ _s.divers) {
          return diver;
        }
        final fleet = [
          for (final t in _s.fleet)
            if (t == UnitType.submarine && _rules.has(t))
              diver
            else if (_rules.has(t))
              t,
        ];
        return fleet[warships % fleet.length];
      }
    }
    if (_s.crowd > 0 && _rules.citiesDiffer) {
      final free = _v.units.length + _v.unitsToSpare;
      if (_v.units.length * 100 >= free * _s.crowd) return null;
    }
    final allArmies = count(_w.isTroop);
    return allArmies < 10 + 4 * cities ? UnitType.army : null;
  }

  /// The gun that [city] should build, if any.
  UnitType? _wantsGun(
    City city,
    Landmass land,
    int armies,
    int Function(UnitType) count,
  ) {
    if (!_rules.has(UnitType.lightArtillery) || armies < 3) return null;
    if (_s.citiesPerBattery > 0 &&
        _v.sightings.values.any((e) => _isAircraft(e.type)) &&
        count(UnitType.antiAir) < _v.ownCities.length ~/ _s.citiesPerBattery) {
      return UnitType.antiAir;
    }
    if (!land.isContested) return null;
    final siege = count(UnitType.heavyArtillery);
    final drives = _s.trucks && _rules.has(UnitType.truck);
    if (siege < _s.siegeGuns &&
        // This takes long, so it is only for those who can spare a city.
        (drives && _v.ownCities.length >= 10 && armies >= land.need ||
            _nearEnemyCity(city.pos, 4) && _w.near[city.pos].any(_isBattery))) {
      return UnitType.heavyArtillery;
    }
    if (drives && count(UnitType.truck) < siege) return UnitType.truck;
    return count(UnitType.lightArtillery) * 12 < armies * _s.gunShare
        ? UnitType.lightArtillery
        : null;
  }

  /// Whether a heavy gun could fire at an enemy city from [pos].
  bool _isBattery(int pos) =>
      _w.isWalkable(pos) &&
      !_v.knownCities.containsKey(pos) &&
      _nearEnemyCity(pos, _rules[UnitType.heavyArtillery].fireRange);

  // -------------------------------------------------------------------- Guns

  /// What a salvo brings on average, for the best target in range.
  ({int pos, double worth})? _bestShot(Unit u) {
    if (!_v.canFire(u)) return null;
    ({int pos, double worth})? best;
    void consider(int pos, double worth) {
      if (worth > (best?.worth ?? 0)) best = (pos: pos, worth: worth);
    }

    for (final pos in _v.contacts) {
      final chance = _v.fireChance(u, pos);
      if (chance == null) continue;
      final type = _v.sightings[pos]!.type, damage = _rules[u.type].fireDamage;
      final hits = (_rules[type].hp + damage - 1) ~/ damage;
      var share = 0.0, next = 1.0;
      for (var i = 0; i < hits; i++) {
        next *= chance;
        share += next / hits;
      }
      consider(pos, share * _value(type));
    }
    for (final MapEntry(key: pos, value: enemy) in _v.sky.entries) {
      if (_v.fireFields(u).contains(pos)) {
        consider(pos, (_v.fireChance(u, pos) ?? 0) * _value(enemy.type));
      }
    }
    if (_rules[u.type].shellsCities) {
      for (final pos in _v.knownCities.keys) {
        // Half of what is being built, and lasting damage.
        if (_v.fireChance(u, pos) case final chance?) consider(pos, chance * 8);
      }
    }
    return best;
  }

  /// Takes heavy guns to where they can fire at a city.
  Command? _truck(Unit u) {
    final loaded = _v.units.values.any((o) => o.host == u.id);
    if (u.host != null) return null;
    bool isStop(int pos) =>
        _w.near[pos].any((n) => _isBattery(n) && !_w.occupied.contains(n));
    if (loaded) {
      if (isStop(u.pos)) {
        _landing.add(u.id);
        return null;
      }
      return _move(
        u,
        _w.stepTo(
          u,
          (pos) =>
              isStop(pos) &&
              _w.passable(Domain.land, pos, u.type) &&
              !_w.occupied.contains(pos),
        ),
      );
    }
    final guns = [
      for (final g in _v.units.values)
        if (_rules[g.type].towed &&
            g.host == null &&
            _w.landOf[g.pos] == _w.landOf[u.pos] &&
            !_nearEnemyCity(g.pos, _rules[g.type].fireRange))
          g,
    ];
    for (final g in guns) {
      if (!_v.routes.canHost(u, g)) continue;
      if (g.pos == u.pos) return Board(g.id, u.id);
      if (_grid.distance(g.pos, u.pos) == 1 &&
          !_v.ownCities.containsKey(u.pos) &&
          !g.fired) {
        return MoveUnit(g.id, u.pos);
      }
    }
    if (guns.isEmpty) return null;
    return _move(
      u,
      _w.stepTo(
        u,
        (pos) => guns.any(
          (g) => _v.ownCities.containsKey(g.pos)
              ? g.pos == pos
              : _grid.distance(g.pos, pos) == 1 &&
                    _w.passable(Domain.land, pos, u.type) &&
                    !_v.ownCities.containsKey(pos) &&
                    !_w.occupied.contains(pos),
        ),
      ),
    );
  }

  Command? _gun(Unit u) {
    if (_bestShot(u) case final shot?) return Fire(u.id, shot.pos);
    final stats = _rules[u.type];
    if (stats.towed) {
      if (!_v.ownCities.containsKey(u.pos) && !_landing.contains(u.host)) {
        return null;
      }
      final spot = _w.near[u.pos]
          .where((n) => _isBattery(n) && !_w.occupied.contains(n))
          .where((n) => !_v.contacts.contains(n))
          .firstOrNull;
      return spot == null ? null : MoveUnit(u.id, spot);
    }
    final targets = stats.firesBack
        ? _v.ownCities.keys
              .where((c) => _w.landOf[c] == _w.landOf[u.pos])
              .where((c) => _claimed(u.id, (p) => p == c) == 0)
              .toList()
        : [
            for (final e in _v.knownCities.entries)
              if (e.value != null && e.value != _v.player) e.key,
            for (final pos in _v.contacts)
              if (_v.sightings[pos]!.type case final type
                  when _rules.canFireAt(u.type, type) && _w.isLand(pos))
                pos,
          ];
    if (targets.isEmpty) return null;
    // A battery guards the city closest to the enemy.
    if (stats.firesBack) {
      int front(int city) => [
        for (final e in _v.knownCities.entries)
          if (e.value != null && e.value != _v.player)
            _grid.distance(city, e.key),
      ].fold(1 << 20, _min);
      targets.sort((a, b) {
        final d = front(a) - front(b);
        return d != 0 ? d : a - b;
      });
      targets.length = 1;
      _claims[u.id] = targets.single;
    }
    final distance = stats.firesBack ? 1 : stats.fireRange;
    bool isPost(int pos) =>
        !_v.knownCities.containsKey(pos) &&
        _w.passable(Domain.land, pos, u.type) &&
        targets.any((t) => _grid.distance(t, pos) == distance);
    if (isPost(u.pos)) return null;
    return _move(
      u,
      _w.stepTo(u, (pos) => isPost(pos) && !_w.occupied.contains(pos)),
    );
  }

  // ------------------------------------------------------------------ Armies

  Command? _army(Unit u) {
    // Leaving a trench in front of the enemy would be foolish.
    if (u.isDugIn && _w.near[u.pos].any(_v.contacts.contains)) return null;
    if (_keepsOpen(u)) return null;
    if (_breakSiege(u) case final command?) return command;
    if (_atHome.contains(u.id)) {
      final capital = _w.capital!;
      if (u.pos == capital) return null;
      final step = _w.stepTo(u, (pos) => pos == capital);
      if (step != null) return _move(u, step);
    }
    final strike = _strike(u);
    if (strike != null) return strike;
    if (_wantsAirBase(u)) return BuildAirbase(u.id);
    if (_idle.contains(u.id)) return _garrison(u) ?? _embark(u);
    final land = _w.landAt(u.pos)!;
    // Enough others are left to attack.
    if (land.armies.length > land.perCity) {
      if (_garrison(u, 4) case final step?) return step;
    }

    final reach = _w.distances([
      u.pos,
    ], (pos) => _w.passable(Domain.land, pos, u.type));
    int stepsTo(int target) {
      var best = -1;
      for (final n in _w.near[target]) {
        final d = reach[n];
        if (d >= 0 && (best < 0 || d < best)) best = d;
      }
      return best < 0 ? -1 : best + 1;
    }

    int? target;
    var best = 60;
    void consider(int pos, int steps, int extra) {
      if (steps < 0) return;
      final cost = steps + extra + 4 * _claimed(u.id, (p) => p == pos);
      if (cost < best) {
        best = cost;
        target = pos;
      }
    }

    for (final e in _v.knownCities.entries) {
      if (e.value != _v.player) {
        consider(
          e.key,
          stepsTo(e.key),
          e.value == null
              ? 0
              : _w.isEnemyCapital(e.key)
              ? -2 - _s.capitalPull
              : -2,
        );
      }
    }
    for (final pos in _v.contacts) {
      if (!_w.isLand(pos)) continue;
      final danger = _v.ownCities.keys.any((c) => _grid.distance(c, pos) <= 4);
      if (danger || _grid.distance(u.pos, pos) <= 3) {
        consider(pos, stepsTo(pos), danger ? -4 : 0);
      }
    }
    // Explorers keep away from each other.
    for (var pos = 0; pos < reach.length; pos++) {
      if (reach[pos] <= 0 || reach[pos] + 3 >= best) continue;
      if (_w.occupied.contains(pos) || !_w.bordersUnknown(pos)) continue;
      final others = _claimed(u.id, (p) => _grid.distance(p, pos) <= 4);
      final dull = _s.landGain == 0
          ? 0
          : (49 - _unknownNear(pos)) * _s.landGain ~/ 10;
      consider(pos, reach[pos], 3 + 6 * others + dull);
    }
    final goal = target;
    if (goal == null) {
      if (_garrison(u) case final step?) return step;
      return _s.digsIn && _v.canDigIn(u) ? SetOrder(u.id, const DigIn()) : null;
    }
    _claims[u.id] = goal;
    if (_w.isEnemyCapital(goal) && _waitsAt(goal)) return _encircle(u, goal);
    return _move(u, _w.stepTo(u, (pos) => pos == goal));
  }

  /// Whether aircraft need a place to land where [u] stands.
  bool _wantsAirBase(Unit u) {
    if (_s.airBases == 0 ||
        !_rules.has(UnitType.airbase) ||
        !_rules[u.type].canSettle ||
        u.movesLeft < _rules.speed(u.type, u.hp) ||
        _v.knownCities.containsKey(u.pos) ||
        !_rules.canSettleOn(_v.groundAt(u.pos)) ||
        _w.near[u.pos].any(_v.contacts.contains)) {
      return false;
    }
    final bases = _v.units.values.where((o) => o.type == UnitType.airbase);
    return bases.length < _s.airBases &&
        _v.units.values.where((o) => _isAircraft(o.type)).length >= 3 &&
        _nearEnemyCity(u.pos, 10) &&
        !_nearEnemyCity(u.pos, 2) &&
        _v.ownCities.keys.every((c) => _grid.distance(c, u.pos) > 7) &&
        bases.every((b) => _grid.distance(b.pos, u.pos) > 7);
  }

  /// Attacks something worthwhile next to an army.
  /// Whether the capital at [pos] is to be cut off before anybody attacks it.
  bool _waitsAt(int pos) =>
      _s.sieges &&
      _rules.hasSieges &&
      _w.isEnemyCapital(pos) &&
      (_v.sieges[pos] ?? 0) < RuleSet.siegeTurns &&
      _v.ringAround(pos).isPossible &&
      _v.units.values
              .where(
                (u) =>
                    u.host == null &&
                    _w.isTroop(u.type) &&
                    _grid.distance(u.pos, pos) <= 2,
              )
              .length <
          _stormWith;

  /// Takes a place around [capital] that is still needed.
  Command? _encircle(Unit u, int capital) {
    final steps = _grid.distance(u.pos, capital);
    final ring = _v.ringAround(capital);
    // Whoever came out of the city to keep a field open has to go first.
    for (final n in _grid.neighbors(u.pos)) {
      if (ring.open.contains(n) &&
          _v.contacts.contains(n) &&
          _v.attackChance(u, n) != null) {
        return MoveUnit(u.id, n);
      }
    }
    if (steps == 1) {
      final without = _v.ringAround(capital, without: u.id);
      if (without.open.length > ring.open.length ||
          without.missing > ring.missing) {
        return null;
      }
    }
    bool isFree(int p) =>
        !_w.occupied.contains(p) &&
        !_v.contacts.contains(p) &&
        !_v.knownCities.containsKey(p);
    final wanted = (ring.open.isEmpty ? ring.places : ring.open)
        .where(isFree)
        .toSet();
    if (!ring.isClosedOnLand && wanted.isNotEmpty) {
      return _move(u, _w.stepTo(u, wanted.contains));
    }
    // The others wait behind them, to take the place of whoever falls.
    if (steps <= 2) return null;
    return _move(
      u,
      _w.stepTo(u, (p) => isFree(p) && _grid.distance(p, capital) <= 2),
    );
  }

  /// The own capital if nothing gets to it on land.
  int? get _besieged {
    final capital = _w.capital;
    return capital != null &&
            _s.sieges &&
            _rules.hasSieges &&
            _v.ringAround(capital).isClosedOnLand
        ? capital
        : null;
  }

  /// Whether the own capital would be cut off if [u] left.
  bool _keepsOpen(Unit u) {
    final capital = _w.capital;
    return capital != null &&
        _s.sieges &&
        _rules.hasSieges &&
        _grid.distance(u.pos, capital) == 1 &&
        !_v.ringAround(capital).isClosed &&
        _v.ringAround(capital, without: u.id).isClosed;
  }

  /// Everybody near the own capital goes for the besieger whose loss opens the
  /// ring, all for the same one. If that is hopeless, one of those inside or
  /// outside takes a field next to it, which keeps that one open.
  Command? _breakSiege(Unit u) {
    final capital = _besieged;
    if (capital == null || _grid.distance(u.pos, capital) > _reliefRange) {
      return null;
    }
    final ring = _v.ringAround(capital);
    bool opens(int b) =>
        ring.besiegers.length <= ring.needed ||
        ring.places.any(
          (p) =>
              _grid.distance(p, b) <= 1 &&
              ring.besiegers.every((o) => o == b || _grid.distance(p, o) > 1),
        );
    double chance(int pos) => _v.attackChance(u, pos) ?? 0;
    final weak = ring.besiegers.where(opens).toList();
    final targets = weak.isEmpty ? ring.besiegers.toList() : weak;
    final near = [
      for (final b in targets)
        if (_grid.distance(u.pos, b) == 1 && chance(b) >= .5) b,
    ];
    if (near.isNotEmpty) {
      near.sort((a, b) {
        final better = chance(b).compareTo(chance(a));
        return better != 0 ? better : a - b;
      });
      return MoveUnit(u.id, near.first);
    }
    final free = ring.places.where(
      (p) =>
          !_v.contacts.contains(p) &&
          !_w.occupied.contains(p) &&
          !_v.knownCities.containsKey(p),
    );
    return _move(
      u,
      _w.stepTo(u, free.isEmpty ? targets.contains : free.contains),
    );
  }

  /// A ship in front of the capital keeps it supplied.
  Command? _supplyCapital(Unit u, {required Command? Function() otherwise}) {
    final capital = _besieged;
    if (capital == null ||
        !_rules.relieves(u.type, Terrain.sea) ||
        _grid.distance(u.pos, capital) > _reliefRange) {
      return otherwise();
    }
    final there = _v.ringAround(capital).relief;
    if (there.length == 1 && there.single == u.pos) return null;
    if (there.isNotEmpty) return otherwise();
    final step = _w.stepTo(
      u,
      (p) =>
          _grid.distance(p, capital) == 1 &&
          _v.terrain[p] == Terrain.sea &&
          !_w.occupied.contains(p) &&
          !_v.contacts.contains(p),
    );
    return step == null ? otherwise() : _move(u, step);
  }

  Command? _strike(Unit u) {
    int? enemy;
    for (final n in _w.near[u.pos]) {
      if (_w.isForeignCity(n)) {
        if (_waitsAt(n)) continue;
        return MoveUnit(u.id, n);
      }
      if (!_v.contacts.contains(n)) continue;
      final chance = _v.attackChance(u, n);
      if (chance == null) continue;
      final type = _v.sightings[n]!.type;
      if (_isFerry(type)) {
        // Unlikely to succeed, but up to six armies may be on board.
        enemy = n;
      } else if (type == UnitType.army ||
          type == UnitType.fighter ||
          chance > 0.45) {
        enemy ??= n;
      }
    }
    return enemy == null ? null : MoveUnit(u.id, enemy);
  }

  /// Boards a ship nearby or waits for one at the coast.
  Command? _embark(Unit u) {
    for (final ship in _v.units.values) {
      if (!_isFerry(ship.type) || !_v.routes.canHost(ship, u)) {
        continue;
      }
      if (ship.pos == u.pos) return Board(u.id, ship.id);
      if (_grid.distance(ship.pos, u.pos) == 1 &&
          !_v.ownCities.containsKey(ship.pos)) {
        return MoveUnit(u.id, ship.pos);
      }
    }
    final ports = _w.landAt(u.pos)!.ports;
    if (ports.contains(u.pos)) return null;
    bool shore(int pos) =>
        _w.isWalkable(pos, u.type) &&
        !_v.knownCities.containsKey(pos) &&
        _w.near[pos].any((n) => _v.terrain[n] == Terrain.sea);
    if (ports.isEmpty) {
      if (shore(u.pos)) return null;
      return _move(
        u,
        _w.stepTo(u, (pos) => shore(pos) && !_w.occupied.contains(pos)),
      );
    }
    return _move(u, _w.stepTo(u, ports.contains));
  }

  Command? _cargo(Unit u) {
    if (_v.ownCities.containsKey(u.pos)) return null;
    if (_v.units[u.host]!.type == UnitType.fort) {
      // Out again once the enemy is gone.
      return _strike(u) ?? (_front(u.pos) <= 12 ? null : _army(u));
    }
    // Nobody attacks while jumping out of an aircraft.
    if (!_isLift(_v.units[u.host]!.type)) {
      final strike = _strike(u);
      if (strike != null) return strike;
    }
    if (!_landing.contains(u.host)) return null;
    int? best;
    var bestCost = 1 << 20;
    for (final n in _w.near[u.pos]) {
      if (!_w.passable(Domain.land, n, u.type) || _w.occupied.contains(n)) {
        continue;
      }
      if (!_w.landAt(n)!.wantsArmies) continue;
      final d = _w.toForeignCity[n];
      final cost = d < 0 ? 1000 : d;
      if (cost < bestCost) {
        best = n;
        bestCost = cost;
      }
    }
    return _move(u, best);
  }

  Command? _move(Unit u, int? to) {
    if (to == null) return null;
    // Whoever has moved already may be too tired for difficult ground.
    if (_rules.hasCosts(u.type) &&
        u.movesLeft < _rules.speed(u.type, u.hp) &&
        !_v.ownCities.containsKey(to) &&
        _v.terrain[to] != null &&
        !_v.contacts.contains(to) &&
        !_w.isForeignCity(to) &&
        !_v.roads.contains(to) &&
        (_rules.enterCost(u.type, _v.terrain[to]!, _v.groundAt(to)) ?? 1) >
            u.movesLeft) {
      return null;
    }
    return MoveUnit(u.id, to);
  }

  // --------------------------------------------------------------- Engineers

  static bool _isBuilding(Unit u) => u.order is Construct || u.order is RoadTo;

  /// Steps from [city] to the closest known enemy.
  int _front(int city) => [
    for (final e in _v.knownCities.entries)
      if (e.value != null && e.value != _v.player) _grid.distance(city, e.key),
    for (final pos in _v.contacts)
      if (_w.isLand(pos)) _grid.distance(city, pos),
  ].fold(1 << 20, _min);

  /// Fields next to [city] that should have a mine. Every other one stays free
  /// for own units, and nothing is closed off completely.
  Iterable<int> _minefield(int city) => _w.near[city].where(
    (n) =>
        (_grid.x(n) + _grid.y(n)).isEven &&
        _w.isWalkable(n) &&
        !_v.knownCities.containsKey(n) &&
        !_v.contacts.contains(n) &&
        !_v.mines.contains(n) &&
        !_v.roads.contains(n) &&
        _w.near[n].where(_w.isWalkable).length >= 6,
  );

  bool get _wantsOil =>
      _rules.hasEconomy &&
      _s.citiesForOil > 0 &&
      _v.ownCities.length >= _s.citiesForOil;

  /// Resources within [reach] where an oil field could stand, the closest
  /// first.
  List<int> _openResources(List<int> reach, {int steps = 14}) => [
    for (final pos in _v.resources)
      if (reach[pos] >= 0 &&
          reach[pos] <= steps &&
          !_nearEnemyCity(pos, 2) &&
          !_own(UnitType.oilfield).any((u) => u.pos == pos))
        pos,
  ]..sort((a, b) => reach[a] != reach[b] ? reach[a] - reach[b] : a - b);

  /// Lets [u] build an oil field.
  Command? _drill(Unit u) {
    if (!_wantsOil) return null;
    final reach = _w.distances([
      u.pos,
    ], (pos) => _w.passable(_rules[u.type].domain, pos, u.type));
    for (final pos in _openResources(reach, steps: 20)) {
      // On board it cannot begin.
      if (pos == u.pos ? u.host != null : _w.occupied.contains(pos)) continue;
      if (_claimed(u.id, (p) => p == pos) > 0) continue;
      _claims[u.id] = pos;
      return pos == u.pos
          ? SetOrder(u.id, const Construct(Work.oilfield))
          : _move(u, _w.stepTo(u, (p) => p == pos));
    }
    return null;
  }

  Command? _engineer(Unit u) {
    if (_s.citiesPerEngineer == 0) {
      return u.host == null ? _army(u) : _cargo(u);
    }
    if (_isBuilding(u)) return null;
    if (_drill(u) case final command?) return command;
    final fronts = [
      for (final c in _v.ownCities.keys)
        if (_w.landOf[c] == _w.landOf[u.pos] && _front(c) <= 12) c,
    ]..sort((a, b) => _front(a) != _front(b) ? _front(a) - _front(b) : a - b);
    if (_s.mines) {
      final reach = _w.distances([
        u.pos,
      ], (pos) => _w.passable(Domain.land, pos, u.type));
      int? target;
      var best = 20;
      for (final city in fronts) {
        for (final pos in _minefield(city)) {
          final steps = reach[pos] + _front(city);
          if (reach[pos] < 0 || steps >= best) continue;
          if (pos != u.pos && _w.occupied.contains(pos)) continue;
          if (_claimed(u.id, (p) => p == pos) > 0) continue;
          best = steps;
          target = pos;
        }
      }
      if (target != null) {
        _claims[u.id] = target;
        return target == u.pos
            ? SetOrder(u.id, const Construct(Work.mine))
            : _move(u, _w.stepTo(u, (pos) => pos == target));
      }
    }
    if (_fortSite(u, fronts) case final site?) {
      _claims[u.id] = site;
      return site == u.pos
          ? SetOrder(u.id, const Construct(Work.fort))
          : _move(u, _w.stepTo(u, (pos) => pos == site));
    }
    if (_s.roads && _rules.has(UnitType.tank)) {
      for (final city in fronts) {
        if (_claimed(u.id, (p) => p == city) > 0) continue;
        final path = _v.routes.route(u, city);
        if (path == null || path.length < 3 || path.length > 14) continue;
        // Only where it helps those on wheels.
        final slow = path.where(
          (p) =>
              !_v.roads.contains(p) &&
              !_v.knownCities.containsKey(p) &&
              _rules.moveCost(UnitType.tank, _v.groundAt(p)) != 1,
        );
        if (slow.length < 3) continue;
        _claims[u.id] = city;
        return SetOrder(u.id, RoadTo(city));
      }
    }
    // The next road begins where it is, so it had better be in a city.
    return _v.ownCities.containsKey(u.pos) || u.host != null
        ? null
        : _move(u, _w.stepTo(u, _v.ownCities.containsKey));
  }

  Iterable<Unit> _own(UnitType type) =>
      _v.units.values.where((u) => u.type == type);

  /// Where a fort would stand in the way of those who come for a city.
  int? _fortSite(Unit u, List<int> fronts) {
    if (_own(UnitType.fort).length >= _s.forts || u.host != null) return null;
    final reach = _w.distances([
      u.pos,
    ], (pos) => _w.passable(Domain.land, pos, u.type));
    int? site;
    var best = 1 << 20;
    for (final city in fronts) {
      if (_front(city) < 4) continue;
      for (final pos in _grid.within(city, 2)) {
        if (_grid.distance(pos, city) != 2 || reach[pos] < 0) continue;
        if (!_w.isWalkable(pos) || _v.knownCities.containsKey(pos)) continue;
        if (pos != u.pos && _w.occupied.contains(pos)) continue;
        if (_own(UnitType.fort).any((f) => _grid.distance(f.pos, pos) <= 5)) {
          continue;
        }
        final cost = 4 * _front(pos) + reach[pos];
        if (cost < best) {
          best = cost;
          site = pos;
        }
      }
    }
    return site;
  }

  /// Leads an army without work into an empty fort nearby.
  Command? _garrison(Unit u, [int within = 8]) {
    if (_s.forts == 0 || !_rules.has(UnitType.fort) || u.isDugIn) return null;
    if (u.host != null) return null;
    for (final fort in _own(UnitType.fort)) {
      if (_w.landOf[fort.pos] != _w.landOf[u.pos] ||
          _grid.distance(fort.pos, u.pos) > within ||
          _front(fort.pos) > 12 ||
          _claimed(u.id, (p) => p == fort.pos) > 0 ||
          _v.units.values.any((o) => o.host == fort.id && _w.isTroop(o.type))) {
        continue;
      }
      _claims[u.id] = fort.pos;
      if (_grid.distance(fort.pos, u.pos) == 1) return MoveUnit(u.id, fort.pos);
      return _move(
        u,
        _w.stepTo(
          u,
          (pos) =>
              _grid.distance(pos, fort.pos) == 1 &&
              _w.passable(Domain.land, pos, u.type) &&
              !_w.occupied.contains(pos),
        ),
      );
    }
    return null;
  }

  /// The place at sea for a port that is closest to the enemy without being
  /// next to them, far from all that is there already.
  int? _portSite(int from) {
    final reach = _w.distances([from], (p) => _w.passable(Domain.sea, p));
    final docks = [
      ..._v.ownCities.keys.where(_v.isCoastal),
      for (final p in _own(UnitType.port)) p.pos,
    ];
    int? site;
    var best = 1 << 20;
    for (var pos = 0; pos < reach.length; pos++) {
      if (reach[pos] < 0 || reach[pos] > 25) continue;
      if (_v.terrain[pos] != Terrain.sea || _v.groundAt(pos) == Ground.deep) {
        continue;
      }
      if (pos != from && _w.occupied.contains(pos)) continue;
      if (_own(UnitType.oilfield).any((o) => o.pos == pos)) continue;
      if (docks.any((d) => _grid.distance(d, pos) < 7)) continue;
      if (_nearEnemyCity(pos, 3) || !_nearEnemyCity(pos, 10)) continue;
      final cost = reach[pos] + 6 * _dangerCount(pos, 4);
      if (cost < best) {
        best = cost;
        site = pos;
      }
    }
    return site;
  }

  Command? _seaBee(Unit u) {
    if (_isBuilding(u)) return null;
    final city = _v.ownCities.containsKey(u.pos);
    if (_drill(u) case final command?) return command;
    if (_s.citiesPerPort > 0 &&
        _own(UnitType.port).length < _v.ownCities.length ~/ _s.citiesPerPort) {
      if (_portSite(u.pos) case final site?) {
        return site == u.pos
            ? SetOrder(u.id, const Construct(Work.port))
            : _move(u, _w.stepTo(u, (pos) => pos == site));
      }
    }
    // Inside the port it built it is as safe as at home.
    return city || u.host != null
        ? null
        : _move(u, _w.stepTo(u, _v.ownCities.containsKey));
  }

  /// Whether ships are repaired there.
  bool _isDock(int pos) =>
      _v.ownCities.containsKey(pos) ||
      _own(UnitType.port).any((p) => p.pos == pos);

  /// Takes a damaged ship to the closest city or port.
  Command? _toDock(Unit u) {
    for (final n in _w.near[u.pos]) {
      if (_isDock(n) && (_v.ownCities.containsKey(n) || _portTakes(n, u))) {
        return MoveUnit(u.id, n);
      }
    }
    return _move(
      u,
      _w.stepTo(
        u,
        (pos) =>
            _v.ownCities.containsKey(pos) ||
            _w.near[pos].any((n) => _portTakes(n, u)) &&
                _w.passable(Domain.sea, pos) &&
                !_w.occupied.contains(pos),
      ),
    );
  }

  bool _portTakes(int pos, Unit ship) =>
      _own(UnitType.port)
          .any((p) => p.pos == pos && _v.routes.canHost(p, ship));

  // ------------------------------------------------------------------- By air

  /// Flies idle armies to a landmass that needs them.
  Command? _lift(Unit u) {
    final stats = _rules[u.type];
    bool open(int pos) =>
        !_v.contacts.contains(pos) &&
        !_w.isForeignCity(pos) &&
        (_v.terrain[pos] == null ||
            _rules.enterCost(u.type, _v.terrain[pos]!, _v.groundAt(pos)) !=
                null);
    final reach = _w.distances([u.pos], open);
    final home = _w.distances(_v.ownCities.keys, open);
    // Without fuel to care for it is still slow.
    final range = u.fuel == null
        ? 14
        : u.movesLeft + (u.fuel! - 1) * stats.speed - 2;
    Command? fly(int target) {
      final rest = _w.distances([target], open);
      int? best;
      for (final n in _w.near[u.pos]) {
        if (!open(n) || rest[n] < 0 || rest[n] >= rest[u.pos]) continue;
        final taken = _w.occupied.contains(n);
        if (u.movesLeft == 1 && taken) continue;
        if (best == null || rest[n] < rest[best]) best = n;
      }
      return best == null ? null : MoveUnit(u.id, best);
    }

    final cargo = _v.routes.cargoCount(u);
    final inCity = _v.ownCities.containsKey(u.pos);
    int? target;
    var best = 1 << 20;
    for (var pos = 0; pos < reach.length; pos++) {
      if (reach[pos] < 0 || home[pos] < 0) continue;
      if (reach[pos] + (u.fuel == null ? 0 : home[pos]) > range) continue;
      if (pos != u.pos && _w.occupied.contains(pos)) continue;
      for (final n in _w.near[pos]) {
        final land = _w.landAt(n);
        if (land == null || !land.wantsArmies || land.foreignCities == 0) {
          continue;
        }
        final march = _w.toForeignCity[n];
        if (march <= 0 ||
            !_w.passable(Domain.land, n) ||
            _v.ownCities.containsKey(n) ||
            _w.occupied.contains(n)) {
          continue;
        }
        final cost =
            reach[pos] ~/ stats.speed +
            march +
            6 * _claimed(u.id, (p) => _grid.distance(p, pos) <= 2);
        if (cost < best) {
          best = cost;
          target = pos;
        }
      }
    }
    if (inCity && target != null) {
      for (final id in _idle) {
        final army = _v.units[id];
        if (army != null &&
            army.pos == u.pos &&
            army.host == null &&
            _v.routes.canHost(u, army)) {
          return Board(id, u.id);
        }
      }
    }
    if (cargo > 0) {
      if (target != null) {
        _claims[u.id] = target;
        if (target == u.pos) {
          _landing.add(u.id);
          return null;
        }
        return fly(target);
      }
      if (inCity) return null;
    }
    // Back, or to where armies wait.
    int? base;
    var near = 1 << 20;
    for (final c in _v.ownCities.keys) {
      if (reach[c] < 0 || reach[c] > range + 2) continue;
      final waiting = _idle.any(
        (id) => _v.units[id]?.pos == c && _v.units[id]?.host == null,
      );
      final cost = reach[c] + (waiting ? 0 : 8);
      if (cost < near) {
        near = cost;
        base = c;
      }
    }
    return base == null || base == u.pos ? null : fly(base);
  }

  // -------------------------------------------------------------- Transports

  Command? _transport(Unit ship) {
    final cargo = _v.routes.cargoCount(ship);
    final room = _rules.capacity(ship.type, ship.hp) - _v.routes.loadOf(ship);
    final reach = _w.distances([ship.pos], (p) => _w.passable(Domain.sea, p));
    if (cargo > 0 && !_waitForMore(ship, cargo, room)) {
      final landing = _landingPlace(ship, reach);
      if (landing != null) {
        _claims[ship.id] = landing.land;
        if (landing.from == ship.pos) {
          _landing.add(ship.id);
          return null;
        }
        return _move(ship, _w.stepTo(ship, (p) => p == landing.from));
      }
      return _exploreSea(ship, reach);
    }
    if (cargo > 0) return null;
    final pickup = _pickup(ship, reach);
    if (pickup != null) {
      _claims[ship.id] = pickup;
      if (pickup == ship.pos) return null;
      return _move(ship, _w.stepTo(ship, (p) => p == pickup));
    }
    return _exploreSea(ship, reach);
  }

  /// Whether more armies will soon board here.
  bool _waitForMore(Unit ship, int cargo, int room) {
    if (room <= 0) return false;
    final inPort = _v.ownCities.containsKey(ship.pos);
    bool isComing(Unit u, int within) =>
        _idle.contains(u.id) &&
        u.host == null &&
        _rules[u.type].weight <= room &&
        _grid.distance(u.pos, ship.pos) <= within;
    if (_v.units.values.any((u) => isComing(u, 1))) return true;
    if (!inPort || cargo >= _s.fullLoad) return false;
    if (_v.units.values.any((u) => isComing(u, 6))) return true;
    // A single army takes a city only every other time.
    return cargo == 1 &&
        _v.ownCities.values.any(
          (c) =>
              c.production == UnitType.army &&
              _grid.distance(c.pos, ship.pos) <= 6,
        );
  }

  /// The best field at sea to land from and the land next to it.
  ({int from, int land})? _landingPlace(Unit ship, List<int> reach) {
    ({int from, int land})? best;
    var bestCost = 1 << 20;
    final claimedLands = <int, int>{};
    for (final e in _claims.entries) {
      final other = _v.units[e.key];
      if (e.key == ship.id || other == null || !_isFerry(other.type)) {
        continue;
      }
      claimedLands.update(_w.landOf[e.value], (n) => n + 1, ifAbsent: () => 1);
    }
    for (var pos = 0; pos < reach.length; pos++) {
      final sailing = reach[pos];
      if (sailing < 0 || _v.terrain[pos] != Terrain.sea) continue;
      if (sailing ~/ 2 - _s.capitalPull >= bestCost) continue;
      if (sailing > 0 && _w.occupied.contains(pos)) continue;
      for (final n in _w.near[pos]) {
        final land = _w.landAt(n);
        if (land == null || !land.wantsArmies) continue;
        final int march;
        if (_w.isForeignCity(n)) {
          march = 0;
        } else if (_w.passable(Domain.land, n) && !_w.occupied.contains(n)) {
          final d = _w.toForeignCity[n];
          march = d < 0 ? 12 : d;
        } else {
          continue;
        }
        final others = claimedLands[_w.landOf[n]] ?? 0;
        final cost =
            sailing ~/ 2 +
            march +
            10 * others -
            (_isNearCapital(n) ? _s.capitalPull : 0) +
            (_s.dangerCost == 0 ? 0 : _danger(pos));
        if (cost < bestCost) {
          bestCost = cost;
          best = (from: pos, land: n);
        }
      }
    }
    return best;
  }

  bool _isNearCapital(int pos) => _v.capitals.keys.any(
    (c) => _w.isEnemyCapital(c) && _grid.distance(c, pos) <= 4,
  );

  /// Where the most idle armies wait without going too far.
  int? _pickup(Unit ship, List<int> reach) {
    final waiting = <int, int>{};
    for (final id in _idle) {
      final u = _v.units[id];
      if (u == null || u.host != null) continue;
      final ports = _w.landAt(u.pos)!.ports;
      if (ports.isNotEmpty) {
        final port = ports.reduce(
          (a, b) =>
              _grid.distance(a, u.pos) <= _grid.distance(b, u.pos) ? a : b,
        );
        waiting.update(port, (n) => n + 1, ifAbsent: () => 1);
      } else {
        for (final n in _w.near[u.pos]) {
          if (_v.terrain[n] == Terrain.sea &&
              (n == ship.pos || !_w.occupied.contains(n))) {
            waiting.update(n, (c) => c + 1, ifAbsent: () => 1);
          }
        }
      }
    }
    int? best;
    var bestCost = 1 << 20;
    for (final MapEntry(key: pos, value: armies) in waiting.entries) {
      if (reach[pos] < 0) continue;
      final others = _claimed(ship.id, (p) => _grid.distance(p, pos) <= 1);
      final cost = reach[pos] ~/ 2 - 3 * _min(armies, 6) + 12 * others;
      if (cost < bestCost) {
        bestCost = cost;
        best = pos;
      }
    }
    if (best != null) return best;
    // Nobody waits yet: be ready where armies are built.
    if (_v.ownCities.containsKey(ship.pos)) return null;
    if (_v.terrain.contains(null)) return null;
    for (final c in _v.ownCities.keys) {
      if (reach[c] >= 0 && (best == null || reach[c] < reach[best])) best = c;
    }
    return best;
  }

  /// Sails to the nearest place with something to discover.
  Command? _exploreSea(Unit ship, List<int> reach) {
    int? target;
    var best = 1 << 20;
    for (var pos = 0; pos < reach.length; pos++) {
      if (reach[pos] <= 0 || reach[pos] >= best) continue;
      if (_w.occupied.contains(pos) || !_w.bordersUnknown(pos)) continue;
      final cost =
          reach[pos] +
          (_s.seaGain == 0 ? 0 : (49 - _unknownNear(pos)) * _s.seaGain ~/ 10) +
          15 * _claimed(ship.id, (p) => _grid.distance(p, pos) <= 5);
      if (cost < best) {
        best = cost;
        target = pos;
      }
    }
    if (target == null) return null;
    _claims[ship.id] = target;
    return _move(ship, _w.stepTo(ship, (p) => p == target));
  }

  /// What enemy warships near [pos] cost a transport there.
  int _danger(int pos) =>
      _s.dangerCost *
      _v.contacts
          .where(
            (c) =>
                _isWarship(_v.sightings[c]!.type) &&
                _grid.distance(c, pos) <= 3,
          )
          .length;

  bool _isThreatened(int city) => _v.contacts.any(
    (pos) => _w.isLand(pos) && _grid.distance(city, pos) <= 4,
  );

  // ---------------------------------------------------------------- Warships

  bool _guards(Unit u, int transport) => switch (u.order) {
    Escort(:final ship) => ship == transport,
    _ => u.guards == transport,
  };

  /// Whether [u] follows a transport with troops on board.
  bool _isEscorting(Unit u) => switch (u.order) {
    Escort(:final ship) =>
      _s.escorts > 0 && _v.units.values.any((o) => o.host == ship),
    _ => false,
  };

  /// Follows a loaded transport nearby that nobody protects yet.
  Command? _escort(Unit u, List<int> reach) {
    if (u.hp * 2 <= _rules[u.type].hp) return null;
    int? ship;
    var best = _s.escorts + 1;
    for (final t in _v.units.values) {
      if (t.type != UnitType.transport ||
          _v.ownCities.containsKey(t.pos) ||
          _v.routes.cargoCount(t) < 3 ||
          _v.units.values.any((o) => _guards(o, t.id))) {
        continue;
      }
      for (final n in _w.near[t.pos]) {
        if (reach[n] >= 0 && reach[n] < best) {
          best = reach[n];
          ship = t.id;
        }
      }
    }
    return ship == null ? null : SetOrder(u.id, Escort(ship));
  }

  int _value(UnitType t) => t == UnitType.transport ? 45 : _rules[t].buildTime;

  /// What an attack brings on average; negative if it costs more.
  double _gain(Unit u, Sighting enemy, int pos) {
    final p = winChance(
      _rules,
      u.type,
      u.hp,
      enemy.type,
      attack: _rules.strength(u.type, u.hp, _v.efficiency.combat),
      defense: _v.efficiencies[enemy.owner].combat,
      ground: _v.groundAt(pos),
      dugIn: enemy.dugIn,
      shift: _rules.readinessShift(u.readiness, RuleSet.startReadiness),
    );
    return p * _value(enemy.type) - (1 - p) * _value(u.type) * 0.8;
  }

  /// Dives where enemies are and rises to get ahead, null to stay as it is.
  UnitType? _depth(Unit u) {
    final (:up, :down) = _rules.depthsOf(u.type);
    if ((up ?? down) == null || _isDock(u.pos)) return null;
    if (_v.knownCities.containsKey(u.pos)) return null;
    if (u.fired || u.movesLeft < _rules.speed(u.type, u.hp)) return null;
    bool near(int within, [bool Function(UnitType)? wanted]) => _v.contacts.any(
      (c) =>
          _grid.distance(c, u.pos) <= within &&
          _rules[_v.sightings[c]!.type].domain == Domain.sea &&
          (wanted == null || wanted(_v.sightings[c]!.type)),
    );
    bool hunts(UnitType t) => _rules[t].detectsStealth;
    switch (u.type) {
      case UnitType.surfacedSub:
        return near(4) || _nearEnemyCity(u.pos, 5) ? down : null;
      case UnitType.submarine:
        if (u.hp < _rules[u.type].hp &&
            near(2, hunts) &&
            _v.groundAt(u.pos) == Ground.deep) {
          return down;
        }
        return near(7) || _nearEnemyCity(u.pos, 8) ? null : up;
      default:
        return near(3, hunts) ? null : up;
    }
  }

  Command? _warship(Unit u) {
    final stats = _rules[u.type];
    if (_depth(u) case final to?) return ChangeDepth(u.id, to);
    if (stats.deep) return null;
    final reach = _w.distances([u.pos], (p) => _w.passable(Domain.sea, p));
    final inPort = _isDock(u.pos);

    int? prey;
    var bestWorth = 0.0;
    for (final pos in _v.contacts) {
      final type = _v.sightings[pos]!.type;
      if (_v.knownCities.containsKey(pos)) continue;
      if (!_rules.canAttack(u.type, type)) continue;
      var steps = -1;
      for (final n in _w.near[pos]) {
        if (reach[n] >= 0 && (steps < 0 || reach[n] < steps)) steps = reach[n];
      }
      if (steps < 0 || steps > (_isEscorting(u) ? 2 : 10)) continue;
      final worth = _gain(u, _v.sightings[pos]!, pos) / (steps + 2);
      if (worth > bestWorth) {
        bestWorth = worth;
        prey = pos;
      }
    }
    if (_s.fires && !_isEscorting(u)) {
      if (_bestShot(u) case final shot?) {
        final attack = prey != null && _grid.distance(prey, u.pos) == 1
            ? _gain(u, _v.sightings[prey]!, prey)
            : 0;
        if (shot.worth > attack) return Fire(u.id, shot.pos);
      }
    }
    if (prey != null) {
      _claims[u.id] = prey;
      return _move(u, _w.stepTo(u, (p) => p == prey));
    }
    if (u.hp < stats.hp && (inPort || u.hp * 2 <= stats.hp)) {
      return inPort ? null : _toDock(u);
    }
    if (_s.escorts > 0) {
      if (_isEscorting(u)) return null;
      final escort = _escort(u, reach);
      if (escort != null) return escort;
    }
    final explore = _exploreSea(u, reach);
    if (explore != null) return explore;
    // Lie in wait off an enemy port.
    int? post;
    var best = 1 << 20;
    for (final e in _v.knownCities.entries) {
      if (e.value == null || e.value == _v.player) continue;
      for (final n in _w.near[e.key]) {
        if (_v.terrain[n] != Terrain.sea || reach[n] < 0) continue;
        if (n != u.pos && _w.occupied.contains(n)) continue;
        final cost =
            reach[n] + 20 * _claimed(u.id, (p) => _grid.distance(p, n) <= 2);
        if (cost < best) {
          best = cost;
          post = n;
        }
      }
    }
    if (post == null) return null;
    _claims[u.id] = post;
    return post == u.pos ? null : _move(u, _w.stepTo(u, (p) => p == post));
  }

  // ---------------------------------------------------------------- Carriers

  /// Takes fighters to where they can reach enemy cities.
  Command? _carrier(Unit u) {
    final stats = _rules[u.type];
    final inPort = _v.ownCities.containsKey(u.pos);
    if (inPort && u.hp < stats.hp) return null;
    final aboard = _v.routes.cargoCount(u);
    final cities = _w.distances(
      _v.ownCities.keys,
      (p) => !_v.contacts.contains(p) && !_w.isForeignCity(p),
    );
    // Those still in the air must find the ship where they left it.
    var out = 0;
    for (final f in _v.units.values) {
      if (f.type != UnitType.fighter || f.host != null) continue;
      if (_v.ownCities.containsKey(f.pos)) continue;
      if (_grid.distance(f.pos, u.pos) > 20) continue;
      final range = f.movesLeft + (f.fuel! - 1) * _rules[f.type].speed;
      final back = cities[f.pos];
      if (back < 0 || back > range - 2) return null;
      out++;
    }
    final reach = _w.distances([u.pos], (p) => _w.passable(Domain.sea, p));
    final weak = u.hp * 2 <= stats.hp;
    final full = _min(_s.airWing, _rules.capacity(u.type, u.hp));
    if (inPort ? aboard < _min(full, 3) : weak || aboard + out < 1) {
      return inPort ? null : _move(u, _w.stepTo(u, _v.ownCities.containsKey));
    }
    int? post;
    var best = 1 << 20;
    for (var pos = 0; pos < reach.length; pos++) {
      if (reach[pos] < 0 || _v.terrain[pos] != Terrain.sea) continue;
      if (pos != u.pos && _w.occupied.contains(pos)) continue;
      var near = 1 << 20;
      var targets = 0;
      for (final e in _v.knownCities.entries) {
        if (e.value == null || e.value == _v.player) continue;
        final d = _grid.distance(e.key, pos);
        near = _min(near, d);
        if (d <= 9) targets++;
      }
      // Close enough to strike, but out of sight.
      if (near < 3 || near > 9) continue;
      final cost =
          reach[pos] + 2 * near - 3 * targets + 6 * _dangerCount(pos, 4);
      if (cost < best) {
        best = cost;
        post = pos;
      }
    }
    if (post == null || post == u.pos) return null;
    _claims[u.id] = post;
    return _move(u, _w.stepTo(u, (p) => p == post));
  }

  bool _nearEnemyCity(int pos, int within) => _v.knownCities.entries.any(
    (e) =>
        e.value != null &&
        e.value != _v.player &&
        _grid.distance(e.key, pos) <= within,
  );

  int _dangerCount(int pos, int within) => _v.contacts
      .where(
        (c) =>
            _isWarship(_v.sightings[c]!.type) &&
            _grid.distance(c, pos) <= within,
      )
      .length;

  // -------------------------------------------------------------- Air routes

  /// Whether [u] is on its way between two own cities.
  bool _isTransferring(Unit u) => switch (u.order) {
    GoTo(:final target) =>
      _s.airRoutes && _isAircraft(u.type) && _v.ownCities.containsKey(target),
    _ => false,
  };

  /// Sends fighters from the cities behind to those at the front.
  Command? _airRoute() {
    final enemies = [
      for (final e in _v.knownCities.entries)
        if (e.value != null && e.value != _v.player) e.key,
    ];
    int front(int city) =>
        enemies.map((e) => _grid.distance(city, e)).fold(1 << 20, _min);
    final range = _rules[UnitType.fighter].range! - 3;
    for (final c in _v.ownCities.values) {
      int? to;
      if (enemies.isNotEmpty && front(c.pos) > 10) {
        var best = front(c.pos) - 4;
        for (final other in _v.ownCities.keys) {
          if (other == c.pos || _grid.distance(c.pos, other) > range) continue;
          if (front(other) < best) {
            best = front(other);
            to = other;
          }
        }
      }
      // Changing between equal ones all the time would lead nowhere.
      final now = c.airRoute;
      if (to != null && now != null && front(now) <= front(to)) continue;
      if (now != to) return SetAirRoute(c.pos, to);
    }
    return null;
  }

  // ---------------------------------------------------------------- Fighters

  // ---------------------------------------------------- Satellites, missiles

  /// Every field a missile of this type can strike, from its city on.
  int _range(UnitType type) =>
      // The launch and coming down cost one move each.
      _rules[type].speed * (_rules[type].fuel! + 1) - 2;

  UnitType? _wantsOrbital(
    City city,
    int cities,
    int Function(bool Function(UnitType)) count,
  ) {
    final enemies = _enemyCities.toList();
    if (enemies.isEmpty) return null;
    // They take long and never capture anything: one at a time is enough.
    if (_v.ownCities.values.any(
      (c) =>
          c.pos != city.pos &&
          c.production != null &&
          _rules[c.production!].domain == Domain.orbit,
    )) {
      return null;
    }
    bool lacks(int perUnit, bool Function(UnitType) wanted) =>
        perUnit > 0 && count(wanted) < cities ~/ perUnit;
    if (lacks(_s.citiesPerSatellite, (t) => t == UnitType.scoutSatellite)) {
      return UnitType.scoutSatellite;
    }
    // Somebody is looking down on us.
    if (_v.sky.values.any((e) => !_rules[e.type].explodes) &&
        lacks(_s.citiesPerSatellite, (t) => t == UnitType.armedSatellite)) {
      return UnitType.armedSatellite;
    }
    final near = enemies
        .map((c) => _grid.distance(city.pos, c))
        .reduce((a, b) => a < b ? a : b);
    for (final (perUnit, nuclear, short, long) in [
      (_s.citiesPerNuke, true, UnitType.shortNuke, UnitType.longNuke),
      (_s.citiesPerMissile, false, UnitType.shortMissile, UnitType.longMissile),
    ]) {
      if (!_rules.has(short) ||
          !lacks(
            perUnit,
            (t) => _rules[t].explodes && _rules[t].nuclear == nuclear,
          )) {
        continue;
      }
      if (near <= _range(short)) return short;
      if (near <= _range(long)) return long;
    }
    return null;
  }

  Iterable<int> get _enemyCities => _v.knownCities.entries
      .where((c) => c.value != null && c.value != _v.player)
      .map((c) => c.key);

  /// What it brings on average if [u] strikes [pos].
  double _strikeWorth(Unit u, int pos) {
    final chance = _v.strikeChance(u, pos);
    if (chance == null) return 0;
    final enemy = _v.contacts.contains(pos) ? _v.sightings[pos] : null;
    final isCity = _v.knownCities.containsKey(pos);
    if (_rules[u.type].nuclear) {
      if (isCity) {
        if (_v.knownCities[pos] == null) return 0;
        // Better a city that nobody else is about to capture.
        final soon = _v.units.values.any(
          (o) =>
              _w.isTroop(o.type) &&
              o.host == null &&
              _grid.distance(o.pos, pos) <= 3,
        );
        return chance * (soon ? 60 : 200);
      }
      return enemy == null ? 0 : chance * _value(enemy.type);
    }
    if (isCity) {
      final builds = _v.scouted[pos]?.production;
      return chance *
          (_s.wreckValue + (builds == null ? 6 : _value(builds) / 3));
    }
    if (enemy == null || _rules[enemy.type].deep) return 0;
    var all = 1.0;
    for (var hp = _rules[enemy.type].hp; hp > 0; hp--) {
      all *= chance;
    }
    return all * _value(enemy.type);
  }

  /// The best place to strike among [fields].
  int? _bestStrike(Unit u, Iterable<int> fields) {
    int? best;
    var worth = 0.0;
    for (final pos in fields) {
      // Not all of them at the same one.
      final w = _strikeWorth(u, pos) / (1 + _claimed(u.id, (p) => p == pos));
      if (w > worth) (best, worth) = (pos, w);
    }
    if (best != null) _claims[u.id] = best;
    return best;
  }

  Command? _orbital(Unit u) {
    final stats = _rules[u.type];
    if (!stats.explodes) return _satellite(u);
    if (u.flight == Flight.reentry) {
      final to = _bestStrike(u, _v.strikeFields(u));
      return to == null ? null : Detonate(u.id, to);
    }
    // How far it could still go before it has to come down, and strike then.
    final flies = u.flight == null
        ? _range(u.type)
        : u.movesLeft + (u.fuel! - 1) * stats.speed - 1 + stats.speed;
    final to = _bestStrike(u, [
      // Everybody else would be gone by the time it strikes.
      for (final pos in _enemyCities)
        if (_grid.distance(u.pos, pos) <= flies) pos,
    ]);
    if (u.flight == null) {
      // Not right behind another one, which would be in the way.
      final follows = _v.units.values.any(
        (o) =>
            o.flight != null &&
            _rules[o.type].explodes &&
            _grid.distance(o.pos, u.pos) <= 2 * stats.speed,
      );
      return to != null && !follows && _v.canLaunch(u) ? Launch(u.id) : null;
    }
    for (final pos in _w.near[u.pos]) {
      final enemy = _v.sky[pos];
      // Satellites are worth more than most of what is below.
      if (enemy != null && !stats.nuclear && _value(enemy.type) > 50) {
        return MoveUnit(u.id, pos);
      }
    }
    if (to == null ||
        _grid.distance(u.pos, to) <= stats.speed ||
        // The last move is needed to come down.
        u.fuel! <= 1 && u.movesLeft <= 1) {
      return Reenter(u.id);
    }
    if (_drift(u, to) case final way?) return way;
    // Somebody is in the way: past them, or wait as long as there is fuel.
    for (final pos in _w.near[u.pos]) {
      if (_grid.distance(pos, to) <= _grid.distance(u.pos, to) &&
          !_v.sky.containsKey(pos) &&
          !_v.units.values.any((o) => o.flight != null && o.pos == pos)) {
        return MoveUnit(u.id, pos);
      }
    }
    return u.fuel! > 1 ? null : Reenter(u.id);
  }

  /// One step through orbit towards [to], null if somebody is in the way.
  Command? _drift(Unit u, int to) {
    final here = _grid.distance(u.pos, to);
    for (final pos in _w.near[u.pos]) {
      if (_grid.distance(pos, to) < here &&
          !_v.sky.containsKey(pos) &&
          !_v.units.values.any((o) => o.flight != null && o.pos == pos)) {
        return MoveUnit(u.id, pos);
      }
    }
    return null;
  }

  /// Flies from one enemy city to the next, or to where nobody was before.
  Command? _satellite(Unit u) {
    if (u.flight == null) return _v.canLaunch(u) ? Launch(u.id) : null;
    if (_v.canFire(u)) {
      final shot = _bestShot(u);
      if (shot != null) return Fire(u.id, shot.pos);
    }
    int? to;
    var best = 1 << 20;
    void consider(int pos, int detour) {
      final d = _grid.distance(u.pos, pos) + detour;
      if (d < best && _claimed(u.id, (p) => _grid.distance(p, pos) < 6) == 0) {
        (to, best) = (pos, d);
      }
    }

    if (_rules[u.type].fireRange > 0) {
      for (final pos in _v.sky.keys) {
        consider(pos, -20);
      }
    }
    for (final pos in _enemyCities) {
      if (!_v.visible.contains(pos)) consider(pos, 0);
    }
    if (to == null) {
      for (var pos = 0; pos < _grid.size; pos++) {
        if (_w.isUnknown(pos)) consider(pos, 0);
      }
    }
    if (to == null) return null;
    _claims[u.id] = to!;
    return _drift(u, to!);
  }

  Command? _fighter(Unit u) {
    final stats = _rules[u.type];
    if (_isTransferring(u)) return null;
    final inCity = _v.ownCities.containsKey(u.pos);
    if (inCity) {
      for (final ship in _v.units.values) {
        if (ship.pos == u.pos &&
            ship.type == UnitType.carrier &&
            u.host == null &&
            _v.routes.cargoCount(ship) < _s.airWing &&
            _v.routes.canHost(ship, u)) {
          return Board(u.id, ship.id);
        }
      }
      // The ship takes them to the enemy.
      if (u.host != null) return null;
    }
    final atBase = inCity || u.host != null;
    if (atBase && u.fuel! < stats.fuel!) return null; // Refuels overnight.
    final range = u.movesLeft + (u.fuel! - 1) * stats.speed;
    bool open(int pos) => !_v.contacts.contains(pos) && !_w.isForeignCity(pos);
    final decks = {
      for (final ship in _v.units.values)
        if (!_v.ownCities.containsKey(ship.pos) &&
            (ship.id == u.host || _v.routes.canHost(ship, u)))
          ship.pos,
    };
    bool taken(int pos) => _w.occupied.contains(pos) && !decks.contains(pos);
    final toBase = _w.distances([..._v.ownCities.keys, ...decks], open);
    final reach = _w.distances([u.pos], open);
    const never = 1 << 20;
    int home(int pos) => toBase[pos] < 0 ? never : toBase[pos];
    // Enemies turning up on the way cost some detours.
    const reserve = 2;
    // Whoever cannot get back anyway does as much damage as possible.
    final doomed = home(u.pos) > range;
    final crowded = _v.units.values.any(
      (o) => o.id != u.id && o.id != u.host && o.pos == u.pos && o.host == null,
    );
    int? towards(int target) {
      final rest = _w.distances([target], open);
      int? best;
      for (final n in _w.near[u.pos]) {
        if (n == target) return n;
        if (!open(n) || rest[n] < 0) continue;
        // A turn cannot end above an own unit.
        if (u.movesLeft == 1 && taken(n)) continue;
        if (best == null || rest[n] < rest[best]) best = n;
      }
      return best;
    }

    /// Steps to attack [target], or null if the fighter would not get back.
    int? attack(int target, {bool raid = false}) {
      // The winner of a fight takes the place of its prey, a raider stays where
      // it is, and that must not be above an own unit when the turn ends.
      if (raid && u.movesLeft == 1 && crowded) return null;
      final back = raid ? 0 : 1 + _w.near[target].map(home).reduce(_min);
      int? best;
      for (final n in _w.near[target]) {
        if (reach[n] < 0) continue;
        final steps = reach[n] + 1;
        final whole = steps + (raid ? home(n) : back);
        if (doomed ? steps > range : whole > range - reserve) continue;
        if (best == null || steps < best) best = steps;
      }
      return best;
    }

    // Attack what endangers a city or is worth the risk.
    int? prey;
    var bestWorth = 0.0;
    for (final pos in _v.contacts) {
      if (_v.knownCities.containsKey(pos)) continue;
      final d = attack(pos);
      if (d == null) continue;
      final type = _v.sightings[pos]!.type;
      final danger =
          _w.isTroop(type) &&
          _v.ownCities.keys.any((c) => _grid.distance(c, pos) <= 3);
      final gain = _gain(u, _v.sightings[pos]!, pos) + (danger ? 12 : 0);
      final worth = gain / (d + 2);
      if (worth > bestWorth) {
        bestWorth = worth;
        prey = pos;
      }
    }
    if (prey != null) return _move(u, towards(prey));
    // Under way, nobody leaves the ship just to look around.
    if (u.host != null && !_nearEnemyCity(u.pos, 10)) return null;

    // Fly where the most can be seen while the way back is safe.
    int? next;
    var mostSeen = 0;
    for (final n in _w.near[u.pos]) {
      if (!open(n) || home(n) > range - reserve) continue;
      if (u.movesLeft == 1 && taken(n)) continue;
      final seen = _w.near[n].where(_w.isUnknown).length;
      if (seen > mostSeen) {
        mostSeen = seen;
        next = n;
      }
    }
    if (next != null) return MoveUnit(u.id, next);
    int? target;
    var best = 1 << 20;
    for (var pos = 0; pos < _grid.size; pos++) {
      if (_w.isUnknown(pos) || !_w.bordersUnknown(pos)) continue;
      final d = reach[pos];
      if (d <= 0 || d >= best || d + home(pos) > range - reserve) continue;
      final cost = d + 10 * _claimed(u.id, (p) => _grid.distance(p, pos) <= 5);
      if (cost < best) {
        best = cost;
        target = pos;
      }
    }
    if (target != null) {
      _claims[u.id] = target;
      return _move(u, towards(target));
    }

    int? raid;
    var shortest = never;
    var bestRaid = 0.0;
    for (final e in _v.knownCities.entries) {
      if (e.value == null || e.value == _v.player) continue;
      final d = attack(e.key, raid: true);
      if (d == null) continue;
      if (_s.smartRaids) {
        final report = _v.scouted[e.key];
        if (report != null && _v.turn - report.turn <= 12) {
          // On average half of it is done; every other attack fails.
          final built = report.production;
          final time = built == null ? 0 : _rules[built].buildTime;
          final harm = stats.wrecksCities ? _s.wreckValue : 0;
          final worth = (time / 2 + harm - stats.buildTime) / (d + 2);
          if (worth > bestRaid) {
            bestRaid = worth;
            raid = e.key;
          }
          continue;
        }
        // Have a look at it first, unless something better is known.
        if (bestRaid > 0 || d <= 1) continue;
      }
      if (d < shortest) {
        shortest = d;
        raid = e.key;
      }
    }
    if (raid != null) return _move(u, towards(raid));
    if (u.host != null) return null; // Stays with the ship.
    if (!atBase && decks.isNotEmpty) {
      // Back to the ship rather than to a city far behind.
      final deck = decks.reduce((a, b) => reach[a] <= reach[b] ? a : b);
      if (reach[deck] > 0 && reach[deck] <= range - 1) {
        return _move(u, towards(deck));
      }
    }
    if (_s.coastGuard) {
      // Another stretch of water every few turns.
      final waters = [
        for (var pos = 0; pos < _grid.size; pos++)
          if (reach[pos] > 0 &&
              _v.terrain[pos] == Terrain.sea &&
              !_w.occupied.contains(pos) &&
              home(pos) <= 6 &&
              reach[pos] + home(pos) <= range - reserve)
            pos,
      ];
      if (waters.isNotEmpty) {
        final leg = _v.turn ~/ 2 * 31 + u.id * 17;
        return _move(u, towards(waters[leg * 7919 % waters.length]));
      }
    }

    // Move on to the base closest to something interesting.
    int interest(int base) {
      var near = 1 << 20;
      for (var pos = 0; pos < _grid.size; pos++) {
        final enemy = _w.isForeignCity(pos) && _v.knownCities[pos] != null;
        if (enemy || _w.isUnknown(pos)) {
          near = _min(near, _grid.distance(base, pos));
        }
      }
      return near;
    }

    int? base;
    var bestBase = never * 2;
    for (final c in [
      ..._v.ownCities.keys,
      if (_s.airBases > 0)
        for (final o in _v.units.values)
          if (o.type == UnitType.airbase) o.pos,
    ]) {
      if (reach[c] < 0 || reach[c] > range) continue;
      // In doubt the nearest one counts, not the most interesting.
      final cost = reach[c] > range - reserve ? never + reach[c] : interest(c);
      if (cost < bestBase) {
        bestBase = cost;
        base = c;
      }
    }
    if (base == null || base == u.pos) return null;
    return _move(u, towards(base));
  }

  /// Unknown fields up to three steps away.
  int _unknownNear(int pos) {
    var n = 0;
    final x = _grid.x(pos), y = _grid.y(pos);
    for (var py = y - 3; py <= y + 3; py++) {
      if (py < 0 || py >= _grid.height) continue;
      for (var px = x - 3; px <= x + 3; px++) {
        if (px >= 0 && px < _grid.width && _w.isUnknown(_grid.at(px, py))) n++;
      }
    }
    return n;
  }
}

/// Plays one whole turn of the current player. [onApplied] receives every
/// step, for example to collect events. Returns the state afterwards.
GameState playComputerTurn(
  GameState state,
  ComputerLevel level, {
  void Function(Applied step)? onApplied,
}) {
  final turn = ComputerTurn(state, level, onApplied: onApplied);
  while (!turn.isOver) {
    turn.step();
  }
  return turn.state;
}

/// A turn in single steps, for platforms that must stay responsive.
class ComputerTurn {
  ComputerTurn(
    this.state,
    ComputerLevel level, {
    this.onApplied,
    Strategy? strategy,
  }) : player = state.currentPlayer,
       _turn = state.turn,
       _computer = ComputerPlayer(level, strategy: strategy);

  GameState state;
  final int player;
  final int _turn;
  final ComputerPlayer _computer;
  final void Function(Applied step)? onApplied;
  int _steps = 0;

  bool get isOver =>
      state.winner != null ||
      state.currentPlayer != player ||
      state.turn != _turn;

  void step() {
    // Far more than any turn needs: the game must go on in any case.
    final command = _steps++ < 5000
        ? _computer.next(viewFor(state, player))
        : const EndTurn();
    switch (applyCommand(state, player, command, autoCargo: false)) {
      case final Applied result:
        state = result.state;
        onApplied?.call(result);
      case Rejected():
        _computer.rejected(command);
    }
  }
}
