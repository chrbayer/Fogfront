import 'package:empire_app/game_controller.dart';
import 'package:empire_app/l10n/app_localizations_de.dart';
import 'package:empire_app/main.dart';
import 'package:empire_app/map/map_view.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/screens/city_sheet.dart';
import 'package:empire_app/session/game_session.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_app/texts.dart';
import 'package:empire_core/empire_core.dart';
import 'package:empire_core/src/engine.dart' show updateKnowledge;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Two own cities on the west coast, a foreign one in the east.
const _west = 2 * 20 + 2, _south = 10 * 20 + 2, _enemy = 6 * 20 + 12;

(LocalSession, Unit Function(UnitType, int)) _session() {
  const grid = Grid(20, 16);
  final game = GameState(
    rules: RuleSet.standard,
    grid: grid,
    terrain: [
      for (var p = 0; p < grid.size; p++)
        grid.x(p) < 4 || grid.x(p) > 11 ? Terrain.land : Terrain.sea,
    ],
    cities: {
      _west: City(pos: _west, owner: 0, production: UnitType.army),
      _south: City(pos: _south, owner: 0, production: UnitType.army),
      _enemy: City(pos: _enemy, owner: 1, production: UnitType.cruiser),
    },
    units: {},
    players: [
      for (var i = 0; i < 2; i++) PlayerState(explored: Uint8List(grid.size)),
    ],
    rng: Rng(1),
  );
  Unit add(UnitType type, int pos) {
    final id = game.players[0].nextUnit++ * GameState.maxPlayers;
    return game.units[id] = Unit(
      id: id,
      owner: 0,
      type: type,
      pos: pos,
      hp: game.rules[type].hp,
      movesLeft: game.rules[type].speed,
      fuel: game.rules[type].fuel,
    );
  }

  add(UnitType.fighter, _enemy - 1);
  add(UnitType.transport, 5 * 20 + 4);
  add(UnitType.army, 5 * 20 + 3);
  updateKnowledge(game);
  return (
    LocalSession.start(id: 'test', names: ['Anna', 'Ben'], state: game),
    add,
  );
}

void main() {
  test('a ship waits for cargo, a fighter returns home', () async {
    final (s, _) = _session();
    final c = GameController(s, advanceDelay: Duration.zero);
    addTearDown(c.dispose);
    await c.startTurn();
    final [fighter, ship, army] = s.view.units.keys.toList();
    c.select(army);
    expect((c.canGoHome, c.canWaitForCargo), (false, false));
    c.select(ship);
    expect((c.canGoHome, c.canWaitForCargo), (false, true));
    await c.order(const Loading());
    expect(s.view.units[army]!.host, ship);
    expect(s.view.units[ship]!.order, isA<Loading>());
    c.select(fighter);
    expect((c.canGoHome, c.canWaitForCargo), (true, false));
    await c.order(const GoHome());
    expect(s.view.units[fighter]!.order, isA<GoHome>());
  });

  test('an air route is chosen on the map', () async {
    final (s, _) = _session();
    final c = GameController(s, advanceDelay: Duration.zero);
    addTearDown(c.dispose);
    await c.startTurn();
    final fighter = s.view.units.keys.first;
    var told = 0;
    c.onAirRouteSet = () => told++;
    c.chooseAirRoute(_west);
    await c.tap(_west);
    await c.tap(_enemy);
    expect((c.mode, told), (TapMode.airRoute, 0));
    await c.tap(_south);
    expect((c.mode, told, c.airRoutesShown), (TapMode.normal, 1, true));
    expect(s.view.ownCities[_west]!.airRoute, _south);
    c.select(fighter);
    expect(c.airRoutesShown, isFalse);

    // Landed there, it flies on and need not be asked.
    while (s.view.units[fighter]!.pos != _west) {
      if (s.view.units[fighter]!.movesLeft == 0) {
        await s.send(const EndTurn());
        await s.unlock();
        if (s.view.player == 1) await s.send(const EndTurn());
        await s.unlock();
      }
      final u = s.view.units[fighter]!;
      await s.send(MoveUnit(fighter, s.view.routes.route(u, _west)!.first));
    }
    if (s.view.units[fighter]!.movesLeft > 0) {
      expect(c.waiting.map((u) => u.id), isNot(contains(fighter)));
    }
    await s.send(const EndTurn());
    await s.unlock();
    await s.send(const EndTurn());
    await s.unlock();
    expect(s.view.units[fighter]!.pos, isNot(_west));
  });

  test('texts tell what a scouted city builds', () {
    final (s, _) = _session();
    final l = AppLocalizationsDe();
    expect(
      l.cityInfo(s.view, _enemy, s.names),
      'Stadt von Ben\nBaut: Kreuzer (gesehen in Zug 1)',
    );
  });

  testWidgets('the city window offers air routes', (tester) async {
    tester.view
      ..physicalSize = const Size(420, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (s, _) = _session();
    final store = SaveStore(MemoryStorage());
    await store.save(s);
    await tester.pumpWidget(
      EmpireApp(
        store: store,
        online: OnlineStore(MemoryStorage()),
        locale: const Locale('de'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Anna'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zug beginnen'));
    await tester.pumpAndSettle();
    final c = tester.widget<MapView>(find.byType(MapView)).controller;
    c.open(_west);
    await tester.pumpAndSettle();
    expect(find.byType(CitySheet), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Flugroute setzen'),
      200,
      scrollable: find.descendant(
        of: find.byType(CitySheet),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flugroute setzen'));
    await tester.pumpAndSettle();
    expect(find.textContaining('höchstens 20 Felder'), findsOneWidget);
    await c.tap(_south);
    await tester.pump(const Duration(milliseconds: 600));
    expect(
      find.text('Jäger fliegen jetzt von selbst dorthin.'),
      findsOneWidget,
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });
}
