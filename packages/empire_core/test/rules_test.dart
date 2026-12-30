import 'package:empire_core/empire_core.dart';
import 'package:test/test.dart';

import 'helpers.dart';

const flat = '''
  0#######
  ########
  ########
  .......1''';

const coast = '''
  0..........
  ...........
  ...........
  ...........
  ..........1''';

void main() {
  group('movement', () {
    test('costs moves and respects terrain', () {
      final g = TestGame(flat);
      final army = g.add(0, UnitType.army, 3, 2);
      g.reject(MoveUnit(army, g.at(3, 3)), Violation.impassable);
      g.reject(MoveUnit(army, g.at(3, 0)), Violation.notAdjacent);
      g.run(MoveUnit(army, g.at(4, 1)));
      expect(g.unit(army).pos, g.at(4, 1));
      g.reject(MoveUnit(army, g.at(5, 1)), Violation.noMovesLeft);
    });

    test('ships enter own cities only from the sea', () {
      final g = TestGame(coast);
      final ship = g.add(0, UnitType.destroyer, 1, 1);
      g.run(MoveUnit(ship, g.at(0, 0)));
      expect(g.unit(ship).pos, g.at(0, 0));
    });

    test('the map does not wrap around', () {
      final g = TestGame(flat);
      final army = g.add(0, UnitType.army, 7, 0);
      g.reject(MoveUnit(army, g.at(0, 1)), Violation.notAdjacent);
      g.reject(MoveUnit(army, -1), Violation.invalidTarget);
      g.reject(MoveUnit(army, 999), Violation.invalidTarget);
    });

    test('commands are only accepted from the right player', () {
      final g = TestGame(flat);
      final mine = g.add(0, UnitType.army, 1, 1);
      final other = g.add(1, UnitType.army, 6, 1);
      g.reject(MoveUnit(other, g.at(6, 2)), Violation.unknownUnit);
      g.reject(MoveUnit(mine, g.at(1, 2)), Violation.notYourTurn, player: 1);
      g.reject(const EndTurn(), Violation.notYourTurn, player: 7);
    });

    test('a rejected or applied command leaves the old state alone', () {
      final g = TestGame(flat);
      final army = g.add(0, UnitType.army, 3, 1);
      final old = g.state;
      final before = old.toJson().toString();
      g.run(MoveUnit(army, g.at(4, 1)));
      expect(old.toJson().toString(), before);
    });
  });

  group('stacking', () {
    test('one unit per open field, any number in a city', () {
      final g = TestGame(flat);
      final a = g.add(0, UnitType.army, 1, 1);
      final b = g.add(0, UnitType.army, 2, 1);
      g.reject(MoveUnit(a, g.at(2, 1)), Violation.occupied);
      g.run(MoveUnit(a, g.at(0, 0)));
      expect(g.exists(b), isTrue);
      g.add(0, UnitType.army, 0, 0);
      expect(g.state.unitsAt(g.at(0, 0)), hasLength(2));
    });

    test('fighters pass over own units but do not stay there', () {
      final g = TestGame(flat);
      g.add(0, UnitType.army, 3, 1);
      final f = g.add(0, UnitType.fighter, 2, 1);
      g.run(MoveUnit(f, g.at(3, 1)));
      g.run(const EndTurn());
      expect(g.unit(f).pos, isNot(g.at(3, 1)));
      expect(g.state.unitsAt(g.at(3, 1)), hasLength(1));
    });

    test('the last move of a fighter cannot end above an own unit', () {
      final g = TestGame(flat);
      g.add(0, UnitType.army, 3, 1);
      final f = g.add(0, UnitType.fighter, 2, 1);
      g.unit(f).movesLeft = 1;
      g.reject(MoveUnit(f, g.at(3, 1)), Violation.occupied);
    });
  });

  group('transport', () {
    test('armies board, travel along and land', () {
      final g = TestGame(coast);
      final army = g.add(0, UnitType.army, 0, 0);
      final ship = g.add(0, UnitType.transport, 1, 0);
      g.run(MoveUnit(army, g.at(1, 0)));
      expect(g.unit(army).host, ship);
      g.run(MoveUnit(ship, g.at(2, 0)));
      expect(g.unit(army).pos, g.at(2, 0));
      g.run(MoveUnit(ship, g.at(1, 0)));
      g.endRound();
      g.run(MoveUnit(army, g.at(0, 0)));
      expect(g.unit(army).host, isNull);
    });

    test('a transport carries six armies', () {
      final g = TestGame(coast);
      final ship = g.add(0, UnitType.transport, 0, 0);
      final armies = [
        for (var i = 0; i < 7; i++) g.add(0, UnitType.army, 0, 0),
      ];
      for (final a in armies.take(6)) {
        g.run(Board(a, ship));
      }
      g.reject(Board(armies.last, ship), Violation.cannotBoard);
      g.run(Unload(armies.first));
      g.run(Board(armies.last, ship));
    });

    group('without being told', () {
      const strait = '''
        0...0
        #...#
        1....
      ''';

      test('takes idle armies along and puts them ashore', () {
        final g = TestGame(strait);
        final ship = g.add(0, UnitType.transport, 0, 0);
        final armies = [
          for (var i = 0; i < 8; i++) g.add(0, UnitType.army, 0, 0),
        ];
        g.run(SetOrder(armies[0], const Sentry()));
        g.run(MoveUnit(ship, g.at(1, 0)));
        expect(g.unit(armies[0]).host, isNull);
        expect(g.state.cargoOf(g.unit(ship)), hasLength(6));
        expect(g.unit(armies[7]).pos, g.at(0, 0));
        // Woken up in the city, even if they slept on board.
        g.run(SetOrder(armies[1], const Sentry()));
        g.run(SetOrder(ship, GoTo(g.at(4, 0))));
        g.endRound();
        g.endRound();
        expect(g.unit(ship).pos, g.at(4, 0));
        expect(g.state.cargoOf(g.unit(ship)), isEmpty);
        expect(g.unit(armies[1]).pos, g.at(4, 0));
        expect(g.unit(armies[1]).order, isNull);
      });

      test('keeps its cargo while passing through', () {
        final g = TestGame('''
          ##0##
          ..0..
          ##1##
        ''');
        final ship = g.add(0, UnitType.transport, 1, 1);
        final army = g.add(0, UnitType.army, 1, 1, host: ship);
        g.run(SetOrder(ship, GoTo(g.at(4, 1))));
        expect(g.unit(ship).pos, g.at(3, 1));
        expect(g.unit(army).host, ship);
      });

      test('can be switched off, by players and for computers', () {
        final g = TestGame(strait);
        final ship = g.add(0, UnitType.transport, 0, 0);
        final army = g.add(0, UnitType.army, 0, 0);
        final byComputer = applyCommand(
          g.state,
          0,
          MoveUnit(ship, g.at(1, 0)),
          autoCargo: false,
        ) as Applied;
        expect(byComputer.state.units[army]!.host, isNull);
        g.run(const SetAutoCargo(false));
        g.state = GameState.fromJson(g.state.toJson());
        expect(viewFor(g.state, 0).autoCargo, isFalse);
        expect(viewFor(g.state, 1).autoCargo, isTrue);
        g.run(Board(army, ship));
        g.run(MoveUnit(ship, g.at(1, 0)));
        g.run(MoveUnit(ship, g.at(0, 0)));
        expect(g.unit(army).host, ship);
      });

      test('leaves behind who was just put ashore', () {
        final g = TestGame(strait);
        final ship = g.add(0, UnitType.transport, 0, 0);
        final army = g.add(0, UnitType.army, 0, 0, host: ship);
        g.run(Unload(army));
        g.state = GameState.fromJson(g.state.toJson());
        g.run(MoveUnit(ship, g.at(1, 0)));
        expect(g.unit(army).host, isNull);
        g.run(MoveUnit(ship, g.at(0, 0)));
        g.endRound();
        // Next turn it is an idle army like any other.
        g.run(MoveUnit(ship, g.at(1, 0)));
        expect(g.unit(army).host, ship);
      });

      test('stays loaded on patrol', () {
        final g = TestGame(strait);
        final ship = g.add(0, UnitType.transport, 1, 0);
        final army = g.add(0, UnitType.army, 1, 0, host: ship);
        g.run(SetOrder(ship, Patrol(g.at(0, 0), g.at(2, 0))));
        expect(g.unit(army).host, ship);
      });
    });

    test('damage reduces the capacity of a carrier', () {
      final g = TestGame(coast);
      final ship = g.add(0, UnitType.carrier, 1, 0, hp: 3);
      expect(g.state.capacityOf(g.unit(ship)), 3);
    });

    test('damage throws units overboard that no longer fit', () {
      final seen = <int>{};
      for (var seed = 0; seed < 60; seed++) {
        final g = TestGame(coast, seed: seed);
        final ship = g.add(0, UnitType.transport, 4, 2);
        for (var i = 0; i < 6; i++) {
          g.add(0, UnitType.army, 4, 2, host: ship);
        }
        final enemy = g.add(1, UnitType.transport, 5, 2);
        g.run(MoveUnit(ship, g.at(5, 2)));
        if (!g.exists(ship)) continue;
        expect(g.exists(enemy), isFalse);
        final hp = g.unit(ship).hp;
        seen.add(hp);
        final left = g.state.cargoOf(g.unit(ship)).toList();
        expect(left, hasLength(hp * 2));
        expect(left.every((u) => u.pos == g.at(5, 2)), isTrue);
        final lost = g.events<UnitLost>(0);
        expect(lost, hasLength(6 - hp * 2));
        expect(lost.every((e) => e.reason == LossReason.shipDamaged), isTrue);
      }
      expect(seen, {1, 2, 3});
    });

    test('in a city they go ashore instead', () {
      for (var seed = 0; seed < 30; seed++) {
        final g = TestGame(coast, seed: seed);
        final ship = g.add(0, UnitType.transport, 0, 0);
        final armies = [
          for (var i = 0; i < 6; i++) g.add(0, UnitType.army, 0, 0, host: ship),
        ];
        g.add(1, UnitType.transport, 1, 0);
        g.run(MoveUnit(ship, g.at(1, 0)));
        if (!g.exists(ship)) continue;
        expect(armies.every(g.exists), isTrue);
        expect(
          g.state.unitsAt(0).length,
          6 - g.state.cargoOf(g.unit(ship)).length,
        );
      }
    });

    test('cargo sinks with its ship', () {
      final sunk = share((seed) {
        final g = TestGame(coast, seed: seed);
        final sub = g.add(0, UnitType.submarine, 3, 2);
        final ship = g.add(1, UnitType.transport, 4, 2);
        final army = g.add(1, UnitType.army, 4, 2, host: ship);
        g.run(MoveUnit(sub, g.at(4, 2)));
        expect(g.exists(army), g.exists(ship));
        if (!g.exists(ship)) {
          expect(g.events<UnitLost>(1).single.reason, LossReason.lostWithShip);
        }
        return !g.exists(ship);
      }, runs: 200);
      expect(sunk, inInclusiveRange(50, 95));
    });
  });

  group('fighters', () {
    test('crash after four turns without landing', () {
      final g = TestGame(coast);
      final f = g.add(0, UnitType.fighter, 5, 2);
      for (var i = 0; i < 3; i++) {
        g.endRound();
        expect(g.exists(f), isTrue);
      }
      g.run(const EndTurn());
      expect(g.exists(f), isFalse);
      expect(g.events<UnitLost>(0).single.reason, LossReason.outOfFuel);
    });

    test('refuel in cities and on carriers', () {
      final g = TestGame(coast);
      final carrier = g.add(0, UnitType.carrier, 5, 2);
      final a = g.add(0, UnitType.fighter, 4, 2);
      final b = g.add(0, UnitType.fighter, 1, 1);
      g.unit(a).fuel = 1;
      g.unit(b).fuel = 1;
      g.run(MoveUnit(a, g.at(5, 2)));
      g.run(MoveUnit(b, g.at(0, 0)));
      g.run(const EndTurn());
      expect(g.unit(a).host, carrier);
      expect(g.unit(a).fuel, 4);
      expect(g.unit(b).fuel, 4);
    });

    test('orders stop before a safe return becomes impossible', () {
      final g = TestGame('0${'.' * 39}1');
      final f = g.add(0, UnitType.fighter, 0, 0);
      g.run(SetOrder(f, GoTo(g.at(35, 0))));
      while (g.unit(f).order != null) {
        g.run(const EndTurn());
        g.run(const EndTurn());
        g.run(const RunOrders());
      }
      final u = g.unit(f);
      final range = u.movesLeft + (u.fuel! - 1) * 5;
      expect(u.pos, 10);
      expect(range, greaterThanOrEqualTo(u.pos));
    });
  });

  group('combat', () {
    double wins(UnitType att, UnitType def, {bool land = false}) =>
        share((seed) {
          final g = TestGame(land ? flat : coast, seed: seed);
          final a = g.add(0, att, 4, 1);
          final d = g.add(1, def, 5, 1);
          g.run(MoveUnit(a, g.at(5, 1)));
          expect(g.exists(a), isNot(g.exists(d)));
          if (g.exists(a)) expect(g.unit(a).pos, g.at(5, 1));
          return g.exists(a);
        });

    test('equal units have equal chances', () {
      expect(wins(UnitType.army, UnitType.army, land: true), closeTo(50, 4));
      expect(wins(UnitType.destroyer, UnitType.destroyer), closeTo(50, 4));
    });

    test('ships hit fighters in a third of all rounds', () {
      // One hit decides for the ship, three hits for the fighter.
      final expected = (1 - 0.67 * 0.67 * 0.67) * 100;
      expect(wins(UnitType.destroyer, UnitType.fighter), closeTo(expected, 4));
    });

    test('battleships beat destroyers', () {
      expect(wins(UnitType.battleship, UnitType.destroyer), greaterThan(99));
    });

    test('both sides learn what the survivor has left', () {
      final damages = <int>{};
      for (var seed = 0; seed < 100; seed++) {
        final g = TestGame(coast, seed: seed);
        final f = g.add(0, UnitType.fighter, 4, 1);
        final t = g.add(1, UnitType.transport, 5, 1);
        g.unit(t).hp = 2;
        g.run(MoveUnit(f, g.at(5, 1)));
        for (final p in [0, 1]) {
          final e = g.events<Combat>(p).single;
          final survivor = g.unit(e.attackerWon ? f : t);
          expect(e.survivorHp, survivor.hp);
          expect(e.survivorDamage, (e.attackerWon ? 1 : 2) - survivor.hp);
          if (!e.attackerWon) damages.add(e.survivorDamage!);
        }
      }
      expect(damages, {0, 1});
    });

    test('only cruisers and battleships attack land, without moving', () {
      final g = TestGame(flat);
      final army = g.add(1, UnitType.army, 4, 2);
      final ship = g.add(0, UnitType.destroyer, 4, 3);
      g.reject(MoveUnit(ship, g.at(4, 2)), Violation.cannotAttack);
      final big = g.add(0, UnitType.battleship, 5, 3);
      g.run(MoveUnit(big, g.at(4, 2)));
      expect(g.exists(army), isFalse);
      expect(g.unit(big).pos, g.at(5, 3));
    });
  });

  group('cities', () {
    test('are captured half of the time and use up the army', () {
      final captured = share((seed) {
        final g = TestGame('0#*#1', seed: seed);
        final army = g.add(0, UnitType.army, 1, 0);
        g.run(MoveUnit(army, 2));
        expect(g.exists(army), isFalse);
        return g.state.cities[2]!.owner == 0;
      });
      expect(captured, closeTo(50, 4));
    });

    test('everything inside is destroyed on capture', () {
      for (var seed = 0; ; seed++) {
        final g = TestGame('0#1#1', seed: seed);
        final army = g.add(0, UnitType.army, 1, 0);
        final guard = g.add(1, UnitType.army, 2, 0);
        g.run(MoveUnit(army, 2));
        final captured = g.state.cities[2]!.owner == 0;
        expect(g.exists(guard), !captured);
        if (captured) break;
      }
    });

    test('fighters raid enemy cities but not neutral ones', () {
      final results = <CityAttackResult>{};
      for (var seed = 0; seed < 50; seed++) {
        final g = TestGame('0*#1', seed: seed);
        g.add(1, UnitType.army, 3, 0);
        g.state.cities[3]!
          ..production = UnitType.army
          ..progress = 4;
        final f = g.add(0, UnitType.fighter, 2, 0);
        g.reject(MoveUnit(f, 1), Violation.cannotAttack);
        g.run(MoveUnit(f, 3));
        results.add(g.events<CityAttacked>(1).single.result);
        expect(g.state.cities[3]!.owner, 1);
      }
      expect(results, {
        CityAttackResult.repelled,
        CityAttackResult.unitDestroyed,
        CityAttackResult.productionReset,
      });
    });
  });

  group('production', () {
    test('first unit takes the full time, further ones less', () {
      final g = TestGame(flat);
      g.run(SetProduction(g.at(0, 0), UnitType.army));
      final built = <int>[];
      while (built.length < 3) {
        g.endRound();
        if (g.state.unitsOf(0).length > built.length) built.add(g.state.turn);
      }
      expect(built, [7, 12, 17]);
    });

    test('changing the type discards progress', () {
      final g = TestGame(coast);
      g.run(SetProduction(0, UnitType.army));
      g.endRound();
      g.endRound();
      expect(g.state.cities[0]!.progress, 2);
      g.run(const SetProduction(0, UnitType.army));
      expect(g.state.cities[0]!.progress, 2);
      g.run(const SetProduction(0, UnitType.destroyer));
      expect(g.state.cities[0]!.progress, 0);
    });

    test('a change can be taken back until the turn ends', () {
      final g = TestGame(coast);
      City city() => g.state.cities[0]!;
      g.run(const SetProduction(0, UnitType.army));
      while (g.state.unitsOf(0).isEmpty) {
        g.endRound();
      }
      expect((city().progress, city().repeat), (0, true));
      g.endRound();
      g.endRound();
      expect(city().turnsLeft(g.state.rules, UnitType.army), 3);

      g.run(const SetProduction(0, UnitType.destroyer));
      g.run(const SetProduction(0, null));
      g.run(const SetProduction(0, UnitType.fighter));
      expect((city().progress, city().repeat), (0, false));
      expect(city().turnsLeft(g.state.rules, UnitType.army), 3);
      expect(city().turnsLeft(g.state.rules, UnitType.fighter), 12);
      g.state = GameState.fromJson(g.state.toJson());
      g.run(const SetProduction(0, UnitType.army));
      expect((city().progress, city().repeat), (2, true));

      g.run(const SetProduction(0, UnitType.fighter));
      g.endRound();
      expect(city().former, isNull);
      g.run(const SetProduction(0, UnitType.army));
      expect((city().progress, city().repeat), (0, false));
    });

    test('inland cities build no ships', () {
      final g = TestGame('0##\n###\n..1');
      g.reject(
        const SetProduction(0, UnitType.transport),
        Violation.notCoastal,
      );
    });

    test('new units go to the rally point', () {
      final g = TestGame(flat);
      g.run(SetProduction(0, UnitType.army));
      g.run(SetRallyPoint(0, g.at(2, 1)));
      while (g.state.unitsOf(0).isEmpty) {
        g.endRound();
      }
      g.endRound();
      g.endRound();
      expect(g.state.unitsOf(0).first.pos, g.at(2, 1));
    });

    test('a ship on guard reports once it is repaired', () {
      final g = TestGame(coast);
      final ship = g.add(0, UnitType.transport, 0, 0, hp: 1);
      final sound = g.add(0, UnitType.transport, 0, 0);
      g.run(const SetProduction(0, UnitType.battleship));
      g.run(SetOrder(ship, const Sentry()));
      g.run(SetOrder(sound, const Sentry()));
      g.endRound();
      expect(g.unit(ship).hp, 2);
      expect(g.unit(ship).order, isA<Sentry>());
      expect(g.events<OrderHalted>(0), isEmpty);
      g.endRound();
      expect((g.unit(ship).hp, g.unit(ship).order), (3, null));
      final report = g.events<OrderHalted>(0).single;
      expect((report.unit, report.reason), (ship, HaltReason.repaired));
      expect(g.unit(sound).order, isA<Sentry>());
    });

    test('fast forward ends once a ship is repaired', () {
      final g = TestGame(coast);
      final ship = g.add(0, UnitType.transport, 0, 0, hp: 1);
      g.add(1, UnitType.army, 10, 4);
      g.run(const SetProduction(0, UnitType.battleship));
      g.run(SetOrder(ship, const Sentry()));
      g.run(const EndTurn(untilEvent: true));
      while (g.state.currentPlayer == 1) {
        g.run(const EndTurn());
      }
      expect(g.state.turn, 3);
      expect(g.unit(ship).hp, 3);
    });

    test('resting in a city repairs one point per turn', () {
      final g = TestGame(coast);
      final ship = g.add(0, UnitType.cruiser, 1, 0, hp: 3);
      g.run(MoveUnit(ship, 0));
      g.endRound();
      expect(g.unit(ship).hp, 3, reason: 'moved in the last turn');
      g.endRound();
      expect(g.unit(ship).hp, 4);
    });
  });

  group('orders', () {
    test('go around obstacles over several turns', () {
      final g = TestGame('0###\n...#\n1###');
      final army = g.add(0, UnitType.army, 1, 0);
      g.run(SetOrder(army, GoTo(g.at(1, 2))));
      for (var i = 0; i < 6; i++) {
        g.endRound();
      }
      expect(g.unit(army).pos, g.at(1, 2));
      expect(g.unit(army).order, isNull);
    });

    test('are carried out when a turn ends without RunOrders', () {
      final g = TestGame(flat);
      final army = g.add(0, UnitType.army, 1, 1);
      g.run(SetOrder(army, GoTo(g.at(4, 1))));
      g.run(const EndTurn());
      g.run(const EndTurn());
      expect(g.unit(army).pos, g.at(2, 1));
      g.run(const EndTurn());
      expect(g.unit(army).pos, g.at(3, 1));
    });

    test('stop when an enemy comes into sight', () {
      final g = TestGame(flat);
      final sentry = g.add(0, UnitType.army, 2, 1);
      final enemy = g.add(1, UnitType.army, 4, 1);
      g.run(SetOrder(sentry, const Sentry()));
      g.run(const EndTurn());
      g.run(MoveUnit(enemy, g.at(3, 1)));
      expect(g.unit(sentry).order, isNull);
      expect(g.events<OrderHalted>(0).single.reason, HaltReason.enemySighted);
      expect(g.events<EnemySighted>(0).single.pos, g.at(3, 1));
    });

    test('outdated sightings do not block a route', () {
      final g = TestGame('0######1');
      final army = g.add(0, UnitType.army, 1, 0);
      final enemy = g.add(1, UnitType.army, 5, 0);
      final scout = g.add(0, UnitType.army, 4, 0);
      g.run(Disband(scout));
      g.run(const EndTurn());
      g.run(MoveUnit(enemy, g.at(6, 0)));
      g.run(const EndTurn());
      expect(viewFor(g.state, 0).sightings.keys, [5]);
      g.run(SetOrder(army, const GoTo(5)));
      expect(g.unit(army).pos, 2);
      expect(g.unit(army).order, isNotNull);
    });

    test('the previewed route is the one a unit takes', () {
      final g = TestGame(flat);
      final army = g.add(0, UnitType.army, 1, 1);
      g.add(0, UnitType.army, 3, 1);
      final view = viewFor(g.state, 0);
      final route = view.routes.route(view.units[army]!, g.at(5, 1))!;
      expect(route, hasLength(4));
      g.run(SetOrder(army, GoTo(g.at(5, 1))));
      expect(g.unit(army).pos, route.first);
    });

    test('patrols go back and forth', () {
      final g = TestGame(coast);
      final ship = g.add(0, UnitType.destroyer, 2, 2);
      g.run(SetOrder(ship, Patrol(g.at(5, 2), g.at(2, 2))));
      expect(g.unit(ship).pos, g.at(5, 2));
      g.endRound();
      g.run(const RunOrders());
      expect(g.unit(ship).pos, g.at(2, 2));
    });

    test('exploring uncovers all reachable land', () {
      final g = TestGame(flat);
      final army = g.add(0, UnitType.army, 0, 0);
      g.run(SetOrder(army, const Explore()));
      var cities = 0;
      for (var i = 0; i < 40; i++) {
        g.endRound();
        if (g.unit(army).order != null) continue;
        if (!viewFor(g.state, 0).terrain.contains(null)) break;
        // A new city deserves a decision.
        cities++;
        g.run(SetOrder(army, const Explore()));
      }
      expect(cities, 1);
      expect(viewFor(g.state, 0).terrain, isNot(contains(null)));
    });
  });

  group('troops and targets above or on the water', () {
    // Row 0: land, row 1: sea next to it, row 2: open sea, row 3: far land.
    TestGame game([int seed = 1]) =>
        TestGame('0####\n.....\n.....\n####1', seed: seed);

    test('nobody attacks from on board what is out at sea', () {
      for (final type in [
        UnitType.fighter,
        UnitType.transport,
        UnitType.destroyer,
      ]) {
        final g = game();
        final ship = g.add(0, UnitType.transport, 2, 1);
        final army = g.add(0, UnitType.army, 2, 1, host: ship);
        final enemy = g.add(1, type, 2, 2);
        expect(
          viewFor(g.state, 0).attackChance(g.unit(army), g.at(2, 2)),
          isNull,
        );
        g.reject(MoveUnit(army, g.at(2, 2)), Violation.cannotAttack);
        expect(g.unit(army).host, ship);
        expect(g.exists(enemy), isTrue);
      }
    });

    test('from on board, troops still attack the shore', () {
      for (final type in [UnitType.army, UnitType.fighter]) {
        final g = game();
        final ship = g.add(0, UnitType.transport, 2, 2);
        final army = g.add(0, UnitType.army, 2, 2, host: ship);
        g.add(1, type, 2, 3);
        expect(
          viewFor(g.state, 0).attackChance(g.unit(army), g.at(2, 3)),
          isNotNull,
        );
        g.run(MoveUnit(army, g.at(2, 3)));
        expect(g.events<Combat>(0), hasLength(1));
      }
    });

    test('from the shore, armies attack ships and aircraft at sea', () {
      for (final type in [UnitType.fighter, UnitType.destroyer]) {
        var won = 0;
        for (var seed = 0; seed < 40; seed++) {
          final g = game(seed);
          final army = g.add(0, UnitType.army, 2, 0);
          final enemy = g.add(1, type, 2, 1);
          expect(
            viewFor(g.state, 0).attackChance(g.unit(army), g.at(2, 1)),
            isNotNull,
          );
          g.run(MoveUnit(army, g.at(2, 1)));
          expect(g.events<Combat>(0), hasLength(1));
          expect(g.exists(army), isNot(g.exists(enemy)));
          if (!g.exists(army)) continue;
          // The winner stays ashore.
          won++;
          expect(g.unit(army).pos, g.at(2, 0));
        }
        expect(won, greaterThan(0));
      }
    });

    test('from a city at the coast, armies attack aircraft at sea', () {
      final g = game();
      final army = g.add(0, UnitType.army, 0, 0);
      g.add(1, UnitType.fighter, 0, 1);
      g.run(MoveUnit(army, g.at(0, 1)));
      expect(g.events<Combat>(0), hasLength(1));
    });

    test('submarines stay out of reach from the shore', () {
      final g = game();
      final army = g.add(0, UnitType.army, 2, 0);
      g.add(1, UnitType.submarine, 2, 1);
      expect(
        viewFor(g.state, 0).attackChance(g.unit(army), g.at(2, 1)),
        isNull,
      );
      g.reject(MoveUnit(army, g.at(2, 1)), Violation.impassable);
    });

    test('on roads across the water, troops fight as on land', () {
      for (final aboard in [true, false]) {
        final g = game();
        g.state.roads.addAll([g.at(2, 1), g.at(2, 2)]);
        final ship = aboard ? g.add(0, UnitType.transport, 2, 1) : null;
        final army = g.add(0, UnitType.army, 2, 1, host: ship);
        g.add(1, UnitType.army, 2, 2);
        g.run(MoveUnit(army, g.at(2, 2)));
        expect(g.events<Combat>(0), hasLength(1));
      }
      // From there, ships and aircraft are within reach as well.
      for (final type in [UnitType.destroyer, UnitType.fighter]) {
        final g = game();
        g.state.roads.add(g.at(2, 1));
        final army = g.add(0, UnitType.army, 2, 1);
        g.add(1, type, 2, 2);
        g.run(MoveUnit(army, g.at(2, 2)));
        expect(g.events<Combat>(0), hasLength(1));
      }
      // From on board above a road, aircraft still are not.
      final g = game();
      g.state.roads.addAll([g.at(2, 1), g.at(2, 2)]);
      final ship = g.add(0, UnitType.transport, 2, 1);
      final army = g.add(0, UnitType.army, 2, 1, host: ship);
      g.add(1, UnitType.fighter, 2, 2);
      g.reject(MoveUnit(army, g.at(2, 2)), Violation.cannotAttack);
    });

    test('aircraft and ships attack out there as before', () {
      for (final type in [UnitType.fighter, UnitType.destroyer]) {
        final g = game();
        final own = g.add(0, type, 2, 1);
        g.add(1, UnitType.fighter, 2, 2);
        g.run(MoveUnit(own, g.at(2, 2)));
        expect(g.events<Combat>(0), hasLength(1));
      }
    });
  });

  group('submarines and aircraft', () {
    test('submarines do not notice aircraft next to them', () {
      final g = TestGame('0......1');
      final sub = g.add(0, UnitType.submarine, 4, 0);
      final fighter = g.add(1, UnitType.fighter, 6, 0);
      g.run(SetOrder(sub, const Sentry()));
      g.run(const EndTurn());
      g.run(MoveUnit(fighter, 5));
      expect(viewFor(g.state, 0).contacts, isEmpty);
      expect(viewFor(g.state, 0).visible, contains(5));
      expect(g.events<EnemySighted>(0), isEmpty);
      expect(g.unit(sub).order, isA<Sentry>());
    });

    test('others do, and ships are seen by submarines as well', () {
      for (final (mine, theirs) in [
        (UnitType.destroyer, UnitType.fighter),
        (UnitType.submarine, UnitType.destroyer),
      ]) {
        final g = TestGame('0......1');
        g.add(0, mine, 4, 0);
        final enemy = g.add(1, theirs, 6, 0);
        g.run(const EndTurn());
        g.run(MoveUnit(enemy, 5));
        expect(viewFor(g.state, 0).contacts, {5});
      }
    });
  });

  test('only cruisers and battleships catch troops at a disadvantage', () {
    final r = RuleSet.fullExpert;
    for (final (type, chance) in [
      (UnitType.cruiser, 67),
      (UnitType.battleship, 67),
      (UnitType.patrolBoat, 50),
      (UnitType.seaBee, 50),
    ]) {
      expect(r.hitChanceFor(type, UnitType.army), chance, reason: type.name);
    }
  });

  group('hidden information', () {
    test('a view contains no unexplored fields or unseen enemies', () {
      final g = TestGame(coast);
      g.add(1, UnitType.destroyer, 9, 3);
      final view = viewFor(g.state, 0);
      expect(view.terrain.nonNulls, hasLength(4));
      expect(view.sightings, isEmpty);
      expect(view.knownCities.keys, [0]);
      expect(view.units, isEmpty);
    });

    test('submarines are only seen by detecting units', () {
      final g = TestGame(coast);
      final pos = g.at(5, 2);
      g.add(1, UnitType.submarine, 5, 2);
      g.add(0, UnitType.battleship, 4, 2);
      expect(viewFor(g.state, 0).visible, contains(pos));
      expect(viewFor(g.state, 0).sightings, isEmpty);
      g.add(0, UnitType.destroyer, 6, 2);
      expect(viewFor(g.state, 0).sightings[pos]!.type, UnitType.submarine);
    });

    test('nobody hears about moves out of sight', () {
      final g = TestGame(coast);
      final ship = g.add(0, UnitType.destroyer, 5, 1);
      g.run(MoveUnit(ship, g.at(5, 2)));
      expect(g.last.eventsFor(1), isEmpty);
    });

    test('observers do not learn unit ids or hidden fields', () {
      final g = TestGame(coast);
      g.add(1, UnitType.destroyer, 5, 2);
      final ship = g.add(0, UnitType.destroyer, 3, 2);
      g.run(MoveUnit(ship, g.at(4, 2)));
      final seen = g.events<UnitMoved>(1).single;
      expect(seen.unit, isNull);
      expect(seen.from, isNull);
      expect(seen.to, g.at(4, 2));
    });

    test('last known positions stay until the field is seen again', () {
      final g = TestGame(coast);
      final scout = g.add(0, UnitType.destroyer, 4, 2);
      final enemy = g.add(1, UnitType.destroyer, 5, 2);
      g.run(MoveUnit(scout, g.at(3, 2)));
      g.run(const EndTurn());
      g.run(MoveUnit(enemy, g.at(6, 2)));
      expect(viewFor(g.state, 0).sightings.keys, [g.at(5, 2)]);
      g.run(const EndTurn());
      g.run(MoveUnit(scout, g.at(4, 2)));
      expect(viewFor(g.state, 0).sightings, isEmpty);
    });

    test('a unit is remembered in one place only', () {
      final g = TestGame('0######1');
      final scout = g.add(0, UnitType.army, 2, 0);
      final enemy = g.add(1, UnitType.army, 3, 0);
      final other = g.add(1, UnitType.army, 6, 0);
      // The first one is left behind, then turns up beside another own unit.
      g.run(Disband(scout));
      expect(viewFor(g.state, 0).sightings.keys, [3]);
      g.add(0, UnitType.army, 5, 0);
      expect(viewFor(g.state, 0).sightings.keys, unorderedEquals([3, 6]));
      g.run(const EndTurn());
      g.run(MoveUnit(enemy, 4));
      expect(viewFor(g.state, 0).sightings.keys, unorderedEquals([4, 6]));
      expect(g.exists(other), isTrue);
      // Ids would tell how much the enemy has built.
      final json = viewFor(g.state, 0).toJson()['sightings'] as List;
      expect(json, everyElement(isNot(contains('unit'))));
      final copy = GameState.fromJson(g.state.toJson());
      expect(copy.players[0].sightings[4]!.unit, enemy);
    });

    test('a unit destroyed before my eyes leaves no trace', () {
      for (var seed = 0; ; seed++) {
        final g = TestGame('0*#####1', seed: seed);
        final scout = g.add(0, UnitType.army, 3, 0);
        final enemy = g.add(1, UnitType.army, 4, 0);
        g.run(Disband(scout));
        expect(viewFor(g.state, 0).sightings.keys, [4]);
        final target = g.add(0, UnitType.army, 6, 0);
        g.run(const EndTurn());
        // Seen last on field 4, it strikes from field 5.
        g.unit(enemy).pos = 5;
        g.run(MoveUnit(enemy, 6));
        if (g.exists(enemy)) continue;
        expect(g.exists(target), isTrue);
        expect(viewFor(g.state, 0).sightings, isEmpty);
        break;
      }
    });

    test('the loser of a city knows about it', () {
      for (var seed = 0; ; seed++) {
        final g = TestGame('0#1####1', seed: seed);
        final army = g.add(0, UnitType.army, 1, 0);
        g.run(MoveUnit(army, 2));
        if (g.state.cities[2]!.owner != 0) continue;
        expect(viewFor(g.state, 1).knownCities[2], 0);
        break;
      }
    });

    test('garrisons of foreign cities stay hidden', () {
      final g = TestGame('0#1');
      g.add(1, UnitType.army, 2, 0);
      g.add(0, UnitType.army, 1, 0);
      expect(viewFor(g.state, 0).sightings, isEmpty);
      expect(viewFor(g.state, 0).knownCities[2], 1);
    });
  });

  group('victory', () {
    test('losing the last city without an army ends the game', () {
      for (var seed = 0; ; seed++) {
        final g = TestGame('0#1', seed: seed);
        final army = g.add(0, UnitType.army, 1, 0);
        g.run(MoveUnit(army, 2));
        if (g.state.cities[2]!.owner != 0) continue;
        expect(g.state.winner, 0);
        expect(g.events<GameWon>(1), hasLength(1));
        g.reject(const EndTurn(), Violation.gameOver);
        break;
      }
    });

    test('an army alone keeps a player in the game', () {
      final g = TestGame('0###', players: 2);
      g.add(1, UnitType.army, 3, 0);
      g.run(const EndTurn());
      expect(g.state.winner, isNull);
    });

    test('resigning works at any time and passes the turn on', () {
      final g = TestGame('0#1#2', players: 3);
      g.run(const Resign(), player: 1);
      expect(g.state.currentPlayer, 0);
      expect(g.state.cities[2]!.owner, isNull);
      g.run(const EndTurn());
      expect(g.state.currentPlayer, 2);
      g.run(const Resign());
      expect(g.state.winner, 0);
    });
  });
}
