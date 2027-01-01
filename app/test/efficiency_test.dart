import 'dart:convert';

import 'package:empire_app/main.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/screens/efficiency_form.dart';
import 'package:empire_app/screens/opponent.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  testWidgets('efficiencies are set before a game', (tester) async {
    tester.view
      ..physicalSize = const Size(400, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final storage = MemoryStorage();
    await tester.pumpWidget(
      EmpireApp(
        store: SaveStore(storage),
        online: OnlineStore(MemoryStorage()),
        locale: const Locale('de'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Neues Spiel'));
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsNothing);
    await tester.tap(find.text('Effizienz'));
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsNWidgets(4));
    // To the far right and the far left.
    await tester.drag(find.byType(Slider).at(2), const Offset(400, 0));
    await tester.pump();
    await tester.drag(find.byType(Slider).at(1), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<EfficiencyForm>(find.byType(EfficiencyForm))
          .values
          .take(2)
          .map((e) => (e.production, e.combat)),
      [(50, 25), (100, 50)],
    );
    expect(
      find.textContaining('Computer 2: Produktion 100 %, Kampf 50 %'),
      findsOneWidget,
    );
    await tester.tap(find.text('Klein'));
    await tester.ensureVisible(find.text('Spiel starten'));
    await tester.tap(find.text('Spiel starten'));
    for (var i = 0; i < 100 && storage.values.isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    final saved = jsonDecode(storage.values.values.first) as Map;
    final players = (saved['state'] as Map)['players'] as List;
    expect(
      [for (final p in players) (p as Map)['efficiency']],
      [
        {'production': 50, 'combat': 25},
        {'production': 100, 'combat': 50},
      ],
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  for (final online in [false, true]) {
    testWidgets('very hard shows its advantage, online: $online', (t) async {
      t.view
        ..physicalSize = const Size(400, 2000)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        EmpireApp(
          store: SaveStore(MemoryStorage()),
          online: OnlineStore(MemoryStorage()),
          locale: const Locale('de'),
        ),
      );
      await t.pumpAndSettle();
      for (final page
          in online
              ? ['Online spielen', 'Online-Partie erstellen']
              : ['Neues Spiel']) {
        await t.tap(find.text(page));
        await t.pumpAndSettle();
      }
      await t.pumpAndSettle();
      Efficiency second() =>
          t.widget<EfficiencyForm>(find.byType(EfficiencyForm)).values[1];
      Future<void> choose(String name) async {
        await t.tap(
          find.byType(DropdownButtonFormField<Opponent>).at(online ? 0 : 1),
        );
        await t.pumpAndSettle();
        await t.tap(find.textContaining(name).last);
        await t.pumpAndSettle();
      }

      await choose('Sehr schwer');
      expect(second().production, 60);
      expect(find.textContaining('ein Fünftel schneller'), findsOneWidget);
      expect(find.textContaining('Produktion 60 %'), findsOneWidget);
      // Another efficiency is no longer that level.
      await t.tap(find.text('Effizienz'));
      await t.pumpAndSettle();
      await t.drag(find.byType(Slider).at(2), const Offset(400, 0));
      await t.pumpAndSettle();
      expect(second().production, 100);
      expect(find.textContaining('ein Fünftel schneller'), findsNothing);
      expect(find.textContaining('Schwer'), findsOneWidget);
      await choose('Sehr schwer');
      await choose('Normal');
      expect(second().isNormal, isTrue);
    });
  }
}
