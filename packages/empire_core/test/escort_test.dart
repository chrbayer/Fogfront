import 'package:empire_core/empire_core.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  final sea = '0${'.' * 18}1\n${'.' * 20}\n${'.' * 20}\n${'.' * 20}';

  group('escort', () {
    test('follows every step and over several turns', () {
      final g = TestGame(sea);
      final ship = g.add(0, UnitType.transport, 5, 1);
      final guard = g.add(0, UnitType.destroyer, 3, 1);
      int gap() => g.state.grid.distance(g.unit(ship).pos, g.unit(guard).pos);
      g.run(SetOrder(guard, Escort(ship)));
      expect(gap(), 1);
      expect(g.unit(guard).movesLeft, 2);
      g.run(MoveUnit(ship, g.at(6, 1)));
      expect(gap(), 1);
      g.run(SetOrder(ship, GoTo(g.at(15, 2))));
      for (var i = 0; i < 6; i++) {
        g.endRound();
        g.run(const RunOrders());
        expect(gap(), lessThanOrEqualTo(1));
      }
      expect(g.unit(ship).pos, g.at(15, 2));
      expect(g.unit(guard).order, isA<Escort>());
    });

    test('several escorts and chains all keep up', () {
      final g = TestGame(sea);
      final ship = g.add(0, UnitType.transport, 8, 1);
      // The last one has the lowest number and must still move last.
      final third = g.add(0, UnitType.destroyer, 1, 2);
      final first = g.add(0, UnitType.destroyer, 5, 1);
      final second = g.add(0, UnitType.cruiser, 5, 2);
      g
        ..run(SetOrder(first, Escort(ship)))
        ..run(SetOrder(second, Escort(ship)))
        ..run(SetOrder(third, Escort(first)))
        ..run(SetOrder(ship, GoTo(g.at(16, 2))));
      for (var i = 0; i < 9; i++) {
        g.endRound();
      }
      int gap(int a, int b) =>
          g.state.grid.distance(g.unit(a).pos, g.unit(b).pos);
      expect(
        (gap(first, ship), gap(second, ship), gap(third, first)),
        (1, 1, 1),
      );
      expect({for (final u in g.state.units.values) u.pos}, hasLength(4));
    });

    test('only ships, no circles', () {
      final g = TestGame(sea);
      final a = g.add(0, UnitType.destroyer, 3, 1);
      final b = g.add(0, UnitType.destroyer, 4, 1);
      final c = g.add(0, UnitType.destroyer, 5, 1);
      final plane = g.add(0, UnitType.fighter, 6, 1);
      final foreign = g.add(1, UnitType.destroyer, 15, 3);
      g
        ..reject(SetOrder(a, Escort(a)), Violation.invalidTarget)
        ..reject(SetOrder(a, Escort(plane)), Violation.invalidTarget)
        ..reject(SetOrder(plane, Escort(a)), Violation.invalidTarget)
        ..reject(SetOrder(a, Escort(foreign)), Violation.unknownUnit)
        ..run(SetOrder(a, Escort(b)))
        ..run(SetOrder(b, Escort(c)))
        ..reject(SetOrder(c, Escort(a)), Violation.invalidTarget);
    });

    test('ends with the ship', () {
      final g = TestGame(sea);
      final ship = g.add(0, UnitType.transport, 5, 1);
      final guard = g.add(0, UnitType.destroyer, 4, 1);
      g
        ..run(SetOrder(guard, Escort(ship)))
        ..run(Disband(ship));
      expect(g.unit(guard).order, isNull);
      expect(g.events<OrderHalted>(0).single.reason, HaltReason.escortedLost);
    });

    test('comes back after an own step or attack', () {
      final g = TestGame(sea);
      final ship = g.add(0, UnitType.transport, 6, 1);
      final guard = g.add(0, UnitType.destroyer, 5, 1);
      g
        ..run(SetOrder(guard, Escort(ship)))
        ..run(MoveUnit(guard, g.at(4, 1)));
      expect((g.unit(guard).order, g.unit(guard).guards), (null, ship));
      final saved = Unit.fromJson(g.unit(guard).toJson());
      expect((saved.guards, saved.clone().guards), (ship, ship));
      g.run(const EndTurn());
      expect(g.unit(guard).order, isA<Escort>());
      expect(g.unit(guard).guards, isNull);
      expect(g.unit(guard).pos, g.at(5, 1));
    });

    test('any other order ends it, and so does a port', () {
      for (final order in [null, const Sentry(), const Explore()]) {
        final g = TestGame(sea);
        final ship = g.add(0, UnitType.transport, 6, 1);
        final guard = g.add(0, UnitType.destroyer, 5, 1);
        g
          ..run(SetOrder(guard, Escort(ship)))
          ..run(MoveUnit(guard, g.at(4, 1)))
          ..run(SetOrder(guard, order))
          ..run(const EndTurn());
        expect(g.unit(guard).guards, isNull);
        expect(g.unit(guard).order, isNot(isA<Escort>()));
      }
      final g = TestGame(sea);
      final ship = g.add(0, UnitType.transport, 2, 1);
      final guard = g.add(0, UnitType.destroyer, 1, 1);
      g
        ..run(SetOrder(guard, Escort(ship)))
        ..run(MoveUnit(guard, g.at(0, 0)))
        ..run(const EndTurn());
      expect((g.unit(guard).pos, g.unit(guard).order), (g.at(0, 0), null));
    });

    test('does not come back into a circle or to a lost ship', () {
      final g = TestGame(sea);
      final a = g.add(0, UnitType.destroyer, 5, 1);
      final b = g.add(0, UnitType.destroyer, 6, 1);
      g
        ..run(SetOrder(a, Escort(b)))
        ..run(MoveUnit(a, g.at(5, 2)))
        ..run(SetOrder(b, Escort(a)))
        ..run(const EndTurn());
      expect(g.unit(a).order, isNull);
      expect(g.unit(b).order, isA<Escort>());
      final h = TestGame(sea);
      final ship = h.add(0, UnitType.transport, 6, 1);
      final guard = h.add(0, UnitType.destroyer, 5, 1);
      h
        ..run(SetOrder(guard, Escort(ship)))
        ..run(MoveUnit(guard, h.at(4, 1)))
        ..run(Disband(ship))
        ..run(const EndTurn());
      expect((h.unit(guard).order, h.unit(guard).guards), (null, null));
    });

    test('stops for whoever threatens the ship, but never attacks', () {
      for (final forward in [false, true]) {
        final g = TestGame(sea);
        g.state.cities[g.at(0, 0)]!.production = UnitType.battleship;
        final ship = g.add(0, UnitType.transport, 6, 1);
        final guard = g.add(0, UnitType.destroyer, 5, 1);
        final enemy = g.add(1, UnitType.destroyer, 9, 1);
        g
          ..run(SetOrder(guard, Escort(ship)))
          ..run(SetOrder(ship, const Sentry()))
          ..run(EndTurn(untilEvent: forward))
          ..run(MoveUnit(enemy, g.at(8, 1)))
          ..run(MoveUnit(enemy, g.at(7, 1)))
          ..run(const EndTurn());
        // The enemy is two fields away from the escort itself.
        expect(g.state.currentPlayer, 0);
        final u = g.unit(guard);
        expect((u.order, u.guards, u.movesLeft), (null, ship, 3));
        expect(g.exists(enemy), isTrue);
        // Nothing decided: it goes on, and does not ask for the same again.
        g.run(const EndTurn());
        expect(g.unit(guard).order, isA<Escort>());
        g.run(const EndTurn());
        expect(g.unit(guard).order, isA<Escort>());
      }
    });

    test('an enemy met on the way is asked about in the next turn', () {
      final g = TestGame(sea);
      g.state.cities[g.at(0, 0)]!.production = UnitType.battleship;
      final ship = g.add(0, UnitType.transport, 5, 1);
      final guard = g.add(0, UnitType.destroyer, 4, 1);
      g.add(1, UnitType.destroyer, 13, 1);
      g
        ..run(SetOrder(guard, Escort(ship)))
        ..run(SetOrder(ship, GoTo(g.at(18, 2))))
        ..run(const EndTurn(untilEvent: true));
      while (g.state.currentPlayer == 1) {
        g.run(const EndTurn());
      }
      final u = g.unit(guard);
      expect((u.order, u.guards, u.movesLeft), (null, ship, 3));
    });

    test('survives saving', () {
      final order = Order.fromJson(const Escort(8).toJson());
      expect((order as Escort).ship, 8);
    });
  });

  group('surrender', () {
    GameState offered(TestGame g) => offerSurrender(g.state, 1).state;

    test('accepting wins the game', () {
      final g = TestGame(sea);
      final offer = offerSurrender(g.state, 1);
      expect(offer.eventsFor(0).single, isA<SurrenderOffered>());
      expect(offer.eventsFor(1), isEmpty);
      g.state = GameState.fromJson(offer.state.toJson());
      expect(viewFor(g.state, 0).surrenderOffers, {1});
      expect(viewFor(g.state, 1).surrenderOffers, isEmpty);
      final sent = PlayerView.fromJson(viewFor(g.state, 0).toJson());
      expect(sent.surrenderOffers, {1});
      g.run(const AnswerSurrender(true));
      expect(g.state.winner, 0);
    });

    test('refusing goes on, and it does not ask again', () {
      final g = TestGame(sea)..state = offered(TestGame(sea));
      g.run(const AnswerSurrender(false));
      expect(g.state.winner, isNull);
      expect(viewFor(g.state, 0).surrenderOffers, isEmpty);
      g.state = offered(g);
      expect(viewFor(g.state, 0).surrenderOffers, isEmpty);
      g.reject(const AnswerSurrender(true), Violation.invalidTarget);
    });

    test('is not possible while others are left', () {
      final g = TestGame('0....1\n.....2', players: 3);
      expect(offerSurrender(g.state, 1).eventsFor(0), isEmpty);
    });
  });

  group('chance of an attack', () {
    test('only against what can be attacked', () {
      final g = TestGame('.1.*\n0##.\n####');
      final army = g.add(0, UnitType.army, 1, 1);
      final plane = g.add(0, UnitType.fighter, 2, 1);
      final ship = g.add(1, UnitType.transport, 0, 0);
      final view = viewFor(g.state, 0);
      double? chance(int unit, int x, int y) =>
          view.attackChance(view.units[unit]!, g.at(x, y));
      expect(chance(army, 1, 0), 0.5);
      expect(chance(army, 0, 0), closeTo(0.3, 0.001));
      expect(chance(army, 0, 1), isNull, reason: 'own city');
      expect(chance(army, 1, 2), isNull, reason: 'empty field');
      expect(chance(plane, 1, 0), 0.5);
      expect(chance(plane, 3, 0), isNull, reason: 'neutral city');
      expect(chance(plane, 0, 0), isNull, reason: 'too far');
      expect(g.exists(ship), isTrue);
    });

    test('is how often attacks succeed', () {
      const pairs = [
        (UnitType.cruiser, UnitType.destroyer),
        (UnitType.submarine, UnitType.battleship),
        (UnitType.destroyer, UnitType.submarine),
      ];
      for (final (a, d) in pairs) {
        late double said;
        final won = share((seed) {
          final g = TestGame('0....1\n......', seed: seed);
          final attacker = g.add(0, a, 2, 1);
          g.add(1, d, 3, 1);
          final view = viewFor(g.state, 0);
          said = view.attackChance(view.units[attacker]!, g.at(3, 1))!;
          g.run(MoveUnit(attacker, g.at(3, 1)));
          return g.exists(attacker);
        });
        expect(won, closeTo(said * 100, 4), reason: '$a against $d');
      }
    });
  });
}
