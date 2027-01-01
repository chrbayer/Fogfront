import 'package:empire_core/empire_core.dart' show Grid, Rng;

import 'battle.dart';
import 'troops.dart';

enum BattleSize {
  small(15, 11, 2, 4, 1),
  medium(20, 14, 2, 7, 2),
  large(26, 18, 3, 11, 2);

  const BattleSize(
    this.width,
    this.height,
    this.near,
    this.cities,
    this.barracks,
  );
  final int width, height;

  /// How many of the [cities] of each side lie close to its headquarters.
  final int near, cities, barracks;
}

/// Makes a land battle. The map looks the same from both sides, turned by half.
Battle newBattle(int seed, {required BattleSize size, bool fog = true}) {
  final rng = Rng(seed);
  while (true) {
    final battle = _draw(rng, size, fog);
    if (battle != null) return battle;
  }
}

Battle? _draw(Rng rng, BattleSize size, bool fog) {
  final w = size.width, h = size.height, grid = Grid(w, h);
  final fields = List.filled(grid.size, Field.plain);
  int other(int pos) => grid.size - 1 - pos;
  void put(int pos, Field f) => fields[pos] = fields[other(pos)] = f;
  int far(int a, int b) =>
      (grid.x(a) - grid.x(b)).abs() + (grid.y(a) - grid.y(b)).abs();
  int anywhere() => rng.nextInt(grid.size);

  // Patches of ground.
  void patches(Field f, int count, int fieldsEach) {
    for (var i = 0; i < count; i++) {
      var pos = anywhere();
      for (var n = 0; n < fieldsEach; n++) {
        put(pos, f);
        final next = [...grid.neighbors(pos).take(3)];
        pos = next[rng.nextInt(next.length)];
      }
    }
  }

  final share = grid.size ~/ 70;
  patches(Field.forest, share * 2, 4);
  patches(Field.hills, share, 4);
  patches(Field.mountain, share, 3);
  patches(Field.sea, share ~/ 2, 5);

  // Places, never side by side.
  final places = <int>[];
  int? place(Field f, bool Function(int pos) fits, [int apart = 2]) {
    for (var i = 0; i < 300; i++) {
      final pos = anywhere();
      if (!fits(pos) || far(pos, other(pos)) < 3) continue;
      if (places.any((p) => far(p, pos) < apart)) continue;
      put(pos, f);
      places.addAll([pos, other(pos)]);
      return pos;
    }
    return null;
  }

  bool inside(int p) =>
      grid.x(p) > 0 && grid.x(p) < w - 1 && grid.y(p) > 0 && grid.y(p) < h - 1;
  final home = place(
    Field.headquarters,
    (p) => inside(p) && grid.x(p) <= 2 && grid.y(p) != h ~/ 2,
  );
  if (home == null) return null;
  final barracks = <int>[];
  for (var i = 0; i < size.barracks; i++) {
    final b = place(
      Field.barracks,
      (p) => inside(p) && far(p, home) <= 5 && grid.x(p) <= w ~/ 3,
    );
    if (b == null) return null;
    barracks.add(b);
  }
  for (var i = 0; i < size.cities; i++) {
    final isNear = i < size.near;
    final pos = place(
      Field.city,
      (p) => isNear
          ? far(p, home) <= 6
          : far(p, home) > 6 && far(p, home) <= far(p, other(home)),
      3,
    );
    if (pos == null) return null;
  }

  // A road from one end to the other, and from the barracks to it.
  List<int>? road(int from, int to) {
    final cost = {from: 0}, before = <int, int>{};
    final open = [from];
    while (open.isNotEmpty) {
      open.sort((a, b) => cost[b]!.compareTo(cost[a]!));
      final pos = open.removeLast();
      if (pos == to) {
        final way = [to];
        while (way.last != from) {
          way.add(before[way.last]!);
        }
        return way;
      }
      for (final n in grid.neighbors(pos).where((n) => far(n, pos) == 1)) {
        final step = switch (fields[n]) {
          Field.road => 1,
          Field.plain || Field.city || Field.barracks => 3,
          Field.forest || Field.hills || Field.headquarters => 5,
          Field.mountain || Field.river => 9,
          Field.sea => 14,
        };
        final sum = cost[pos]! + step;
        if (sum >= (cost[n] ?? 1 << 30)) continue;
        cost[n] = sum;
        before[n] = pos;
        if (!open.contains(n)) open.add(n);
      }
    }
    return null;
  }

  void build(int from, int to) {
    for (final pos in road(from, to) ?? const <int>[]) {
      if (!fields[pos].canBeTaken) put(pos, Field.road);
    }
  }

  build(home, other(home));
  for (final b in barracks) {
    build(b, home);
  }

  final battle = Battle(
    grid: grid,
    fields: fields,
    owners: {
      for (var pos = 0; pos < grid.size; pos++)
        if (fields[pos].canBeTaken) pos: null,
    },
    troops: {},
    rng: Rng(rng.nextUint32()),
    fog: fog,
  );
  // Everything can be reached, by tanks too.
  final reached = {home}, open = [home];
  while (open.isNotEmpty) {
    for (final n in battle.around(open.removeLast())) {
      if (fields[n].costFor(Gait.wheels) != null && reached.add(n)) open.add(n);
    }
  }
  if (!battle.owners.keys.every(reached.contains)) return null;

  for (final (player, turned) in const [(0, false), (1, true)]) {
    int mine(int pos) => turned ? other(pos) : pos;
    battle.owners[mine(home)] = player;
    for (final b in barracks) {
      battle.owners[mine(b)] = player;
    }
    void add(TroopType type, int pos) => battle.troops[battle.nextId] = Troop(
      id: battle.nextId++,
      owner: player,
      type: type,
      pos: mine(pos),
    );
    add(TroopType.infantry, home);
    add(TroopType.infantry, barracks.first);
    // Whoever comes second has somebody more in return.
    if (player == 1) {
      final free = battle
          .around(mine(home))
          .where((p) => fields[p].costFor(Gait.foot) != null)
          .firstOrNull;
      if (free == null) return null;
      battle.troops[battle.nextId] = Troop(
        id: battle.nextId++,
        owner: 1,
        type: TroopType.infantry,
        pos: free,
      );
    }
  }
  battle.beginTurn();
  return battle;
}
