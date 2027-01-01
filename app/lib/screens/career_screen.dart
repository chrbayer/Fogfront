import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:turn_frame_app/turn_frame_app.dart' as shared show Award;

import '../frame.dart';
import '../l10n/app_localizations.dart';
import '../session/campaign.dart';
import '../session/career.dart';
import '../session/highlights.dart';
import '../session/save_store.dart';
import '../texts.dart';

/// All finished games of this device in numbers, and the awards.
Future<void> openCareer(
  BuildContext context,
  SaveStore store, {

  /// Whether to begin with the numbers instead of the awards.
  bool showNumbers = false,
}) async {
  await store.career.catchUp(store);
  final games = await store.career.games();
  final missions = await store.campaign.results();
  if (!context.mounted) return;
  final l = AppLocalizations.of(context);
  await Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => CareerPage(
        awards: awardGroups(l, games, missions),
        numbers: _numbersOf(l, FrameLocalizations.of(context), games),
        note: l.careerHint,
        showNumbers: showNumbers,
      ),
    ),
  );
}

/// All awards and how far the player has come.
List<AwardGroup> awardGroups(
  AppLocalizations l,
  Iterable<Outcome> games,
  Map<MissionRef, MissionResult> missions,
) => [
  for (final forMissions in [false, true])
    (
      title: forMissions ? l.missions : l.awardsGames,
      awards: [
        for (final a in Award.values)
          if (a.isForMissions == forMissions)
            describeAward(l, a, a.progress(games, missions)),
      ],
    ),
];

shared.Award describeAward(AppLocalizations l, Award award, int progress) =>
    shared.Award(
      title: l.awardName(award),
      hint: l.awardHint(award),
      progress: progress,
      goal: award.goal,
    );

CareerNumbers _numbersOf(
  AppLocalizations l,
  FrameLocalizations f,
  List<Outcome> games,
) {
  final won = games.where((g) => g.won).length;
  final units = <UnitType, Score>{};
  for (final g in games) {
    g.units.forEach((type, s) {
      final sum = units[type] ?? (won: 0, lost: 0);
      units[type] = (won: sum.won + s.won, lost: sum.lost + s.lost);
    });
  }
  final best = bestOf(units);
  List<(String, String)> scores<T>(
    Iterable<T> all,
    String Function(T) name,
    T Function(Outcome) of,
  ) => [
    for (final one in all)
      if (games.where((g) => of(g) == one) case final some when some.isNotEmpty)
        (
          name(one),
          f.careerScore(
            some.where((g) => g.won).length,
            some.where((g) => !g.won).length,
          ),
        ),
  ];
  return CareerNumbers(
    won: won,
    lost: games.length - won,
    groups: [
      (title: l.rules, lines: scores(RuleSet.all, l.rulesName, (g) => g.rules)),
      (
        title: l.careerRivals,
        lines: scores(Rival.values, l.rivalName, (g) => g.rival),
      ),
      (
        title: l.careerDeeds,
        lines: [
          (l.careerCities, '${games.fold(0, (sum, g) => sum + g.captured)}'),
          (l.careerFights, '${units.values.fold(0, (sum, s) => sum + s.won)}'),
          if (best != null)
            (
              l.careerBest(l.unitName(best.type)),
              f.careerScore(best.score.won, best.score.lost),
            ),
        ],
      ),
    ],
  );
}
