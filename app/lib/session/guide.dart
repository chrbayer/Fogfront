import 'package:empire_core/empire_core.dart';

/// What a new player is told while playing, the most urgent first.
enum Lesson {
  production,
  endTurn,
  failed,
  graduate,
  land,
  fighter,
  scout,
  fire,
  truck,
  drop,
  dive,
  construct,
  launch,
  comeDown,
  strike,
  oil,
  supply,
  submarine,
  carrier,
  tank,
  bomber,
  airbase,
  enemy,
  damaged,
  captured,
  tired,
  specialty,
  quality,
  capture,
  sail,
  ship,
  move,
  ground,
  fog,
  journey,
  explore,
  next,
  fastForward,
  repeat,
  crowd,
  arsenal,
  airborne,
  deepSea,
  building,
  economy,
  missiles,
  nukes,
  dig,
  units,
}

/// How far a player has come in a guided game. Saved with the game.
class Guide {
  /// Without hints about what the player has [known] before.
  Guide({Iterable<Lesson> known = const []}) {
    done.addAll(known);
  }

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

/// A map for learning: a few free cities on the own island, and the opponent
/// across the sea, so there is time. The human is player 0.
GameState guidedGame(({int seed, RuleSet rules}) task) {
  final (:seed, :rules) = task;
  for (var i = 0; i < 1000; i++) {
    final GameState state;
    try {
      state = newGame(
        GameConfig(
          seed: (seed + i) & 0x7FFFFFFF,
          width: 36,
          height: 28,
          landPercent: 40,
          rules: rules,
          sight: usualSight(rules),
        ),
      );
    } on ArgumentError {
      continue;
    }
    if (_suits(state)) return state;
  }
  throw StateError('No map for a guided game');
}

/// What the map is like unless the player wants something else.
Sight usualSight(RuleSet rules) => rules.explores ? Sight.fog : Sight.all;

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
  final near = others.where((c) => state.grid.distance(start, c.pos) <= 10);
  return others.every((c) => c.owner == null) &&
      near.length >= 2 &&
      // What there is to learn should also turn up.
      (!state.rules.citiesDiffer || near.any((c) => c.specialty != null));
}
