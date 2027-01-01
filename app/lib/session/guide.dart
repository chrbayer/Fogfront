/// What a new player is told while playing, the most urgent first.
enum Lesson {
  production,
  endTurn,

  /// The same without a city.
  endMoves,
  failed,
  capital,
  garrison,

  /// A capital is to be cut off, and attacked once it starves.
  encircle,
  storm,

  /// The own one is, and who keeps it supplied.
  besieged,
  harbor,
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
  destroyer,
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
  move,
  ground,
  lookout,
  cover,
  fog,
  journey,
  explore,
  next,
  fastForward,
  repeat,
  dig,
  units,
}

/// How far a player has come in a mission with hints. Saved with the game.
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
