import 'dart:convert';

import 'package:empire_core/empire_core.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  test('every round leaves a frame, also after saving and loading', () {
    var state = newGame(
      const GameConfig(seed: 3, width: 30, height: 24, skipIdle: false),
    );
    for (var i = 0; i < 6; i++) {
      state = (applyCommand(
        state,
        state.currentPlayer,
        const EndTurn(),
      ) as Applied).state;
      state = GameState.fromJson(
        jsonDecode(jsonEncode(state.toJson())) as Map<String, dynamic>,
      );
    }
    expect([for (final f in state.history) f.turn], [1, 2, 3, 4]);
    expect(state.toJson(withHistory: false), isNot(contains('history')));
    final json = jsonEncode(Review.of(state).toJson());
    final review = Review.fromJson(jsonDecode(json) as Map<String, dynamic>);
    expect(jsonEncode(review.toJson()), json);
    expect(review.frames.last.turn, 4);
    expect(review.cities, state.cities.keys);
    expect(review.frames.last.owners, [
      for (final c in state.cities.values) c.owner,
    ]);
    expect(review.frames.last.tallies, [
      (cities: 1, units: 0, losses: 0),
      (cities: 1, units: 0, losses: 0),
    ]);
  });

  test('units in cities and on ships count, but are not on the map', () {
    final g = TestGame('''
      0.....
      ......
      ##...1
    ''');
    final ship = g.add(0, UnitType.transport, 3, 1);
    g
      ..add(0, UnitType.army, 3, 1, host: ship)
      ..add(0, UnitType.army, 0, 0)
      ..add(1, UnitType.destroyer, 5, 1);
    final frame = Frame.of(g.state);
    expect(frame.units, [
      (pos: g.at(3, 1), owner: 0, type: UnitType.transport),
      (pos: g.at(5, 1), owner: 1, type: UnitType.destroyer),
    ]);
    expect([for (final t in frame.tallies) t.units], [3, 1]);
  });

  test('disbanded units are no losses, but the cargo of a ship is', () {
    final g = TestGame('''
      0.....
      ......
      ##...1
    ''');
    final army = g.add(0, UnitType.army, 0, 0);
    g.run(Disband(army));
    expect(g.state.players[0].losses, 0);
    final ship = g.add(1, UnitType.transport, 4, 1, hp: 1);
    g.add(1, UnitType.army, 4, 1, host: ship);
    final attacker = g.add(0, UnitType.battleship, 3, 1);
    g.run(MoveUnit(attacker, g.at(4, 1)));
    expect(g.exists(ship), isFalse);
    expect(g.state.players[1].losses, 2);
  });

  test('no view tells anything about the history', () {
    final state = newGame(const GameConfig(seed: 3, width: 30, height: 24));
    final view = jsonEncode(viewFor(state, 0).toJson());
    expect(view, isNot(contains('history')));
    expect(view, isNot(contains('losses')));
  });
}
