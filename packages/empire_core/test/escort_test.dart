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
