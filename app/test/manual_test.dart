import 'package:empire_app/main.dart';
import 'package:empire_app/map/figure.dart';
import 'package:empire_app/map/map_view.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/screens/manual_screen.dart';
import 'package:empire_app/screens/unit_details.dart';
import 'package:empire_app/session/game_session.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  Future<void> start(
    WidgetTester tester, {
    Size size = const Size(400, 860),
    double scale = 1,
    Locale locale = const Locale('de'),
    SaveStore? store,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      EmpireApp(
        store: store ?? SaveStore(MemoryStorage()),
        online: OnlineStore(MemoryStorage()),
        locale: locale,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
  }

  /// All that is written in the open manual, chapter by chapter.
  Future<String> read(WidgetTester tester) async {
    final all = StringBuffer();
    final count = find.byType(ExpansionTile).evaluate().length;
    for (var i = 0; i < count; i++) {
      final tile = find.byType(ExpansionTile).at(i);
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: tile, matching: find.byType(ListTile)).first,
      );
      await tester.pumpAndSettle();
      for (final t in tester.widgetList<Text>(
        find.descendant(of: tile, matching: find.byType(Text)),
      )) {
        all.writeln(t.data);
      }
      await tester.tap(
        find.descendant(of: tile, matching: find.byType(ListTile)).first,
      );
      await tester.pumpAndSettle();
    }
    return '$all';
  }

  for (final (size, scale, locale) in [
    (const Size(400, 3000), 1.0, const Locale('de')),
    (const Size(320, 4000), 1.6, const Locale('de')),
    (const Size(740, 3000), 1.0, const Locale('en')),
  ]) {
    testWidgets('the manual fits the rules, $size $locale', (tester) async {
      await start(tester, size: size, scale: scale, locale: locale);
      final german = locale.languageCode == 'de';
      await tester.tap(find.byTooltip(german ? 'Anleitung' : 'Manual'));
      await tester.pumpAndSettle();
      final original = await read(tester);
      expect(original, contains(german ? 'Sechstel' : 'a sixth'));
      expect(original, contains(german ? 'Heimkehren' : 'Go home'));
      await tester.tap(find.text(german ? 'Basis' : 'Basic'));
      await tester.pumpAndSettle();
      final basic = await read(tester);
      expect(basic.length, lessThan(original.length));
      expect(basic, isNot(contains(german ? 'Sechstel' : 'a sixth')));
      expect(basic, isNot(contains(german ? 'Jäger' : 'ighter')));
      expect(basic, isNot(contains(german ? 'Träger' : 'arrier')));
      expect(basic, isNot(contains(german ? 'Sumpf' : 'Swamp')));
      expect(find.byType(MapFigure), findsNothing);
      await tester.tap(find.text(german ? 'Erweitert' : 'Advanced'));
      await tester.pumpAndSettle();
      final advanced = await read(tester);
      expect(advanced, contains(german ? 'Sumpf' : 'Swamp'));
      expect(
        advanced,
        contains(german ? 'unpassierbar' : 'Impassable for armies'),
      );
      await tester.tap(find.text(german ? 'Experte' : 'Expert'));
      await tester.pumpAndSettle();
      final expert = await read(tester);
      expect(expert, contains(german ? 'Fernkampf' : 'Ranged combat'));
      expect(
        expert,
        contains(german ? 'Eingraben kostet' : 'Digging in takes'),
      );
      expect(advanced, isNot(contains(german ? 'Fernkampf' : 'Ranged combat')));
      final back = find.text(german ? 'Basis' : 'Basic');
      await tester.ensureVisible(back);
      await tester.pumpAndSettle();
      await tester.tap(back);
      await tester.pumpAndSettle();
      // The units are a chapter like all others.
      final units = find.widgetWithText(
        ListTile,
        german ? 'Einheiten' : 'Units',
      );
      await tester.ensureVisible(units);
      await tester.pumpAndSettle();
      await tester.tap(units);
      await tester.pumpAndSettle();
      expect(
        tester
            .widgetList<UnitDetails>(find.byType(UnitDetails))
            .map((u) => u.type),
        RuleSet.basic.types,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('chapters have pictures, one for each kind of ground', (
    tester,
  ) async {
    await start(tester, size: const Size(400, 6000));
    await tester.tap(find.byTooltip('Anleitung'));
    await tester.pumpAndSettle();
    for (final chapter in ['Kampf', 'Schiffe', 'Jäger']) {
      await tester.tap(find.text(chapter));
      await tester.pumpAndSettle();
    }
    expect(find.byType(MapFigure), findsNWidgets(3));
    await tester.tap(find.text('Erweitert'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gelände'));
    await tester.pumpAndSettle();
    // Without deep water and wasteland, which belong to options.
    final kinds = Ground.values.length - 2;
    expect(find.byType(MapFigure), findsNWidgets(3 + kinds));
    await tester.tap(find.text('Experte'));
    await tester.pumpAndSettle();
    expect(find.byType(MapFigure), findsNWidgets(3 + kinds));
    for (final chapter in [
      'Lastwagen',
      'Luftlandung',
      'Tiefsee',
      'Bauen',
      'Raketen',
      'Atomwaffen',
    ]) {
      await tester.ensureVisible(find.text(chapter));
      await tester.tap(find.text(chapter));
      await tester.pumpAndSettle();
    }
    expect(find.byType(MapFigure), findsNWidgets(11 + kinds));
    expect(tester.takeException(), isNull);
  });

  testWidgets('options are explained where they are chosen', (tester) async {
    await start(tester, size: const Size(400, 3000));
    await tester.tap(find.text('Neues Spiel'));
    await tester.pumpAndSettle();
    expect(find.text('Tiefsee'), findsNothing);
    await tester.tap(find.text('Experte'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiefsee'));
    await tester.pumpAndSettle();
    // Choosing the same rules again keeps the options.
    await tester.tap(find.text('Experte'));
    await tester.pumpAndSettle();
    final on = tester
        .widgetList<SwitchListTile>(find.byType(SwitchListTile))
        .where((t) => t.value)
        .map((t) => (t.title! as Text).data);
    expect(on, contains('Tiefsee'));
    expect(on, isNot(contains('Bauen')));
    await tester.tap(find.byTooltip('Anleitung: Bauen'));
    await tester.pumpAndSettle();
    expect(find.byType(ManualScreen), findsOneWidget);
    // Told completely, although the option is off.
    expect(find.textContaining('Pioniere bauen Straßen'), findsOneWidget);
    expect(
      tester
          .widgetList<UnitDetails>(find.byType(UnitDetails))
          .map((u) => u.type)
          .toSet(),
      RuleOption.building.units,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('nuclear weapons need missiles and are off at first', (
    tester,
  ) async {
    await start(tester, size: const Size(400, 3000));
    await tester.tap(find.text('Neues Spiel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Experte'));
    await tester.pumpAndSettle();
    SwitchListTile tile(String name) =>
        tester.widget(find.widgetWithText(SwitchListTile, name));
    Future<void> tap(String name) async {
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
    }

    expect(tile('Atomwaffen').onChanged, isNull);
    await tap('Raketen');
    expect(tile('Raketen').value, isTrue);
    expect(tile('Atomwaffen').value, isFalse);
    await tap('Atomwaffen');
    expect(tile('Atomwaffen').value, isTrue);
    // They go together.
    await tap('Raketen');
    expect(tile('Atomwaffen').value, isFalse);
  });

  testWidgets('a field tells what its ground is like', (tester) async {
    final store = SaveStore(MemoryStorage());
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
    await store.save(
      LocalSession.start(id: 'x', names: const ['Anna', 'Ben'], state: state),
    );
    await start(tester, store: store);
    await tester.ensureVisible(find.text('Anna, Ben'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Anna, Ben'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anna, Ben'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zug beginnen'));
    await tester.pumpAndSettle();
    final c = tester.widget<MapView>(find.byType(MapView)).controller;
    c.open(state.ground.indexOf(Ground.peak));
    await tester.pump();
    expect(find.textContaining('Gipfel: Für Armeen'), findsOneWidget);
    c.open(state.ground.indexOf(Ground.forest));
    await tester.pump();
    expect(find.textContaining('Wald: Kostet Panzer'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('the manual opens from everywhere', (tester) async {
    final store = SaveStore(MemoryStorage());
    await store.save(newSession());
    await start(tester, store: store, size: const Size(400, 1400));
    Future<void> look(Finder button) async {
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.byType(ManualScreen), findsOneWidget);
      await back(tester);
      expect(find.byType(ManualScreen), findsNothing);
    }

    final icon = find.byTooltip('Anleitung');
    await look(icon);
    await look(find.text('Anleitung'));
    await tester.tap(find.text('Neues Spiel'));
    await tester.pumpAndSettle();
    await look(icon);
    await back(tester);
    await tester.tap(find.text('Online spielen'));
    await tester.pumpAndSettle();
    await look(icon);
    for (final page in [
      'Online-Partie erstellen',
      'Offene Partien',
      'Online-Partie beitreten',
    ]) {
      await tester.tap(find.text(page));
      await tester.pumpAndSettle();
      await look(icon);
      await back(tester);
    }
    await back(tester);
    // Before a turn, during it and after the game.
    await tester.ensureVisible(find.text('Anna, Ben'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anna, Ben'));
    await tester.pumpAndSettle();
    await look(find.text('Anleitung'));
    await tester.tap(find.text('Zug beginnen'));
    await tester.pumpAndSettle();
    expect(find.byType(MapView), findsOneWidget);
    final menu = find.byType(PopupMenuButton<VoidCallback>);
    await tester.tap(menu);
    await tester.pumpAndSettle();
    await look(find.text('Anleitung'));
    await tester.tap(menu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aufgeben'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Aufgeben'));
    await tester.pumpAndSettle();
    await look(find.text('Anleitung'));
  });

  testWidgets('a game by the basic rules offers only its units', (
    tester,
  ) async {
    await start(tester, size: const Size(400, 2000));
    await tester.tap(find.text('Neues Spiel'));
    await tester.pumpAndSettle();
    expect(find.textContaining('klassischen Regeln'), findsOneWidget);
    await tester.tap(find.text('Basis'));
    await tester.pumpAndSettle();
    // They come with everything in sight.
    expect(find.textContaining('Alle sehen alles'), findsOneWidget);
    await tester.tap(find.text('Klein'));
    await tester.tap(find.text('Spiel starten'));
    for (var i = 0; i < 100 && find.byType(MapView).evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    final c = tester.widget<MapView>(find.byType(MapView)).controller;
    expect(c.view.rules, RuleSet.basic);
    c.onOpenCity!(c.view.ownCities.keys.first);
    await tester.pumpAndSettle();
    expect(find.text('Schlachtschiff'), findsOneWidget);
    expect(find.text('Jäger'), findsNothing);
    expect(find.text('U-Boot'), findsNothing);
    expect(find.text('Flugroute'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });
}
