import 'package:empire_ai/empire_ai.dart';
import 'package:empire_app/main.dart';
import 'package:empire_app/map/map_view.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/screens/game_screen.dart';
import 'package:empire_app/screens/opponent.dart';
import 'package:empire_app/session/computers.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  Future<SaveStore> open(
    WidgetTester tester, {
    Size size = const Size(400, 860),
    double textScale = 1,
    Locale locale = const Locale('de'),
    int armies = 0,
    bool harbour = false,
    bool built = false,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final store = SaveStore(MemoryStorage());
    final session = harbour ? harbourSession() : newSession();
    if (armies > 0) await playUntilArmy(session);
    // Until one turn before the army that is being built is there.
    while (built && (session.turn < 6 || session.view.player != 0)) {
      await session.unlock();
      for (final c in session.view.ownCities.values) {
        if (c.production == null) {
          await session.send(SetProduction(c.pos, UnitType.battleship));
        }
      }
      await session.send(const EndTurn());
    }
    await store.save(session);
    await tester.pumpWidget(
      EmpireApp(
        store: store,
        online: OnlineStore(MemoryStorage()),
        locale: locale,
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Anna, Ben'), 100);
    await tester.ensureVisible(find.text('Anna, Ben'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Anna, Ben'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anna, Ben'));
    await tester.pumpAndSettle();
    return store;
  }

  testWidgets('a turn from handover to handover', (tester) async {
    final store = await open(tester);
    expect(find.text('Anna'), findsOneWidget);
    expect(find.byType(MapView), findsNothing);

    await tester.tap(find.text('Zug beginnen'));
    await tester.pumpAndSettle();
    expect(find.byType(MapView), findsOneWidget);

    // The own city is in the middle of the map.
    await tester.tap(find.byType(MapView));
    await tester.pumpAndSettle();
    expect(find.text('Produktion'), findsOneWidget);
    await tester.tap(find.text('Armee'));
    await tester.pumpAndSettle();
    expect(find.text('Produktion'), findsNothing);

    await tester.tap(find.text('Zug beenden'));
    await tester.pumpAndSettle();
    expect(find.text('Ben'), findsOneWidget);
    expect(find.byType(MapView), findsNothing);

    final saved = (await store.load('test'))!;
    expect(saved.view.player, 1);
    await tester.tap(find.text('Hauptmenü'));
    await tester.pumpAndSettle();
    expect(find.text('Gespeicherte Spiele'), findsOneWidget);
  });

  testWidgets('fast forward lets an explorer go on without handover', (
    tester,
  ) async {
    final store = SaveStore(MemoryStorage());
    final session = newSession();
    await session.unlock();
    await session.send(
      SetProduction(session.view.ownCities.keys.first, UnitType.army),
    );
    await session.send(const EndTurn());
    await session.unlock();
    // The opponent is busy for a long time.
    await session.send(
      SetProduction(session.view.ownCities.keys.first, UnitType.battleship),
    );
    await session.send(const EndTurn());
    await store.save(session);
    tester.view
      ..physicalSize = const Size(400, 860)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      EmpireApp(
        store: store,
        online: OnlineStore(MemoryStorage()),
        locale: const Locale('de'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Anna, Ben'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anna, Ben'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zug beginnen'));
    await tester.pumpAndSettle();
    expect(find.text('5 Züge übersprungen'), findsOneWidget);
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    expect(find.text('Vorspulen'), findsNothing);
    await tester.tap(find.text('Wache'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vorspulen'));
    await tester.pumpAndSettle();
    // The next army is ready five turns later.
    expect(find.text('4 Züge übersprungen'), findsOneWidget);
    expect(find.textContaining('hat gebaut: Armee'), findsOneWidget);
    expect(find.text('Zug beginnen'), findsNothing);
    expect(find.byType(MapView), findsOneWidget);
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wache'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zug beenden'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Zug 13: Du bist gleich wieder dran.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  testWidgets('a repeat build is marked and a change can be taken back', (
    tester,
  ) async {
    await open(tester, armies: 1);
    await tester.tap(find.text('Zug beginnen'));
    await tester.pumpAndSettle();
    if (find.text('Bericht').evaluate().isNotEmpty) {
      await tester.tapAt(const Offset(200, 100));
      await tester.pumpAndSettle();
    }
    Future<void> openCity() async {
      await tester.tap(find.byIcon(Icons.location_city));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ListTile).at(1));
      await tester.pumpAndSettle();
      expect(find.text('Produktion'), findsOneWidget);
    }

    await openCity();
    expect(find.text('noch 5 Züge'), findsOneWidget);
    expect(find.text('Serienbau, geht schneller'), findsOneWidget);
    await tester.tap(find.text('Jäger'));
    await tester.pumpAndSettle();
    await openCity();
    expect(find.text('noch 12 Züge'), findsOneWidget);
    expect(find.text('noch 5 Züge'), findsOneWidget);
    expect(find.text('Serienbau, geht schneller'), findsOneWidget);
  });

  testWidgets('a unit tapped in the report is the active one', (tester) async {
    await open(tester, harbour: true, built: true);
    await tester.tap(find.text('Zug beginnen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zug beenden'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Zug beenden').last);
    await tester.pumpAndSettle();
    // The ship was there first, but the report is about the new army.
    expect(find.text('Bericht'), findsOneWidget);
    await tester.tap(
      find.ancestor(
        of: find.textContaining('hat gebaut: Armee'),
        matching: find.byType(ListTile),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bericht'), findsNothing);
    expect(find.text('Transporter'), findsNothing);
    expect(find.text('Armee'), findsOneWidget);
    expect(find.text('Erkunden'), findsOneWidget);
  });

  for (final scale in [1.0, 1.6]) {
    testWidgets('a city shows who is on board, text x$scale', (tester) async {
      await open(
        tester,
        harbour: true,
        textScale: scale,
        size: const Size(360, 760),
      );
      await tester.tap(find.text('Zug beginnen'));
      await tester.pumpAndSettle();
      // The ship was built first, so it is asked first. Four fit when damaged.
      expect(find.text('Transporter'), findsOneWidget);
      expect(find.textContaining('Ladung 2/4'), findsOneWidget);
      expect(find.text('Beim Auslaufen steigen 2 Armeen zu'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.location_city));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ListTile).at(1));
      await tester.pumpAndSettle();
      expect(find.text('Ladung 2/4'), findsOneWidget);
      expect(find.widgetWithText(ActionChip, 'Armee'), findsNWidgets(5));
      expect(
        find.widgetWithText(ActionChip, 'Armee · Auf Wache'),
        findsOneWidget,
      );
    });
  }

  testWidgets('idle cities cause a question before the turn ends', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Zug beginnen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zug beenden'));
    await tester.pumpAndSettle();
    expect(find.text('1 Stadt baut nichts.'), findsOneWidget);
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();
    expect(find.byType(MapView), findsOneWidget);
  });

  testWidgets('the warning leads to the idle city', (tester) async {
    await open(tester);
    await tester.tap(find.text('Zug beginnen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zug beenden'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anzeigen'));
    await tester.pumpAndSettle();
    expect(find.text('Produktion'), findsOneWidget);
  });

  testWidgets('going back first ends a choice on the map', (tester) async {
    await open(tester, harbour: true);
    await tester.tap(find.text('Zug beginnen'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Patrouille'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Patrouille'));
    await tester.pumpAndSettle();
    expect(find.text('Tippe auf den Endpunkt der Patrouille.'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Tippe auf den Endpunkt der Patrouille.'), findsNothing);
    expect(find.byType(MapView), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MapView), findsNothing);
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(320, 568), 1.6),
    (const Size(400, 860), 1.0),
    (const Size(740, 360), 1.6),
    (const Size(1280, 800), 1.0),
  ]) {
    testWidgets('choosing somebody else in a city at $size x$scale', (
      tester,
    ) async {
      await open(tester, size: size, textScale: scale, harbour: true);
      await tester.ensureVisible(find.text('Zug beginnen'));
      await tester.tap(find.text('Zug beginnen'));
      await tester.pumpAndSettle();
      final c = tester.widget<MapView>(find.byType(MapView)).controller;
      final view = c.view;
      final city = view.ownCities.keys.first;
      final army = view.units.values.firstWhere(
        (u) => u.type == UnitType.army && u.host == null && u.order == null,
      );
      c.select(army.id);
      await c.tap(
        view.grid
            .neighbors(city)
            .firstWhere((n) => view.terrain[n] == Terrain.land),
      );
      c.select(army.id, focus: true);
      await tester.pumpAndSettle();
      await c.tap(city);
      await tester.pumpAndSettle();
      expect(find.text('Oder stattdessen auswählen:'), findsOneWidget);
      if (const bool.fromEnvironment('shots')) {
        await expectLater(
          find.byType(EmpireApp),
          matchesGoldenFile('pick_${size.width.toInt()}_$scale.png'),
        );
      }
      final guard = find.widgetWithText(ActionChip, 'Armee · Auf Wache');
      await tester.ensureVisible(guard.first);
      await tester.pumpAndSettle();
      await tester.tap(guard.first);
      await tester.pumpAndSettle();
      expect(c.selected!.order, isA<Sentry>());
      await tester.ensureVisible(find.byTooltip('Abwählen'));
      await tester.pumpAndSettle();
      if (const bool.fromEnvironment('shots')) {
        await expectLater(
          find.byType(EmpireApp),
          matchesGoldenFile('info_${size.width.toInt()}_$scale.png'),
        );
      }
      await tester.tap(find.byTooltip('Abwählen'));
      await tester.pumpAndSettle();
      expect(c.selected, isNull);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('everyone on board can be picked', (tester) async {
    await open(tester, harbour: true);
    await tester.tap(find.text('Zug beginnen'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('An Bord'));
    await tester.pumpAndSettle();
    expect(find.byType(PopupMenuItem<int>), findsNWidgets(2));
    await tester.tap(find.byType(PopupMenuItem<int>).last);
    await tester.pumpAndSettle();
    expect(find.text('An Land'), findsOneWidget);
  });

  testWidgets('a tap on the active unit below shows it', (tester) async {
    await open(tester, harbour: true);
    await tester.tap(find.text('Zug beginnen'));
    await tester.pumpAndSettle();
    final map = tester.widget<MapView>(find.byType(MapView));
    final ship = map.controller.view.units.values.first;
    map.controller.select(ship.id);
    map.camera.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transporter'));
    await tester.pumpAndSettle();
    expect(map.camera.center, map.camera.centerOf(ship.pos));
    expect(map.controller.selected!.id, ship.id);
  });

  testWidgets('the map finds a unit while it is still moving', (tester) async {
    await open(tester, harbour: true);
    await tester.tap(find.text('Zug beginnen'));
    await tester.pumpAndSettle();
    final map = tester.widget<MapView>(find.byType(MapView));
    map.camera.moveTo(const Offset(15, 12));
    map.controller.onFocus!(0);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final c = map.camera.center;
    final pos = map.camera.grid.at(c.dx.floor(), c.dy.floor());
    expect(map.camera.shows(pos), isTrue);
    expect(map.camera.shows(pos, center: const Offset(0.5, 0.5)), isFalse);
    map.controller.onFocus!(pos);
    await tester.pumpAndSettle();
    expect(map.camera.shows(pos), isTrue);
  });

  testWidgets('the panel and messages never hide the next unit', (
    tester,
  ) async {
    await open(tester, harbour: true);
    await tester.tap(find.text('Zug beginnen'));
    await tester.pumpAndSettle();
    final map = tester.widget<MapView>(find.byType(MapView));
    final camera = map.camera;
    final ship = map.controller.view.units.values.first;
    camera.zoom(32 / camera.tile, Offset.zero);
    for (final step in [0.1, -0.1]) {
      map.controller.select(null);
      await tester.pumpAndSettle();
      // Just inside of the upper or lower edge.
      final middle = camera.centerOf(ship.pos);
      var shift = 0.0;
      while (shift.abs() < 20 &&
          camera.shows(ship.pos, center: middle + Offset(0, shift + step))) {
        shift += step;
      }
      camera.moveTo(middle + Offset(0, shift));
      expect(camera.center, camera.within(middle + Offset(0, shift)));
      if (step > 0) map.controller.onRejected!(Violation.impassable);
      map.controller.select(ship.id, focus: true);
      await tester.pumpAndSettle();
      expect(camera.shows(ship.pos), isTrue);
      await tester.pump(const Duration(seconds: 6));
    }
  });

  testWidgets('resigning shows the winner', (tester) async {
    await open(tester, locale: const Locale('en'));
    await tester.tap(find.text('Start turn'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(PopupMenuButton<VoidCallback>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resign'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Resign'));
    await tester.pumpAndSettle();
    expect(find.text('Ben wins'), findsOneWidget);
    await tester.tap(find.text('Look at the map'));
    await tester.pumpAndSettle();
    expect(find.byType(GameScreen), findsOneWidget);
    expect(find.byType(MapView), findsOneWidget);
  });

  testWidgets('a single player never hands over the device', (tester) async {
    runComputers = playComputersInSteps;
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = SaveStore(MemoryStorage());
    await store.save(newSession(computers: [null, ComputerLevel.normal]));
    await tester.pumpWidget(
      EmpireApp(
        store: store,
        online: OnlineStore(MemoryStorage()),
        locale: const Locale('de'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weiterspielen'));
    await tester.pumpAndSettle();
    expect(find.text('Zug beginnen'), findsNothing);
    await tester.tap(find.byType(MapView));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Armee'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zug beenden'));
    await tester.pumpAndSettle();
    expect(findTitle('Anna · Zug 7'), findsOneWidget);
    expect(find.textContaining('hat gebaut: Armee'), findsOneWidget);
    await tester.tapAt(const Offset(160, 20));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(PopupMenuButton<VoidCallback>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aufgeben'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Aufgeben'));
    await tester.pumpAndSettle();
    expect(find.text('Niederlage'), findsOneWidget);
  });

  // Overflowing layouts make these tests fail.
  for (final (name, size, scale) in [
    ('small phone', const Size(320, 568), 1.0),
    ('small phone with large text', const Size(320, 568), 1.6),
    ('landscape', const Size(740, 360), 1.0),
    ('landscape with large text', const Size(740, 360), 1.6),
    ('tablet', const Size(1280, 800), 1.0),
  ]) {
    testWidgets('fits on: $name', (tester) async {
      await open(tester, size: size, textScale: scale, armies: 1);
      await tester.ensureVisible(find.text('Zug beginnen'));
      await tester.tap(find.text('Zug beginnen'));
      await tester.pumpAndSettle();
      // The game was left in the middle of the turn, so the report is back.
      expect(find.textContaining('hat gebaut: Armee'), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text('Armee'), findsOneWidget);
      await tester.ensureVisible(find.text('Wache'));
      await tester.tap(find.text('Wache'));
      await tester.pumpAndSettle();
      expect(find.text('Vorspulen'), findsOneWidget);
      await tester.tap(find.byTooltip('Städte'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ListTile).at(1));
      await tester.pumpAndSettle();
      expect(find.text('Einheiten hier'), findsOneWidget);
    });
  }

  testWidgets('a game can begin with a known map', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 2400)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final store = SaveStore(MemoryStorage());
    await tester.pumpWidget(
      EmpireApp(
        store: store,
        online: OnlineStore(MemoryStorage()),
        locale: const Locale('de'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Neues Spiel'));
    await tester.pumpAndSettle();
    expect(find.textContaining('So ist das Spiel gedacht'), findsOneWidget);
    await tester.tap(find.text('Alles'));
    await tester.pumpAndSettle();
    expect(find.textContaining('außer U-Booten'), findsOneWidget);
    await tester.tap(find.text('Karte bekannt'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Klein'));
    await tester.ensureVisible(find.text('Spiel starten'));
    await tester.tap(find.text('Spiel starten'));
    for (var i = 0; i < 100 && find.byType(MapView).evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    final view = tester.widget<MapView>(find.byType(MapView)).controller.view;
    expect(view.terrain, isNot(contains(null)));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a new game can be set up', (tester) async {
    tester.view
      ..physicalSize = const Size(400, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      EmpireApp(
        store: SaveStore(MemoryStorage()),
        online: OnlineStore(MemoryStorage()),
        locale: const Locale('de'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Neues Spiel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3'));
    await tester.tap(find.text('Klein'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(3));
    await tester.enterText(find.byType(TextField).first, 'Kim');
    // The second player becomes a human, the third stays a computer.
    await tester.tap(find.byKey(const ValueKey(('kind', 1, Opponent.normal))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mensch').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Spiel starten'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Spiel starten'));
      await Future<void>.delayed(const Duration(seconds: 2));
    });
    await tester.pumpAndSettle();
    expect(find.text('Kim'), findsOneWidget);
    expect(find.text('Zug beginnen'), findsOneWidget);
    expect(RuleSet.standard.types, hasLength(8));
  });
}
