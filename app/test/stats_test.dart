import 'package:empire_app/l10n/app_localizations.dart';
import 'package:empire_app/main.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/screens/stats_screen.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_app/theme.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  FightRecord record(int won, int lost, {int since = 1}) => FightRecord(
    since: since,
    units: {
      UnitType.army: (
        attack: (won: won, lost: lost),
        defense: (won: 1, lost: 0),
      ),
      UnitType.battleship: (
        attack: (won: 0, lost: 1),
        defense: (won: 0, lost: 0),
      ),
    },
    fire: (won: 2, lost: 1),
    captured: 4,
  );

  Widget page(Map<int, FightRecord> records, {String locale = 'de'}) =>
      MaterialApp(
        theme: appTheme(Brightness.light),
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: StatsScreen(
          records: records,
          names: const ['Anna', 'Computer mit langem Namen'],
          player: records.isEmpty ? 0 : records.keys.first,
        ),
      );

  for (final (size, scale) in const [
    (Size(320, 568), 2.0),
    (Size(400, 860), 1.0),
    (Size(860, 400), 1.0),
  ]) {
    testWidgets('numbers fit on $size with text at $scale', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(page({0: record(5, 2), 1: record(20, 30)}));
      expect(find.text('6 gewonnen, 3 verloren'), findsOneWidget);
      if (scale > 1) return;
      await tester.tap(find.text('Computer mit langem Namen'));
      await tester.pumpAndSettle();
      expect(find.text('21 gewonnen, 31 verloren'), findsOneWidget);
    });
  }

  testWidgets('one player alone, begun late, or without numbers', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(400, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(page({0: record(5, 2, since: 12)}));
    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.text('Gezählt ab Zug 12'), findsOneWidget);
    await tester.pumpWidget(page({0: const FightRecord()}, locale: 'en'));
    await tester.pumpAndSettle();
    expect(find.text('No fights between units yet.'), findsOneWidget);
    await tester.pumpWidget(page(const {}));
    await tester.pumpAndSettle();
    expect(find.textContaining('0.41.0'), findsOneWidget);
  });

  for (final over in [false, true]) {
    testWidgets('${over ? 'the result' : 'the menu'} opens them', (
      tester,
    ) async {
      final s = newSession();
      await tester.runAsync(() async {
        await playUntilArmy(s);
        if (over) await s.send(const Resign());
      });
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
      await tester.ensureVisible(find.text('Anna, Ben'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Anna, Ben'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Anna, Ben'));
      await tester.pumpAndSettle();
      if (!over) {
        await tester.tap(find.text('Zug beginnen'));
        await tester.pumpAndSettle();
      }
      if (find.text('Bericht').evaluate().isNotEmpty) {
        await tester.tapAt(const Offset(5, 60));
        await tester.pumpAndSettle();
      }
      if (!over) {
        await tester.tap(find.byType(PopupMenuButton<VoidCallback>));
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(find.text('Statistik'));
      await tester.tap(find.text('Statistik'));
      await tester.pumpAndSettle();
      expect(find.byType(StatsScreen), findsOneWidget);
      // Others are nobody's business until the game is over.
      expect(
        find.descendant(
          of: find.byType(StatsScreen),
          matching: find.byType(ChoiceChip),
        ),
        over ? findsNWidgets(2) : findsNothing,
      );
    });
  }
}
