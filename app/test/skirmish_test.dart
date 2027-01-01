import 'package:empire_app/l10n/app_localizations.dart';
import 'package:empire_app/frame.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_app/skirmish/battle_screen.dart';
import 'package:empire_app/skirmish/game.dart';
import 'package:empire_app/skirmish/start_screen.dart';
import 'package:empire_app/theme.dart';
import 'package:empire_skirmish/empire_skirmish.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

Widget _app(Widget home, [double scale = 1]) => MaterialApp(
  theme: appTheme(Brightness.light),
  locale: const Locale('de'),
  localizationsDelegates: const [
    FrameLocalizations.delegate,
    ...AppLocalizations.localizationsDelegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery.withClampedTextScaling(
    minScaleFactor: scale,
    maxScaleFactor: scale,
    child: child!,
  ),
  home: home,
);

void main() {
  for (final (size, scale) in const [
    (Size(400, 860), 1.0),
    (Size(360, 640), 1.6),
    (Size(740, 360), 1.0),
  ]) {
    testWidgets('a few turns on $size', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final store = SaveStore(MemoryStorage());
      await tester.pumpWidget(_app(SkirmishStart(store), scale));
      await tester.pumpAndSettle();
      final start = find.widgetWithText(FilledButton, 'Gefecht beginnen');
      await tester.scrollUntilVisible(
        start,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(start);
      await tester.pumpAndSettle();
      await tester.tap(start);
      await tester.pumpAndSettle();
      expect(find.text('Zug 1'), findsOneWidget);
      final game = tester.widget<BattleScreen>(find.byType(BattleScreen)).game;

      // A troop, a field for it, and what it does there.
      await tester.tap(find.text('Nächste (2)'));
      await tester.pumpAndSettle();
      final t = game.selected!;
      final to = game.reach.keys.firstWhere((p) => game.battle.at(p) == null);
      game.tap(to);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Hier bleiben'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hier bleiben'));
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
      expect(game.battle.troops[t.id]!.pos, to);
      expect(await store.skirmish(), isNotNull);

      // Somebody new, unless the barracks are still taken.
      final shop = game.battle.owners.entries.firstWhere(
        (e) => e.value == 0 && game.battle.fields[e.key] == Field.barracks,
      );
      if (game.battle.at(shop.key) == null) {
        game.tap(shop.key);
        await tester.pumpAndSettle();
        expect(find.text('Neue Truppe'), findsOneWidget);
        game.clear();
        await tester.pumpAndSettle();
      }

      await tester.ensureVisible(find.text('Zug beenden'));
      await tester.tap(find.text('Zug beenden'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Zug beenden').last);
      for (var i = 0; i < 200 && game.battle.turn == 1; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
      expect(find.text('Zug 2'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Weiterspielen · Zug 2'),
        -100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Weiterspielen · Zug 2'));
      await tester.pumpAndSettle();
      expect(find.text('Zug 2'), findsOneWidget);
    });
  }

  test('attacks show from where, and the computer answers', () async {
    final store = SaveStore(MemoryStorage());
    final game = SkirmishGame(
      newBattle(5, size: BattleSize.small, fog: false),
      SkirmishFoe.hard,
      store,
      quick: true,
    );
    final mine = Captain(game.battle, seed: 3);
    while (game.battle.winner == null && game.battle.turn < 80) {
      await game.send(mine.next());
    }
    expect(game.battle.winner, isNotNull);
    expect(await store.skirmish(), isNull);
  });

  test('two people hand over the device', () async {
    final game = SkirmishGame(
      newBattle(5, size: BattleSize.small),
      SkirmishFoe.human,
      SaveStore(MemoryStorage()),
      quick: true,
    );
    await game.send(const EndTurn());
    expect(game.isCovered, isTrue);
    expect(game.isMyTurn, isFalse);
    expect(game.viewer, 1);
    game.uncover();
    expect(game.isMyTurn, isTrue);
  });
}
