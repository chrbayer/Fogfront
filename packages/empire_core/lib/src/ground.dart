import 'grid.dart';
import 'rng.dart';
import 'ruleset.dart';

/// What land is like. Only matters in rules with [RuleSet.usesGround].
enum Ground {
  clear,
  forest,
  hills,
  river,
  swamp,
  desert,
  mountain,

  /// Too steep even for armies.
  peak,

  /// Sea far from any land. All other water counts as [clear].
  deep,

  /// What a nuclear missile leaves behind, on land or at sea. Only aircraft get
  /// across.
  waste;

  static Ground fromCode(int code) => values[code - 0x30];
}

/// One digit per field, for saving.
String groundToText(Iterable<Ground?> ground) =>
    [for (final g in ground) g == null ? '.' : g.index].join();

/// Marks the sea more than two fields away from land as deep.
void addDepths(Grid grid, List<Terrain> terrain, List<Ground> ground) {
  for (var pos = 0; pos < grid.size; pos++) {
    if (terrain[pos] == Terrain.sea &&
        ground[pos] == Ground.clear &&
        grid.within(pos, 2).every((p) => terrain[p] == Terrain.sea)) {
      ground[pos] = Ground.deep;
    }
  }
}

/// Spreads mountains, rivers, woods and so on over the land. Integers only, so
/// every platform creates the same map. Cities lie on clear ground and stay
/// connected for armies as they were.
List<Ground> createGround(
  Grid grid,
  List<Terrain> terrain,
  Set<int> cities,
  Rng rng, {
  bool depths = false,
}) {
  List<int> noise(int passes) {
    var field = [for (var i = 0; i < grid.size; i++) rng.nextInt(100000)];
    for (var pass = 0; pass < passes; pass++) {
      field = [
        for (var i = 0; i < grid.size; i++)
          () {
            var sum = field[i] * 2, count = 2;
            for (final n in grid.neighbors(i)) {
              sum += field[n];
              count++;
            }
            return sum ~/ count;
          }(),
      ];
    }
    return field;
  }

  final height = noise(2), wetness = noise(3);
  final result = List.filled(grid.size, Ground.clear);
  final land = [
    for (var i = 0; i < grid.size; i++)
      if (terrain[i] == Terrain.land) i,
  ];
  int by(List<int> field, int a, int b) =>
      field[a] != field[b] ? field[b] - field[a] : a - b;
  final high = [...land]..sort((a, b) => by(height, a, b));
  int share(int percent) => land.length * percent ~/ 100;
  for (final (i, pos) in high.indexed) {
    if (i >= share(24)) break;
    result[pos] = i < share(3)
        ? Ground.peak
        : i < share(11)
        ? Ground.mountain
        : Ground.hills;
  }
  final low = [
    for (final pos in land)
      if (result[pos] == Ground.clear) pos,
  ]..sort((a, b) => by(wetness, a, b));
  for (final (i, pos) in low.indexed) {
    if (i < share(5)) {
      result[pos] = Ground.swamp;
    } else if (i < share(27)) {
      result[pos] = Ground.forest;
    } else if (i >= low.length - share(9)) {
      result[pos] = Ground.desert;
    }
  }
  _rivers(grid, terrain, result, rng, land.length ~/ 90);
  for (final city in cities) {
    result[city] = Ground.clear;
  }
  _openPasses(grid, terrain, cities, result);
  if (depths) addDepths(grid, terrain, result);
  return result;
}

