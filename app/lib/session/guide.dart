import 'package:empire_core/empire_core.dart';

/// What a new player is told while playing, the most urgent first.
enum Lesson {
  production,
  endTurn,

  /// The same without a city.
  endMoves,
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

/// What a guided game with [rules] is about, in the order it helps most. The
/// other lessons are about things that just happen on the way.
List<Lesson> topicsOf(RuleSet rules) => [
  Lesson.production,
  Lesson.move,
  Lesson.capture,
  Lesson.journey,
  if (rules.explores) ...[Lesson.fog, Lesson.explore],
  if (rules.has(UnitType.fighter)) ...[Lesson.fighter, Lesson.scout],
  if (rules.has(UnitType.submarine) && !rules.depths) Lesson.submarine,
  if (rules.has(UnitType.tank)) ...[
    Lesson.ground,
    Lesson.tank,
    Lesson.bomber,
    Lesson.airbase,
  ],
  if (rules.citiesDiffer) ...[Lesson.specialty, Lesson.quality],
  if (rules.isExpert) ...[
    Lesson.dig,
    Lesson.arsenal,
    Lesson.fire,
    Lesson.truck,
  ],
  for (final o in RuleOption.values)
    if (rules.options.contains(o))
      ...switch (o) {
        RuleOption.airborne => const [Lesson.airborne, Lesson.drop],
        RuleOption.deepSea => const [Lesson.deepSea, Lesson.dive],
        RuleOption.building => const [Lesson.building, Lesson.construct],
        // What comes after the launch follows from it.
        RuleOption.missiles => const [Lesson.missiles, Lesson.launch],
        RuleOption.nukes => const [Lesson.nukes],
        RuleOption.economy => const [Lesson.economy, Lesson.oil, Lesson.supply],
      },
  Lesson.ship,
  Lesson.sail,
  Lesson.land,
  // Takes the longest.
  if (rules.has(UnitType.carrier)) Lesson.carrier,
];

/// What has to be built for a topic.
const unitsForTopics = {
  Lesson.fighter: UnitType.fighter,
  Lesson.submarine: UnitType.submarine,
  Lesson.tank: UnitType.tank,
  Lesson.bomber: UnitType.bomber,
  Lesson.fire: UnitType.lightArtillery,
  Lesson.truck: UnitType.truck,
  Lesson.drop: UnitType.helicopter,
  Lesson.dive: UnitType.surfacedSub,
  Lesson.construct: UnitType.engineer,
  Lesson.launch: UnitType.shortMissile,
  Lesson.supply: UnitType.supply,
  Lesson.carrier: UnitType.carrier,
};

/// How far a player has come in a guided game. Saved with the game.
class Guide {
  /// Without hints about what the player has [known] before.
  Guide({Iterable<Lesson> known = const [], this.skips = false}) {
    done.addAll(known);
  }

  Guide.fromJson(Map<String, dynamic> j)
    : on = j['on'] as bool? ?? true,
      skips = j['skips'] as bool? ?? false {
    // Lessons of other versions are left out.
    final names = (j['done'] as List? ?? const []).toSet();
    done.addAll(Lesson.values.where((l) => names.contains(l.name)));
    final foreign = (j['byComputer'] as List? ?? const []).toSet();
    byComputer.addAll(Lesson.values.where((l) => foreign.contains(l.name)));
    final types = (j['shown'] as List? ?? const []).toSet();
    shown.addAll(UnitType.values.where((t) => types.contains(t.name)));
  }

  /// Whether hints are shown.
  bool on = true;
  final Set<Lesson> done = {};

  /// Whether a computer moves for the player until there is something new.
  final bool skips;

  /// What looks as if the player had done it, but it was the computer.
  final Set<Lesson> byComputer = {};

  /// Units the player was given to try.
  final Set<UnitType> shown = {};

  Map<String, dynamic> toJson() => {
    'on': on,
    'done': [for (final l in done) l.name],
    if (skips) ...{
      'skips': true,
      'byComputer': [for (final l in byComputer) l.name],
      'shown': [for (final t in shown) t.name],
    },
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
