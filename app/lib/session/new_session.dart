import 'dart:math';

import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter/foundation.dart';

import 'game_session.dart';
import 'workshop.dart';

/// Returns null if no map fits the configuration.
GameState? _create(GameConfig config) {
  try {
    return newGame(config);
  } on ArgumentError {
    return null;
  }
}

/// The same settings on another map.
GameConfig withSeed(GameConfig config, int seed) => GameConfig(
  seed: seed,
  players: config.players,
  width: config.width,
  height: config.height,
  landPercent: config.landPercent,
  cities: config.cities,
  rules: config.rules,
  skipIdle: config.skipIdle,
  sight: config.sight,
  efficiencies: config.efficiencies,
);

/// Rolls a map that others can play as well. Null if none fits.
Future<GameConfig?> rollMap(GameConfig config) async {
  for (var i = 0; i < 5; i++) {
    final rolled = withSeed(config, Random().nextInt(0x7FFFFFFF));
    if (await compute(_create, rolled) != null) return rolled;
  }
  return null;
}

/// Starts a game on this device, on a new map unless [sameMap]. Returns null
/// if no map fits.
Future<LocalSession?> startGame(
  GameConfig config, {
  required List<String> names,
  required List<ComputerLevel?> computers,
  bool sameMap = false,
}) async {
  final used = sameMap
      ? config
      : withSeed(config, Random().nextInt(0x7FFFFFFF));
  final state = await compute(_create, used);
  if (state == null) return null;
  return LocalSession.start(
    id: '${DateTime.now().microsecondsSinceEpoch}',
    names: names,
    computers: computers,
    state: state,
    config: used,
  );
}

/// Starts a game on a map made by a player.
LocalSession startOwnMap(
  Draft map, {
  required List<String> names,
  required List<ComputerLevel?> computers,
  List<Efficiency> efficiencies = const [],
}) => LocalSession.start(
  id: '${DateTime.now().microsecondsSinceEpoch}',
  names: names,
  computers: computers,
  state: map.begin(Random().nextInt(0x7FFFFFFF), efficiencies: efficiencies),
  map: map,
);

Map<String, dynamic> configToJson(GameConfig c) => {
  'seed': c.seed,
  'players': c.players,
  'width': c.width,
  'height': c.height,
  'land': c.landPercent,
  'cities': ?c.cities,
  'rules': c.rules.id,
  'skipIdle': c.skipIdle,
  'sight': c.sight.name,
  'efficiencies': [for (final e in c.efficiencies) e.toJson()],
};

/// Null if it is missing or from another version. The game itself can still be
/// played then, only not started once more.
GameConfig? configFromJson(Object? json) {
  if (json is! Map<String, dynamic>) return null;
  try {
    return GameConfig(
      seed: json['seed'] as int,
      players: json['players'] as int,
      width: json['width'] as int,
      height: json['height'] as int,
      landPercent: json['land'] as int,
      cities: json['cities'] as int?,
      rules: RuleSet.byId(json['rules'] as String),
      skipIdle: json['skipIdle'] as bool,
      sight: Sight.values.byName(json['sight'] as String),
      efficiencies: [
        for (final e in json['efficiencies'] as List)
          Efficiency.fromJson(e as Map<String, dynamic>),
      ],
    );
  } on Object {
    return null;
  }
}
