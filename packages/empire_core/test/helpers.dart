import 'dart:typed_data';

import 'package:empire_core/empire_core.dart';
import 'package:empire_core/src/engine.dart' show updateKnowledge;
import 'package:test/test.dart';

/// Builds a state from a drawing: `.` sea, `#` land, `*` neutral city,
/// `0` to `3` city of that player.
class TestGame {
  TestGame(String map, {int players = 2, int seed = 1}) {
    final rows = map.trim().split('\n').map((r) => r.trim()).toList();
    final grid = Grid(rows.first.length, rows.length);
    final cells = rows.join().split('');
    state = GameState(
      rules: RuleSet.standard,
      grid: grid,
      terrain: [for (final c in cells) c == '.' ? Terrain.sea : Terrain.land],
      cities: {
        for (final (i, c) in cells.indexed)
          if (c != '.' && c != '#') i: City(pos: i, owner: int.tryParse(c)),
      },
      units: {},
      players: [
        for (var i = 0; i < players; i++)
          PlayerState(explored: Uint8List(grid.size)),
      ],
      rng: Rng(seed),
    );
  }

  late GameState state;
  late Applied last;

  int at(int x, int y) => state.grid.at(x, y);

  int add(int owner, UnitType type, int x, int y, {int? hp, int? host}) {
    final stats = state.rules[type];
    final id = state.players[owner].nextUnit++ * GameState.maxPlayers + owner;
    state.units[id] = Unit(
      id: id,
      owner: owner,
      type: type,
      pos: at(x, y),
      hp: hp ?? stats.hp,
      movesLeft: state.rules.speed(type, hp ?? stats.hp),
      fuel: stats.fuel,
      host: host,
    );
    updateKnowledge(state);
    return id;
  }

  Unit unit(int id) => state.units[id]!;
  bool exists(int id) => state.units.containsKey(id);

  void run(Command command, {int? player}) {
    final result = applyCommand(state, player ?? state.currentPlayer, command);
    if (result is Rejected) fail('${command.toJson()}: ${result.reason}');
    last = result as Applied;
    state = last.state;
  }

  void reject(Command command, Violation reason, {int? player}) {
    final result = applyCommand(state, player ?? state.currentPlayer, command);
    expect(result, isA<Rejected>().having((r) => r.reason, 'reason', reason));
  }

  void endRound() {
    for (var i = 0; i < state.players.length; i++) {
      run(const EndTurn());
    }
  }

  List<T> events<T extends GameEvent>(int player) =>
      last.eventsFor(player).whereType<T>().toList();
}

/// Runs [body] with many seeds and returns how often it was true, in percent.
double share(bool Function(int seed) body, {int runs = 2000}) {
  var hits = 0;
  for (var seed = 0; seed < runs; seed++) {
    if (body(seed)) hits++;
  }
  return hits * 100 / runs;
}
