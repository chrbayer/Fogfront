import 'package:empire_core/empire_core.dart';

import 'strategy.dart';

/// Neighbours of every field. Built once per game, because path searches ask
/// for them all the time.
List<List<int>> neighborTable(Grid grid) => [
  for (var pos = 0; pos < grid.size; pos++)
    grid.neighbors(pos).toList(growable: false),
];

/// A connected piece of known land.
class Landmass {
  /// Known cities that belong to someone else or nobody.
  int foreignCities = 0;

  /// Whether an army could still discover something here.
  bool unexplored = false;

  /// Enemy land units in sight.
  int enemies = 0;

  /// Own armies on the ground.
  final armies = <Unit>[];
  final ports = <int>[];

  /// Own armies that can soon reach a foreign city.
  int attackers = 0;

  /// How many armies to send against one city.
  int perCity = 3;

  /// Armies wanted while something is left to discover here.
  int explorers = 2;

  /// Whether enemies have cities here or were seen on land.
  bool isContested = false;

  /// Troops that guard the own capital here.
  int guards = 0;

  /// Whether the capital of an enemy is here.
  bool hasCapital = false;

  /// Those among them that count twice.
  int tanks = 0;

  /// Armies that have something to do here.
  int get need => _wanted + (unexplored ? explorers : 0) + guards;
  int get _wanted => (foreignCities + (hasCapital ? 1 : 0)) * perCity + enemies;
  bool get wantsArmies =>
      _wanted > attackers + tanks || (unexplored && armies.length < 2);
}

/// What a computer player concludes from its view.
class World {
  World(this.view, this.near, this._strategy) {
    _findLand();
  }

  final PlayerView view;
  final Strategy _strategy;
  final List<List<int>> near;

  /// Index into [lands] for known land, otherwise -1.
  late final List<int> landOf;
  final lands = <Landmass>[];

  /// Fields taken by own units, outside of cities.
  late final Set<int> occupied = {
    for (final u in view.units.values)
      if (u.host == null &&
          u.flight == null &&
          !view.knownCities.containsKey(u.pos))
        u.pos,
  };

  /// Steps an army needs to the nearest foreign city, or -1.
  late final List<int> toForeignCity = distances([
    for (final c in view.knownCities.keys)
      if (isForeignCity(c)) c,
  ], (pos) => isWalkable(pos) && !isForeignCity(pos));

  Grid get grid => view.grid;

  bool isLand(int pos) => view.terrain[pos] == Terrain.land;

  /// Whether armies or others can go there, as far as the ground is concerned.
  bool isWalkable(int pos, [UnitType type = UnitType.army]) =>
      isLand(pos) && view.rules.moveCost(type, view.groundAt(pos)) != null;

  /// Those who conquer. Engineers could, but have better things to do.
  bool isTroop(UnitType type) =>
      view.rules[type].capturesCities && !view.rules[type].engineers;

  /// Whether [type] had better not step onto [pos].
  bool isMined(int pos, UnitType type) =>
      view.mines.contains(pos) && view.rules.strikesMines(type);
  bool isUnknown(int pos) => view.terrain[pos] == null;
  bool isForeignCity(int pos) =>
      view.knownCities.containsKey(pos) && !view.ownCities.containsKey(pos);
  bool isEnemyCapital(int pos) =>
      _strategy.capitalPull > 0 &&
      view.capitals.containsKey(pos) &&
      isForeignCity(pos);

  /// The own capital, if it is worth guarding.
  late final int? capital = _strategy.capitalGuard == 0
      ? null
      : view.capitals.entries
            .where((c) => c.value == view.player)
            .map((c) => c.key)
            .firstOrNull;

  /// Few at first, when every army is needed to find cities.
  late final int guards = capital == null
      ? 0
      : [
          _strategy.capitalGuard,
          view.ownCities.length ~/ 2,
        ].reduce((a, b) => a < b ? a : b);
  bool bordersUnknown(int pos) => near[pos].any(isUnknown);

  bool isAttacker(Unit army) {
    final steps = toForeignCity[army.pos];
    return steps >= 0 && steps <= _strategy.attackRange;
  }

  Landmass? landAt(int pos) => landOf[pos] < 0 ? null : lands[landOf[pos]];

