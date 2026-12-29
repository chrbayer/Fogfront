import 'package:empire_app/game_controller.dart';
import 'package:empire_app/l10n/app_localizations_de.dart';
import 'package:empire_app/main.dart';
import 'package:empire_app/map/map_view.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/screens/city_sheet.dart';
import 'package:empire_app/screens/unit_list.dart';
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

  test('an active unit shows where its order leads', () async {
    final (s, add) = _session();
    final army = add(UnitType.army, 8 * 20 + 1).id;
    final c = GameController(s, advanceDelay: const Duration(hours: 1));
    addTearDown(c.dispose);
    await c.startTurn();
    final [fighter, ship, ...] = s.view.units.keys.toList();
    c.select(army);
    expect(c.planned, isNull);

    const far = 14 * 20 + 1;
    await c.order(const GoTo(far));
    final u = s.view.units[army]!;
    expect(u.order, isA<GoTo>());
    expect(u.movesLeft, 0);
    expect(c.planned!.target, far);
    expect(c.planned!.path, s.view.routes.route(u, far));
    expect(c.planned!.turns, c.planned!.path!.length);
    final before = c.planned!.path!.length;

    // Still there when the unit is chosen again in the next turn, and shorter.
    c.select(null);
    expect(c.planned, isNull);
    for (var i = 0; i < 2; i++) {
      await s.send(const EndTurn());
      await s.unlock();
    }
    c.select(army);
    expect(c.planned!.path!.length, lessThan(before));
    await c.order(null);
    expect(c.planned, isNull);

    c.select(ship);
    final start = s.view.units[ship]!.pos;
    const south = 13 * 20 + 6;
    await c.order(Patrol(south, start));
    expect(c.planned!.target, south);
    expect((c.planned!.back!.last, c.planned!.turns), (start, null));

    c.select(fighter);
    await c.order(const GoHome());
    if (s.view.units[fighter]!.order != null) {
      expect(s.view.ownCities, contains(c.planned!.target));
    }
    await c.order(const Sentry());
    expect(c.planned, isNull);
  });

  test('a patrol is planned at leisure before it begins', () async {
    final (s, add) = _session();
    final fighter = add(UnitType.fighter, _west).id;
    final c = GameController(s, advanceDelay: const Duration(hours: 1));
    addTearDown(c.dispose);
    await c.startTurn();
    c
      ..select(fighter)
      ..choosePatrol();
    expect(c.reach!.oneWay, isNotEmpty);
    await c.tap(_west + 9);
    expect(c.preview!.risk, FuelRisk.none);
    expect(c.preview!.back!.last, _west);
    expect(s.view.units[fighter]!.order, isNull);
    // Too far to come back, so somewhere else.
    await c.tap(_west + 14);
    expect(c.preview!.risk, FuelRisk.noReturn);
    await c.tap(_west);
    expect((c.preview, c.mode), (null, TapMode.patrol));
    c.cancelMode();
    expect((c.selected!.id, c.mode), (fighter, TapMode.normal));
    c.choosePatrol();
    await c.tap(_west + 5);
    await c.tap(_west + 5);
    expect(s.view.units[fighter]!.order, isA<Patrol>());
  });

  test('a flight without return stops once and then goes on', () async {
    final (s, add) = _session();
    final fighter = add(UnitType.fighter, _west).id;
    final c = GameController(s, advanceDelay: const Duration(hours: 1));
    addTearDown(c.dispose);
    await c.startTurn();
    const goal = _west + 17;
    c.select(fighter);
    await c.tap(goal);
    expect(c.preview!.risk, FuelRisk.noReturn);
    await c.go();
    Unit u() => s.view.units[fighter]!;
    for (var i = 0; u().order != null; i++) {
      expect(i, lessThan(10));
      for (var player = 0; player < 2; player++) {
        await s.send(const EndTurn());
        await s.unlock();
      }
    }
    // It asks while there still is a choice.
    expect((u().pos, u().movesLeft), (_west + 10, 5));
    expect(c.waiting.map((w) => w.id), contains(fighter));
    c.select(fighter);
    await c.tap(goal);
    expect(c.preview!.risk, FuelRisk.lastChance);
    await c.go();
    expect((u().pos, u().movesLeft), (_west + 15, 0));
    expect(u().order, isA<GoTo>());
  });

  test('on a small map, a step has to be confirmed', () async {
    final (s, _) = _session();
    final c = GameController(s, advanceDelay: const Duration(hours: 1));
    addTearDown(c.dispose);
    await c.startTurn();
    final army = s.view.units.keys.last;
    final from = s.view.units[army]!.pos;
    c.select(army);
    await c.tap(from + 20, precise: false);
    expect(c.preview!.kind, PlanKind.step);
    expect(s.view.units[army]!.pos, from);
    await c.tap(from + 20, precise: false);
    expect(s.view.units[army]!.pos, from + 20);
  });

  test('a rally point is confirmed as well', () async {
    final (s, _) = _session();
    final c = GameController(s, advanceDelay: Duration.zero);
    addTearDown(c.dispose);
    await c.startTurn();
    c.chooseRallyPoint(_west);
    await c.tap(_west + 21);
    await c.tap(_west + 20);
    expect(s.view.ownCities[_west]!.rallyPoint, isNull);
    expect(c.rallyPreview, (_west, _west + 20));
    await c.go();
    expect(s.view.ownCities[_west]!.rallyPoint, _west + 20);
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(320, 568), 1.6),
    (const Size(400, 860), 1.0),
    (const Size(740, 360), 1.0),
    (const Size(740, 360), 1.6),
    (const Size(1280, 800), 1.0),
    (const Size(960, 600), 1.6),
    (const Size(800, 1280), 1.0),
  ]) {
    testWidgets('planning on the phone at $size x$scale', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final (s, add) = _session();
      final id = add(UnitType.fighter, _west).id;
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
      await tester.ensureVisible(find.textContaining('Anna'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Anna'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Zug beginnen'));
      await tester.tap(find.text('Zug beginnen'));
      await tester.pumpAndSettle();
      final c = tester.widget<MapView>(find.byType(MapView)).controller;
      c.select(id, focus: true);
      await tester.pumpAndSettle();
      expect(find.text('ohne Rückflug'), findsOneWidget);
      if (find.byTooltip('Alle Befehle').evaluate().isNotEmpty) {
        await tester.tap(find.byTooltip('Alle Befehle'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.widgetWithText(ListTile, 'Patrouille'),
          60,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(find.widgetWithText(ListTile, 'Patrouille'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(ListTile, 'Patrouille'));
      } else {
        await tester.ensureVisible(find.text('Patrouille'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Patrouille'));
      }
      await tester.pumpAndSettle();
      expect(c.mode, TapMode.patrol);
      await c.tap(_west + 14);
      await tester.pumpAndSettle();
      expect(find.textContaining('Kein Rückflug möglich'), findsOneWidget);
      if (const bool.fromEnvironment('shots')) {
        await expectLater(
          find.byType(EmpireApp),
          matchesGoldenFile('shot_${size.width.toInt()}_$scale.png'),
        );
      }
      await tester.ensureVisible(find.text('Abbrechen'));
      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();
      expect((c.mode, c.preview), (TapMode.normal, null));
      await c.tap(_west + 9);
      await tester.pumpAndSettle();
      expect(find.textContaining('auch für den Rückflug'), findsOneWidget);
      if (const bool.fromEnvironment('shots')) {
        await expectLater(
          find.byType(EmpireApp),
          matchesGoldenFile('go_${size.width.toInt()}_$scale.png'),
        );
      }
      await tester.ensureVisible(find.text('Los'));
      await tester.tap(find.text('Los'));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(c.view.units[id]!.pos, isNot(_west));
      expect(tester.takeException(), isNull);
    });
  }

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

  testWidgets('the list shows all units and leads to them', (tester) async {
    // Narrow, with large text: nothing may overflow.
    tester.view
      ..physicalSize = const Size(360, 700)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final (s, add) = _session();
    final near = add(UnitType.army, 8 * 20 + 1).id;
    final far = add(UnitType.army, 8 * 20 + 2).id;
    final guard = add(UnitType.army, 9 * 20 + 1).id;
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
    await c.send(SetOrder(far, const GoTo(15 * 20 + 1)));
    await c.send(SetOrder(near, const GoTo(11 * 20 + 1)));
    await c.send(SetOrder(guard, const Sentry()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Einheiten'));
    await tester.pumpAndSettle();
    expect(find.text('Ohne Befehl (3)'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Armee 4'));
    await tester.pumpAndSettle();
    expect(find.text('Ohne Befehl (1)'), findsOneWidget);
    expect(find.text('Unterwegs (2)'), findsOneWidget);
    final arrivals = tester
        .widgetList<Text>(find.textContaining('Ankunft in'))
        .map((t) => t.data!)
        .toList();
    expect(arrivals.first, contains('Ankunft in 2 Zügen'));
    expect(arrivals, hasLength(2));

    final last = find.textContaining('Ankunft in').last;
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    await tester.tap(last);
    await tester.pumpAndSettle();
    expect(find.byType(UnitList), findsNothing);
    expect(c.selected!.id, far);
    expect(c.planned!.target, 15 * 20 + 1);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });
}
