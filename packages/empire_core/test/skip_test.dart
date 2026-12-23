import 'package:empire_core/empire_core.dart';
import 'package:test/test.dart';

import 'helpers.dart';

GameState start({bool skipIdle = true}) => newGame(
  GameConfig(
    seed: 0,
    width: 30,
    height: 24,
    landPercent: 50,
    skipIdle: skipIdle,
  ),
);

Applied apply(GameState s, Command c) =>
    applyCommand(s, s.currentPlayer, c) as Applied;

GameState build(GameState s, UnitType type) {
  final city = s.cities.values.singleWhere((c) => c.owner == s.currentPlayer);
  return apply(s, SetProduction(city.pos, type)).state;
}

void main() {
  group('empty turns', () {
    test('are skipped until the first armies are ready', () {
      var s = build(start(), UnitType.army);
      s = apply(s, const EndTurn()).state;
      expect((s.turn, s.currentPlayer), (1, 1));
      final result = apply(build(s, UnitType.army), const EndTurn());
      s = result.state;
      expect((s.turn, s.currentPlayer), (7, 0));
      expect(result.eventsFor(0).whereType<TurnsSkipped>().single.count, 5);
      expect(result.eventsFor(1).whereType<TurnsSkipped>(), isEmpty);
      s = apply(s, const EndTurn()).state;
      expect((s.turn, s.currentPlayer), (7, 1));
    });

    test('leave the other player in charge', () {
      var s = apply(build(start(), UnitType.army), const EndTurn()).state;
      s = apply(build(s, UnitType.fighter), const EndTurn()).state;
      expect((s.turn, s.currentPlayer), (7, 0));
      s = apply(s, const EndTurn()).state;
      expect((s.turn, s.currentPlayer), (8, 0));
    });

    test('are played if the game wants that', () {
      var s = build(start(skipIdle: false), UnitType.army);
      s = apply(s, const EndTurn()).state;
      s = apply(build(s, UnitType.army), const EndTurn()).state;
      expect((s.turn, s.currentPlayer), (2, 0));
    });

    test('are not skipped while a city is idle', () {
      var s = apply(start(), const EndTurn()).state;
      s = apply(build(s, UnitType.army), const EndTurn()).state;
      expect((s.turn, s.currentPlayer), (2, 0));
    });
  });

  group('until something happens', () {
    // Player 1 has an idle city and therefore always gets a turn.
    /// Ends turns of player 1 until player 0 is asked again.
    void wait(TestGame g) {
      while (g.state.currentPlayer == 1) {
        g.run(const EndTurn());
      }
    }

    TestGame coastal() {
      final g = TestGame('''
      0.########
      ##########
      #########1''');
      g.run(SetProduction(g.at(0, 0), UnitType.battleship));
      return g;
    }

    test('a unit without an order gets its turn', () {
      final g = coastal();
      g.add(0, UnitType.army, 2, 1);
      g.run(const EndTurn(untilEvent: true));
      wait(g);
      expect(g.state.turn, 2);
    });

    test('an army walks on until it arrives', () {
      final g = coastal();
      final army = g.add(0, UnitType.army, 0, 1);
      g.run(SetOrder(army, GoTo(g.at(5, 1))));
      g.run(const EndTurn(untilEvent: true));
      wait(g);
      // The first step was taken when the order was given.
      expect(g.unit(army).pos, g.at(5, 1));
      expect(g.state.turn, 5);
      expect(g.events<TurnsSkipped>(0).single.count, 3);
    });

    test('an approaching enemy ends the wait', () {
      final g = coastal();
      final army = g.add(0, UnitType.army, 1, 1);
      final enemy = g.add(1, UnitType.army, 4, 1);
      g.run(SetOrder(army, const Sentry()));
      g.run(const EndTurn(untilEvent: true));
      g.run(MoveUnit(enemy, g.at(3, 1)));
      g.run(const EndTurn());
      expect(g.state.currentPlayer, 1, reason: 'nothing in sight yet');
      g.run(MoveUnit(enemy, g.at(2, 1)));
      g.run(const EndTurn());
      expect(g.state.currentPlayer, 0);
    });

    test('the choice counts only once', () {
      final g = coastal();
      final army = g.add(0, UnitType.army, 1, 1);
      g.run(SetOrder(army, const Sentry()));
      g.run(const EndTurn(untilEvent: true));
      wait(g);
      expect(g.state.turn, 22, reason: 'at most 20 turns are skipped');
      g.run(const EndTurn());
      wait(g);
      expect(g.state.turn, 23);
    });

    test('two waiting players do not wait forever', () {
      final g = coastal();
      g.run(SetOrder(g.add(0, UnitType.army, 1, 1), const Sentry()));
      g.run(const EndTurn(untilEvent: true));
      g.run(SetProduction(g.at(9, 2), UnitType.army));
      g.run(SetRallyPoint(g.at(9, 2), g.at(8, 2)));
      g.run(SetOrder(g.add(1, UnitType.army, 8, 2), const Sentry()));
      g.run(const EndTurn(untilEvent: true));
      expect(g.state.turn, 22);
      expect(g.state.currentPlayer, 0);
    });

    test('a fighter is not left to crash', () {
      final g = coastal();
      final fighter = g.add(0, UnitType.fighter, 5, 1);
      g.run(SetOrder(fighter, const Sentry()));
      g.run(const EndTurn(untilEvent: true));
      wait(g);
      expect(g.unit(fighter).fuel, 1);
      expect(g.unit(fighter).movesLeft, greaterThan(0));
    });
  });
}
