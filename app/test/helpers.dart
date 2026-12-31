import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:empire_app/session/game_session.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';

class MemoryStorage implements TextStorage {
  final values = <String, String>{};

  @override
  Future<Set<String>> keys() async => values.keys.toSet();
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<void> remove(String key) async => values.remove(key);
}

LocalSession newSession({
  int players = 2,
  int seed = 0,
  List<ComputerLevel?>? computers,
}) => LocalSession.start(
  id: 'test',
  computers: computers,
  names: ['Anna', 'Ben', 'Cleo', 'Dora'].take(players).toList(),
  state: newGame(
    GameConfig(
      seed: seed,
      players: players,
      width: 30,
      height: 24,
      landPercent: 50,
    ),
  ),
);

/// Plays until the first player owns an army that may move.
Future<void> playUntilArmy(LocalSession s) async {
  while (true) {
    await s.unlock();
    if (s.view.player == 0 && s.view.units.isNotEmpty) return;
    for (final c in s.view.ownCities.values) {
      if (c.production == null) {
        await s.send(SetProduction(c.pos, UnitType.army));
      }
    }
    await s.send(const EndTurn());
  }
}

/// The first city of Anna with a damaged transport, two armies on board, three
/// waiting ones and one on guard.
LocalSession harbourSession() {
  final game = GameState.fromJson(
    newSession().toJson()['state'] as Map<String, dynamic>,
  );
  final city = game.cities.values.firstWhere((c) => c.owner == 0);
  city.production = UnitType.army;
  Unit add(UnitType type, {int? hp, int? host, Order? order}) {
    final id = game.players[0].nextUnit++ * GameState.maxPlayers;
    return game.units[id] = Unit(
      id: id,
      owner: 0,
      type: type,
      pos: city.pos,
      hp: hp ?? game.rules[type].hp,
      movesLeft: game.rules[type].speed,
      host: host,
      order: order,
    );
  }

  final ship = add(UnitType.transport, hp: 2);
  add(UnitType.army, host: ship.id);
  add(UnitType.army, host: ship.id);
  for (var i = 0; i < 3; i++) {
    add(UnitType.army);
  }
  add(UnitType.army, order: const Sentry());
  return LocalSession.start(id: 'test', names: ['Anna', 'Ben'], state: game);
}

/// A text by what it stands for, even if there was only room for a part of it.
Finder findTitle(String text) => find.byWidgetPredicate(
  (w) => w is Text && (w.semanticsLabel ?? w.data) == text,
);
