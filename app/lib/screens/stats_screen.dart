import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../map/glyphs.dart';
import '../texts.dart';
import '../theme.dart';
import 'manual_screen.dart';

/// How often fights were won and lost. While the game goes on, everybody only
/// sees their own; after its end, those of all.
class StatsScreen extends StatefulWidget {
  const StatsScreen({
    super.key,
    required this.records,
    required this.names,
    required this.player,
    this.gaveUp,
  });

  /// By player. Empty if the server does not count yet.
  final Map<int, FightRecord> records;
  final List<String> names;

  /// Who is shown first.
  final int player;

  /// Who gave up and in which turn, if computers went on from there.
  final ({int turn, int player})? gaveUp;

  static Future<void> open(
    BuildContext context, {
    required Map<int, FightRecord> records,
    required List<String> names,
    required int player,
    ({int turn, int player})? gaveUp,
  }) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => StatsScreen(
        records: records,
        names: names,
        player: player,
        gaveUp: gaveUp,
      ),
    ),
  );

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  late int _player = widget.player;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final small = Theme.of(context).textTheme.bodySmall;
    final record = widget.records[_player];
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 48,
        title: Text(l.stats),
        actions: const [ManualButton()],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 12),
              children: [
                if (widget.records.length > 1)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(
                      spacing: 8,
                      children: [
                        for (final p in widget.records.keys)
                          ChoiceChip(
                            label: Text(widget.names[p]),
                            selected: p == _player,
                            onSelected: (_) => setState(() => _player = p),
                          ),
                      ],
                    ),
                  ),
                if (record == null)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l.statsMissing),
                  )
                else ...[
                  ..._fights(l, record),
                  _Heading(l.statsCities),
                  _Line(l.statsCaptured, record.captured),
                  if (record.bombed > 0) _Line(l.statsBombed, record.bombed),
                  _Line(l.statsFailed, record.failed),
                  _Line(l.statsHeld, record.held),
                  _Line(l.statsCityLost, record.cityLost),
                  if (record.fire != (won: 0, lost: 0)) ...[
                    _Heading(l.statsFire),
                    _Line(l.statsFireWon, record.fire.won),
                    _Line(l.statsFireLost, record.fire.lost),
                  ],
                  for (final note in [
                    if (record.since > 1) l.statsSince(record.since),
                    if (widget.gaveUp case (:final turn, :final player)
                        when player == _player)
                      l.playedOutSince(turn, widget.names[player]),
                  ])
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: Text(note, style: small),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _fights(AppLocalizations l, FightRecord record) {
    final total = record.total;
    final count = total.won + total.lost;
    if (count == 0) {
      return [
        Padding(padding: const EdgeInsets.all(16), child: Text(l.statsNone)),
      ];
    }
    int fights(Fights f) {
      final sum = FightRecord.totalOf(f);
      return sum.won + sum.lost;
    }

    final units = record.units.entries.toList()
      ..sort((a, b) {
        final order = fights(b.value) - fights(a.value);
        return order != 0 ? order : a.key.index - b.key.index;
      });
    final text = Theme.of(context).textTheme;
    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(
              l.statsTotal(total.won, total.lost),
              style: text.headlineSmall,
            ),
            // The numbers are above, so it need not be read out.
            ExcludeSemantics(child: _Share(total)),
            Text(l.statsQuota(l.percent(total.won / count), count)),
          ],
        ),
      ),
      const SizedBox(height: 8),
      _Pair(l.statsAttacks, record.attack),
      _Pair(l.statsDefenses, record.defense),
      _Heading(l.statsByUnit),
      for (final MapEntry(key: type, value: f) in units)
        ListTile(
          leading: UnitBadge(type, colorOf(_player), player: _player),
          title: Text(l.unitName(type)),
          subtitle: Text(
            [
              if (f.attack != (won: 0, lost: 0))
                l.statsAttackOf(f.attack.won, f.attack.lost),
              if (f.defense != (won: 0, lost: 0))
                l.statsDefenseOf(f.defense.won, f.defense.lost),
            ].join('\n'),
          ),
          trailing: Text(
            l.percent(FightRecord.totalOf(f).won / fights(f)),
            style: text.titleMedium,
          ),
        ),
    ];
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.count);
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Row(
        spacing: 12,
        children: [
          Expanded(child: Text(label)),
          Text('$count', style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    ),
  );
}

class _Pair extends StatelessWidget {
  const _Pair(this.label, this.score);
  final String label;
  final Score score;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 12,
        children: [
          Text(label),
          Text(
            AppLocalizations.of(context).statsTotal(score.won, score.lost),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    ),
  );
}

/// The share of fights won as a filled bar.
class _Share extends StatelessWidget {
  const _Share(this.score);
  final Score score;

  @override
  Widget build(BuildContext context) => LinearProgressIndicator(
    value: score.won / (score.won + score.lost),
    minHeight: 10,
    borderRadius: BorderRadius.circular(4),
  );
}
