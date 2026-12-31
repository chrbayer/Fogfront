import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../map/glyphs.dart';
import '../session/campaign.dart';
import '../session/career.dart';
import '../session/highlights.dart';
import '../session/save_store.dart';
import '../texts.dart';
import '../theme.dart';
import 'manual_screen.dart';

/// All finished games of this device in numbers, and the awards.
class CareerScreen extends StatefulWidget {
  const CareerScreen(this.store, {super.key, this.showNumbers = false});
  final SaveStore store;

  /// Whether to begin with the numbers instead of the awards.
  final bool showNumbers;

  static Future<void> open(
    BuildContext context,
    SaveStore store, {
    bool showNumbers = false,
  }) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => CareerScreen(store, showNumbers: showNumbers),
    ),
  );

  @override
  State<CareerScreen> createState() => _CareerScreenState();
}

class _CareerScreenState extends State<CareerScreen> {
  List<Outcome>? _games;
  Map<MissionRef, MissionResult> _missions = const {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final career = widget.store.career;
    await career.catchUp(widget.store);
    final games = await career.games();
    final missions = await widget.store.campaign.results();
    if (!mounted) return;
    setState(() {
      _games = games;
      _missions = missions;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final games = _games;
    return DefaultTabController(
      length: 2,
      initialIndex: widget.showNumbers ? 1 : 0,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.careerTitle),
          actions: const [ManualButton()],
          bottom: TabBar(
            labelColor: paper,
            unselectedLabelColor: paper.withValues(alpha: 0.75),
            indicatorColor: paper,
            tabs: [
              for (final name in [l.awards, l.career])
                // Smaller rather than cut off with large type.
                Tab(
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(name)),
                ),
            ],
          ),
        ),
        body: games == null
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _page(l, [
                    Text(
                      l.awardsCount(
                        Award.reachedIn(games, _missions).length,
                        Award.values.length,
                      ),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    for (final forMissions in [false, true]) ...[
                      _heading(forMissions ? l.missions : l.awardsGames),
                      for (final a in Award.values)
                        if (a.isForMissions == forMissions)
                          _AwardTile(a, a.progress(games, _missions)),
                    ],
                  ]),
                  _page(l, [
                    if (games.isEmpty)
                      Text(l.careerEmpty)
                    else
                      ..._numbers(l, games),
                  ]),
                ],
              ),
      ),
    );
  }

  Widget _page(AppLocalizations l, List<Widget> children) => SafeArea(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            ...children,
            const SizedBox(height: 16),
            Text(l.careerHint, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    ),
  );

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 4),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );

  List<Widget> _numbers(AppLocalizations l, List<Outcome> games) {
    final text = Theme.of(context).textTheme;
    Score scoreOf(Iterable<Outcome> of) {
      final won = of.where((g) => g.won).length;
      return (won: won, lost: of.length - won);
    }

    final total = scoreOf(games);
    final units = <UnitType, Score>{};
    for (final g in games) {
      g.units.forEach((type, s) {
        final sum = units[type] ?? (won: 0, lost: 0);
        units[type] = (won: sum.won + s.won, lost: sum.lost + s.lost);
      });
    }
    final fights = units.values.fold(0, (sum, s) => sum + s.won);
    final best = bestOf(units);
    return [
      Text(l.careerTotal(total.won, total.lost), style: text.headlineSmall),
      const SizedBox(height: 8),
      ExcludeSemantics(
        child: LinearProgressIndicator(
          value: total.won / games.length,
          minHeight: 10,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      _heading(l.rules),
      for (final rules in RuleSet.all)
        if (games.where((g) => g.rules == rules) case final some
            when some.isNotEmpty)
          _score(l, l.rulesName(rules), scoreOf(some)),
      _heading(l.careerRivals),
      for (final rival in Rival.values)
        if (games.where((g) => g.rival == rival) case final some
            when some.isNotEmpty)
          _score(l, l.rivalName(rival), scoreOf(some)),
      _heading(l.careerDeeds),
      _line(l.careerCities, '${games.fold(0, (sum, g) => sum + g.captured)}'),
      _line(l.careerFights, '$fights'),
      if (best != null)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            spacing: 12,
            children: [
              UnitBadge(best.type, colorOf(0), player: 0),
              Expanded(
                child: Text(
                  l.bestUnit(
                    l.unitName(best.type),
                    best.score.won,
                    best.score.lost,
                  ),
                ),
              ),
            ],
          ),
        ),
    ];
  }

  Widget _score(AppLocalizations l, String label, Score score) =>
      _line(label, l.careerScore(score.won, score.lost));

  Widget _line(String label, String value) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 12,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    ),
  );
}

const awardGold = Color(0xFFC58A12);

/// All medals in a row, those reached in gold. Leads to the awards.
class AwardStrip extends StatelessWidget {
  const AwardStrip(this.reached, {super.key, required this.onTap});
  final Set<Award> reached;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Wrap(
                      spacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(l.awards, style: theme.textTheme.titleMedium),
                        Text(
                          l.awardsCount(reached.length, Award.values.length),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    ExcludeSemantics(
                      child: Wrap(
                        children: [
                          for (final a in Award.values)
                            Icon(
                              reached.contains(a)
                                  ? Icons.military_tech
                                  : Icons.military_tech_outlined,
                              size: 23,
                              color: reached.contains(a)
                                  ? awardGold
                                  : theme.colorScheme.outline.withValues(
                                      alpha: 0.45,
                                    ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _AwardTile extends StatelessWidget {
  const _AwardTile(this.award, this.progress);
  final Award award;
  final int progress;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final reached = progress == award.goal;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        reached ? Icons.military_tech : Icons.lock_outline,
        size: 32,
        color: reached ? awardGold : colors.outline,
        semanticLabel: reached ? l.awardReached : l.awardOpen,
      ),
      title: Text(l.awardName(award)),
      subtitle: Text(l.awardHint(award)),
      trailing: award.goal > 1 && !reached
          ? Text('$progress/${award.goal}')
          : null,
    );
  }
}
