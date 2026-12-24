import 'dart:convert';

import 'package:empire_core/empire_core.dart';
import 'package:test/test.dart';

import 'helpers.dart';

const bay = '''
  0..........
  #..........
  #..........
  ..........1''';

/// Orders and reconnaissance as in the manual of the Amiga version.
void main() {
  group('go home', () {
    test('ships head for the nearest own city and stop there', () {
      final g = TestGame('0.........0..1');
      final ship = g.add(0, UnitType.destroyer, 6, 0);
      g.run(SetOrder(ship, const GoHome()));
      expect(g.unit(ship).pos, 9);
      g.endRound();
      g.run(const RunOrders());
      expect((g.unit(ship).pos, g.unit(ship).order), (10, null));
      g.reject(SetOrder(ship, const GoHome()), Violation.invalidTarget);
    });

    test('a transport puts its troops ashore there', () {
      final g = TestGame(bay);
      final ship = g.add(0, UnitType.transport, 1, 1);
      final army = g.add(0, UnitType.army, 1, 1, host: ship);
      g.run(SetOrder(ship, const GoHome()));
      expect((g.unit(ship).pos, g.unit(army).host), (0, null));
    });

    test('fighters also land on a carrier with room', () {
      for (final hp in [8, 1]) {
        final g = TestGame('0${'.' * 20}1');
        final carrier = g.add(0, UnitType.carrier, 12, 0, hp: hp);
        g.add(0, UnitType.fighter, 12, 0, host: carrier);
        final f = g.add(0, UnitType.fighter, 9, 0);
        g.run(SetOrder(f, const GoHome()));
        expect(g.unit(f).host, hp == 8 ? carrier : null);
        expect(g.unit(f).pos, hp == 8 ? 12 : 4);
      }
    });

    test('follows a carrier that moves on', () {
      final g = TestGame('0${'.' * 38}1');
      final carrier = g.add(0, UnitType.carrier, 26, 0);
      final f = g.add(0, UnitType.fighter, 20, 0);
      g.run(SetOrder(f, const GoHome()));
      expect(g.unit(f).pos, 25);
      g.run(MoveUnit(carrier, 27));
      g.endRound();
      g.run(const RunOrders());
      expect((g.unit(f).host, g.unit(f).order), (carrier, null));
    });

    test('fighters stay if nothing is in reach, armies cannot', () {
      final g = TestGame('0${'.' * 38}1');
      final f = g.add(0, UnitType.fighter, 25, 0);
      g.run(SetOrder(f, const GoHome()));
      expect((g.unit(f).pos, g.unit(f).order), (25, null));
      expect(g.events<OrderHalted>(0).single.reason, HaltReason.noRoute);
      final army = g.add(0, UnitType.army, 0, 0);
      g.reject(SetOrder(army, const GoHome()), Violation.invalidTarget);
    });
  });

  group('loading', () {
    test('takes idle units next to the ship until it is full', () {
      final g = TestGame(bay);
      final ship = g.add(0, UnitType.transport, 1, 1, hp: 1);
      final guard = g.add(0, UnitType.army, 0, 1);
      g.unit(guard).order = const Sentry();
      g.run(SetOrder(ship, const Loading()));
      expect(g.unit(ship).order, isA<Loading>());

      final a = g.add(0, UnitType.army, 0, 2);
      final b = g.add(0, UnitType.army, 0, 0);
      g.unit(b).movesLeft = 0;
      g.run(const RunOrders());
      expect((g.unit(a).host, g.unit(b).host), (ship, null));

      // Refreshed at the start of the next turn.
      g.endRound();
      expect((g.unit(b).host, g.unit(ship).order), (ship, null));
      expect(g.unit(guard).host, isNull);
      expect(g.events<OrderHalted>(0).single.reason, HaltReason.loaded);
      g.reject(SetOrder(ship, const Loading()), Violation.cannotBoard);
    });

    test('works inside a city, but not for those just put ashore', () {
      final g = TestGame(bay);
      final ship = g.add(0, UnitType.transport, 0, 0);
      final a = g.add(0, UnitType.army, 0, 0);
      final b = g.add(0, UnitType.army, 0, 0, host: ship);
      g.unit(a).movesLeft = 0;
      g.run(Unload(b));
      g.run(SetOrder(ship, const Loading()));
      expect((g.unit(a).host, g.unit(b).host), (ship, null));
    });

    test('a carrier collects fighters, other ships cannot load', () {
      final g = TestGame(bay);
      final carrier = g.add(0, UnitType.carrier, 1, 1);
      final f = g.add(0, UnitType.fighter, 2, 2);
      final army = g.add(0, UnitType.army, 0, 1);
      g.run(SetOrder(carrier, const Loading()));
      expect((g.unit(f).host, g.unit(army).host), (carrier, null));
      final d = g.add(0, UnitType.destroyer, 5, 1);
      g.reject(SetOrder(d, const Loading()), Violation.cannotBoard);
    });

    test('new armies do not end fast-forwarding', () {
      final g = TestGame(bay);
      g.state.cities[0]!.production = UnitType.army;
      final ship = g.add(0, UnitType.transport, 1, 1);
      g.add(1, UnitType.army, 10, 3);
      g.run(SetOrder(ship, const Loading()));
      g.run(const EndTurn(untilEvent: true));
      while (g.state.currentPlayer != 0) {
        g.run(const EndTurn());
      }
      expect(g.state.cargoOf(g.unit(ship)).length, greaterThan(1));
    });
  });

  group('air routes', () {
    final map = '0${'.' * 14}0${'.' * 14}0${'.' * 5}1';

    test('fighters built or landing fly on, others stay', () {
      final g = TestGame(map);
      g.run(const SetAirRoute(0, 15));
      g.run(const SetAirRoute(15, 30));
      g.run(const SetRallyPoint(0, 5));
      g.state.cities[0]!
        ..production = UnitType.fighter
        ..progress = 11;
      final resting = g.add(0, UnitType.fighter, 15, 0);
      final manual = g.add(0, UnitType.fighter, 14, 0);
      g.run(MoveUnit(manual, 15));
      g.endRound();
      expect(g.unit(resting).order, isNull);
      expect(g.unit(manual).order, isA<GoTo>());
      expect(g.unit(manual).fuel, 4);
      final built = g.events<UnitBuilt>(0).single.unit;
      for (var i = 0; i < 8; i++) {
        g.endRound();
      }
      expect((g.unit(built).pos, g.unit(manual).pos), (30, 30));
      expect(g.unit(built).order, isNull);
    });

    test('lead to own cities in range only', () {
      final g = TestGame(map);
      g.reject(const SetAirRoute(0, 30), Violation.outOfRange);
      g.reject(const SetAirRoute(0, 7), Violation.invalidTarget);
      g.reject(const SetAirRoute(0, 0), Violation.invalidTarget);
      g.reject(const SetAirRoute(30, 36), Violation.invalidTarget);
      g.reject(const SetAirRoute(36, 30), Violation.unknownCity);
      g.run(const SetAirRoute(0, 15));
      g.run(const SetAirRoute(0, null));
      expect(g.state.cities[0]!.airRoute, isNull);
    });

    test('end when either city is lost', () {
      final taken = share((seed) {
        final g = TestGame('0#0#\n###1', seed: seed);
        g.run(const SetAirRoute(0, 2));
        g.run(const SetAirRoute(2, 0));
        final army = g.add(1, UnitType.army, 3, 0);
        g.run(const EndTurn());
        g.run(MoveUnit(army, 2));
        final lost = g.state.cities[2]!.owner == 1;
        expect(g.state.cities[0]!.airRoute, lost ? null : 2);
        expect(g.state.cities[2]!.airRoute, lost ? null : 0);
        return lost;
      }, runs: 50);
      expect(taken, inExclusiveRange(0, 100));
    });
  });

  group('reconnaissance', () {
    test('a fighter next to a foreign city sees what it builds', () {
      final g = TestGame('0.....*..1#');
      g.state.cities[9]!.production = UnitType.cruiser;
      final ship = g.add(0, UnitType.destroyer, 8, 0);
      expect(viewFor(g.state, 0).knownCities, contains(9));
      expect(viewFor(g.state, 0).scouted, isEmpty);
      g.state.units.remove(ship);

      final f = g.add(0, UnitType.fighter, 7, 0);
      expect(viewFor(g.state, 0).scouted, isEmpty);
      g.run(MoveUnit(f, 8));
      final report = viewFor(g.state, 0).scouted[9]!;
      expect((report.production, report.turn), (UnitType.cruiser, 1));
      expect(viewFor(g.state, 1).scouted, isEmpty);

      // The knowledge stays, but does not follow later changes.
      g.run(MoveUnit(f, 7));
      g.state.cities[9]!.production = UnitType.army;
      expect(viewFor(g.state, 0).scouted[9]!.production, UnitType.cruiser);
      g.run(MoveUnit(f, 8));
      expect(viewFor(g.state, 0).scouted[9]!.production, UnitType.army);
    });

    test('survives saving and ends when the city changes hands', () {
      final g = TestGame('0.....0..1#.1');
      final f = g.add(0, UnitType.fighter, 8, 0);
      expect(viewFor(g.state, 0).scouted[9]!.production, isNull);
      Map<String, dynamic> copy(Object json) =>
          jsonDecode(jsonEncode(json)) as Map<String, dynamic>;
      g.state = GameState.fromJson(copy(g.state.toJson()));
      final view = PlayerView.fromJson(copy(viewFor(g.state, 0).toJson()));
      expect(view.scouted.keys, [9]);
      g.state.cities[9]!.owner = 0;
      g.run(MoveUnit(f, 7));
      g.run(MoveUnit(f, 8));
      expect(viewFor(g.state, 0).scouted, isEmpty);
    });
  });
}
