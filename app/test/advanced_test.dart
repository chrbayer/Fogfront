import 'package:empire_app/main.dart';
import 'package:empire_app/map/map_view.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/screens/city_sheet.dart';
import 'package:empire_app/screens/manual_screen.dart';
import 'package:empire_app/session/game_session.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  for (final (size, scale) in [
    (const Size(400, 860), 1.0),
    (const Size(320, 568), 1.3),
    (const Size(740, 360), 1.0),
  ]) {
    testWidgets('an army becomes an air base at $size', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final state = newGame(
        const GameConfig(
          seed: 12,
          width: 30,
          height: 24,
          landPercent: 50,
          rules: RuleSet.advanced,
          sight: Sight.map,
        ),
      );
      final home = state.cities.values.firstWhere((c) => c.owner == 0)
        ..production = UnitType.tank
        ..efficiency = 88;
      final field = state.grid
          .neighbors(home.pos)
          .firstWhere(
            (p) =>
                state.terrain[p] == Terrain.land &&
                state.ground[p] == Ground.clear,
          );
      Unit add(int id, UnitType type, int pos, {int? host}) =>
          state.units[id] = Unit(
            id: id,
            owner: 0,
            type: type,
            pos: pos,
            hp: state.rules[type].hp,
            movesLeft: state.rules[type].speed,
            fuel: state.rules[type].fuel,
            host: host,
          );
      add(1000, UnitType.army, field);
      final ship = add(1004, UnitType.transport, home.pos);
      add(1008, UnitType.tank, home.pos, host: ship.id);
      add(1012, UnitType.bomber, home.pos);
      final store = SaveStore(MemoryStorage());
      await store.save(
        LocalSession.start(id: 'x', names: const ['Anna', 'Ben'], state: state),
      );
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
      await tester.ensureVisible(find.text('Anna, Ben'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Anna, Ben'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Zug beginnen'));
      await tester.pumpAndSettle();
      final c = tester.widget<MapView>(find.byType(MapView)).controller;

      // The tank takes two of six places.
      c.select(1004);
      await tester.pumpAndSettle();
      expect(find.textContaining('2/6'), findsOneWidget);
      expect(c.canSettle, isFalse);
      c.select(1008);
      expect(c.canSettle, isFalse, reason: 'aboard');

      c.select(1000);
      await tester.pumpAndSettle();
      final button = find.text('Fliegerhorst bauen');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Fliegerhorst bauen'));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(c.view.units[1000]!.type, UnitType.airbase);
      expect(c.waiting.map((u) => u.id), isNot(contains(1000)));

      // A bomber lands there and is counted.
      c.select(1012);
      await c.tap(field);
      await tester.pumpAndSettle();
      expect(find.text('An Bord gehen'), findsOneWidget);
      await c.tap(field);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(c.view.units[1012]!.host, 1000);
      c.select(1000);
      await tester.pumpAndSettle();
      expect(find.textContaining('1 Flugzeug'), findsOneWidget);
      expect(find.text('Erkunden'), findsNothing);
      expect(find.text('Patrouille'), findsNothing);

      // The city offers all that can be built, and its button explains it.
      c.onOpenCity!(home.pos);
      await tester.pumpAndSettle();
      Finder offered(String unit) => find.descendant(
        of: find.byType(CitySheet),
        matching: find.text(unit),
      );
      expect(offered('Panzer'), findsWidgets);
      expect(offered('Fliegerhorst'), findsNothing);
      await tester.ensureVisible(find.text('Einheiten'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Einheiten'));
      await tester.pumpAndSettle();
      expect(find.byType(ManualScreen), findsOneWidget);
      expect(
        find.textContaining('Doppelt so schnell und zäh').hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });
  }

  testWidgets('a city can rest and is not asked for again', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final state = newGame(
      const GameConfig(
        seed: 12,
        width: 30,
        height: 24,
        landPercent: 50,
        rules: RuleSet.advanced,
      ),
    );
    final home = state.cities.values.firstWhere((c) => c.owner == 0)
      ..efficiency = 88;
    for (var i = 0; i < 9; i++) {
      state.units[1000 + 4 * i] = Unit(
        id: 1000 + 4 * i,
        owner: 0,
        type: UnitType.army,
        pos: home.pos,
        hp: 1,
        movesLeft: 1,
        order: const Sentry(),
      );
    }
    final store = SaveStore(MemoryStorage());
    await store.save(
      LocalSession.start(id: 'x', names: const ['Anna', 'Ben'], state: state),
    );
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
    await tester.ensureVisible(find.text('Anna, Ben'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anna, Ben'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zug beginnen'));
    await tester.pumpAndSettle();
    final c = tester.widget<MapView>(find.byType(MapView)).controller;
    expect(c.openIssues, 1);
    c.onOpenCity!(home.pos);
    await tester.pumpAndSettle();
    expect(find.text('Effizienz 88 %'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Ruhen'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(CitySheet),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.textContaining('in 12 Zügen mit 100 %'), findsOneWidget);
    await tester.tap(find.text('Ruhen'));
    await tester.pumpAndSettle();
    expect(c.view.ownCities[home.pos]!.resting, isTrue);
    expect(c.openIssues, 0);
    await tester.tap(find.byIcon(Icons.location_city));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ruht · '), findsOneWidget);
    expect(
      find.text('9 Einheiten, versorgt bis 8 · Neues dauert 12 % länger'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });
}
