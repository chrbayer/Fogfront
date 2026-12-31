import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../map/glyphs.dart';
import '../session/career.dart';
import '../session/highlights.dart';
import '../session/save_store.dart';
import '../texts.dart';
import '../theme.dart';
import 'manual_screen.dart';

/// All finished games of this device in numbers, and the awards.
class CareerScreen extends StatefulWidget {
  const CareerScreen(this.store, {super.key});
  final SaveStore store;

  static Future<void> open(BuildContext context, SaveStore store) =>
      Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => CareerScreen(store)),
      );

  @override
  State<CareerScreen> createState() => _CareerScreenState();
}

class _CareerScreenState extends State<CareerScreen> {
  List<Outcome>? _games;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final career = widget.store.career;
    await career.catchUp(widget.store);
    final games = await career.games();
    if (mounted) setState(() => _games = games);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final games = _games;
    return Scaffold(
      appBar: AppBar(title: Text(l.career), actions: const [ManualButton()]),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: games == null
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    children: [
                      if (games.isEmpty)
                        Text(l.careerEmpty)
                      else
                        ..._numbers(l, games),
                      _heading(l.awards),
                      for (final a in Award.values) _AwardTile(a, games),
                      const SizedBox(height: 16),
                      Text(
                        l.careerHint,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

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

class _AwardTile extends StatelessWidget {
  const _AwardTile(this.award, this.games);
  final Award award;
  final List<Outcome> games;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final progress = award.progress(games);
    final reached = progress == award.goal;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        reached ? Icons.military_tech : Icons.lock_outline,
        size: 32,
        color: reached ? const Color(0xFFC58A12) : colors.outline,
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
