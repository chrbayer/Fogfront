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
