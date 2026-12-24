import 'dart:convert';

import 'package:empire_app/main.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/screens/efficiency_form.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  testWidgets('efficiencies are set before a game', (tester) async {
    tester.view
      ..physicalSize = const Size(400, 1300)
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
}