  void _findLand() {
    landOf = List.filled(grid.size, -1);
    for (var start = 0; start < grid.size; start++) {
      if (landOf[start] >= 0 || !isLand(start)) continue;
      final land = Landmass(), id = lands.length;
      lands.add(land);
      landOf[start] = id;
      final queue = [start];
      for (var head = 0; head < queue.length; head++) {
        final pos = queue[head];
        if (isForeignCity(pos)) {
          land.foreignCities++;
          if (view.knownCities[pos] != null) land.isContested = true;
          if (isEnemyCapital(pos)) land.hasCapital = true;
        } else if (!land.unexplored && isWalkable(pos) && bordersUnknown(pos)) {
          land.unexplored = true;
        }
        if (view.ownCities.containsKey(pos) && view.isCoastal(pos)) {
          land.ports.add(pos);
        }
        if (view.contacts.contains(pos) &&
            view.rules[view.sightings[pos]!.type].domain == Domain.land) {
          land.enemies++;
          land.isContested = true;
        }
        for (final n in near[pos]) {
          if (landOf[n] < 0 && isLand(n)) {
            landOf[n] = id;
            queue.add(n);
          }
        }
      }
    }
    if (capital case final pos?) landAt(pos)!.guards = guards;
    final total = view.units.values.where((u) => isTroop(u.type));
    // Whoever has plenty attacks with more.
    final perCity = 3 + total.length ~/ 25;
    for (final land in lands) {
      land
        ..perCity = perCity
        ..explorers = land.armies.isEmpty && land.ports.isEmpty
            ? 2
            : _strategy.explorers;
    }
    for (final u in total) {
      if (u.host != null) continue;
      final land = landAt(u.pos)!;
      land.armies.add(u);
      if (!isAttacker(u)) continue;
      land.attackers++;
      if (u.type == UnitType.tank) land.tanks++;
    }
  }

  /// Whether a unit of [domain] may stand on [pos], own units aside.
  bool passable(Domain domain, int pos, [UnitType troop = UnitType.army]) {
    final terrain = view.terrain[pos];
    if (terrain == null || view.contacts.contains(pos)) return false;
    if (view.knownCities.containsKey(pos)) {
      return view.ownCities.containsKey(pos);
    }
    if (domain != Domain.air && isMined(pos, troop)) return false;
    return switch (domain) {
      Domain.air || Domain.orbit => true,
      Domain.land => isWalkable(pos, troop),
      Domain.sea =>
        terrain == Terrain.sea && view.groundAt(pos) != Ground.waste,
    };
  }

  /// Steps from the nearest of [from] to every field, or -1.
  List<int> distances(Iterable<int> from, bool Function(int) passable) {
    final result = List.filled(grid.size, -1);
    final queue = <int>[];
    for (final pos in from) {
      result[pos] = 0;
      queue.add(pos);
    }
    for (var head = 0; head < queue.length; head++) {
      final pos = queue[head];
      for (final n in near[pos]) {
        if (result[n] >= 0 || !passable(n)) continue;
        result[n] = result[pos] + 1;
        queue.add(n);
      }
    }
    return result;
  }

  bool _hasRoad(int pos) =>
      view.roads.contains(pos) &&
      isLand(pos) &&
      !view.mines.contains(pos) &&
      !view.contacts.contains(pos);

  /// Difficult land can only be entered and left along a road.
  bool _leadsTo(UnitType type, int from, int to) {
    if (view.knownCities.containsKey(from) ||
        view.knownCities.containsKey(to)) {
      return true;
    }
    return view.roads.contains(to)
        ? view.roads.contains(from) || isWalkable(to, type)
        : isWalkable(from, type) || !view.roads.contains(from);
  }

  /// The first step of [unit] towards the nearest [goal], or null. A goal may
  /// be a field the unit can only attack. Walks around own units if possible.
  int? stepTo(Unit unit, bool Function(int) goal) {
    final stats = view.rules[unit.type], domain = stats.domain;
    final troop = domain == Domain.land ? unit.type : UnitType.army;
    for (final around in const [true, false]) {
      if (view.rules.usesGround && stats.wheels) {
        // The quickest way is not always the shortest.
        final path = findNearest(
          grid,
          unit.pos,
          (n) =>
              goal(n) ||
              (passable(domain, n, troop) || _hasRoad(n)) &&
                  !(around && occupied.contains(n)),
          goal,
          cost: (n) => view.roads.contains(n)
              ? 1
              : view.rules.moveCost(unit.type, view.groundAt(n)) ?? 1,
          link: view.roads.isEmpty
              ? null
              : (from, to) => _leadsTo(unit.type, from, to),
        );
        if (path == null) continue;
        return occupied.contains(path.first) ? null : path.first;
      }
      final first = List.filled(grid.size, -1);
      first[unit.pos] = unit.pos;
      final queue = [unit.pos];
      for (var head = 0; head < queue.length; head++) {
        final pos = queue[head];
        for (final n in near[pos]) {
          if (first[n] >= 0) continue;
          final isGoal = goal(n);
          if (!isGoal &&
              (!passable(domain, n, troop) ||
                  (around && occupied.contains(n)))) {
            continue;
          }
          first[n] = pos == unit.pos ? n : first[pos];
          if (isGoal) {
            final step = first[n];
            // Behind an own unit: wait until it has moved on.
            return occupied.contains(step) ? null : step;
          }
          queue.add(n);
        }
      }
    }
    return null;
  }
}
