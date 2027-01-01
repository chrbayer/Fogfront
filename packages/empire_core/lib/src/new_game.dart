import 'dart:math' show min;
import 'dart:typed_data';

import 'engine.dart';
import 'grid.dart';
import 'ground.dart';
import 'history.dart';
import 'rng.dart';
import 'ruleset.dart';
import 'state.dart';

class GameConfig {
  const GameConfig({
    required this.seed,
    this.players = 2,
    this.width = 60,
    this.height = 40,
    this.landPercent = 35,
    this.cities,
    this.rules = RuleSet.standard,
    this.skipIdle = true,
    this.sight = Sight.fog,
    this.efficiencies = const [],
  });

  /// Same configuration, same map and same dice.
  final int seed;
  final int players;
  final int width;
  final int height;
  final int landPercent;

  /// Number of cities, by default one per 80 fields.
  final int? cities;
  final RuleSet rules;

  /// Whether turns are skipped while a player has no units to command.
  final bool skipIdle;
  final Sight sight;

  /// By player; those without an entry are normal.
  final List<Efficiency> efficiencies;
}

/// Creates a random map and places every player in a coastal city.
///
/// Throws an [ArgumentError] if the configuration is invalid or no suitable
/// map can be found for it.
GameState newGame(GameConfig config) {
  final cityCount = config.cities ?? config.width * config.height ~/ 80;
  if (config.players < 2 || config.players > GameState.maxPlayers) {
    throw ArgumentError.value(config.players, 'players', 'must be 2 to 4');
  }
  if (config.width < 20 || config.height < 20) {
    throw ArgumentError('The map must be at least 20 x 20');
  }
  if (config.landPercent < 10 || config.landPercent > 60) {
    throw ArgumentError.value(config.landPercent, 'landPercent', '10 to 60');
  }
  if (config.efficiencies.length > config.players ||
      config.efficiencies.any((e) => !e.isValid)) {
    throw ArgumentError('Invalid efficiencies');
  }
  if (cityCount < config.players) {
    throw ArgumentError.value(cityCount, 'cities', 'fewer than players');
  }

  final grid = Grid(config.width, config.height);
  final rng = Rng(config.seed);
  for (var attempt = 0; attempt < 300; attempt++) {
    final terrain = _terrain(grid, rng, config.landPercent);
    if (terrain == null) continue;
    final cities = _cities(grid, rng, terrain, cityCount, config.players * 2);
    if (cities == null) continue;
    final starts = _starts(grid, rng, terrain, cities, config.players);
    if (starts == null) continue;

    final state = GameState(
      rules: config.rules,
      grid: grid,
      terrain: List.unmodifiable(terrain),
      cities: config.rules.citiesDiffer
          ? _differentCities(
              grid,
              terrain,
              cities,
              starts,
              config.rules,
              Rng(config.seed ^ 0xC171 + attempt),
            )
          : {for (final pos in cities) pos: City(pos: pos)},
      units: {},
      players: [
        for (var i = 0; i < config.players; i++)
          PlayerState(
            explored: Uint8List(grid.size),
            efficiency:
                config.efficiencies.elementAtOrNull(i) ?? const Efficiency(),
          ),
      ],
      rng: rng,
      skipIdle: config.skipIdle,
      sight: config.sight,
      resources: config.rules.hasEconomy ? {} : const {},
      // From other dice, so that the rest is as it would be without.
      ground: config.rules.usesGround
          ? List.unmodifiable(
              createGround(
                grid,
                terrain,
                cities.toSet(),
                Rng(config.seed ^ 0x5EED + attempt),
                depths: config.rules.depths,
              ),
            )
          : const [],
    );
    for (var i = 0; i < starts.length; i++) {
      state.cities[starts[i]]!.owner = i;
      if (config.rules.hasCapitals) state.players[i].capital = starts[i];
    }
    if (config.rules.hasEconomy) {
      state.resources.addAll(
        createResources(
          grid,
          state.terrain,
          state.ground,
          cities,
          starts,
          Rng(config.seed ^ 0x01FE1D + attempt),
        ),
      );
    }
    if (config.sight != Sight.fog) {
      for (final p in state.players) {
        p.explored.fillRange(0, grid.size, 1);
        p.knownCities.addAll({
          for (final c in state.cities.values) c.pos: c.owner,
        });
      }
    }
    putInPlay(state);
    return state;
  }
  throw ArgumentError('No suitable map found for this configuration');
}

/// Makes a [state] that was put together by hand ready to be played.
void putInPlay(GameState state) {
  updateKnowledge(state);
  state.history = [Frame.of(state)];
}

/// Cities with an efficiency from 80 to 110, one of three with a specialty.
/// All players start with the same ordinary one.
Map<int, City> _differentCities(
  Grid grid,
  List<Terrain> terrain,
  List<int> cities,
  List<int> starts,
  RuleSet rules,
  Rng rng,
) {
  final result = <int, City>{};
  for (final pos in cities) {
    final efficiency = 80 + rng.nextInt(31);
    final types = [
      for (final t in rules.buildable)
        // Few would ever be glad about one for missiles.
        if (switch (rules[t].domain) {
          Domain.orbit => false,
          _ when rules[t].goods => false,
          Domain.sea => _coastal(grid, terrain, pos),
          _ => true,
        })
          t,
    ];
    final type = types[rng.nextInt(types.length)];
    final special = rng.nextInt(3) == 0;
    result[pos] = starts.contains(pos)
        ? City(pos: pos)
        : City(
            pos: pos,
            efficiency: efficiency,
            specialty: special ? type : null,
          );
  }
  return result;
}