/// Lets [count] rivers run from high ground to the sea.
void _rivers(
  Grid grid,
  List<Terrain> terrain,
  List<Ground> ground,
  Rng rng,
  int count,
) {
  // Steps to the sea.
  final far = List.filled(grid.size, -1);
  final queue = [
    for (var i = 0; i < grid.size; i++)
      if (terrain[i] == Terrain.sea) i,
  ];
  for (final pos in queue) {
    far[pos] = 0;
  }
  for (var head = 0; head < queue.length; head++) {
    for (final n in grid.neighbors(queue[head])) {
      if (far[n] >= 0) continue;
      far[n] = far[queue[head]] + 1;
      queue.add(n);
    }
  }
  final springs = [
    for (var i = 0; i < grid.size; i++)
      if (far[i] >= 3 &&
          (ground[i] == Ground.hills || ground[i] == Ground.mountain))
        i,
  ];
  rng.shuffle(springs);
  final used = <int>[];
  for (final spring in springs) {
    if (used.length >= count) break;
    if (used.any((s) => grid.distance(s, spring) < 6)) continue;
    used.add(spring);
    var pos = spring;
    final course = {spring};
    while (far[pos] > 1) {
      // Now and then it runs along the slope instead of straight down.
      final aside = [
        for (final n in grid.neighbors(pos))
          if (far[n] == far[pos] &&
              !course.contains(n) &&
              !grid.neighbors(n).any((m) => m != pos && course.contains(m)))
            n,
      ];
      final down = [
        for (final n in grid.neighbors(pos))
          if (far[n] == far[pos] - 1) n,
      ];
      pos = aside.isNotEmpty && rng.nextInt(100) < 45
          ? aside[rng.nextInt(aside.length)]
          : down[rng.nextInt(down.length)];
      course.add(pos);
      if (ground[pos] == Ground.river) break;
      if (ground[pos] != Ground.peak) ground[pos] = Ground.river;
    }
  }
}

/// Turns peaks into mountains where they would keep armies from a city.
void _openPasses(
  Grid grid,
  List<Terrain> terrain,
  Set<int> cities,
  List<Ground> ground,
) {
  Set<int> around(int start, {required bool climb}) {
    final seen = {start};
    final open = [start];
    while (open.isNotEmpty) {
      for (final n in grid.neighbors(open.removeLast())) {
        if (terrain[n] == Terrain.land &&
            (climb || ground[n] != Ground.peak) &&
            seen.add(n)) {
          open.add(n);
        }
      }
    }
    return seen;
  }

  for (final city in cities) {
    final all = around(city, climb: true);
    final reached = around(city, climb: false);
    // Not only the cities: no corner of the land should be cut off.
    if (all.every((p) => ground[p] == Ground.peak || reached.contains(p))) {
      continue;
    }
    for (final pos in all) {
      if (ground[pos] == Ground.peak) ground[pos] = Ground.mountain;
    }
  }
}

/// Places for oil fields, one for every two cities: first one near each start,
/// then anywhere, a fourth of them in shallow water.
Set<int> createResources(
  Grid grid,
  List<Terrain> terrain,
  List<Ground> ground,
  List<int> cities,
  List<int> starts,
  Rng rng,
) {
  final spots = [for (var i = 0; i < grid.size; i++) i];
  rng.shuffle(spots);
  final result = <int>{};
  bool isFree(int pos, bool sea) =>
      (terrain[pos] == Terrain.sea) == sea &&
      ground[pos] != Ground.deep &&
      ground[pos] != Ground.peak &&
      cities.every((c) => grid.distance(c, pos) >= 2) &&
      result.every((r) => grid.distance(r, pos) >= 4);
  void place(int count, bool sea, bool Function(int pos) fits) {
    for (final pos in spots) {
      if (count == 0) return;
      if (isFree(pos, sea) && fits(pos)) {
        result.add(pos);
        count--;
      }
    }
  }

  for (final start in starts) {
    final near = _landWithin(grid, terrain, ground, start, 6);
    place(1, false, near.contains);
  }
  final count = cities.length ~/ 2;
  place(count ~/ 4, true, (_) => true);
  place(count - result.length, false, (_) => true);
  return result;
}

/// Land that troops reach from [start] in so many turns, on foot.
Set<int> _landWithin(
  Grid grid,
  List<Terrain> terrain,
  List<Ground> ground,
  int start,
  int turns,
) {
  final seen = {start};
  var edge = [start];
  for (var i = 0; i < turns; i++) {
    edge = [
      for (final pos in edge)
        for (final n in grid.neighbors(pos))
          if (terrain[n] == Terrain.land &&
              ground[n] != Ground.peak &&
              seen.add(n))
            n,
    ];
  }
  return seen;
}
