import 'dart:async';

import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../frame.dart' hide Frame;
import '../l10n/app_localizations.dart';
import '../map/glyphs.dart';
import '../session/career.dart';
import '../session/highlights.dart';
import '../texts.dart';
import 'career_screen.dart';
import 'review_screen.dart';
import 'scenery.dart';

/// How the game ended, and what comes next.
class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    this.title,
    this.detail,
    required this.name,
    required this.won,
    required this.color,
    required this.turn,
    required this.eliminated,
    this.lostCapital = false,
    required this.onShowMap,
    required this.onManual,
    required this.onStats,
    this.onAgain,
    this.onNext,
    this.tasks,
    this.onShare,
    this.awards = const {},
    this.past,
    this.best,
    this.names = const [],
    this.onReview,
    this.onMessages,
  });

  /// Shown instead of the usual texts.
  final String? title;
  final String? detail;

  /// Whether a defeat concerns only this player, not all humans.
  final bool eliminated;

  /// Whether a defeat can only mean that the capital fell.
  final bool lostCapital;

  /// Null if no human won.
  final String? name;

  /// Whether it is a day to celebrate for whoever looks at the screen.
  final bool won;
  final Color color;
  final int turn;
  final VoidCallback onShowMap;
  final VoidCallback onManual;
  final VoidCallback onStats;

  /// The whole story, null while there is something to hide.
  final Review? past;
  final ({UnitType type, Score score})? best;
  final List<String> names;

  /// Null if it is not known how the game began.
  final VoidCallback? onAgain;

  /// Only in the campaign, if there is another mission to play.
  final VoidCallback? onNext;

  /// Only in the campaign: what was to be done, and what of it was.
  final Widget? tasks;

  /// Null if the map cannot be played again.
  final VoidCallback? onShare;

  /// What was reached for the first time.
  final Set<Award> awards;
  final VoidCallback? onReview;
  final VoidCallback? onMessages;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ResultPage(
      picture: Scenery(mood: won ? Mood.victory : Mood.defeat),
      title: title ?? (name == null ? l.defeat : l.gameWon(name!)),
      text: detail != null
          ? detail!
          : name != null
          ? l.gameWonDetail(turn)
          : eliminated
          ? (lostCapital ? l.eliminatedCapital : l.eliminatedDetail)
          : l.defeatDetail(turn),
      actions: [
        if (onNext case final next?) (Icons.flag, l.missionNext, next),
        if (onAgain case final again?)
          (Icons.replay, tasks == null ? l.playAgain : l.missionAgain, again),
        (null, l.backToMenu, () => unawaited(Navigator.maybePop(context))),
      ],
      links: [
        if (onReview case final review?) (l.review, review),
        (l.stats, onStats),
        if (onShare case final share?) (l.shareMap, share),
        (l.showMap, onShowMap),
        if (onMessages case final messages?) (l.messages, messages),
        (l.manual, onManual),
      ],
      children: [
        ?tasks,
        if (awards.isNotEmpty)
          NewAwards([for (final a in awards) describeAward(l, a, a.goal)]),
        if (past != null || best != null) _Highlights(this),
      ],
    );
  }
}

/// What the game will be remembered for.
class _Highlights extends StatelessWidget {
  const _Highlights(this.result);
  final ResultScreen result;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final frames = result.past?.frames ?? const <Frame>[];
    final decided = frames.length < 3 ? null : turningPoint(frames);
    Widget line(Widget sign, String text) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        spacing: 12,
        children: [
          SizedBox(width: 36, child: Center(child: sign)),
          Expanded(child: Text(text)),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (frames.length > 2) ...[
          Text(l.cities, style: text.titleSmall),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: result.onReview,
            child: LayoutBuilder(
              builder: (context, box) {
                final scaler = MediaQuery.textScalerOf(context);
                return CustomPaint(
                  size: Size(box.maxWidth, 110 + scaler.scale(20)),
                  painter: ReviewCurves(
                    frames,
                    Metric.cities,
                    frames.length - 1,
                    scaler,
                    DefaultTextStyle.of(context).style,
                    mark: decided == null
                        ? null
                        : frames.indexWhere((f) => f.turn >= decided.turn),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              for (final (p, name) in result.names.indexed)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    PlayerFlag(p),
                    Flexible(child: Text(name)),
                  ],
                ),
            ],
          ),
        ],
        if (decided != null)
          line(
            const Icon(Icons.turn_sharp_right),
            l.turningPoint(decided.turn, result.names[decided.player]),
          ),
        if (result.best case (:final type, :final score)?)
          line(
            UnitBadge(type, result.color),
            l.bestUnit(l.unitName(type), score.won, score.lost),
          ),
      ],
    );
  }
}

/// A card in the middle of the screen.
class Centered extends StatelessWidget {
  const Centered(this.children, {super.key, this.mood = Mood.dusk});
  final List<Widget> children;
  final Mood mood;

  @override
  Widget build(BuildContext context) => Scenery(
    mood: mood,
    child: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(children: children),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