/// Smoothed noise, cut so that the requested share is land. Integers only, so
/// every platform creates the same map.
List<Terrain>? _terrain(Grid grid, Rng rng, int landPercent) {
  var height = [for (var i = 0; i < grid.size; i++) rng.nextInt(1000)];
  // Larger maps need larger landmasses, or they break up into tiny lakes.
  final passes = 2 + min(grid.width, grid.height) ~/ 10;
  for (var pass = 0; pass < passes; pass++) {
    height = [
      for (var i = 0; i < grid.size; i++)
        () {
          var sum = height[i], count = 1;
          for (final n in grid.neighbors(i)) {
            sum += height[n];
            count++;
          }
          // Scaling keeps precision that integer division would lose.
          return pass == 0 ? sum * 1000 ~/ count : sum ~/ count;
        }(),
    ];
  }
  final order = [for (var i = 0; i < grid.size; i++) i]
    ..sort((a, b) {
      final c = height[b].compareTo(height[a]);
      return c != 0 ? c : a.compareTo(b);
    });
  final terrain = List.filled(grid.size, Terrain.sea);
  final land = grid.size * landPercent ~/ 100;
  for (final pos in order.take(land)) {
    terrain[pos] = Terrain.land;
  }

  // Fill everything but the largest sea, so ships can reach every coast.
  final seas = _regions(grid, terrain, Terrain.sea);
  if (seas.isEmpty) return null;
  seas.sort((a, b) => b.length.compareTo(a.length));
  var filled = 0;
  for (final lake in seas.skip(1)) {
    for (final pos in lake) {
      terrain[pos] = Terrain.land;
    }
    filled += lake.length;
  }
  return filled * 10 > grid.size ? null : terrain;
}

List<List<int>> _regions(Grid grid, List<Terrain> terrain, Terrain kind) {
  final seen = List.filled(grid.size, false);
  final regions = <List<int>>[];
  for (var start = 0; start < grid.size; start++) {
    if (seen[start] || terrain[start] != kind) continue;
    seen[start] = true;
    final region = [start];
    for (var head = 0; head < region.length; head++) {
      for (final n in grid.neighbors(region[head])) {
        if (!seen[n] && terrain[n] == kind) {
          seen[n] = true;
          region.add(n);
        }
      }
    }
    regions.add(region);
  }
  return regions;
}

bool _coastal(Grid grid, List<Terrain> terrain, int pos) =>
    grid.neighbors(pos).any((n) => terrain[n] == Terrain.sea);

/// Spreads [count] cities over the land, at least [ports] of them on the coast
/// if there is enough room.
List<int>? _cities(
  Grid grid,
  Rng rng,
  List<Terrain> terrain,
  int count,
  int ports,
) {
  final land = [
    for (var i = 0; i < grid.size; i++)
      if (terrain[i] == Terrain.land) i,
  ];
  rng.shuffle(land);
  final coast = land.where((pos) => _coastal(grid, terrain, pos)).toList();
  final cities = <int>[];
  void place(List<int> spots, int spacing, int limit) {
    for (final pos in spots) {
      if (cities.length >= limit) return;
      if (cities.every((c) => grid.distance(c, pos) >= spacing)) {
        cities.add(pos);
      }
    }
  }

  place(coast, 4, min(ports, count));
  for (final spacing in const [4, 3, 2]) {
    place(land, spacing, count);
  }
  return cities.length == count ? (cities..sort()) : null;
}

/// Picks starting cities that are far apart and have similar surroundings.
List<int>? _starts(
  Grid grid,
  Rng rng,
  List<Terrain> terrain,
  List<int> cities,
  int players,
) {
  final landmass = <int, int>{};
  for (final (i, r) in _regions(grid, terrain, Terrain.land).indexed) {
    for (final pos in r) {
      landmass[pos] = i;
    }
  }
  // Cities a player can reach early without ships.
  int economy(int start) => cities
      .where(
        (c) =>
            c != start &&
            landmass[c] == landmass[start] &&
            grid.distance(c, start) <= 10,
      )
      .length;

  final candidates = [
    for (final c in cities)
      if (_coastal(grid, terrain, c)) (pos: c, economy: economy(c)),
  ];
  if (candidates.length < players) return null;
  rng.shuffle(candidates);
  // Limits the number of combinations on large maps.
  final pool = candidates.take(24).toList();

  List<int>? best;
  var bestScore = 0;
  void search(int from, List<int> chosen, int nearest, int low, int high) {
    if (chosen.length == players) {
      final score = nearest * 2 - (high - low) * 4 + min(low, 3) * 3;
      if (best == null || score > bestScore) {
        best = [...chosen];
        bestScore = score;
      }
      return;
    }
    for (var i = from; i < pool.length; i++) {
      final c = pool[i];
      search(
        i + 1,
        [...chosen, c.pos],
        chosen.fold(nearest, (m, o) => min(m, grid.distance(o, c.pos))),
        min(low, c.economy),
        c.economy > high ? c.economy : high,
      );
    }
  }

  search(0, const [], min(grid.width, grid.height), 1000, 0);
  final starts = best!;
  for (var i = 0; i < starts.length; i++) {
    for (var k = i + 1; k < starts.length; k++) {
      if (grid.distance(starts[i], starts[k]) < 8) return null;
    }
  }
  rng.shuffle(starts);
  return starts;
}
