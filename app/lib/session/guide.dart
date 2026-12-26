import 'package:empire_core/empire_core.dart';

/// What a new player is told while playing, the most urgent first.
enum Lesson {
  production,
  endTurn,
  failed,
  land,
  fighter,
  enemy,
  damaged,
  captured,
  capture,
  sail,
  ship,
  move,
  journey,
  next,
  fastForward,
  units,
}

/// How far a player has come in a guided game. Saved with the game.
class Guide {
  Guide();

  Guide.fromJson(Map<String, dynamic> j) : on = j['on'] as bool? ?? true {
    // Lessons of other versions are left out.
    final names = (j['done'] as List? ?? const []).toSet();
    done.addAll(Lesson.values.where((l) => names.contains(l.name)));
  }

  /// Whether hints are shown.
  bool on = true;
  final Set<Lesson> done = {};

  Map<String, dynamic> toJson() => {
    'on': on,
    'done': [for (final l in done) l.name],
  };
}

/// A map for the first game: a few free cities on the own island, and the
/// opponent across the sea, so there is time to learn. The human is player 0.
GameState guidedGame(int seed) {
  for (var i = 0; i < 1000; i++) {
    final GameState state;
    try {
      state = newGame(
        GameConfig(
          seed: (seed + i) & 0x7FFFFFFF,
          width: 36,
          height: 28,
          landPercent: 40,
        ),
      );
    } on ArgumentError {
      continue;
    }
    if (_suits(state)) return state;
  }
  throw StateError('No map for a guided game');
}

bool _suits(GameState state) {
  final start = state.cities.values.firstWhere((c) => c.owner == 0).pos;
  final island = {start};
  final open = [start];
  while (open.isNotEmpty) {
    for (final n in state.grid.neighbors(open.removeLast())) {
      if (state.terrain[n] == Terrain.land && island.add(n)) open.add(n);
    }
  }
  final others = state.cities.values.where(
    (c) => c.pos != start && island.contains(c.pos),
  );
  return others.every((c) => c.owner == null) &&
      others.where((c) => state.grid.distance(start, c.pos) <= 10).length >= 2;
}
