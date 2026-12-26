import 'package:empire_app/l10n/app_localizations.dart';
import 'package:empire_app/screens/review_screen.dart';
import 'package:empire_app/session/game_session.dart';
import 'package:empire_app/theme.dart';
import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Computers play three players for some time.
Review played({int turns = 60}) {
  var state = newGame(
    const GameConfig(seed: 1, players: 3, width: 40, height: 30),
  );
  while (state.winner == null && state.turn < turns) {
    final turn = ComputerTurn(state, ComputerLevel.normal);
    while (!turn.isOver) {
      turn.step();
    }
    state = turn.state;
  }
  return Review.of(state);
}

void main() {
  test('a local game tells its story only after the end', () async {
    final s = newSession();
    await playUntilArmy(s);
    expect(s.review, isNull);
    // Also after saving in between.
    final copy = LocalSession.fromJson(s.toJson());
    await copy.unlock();
    await copy.send(const Resign());
    final frames = copy.review!.frames;
    expect(frames.length, copy.turn + 1);
    expect(frames.first.turn, 1);
  });

  test('scales have whole steps', () {
    expect([1, 4, 5, 9, 40, 41, 81, 500].map(ReviewCurves.step), [
      1,
      1,
      2,
      5,
      10,
      20,
      50,
      200,
    ]);
    expect(ReviewCurves.at(0, 300, 11, TextScaler.noScaling), 0);
    expect(ReviewCurves.at(300, 300, 11, TextScaler.noScaling), 10);
  });

  final review = played();
  for (final (size, scale) in [
    (const Size(360, 760), 1.0),
    (const Size(320, 568), 1.6),
    (const Size(740, 360), 1.6),
    (const Size(1280, 800), 1.0),
  ]) {
    testWidgets('the review plays on $size, text x$scale', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(
        MaterialApp(
          theme: appTheme(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('de'),
          home: ReviewScreen(review: review, names: const ['A', 'B', 'C']),
        ),
      );
      expect(find.text('Zug ${review.frames.last.turn}'), findsOneWidget);
      await tester.tap(find.byTooltip('Abspielen'));
      await tester.pump();
      expect(find.text('Zug 1'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Zug 1'), findsNothing);
      // Ends by itself.
      await tester.pump(const Duration(seconds: 40));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Abspielen'), findsOneWidget);
      expect(find.text('Zug ${review.frames.last.turn}'), findsOneWidget);
      final curves = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is ReviewCurves,
      );
      await tester.ensureVisible(curves);
      await tester.pumpAndSettle();
      await tester.tapAt(tester.getTopLeft(curves) + const Offset(36, 20));
      await tester.pumpAndSettle();
      expect(find.text('Zug 1'), findsOneWidget);
      await tester.ensureVisible(find.text('Verluste'));
      await tester.tap(find.text('Verluste'));
      await tester.pumpAndSettle();
      expect(find.text('0'), findsNWidgets(3));
    });
  }
}
