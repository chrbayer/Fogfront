import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../map/glyphs.dart';
import '../texts.dart';
import '../theme.dart';

/// What every kind of unit can do and how it fares against the others.
class UnitGuide extends StatefulWidget {
  const UnitGuide({
    super.key,
    required this.rules,
    required this.color,
    this.first = UnitType.army,
    this.production = Efficiency.normal,
  });

  final RuleSet rules;
  final Color color;
  final UnitType first;

  /// Of the player, as it changes how long building takes.
  final int production;

  static Future<void> open(
    BuildContext context,
    PlayerView view, {
    UnitType? first,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => UnitGuide(
        rules: view.rules,
        color: colorOf(view.player),
        first: first ?? UnitType.army,
        production: view.efficiency.production,
      ),
    ),
  );

  @override
  State<UnitGuide> createState() => _UnitGuideState();
}

class _UnitGuideState extends State<UnitGuide> {
  late UnitType _type = widget.first;

  RuleSet get _rules => widget.rules;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final stats = _rules[_type];
    int time({required bool repeat}) =>
        _rules.buildTime(_type, repeat: repeat, production: widget.production);
    final facts = [
      (l.guideBuildTime, l.turns(time(repeat: false))),
      if (_rules.fasterRepeats) (l.repeatBuild, l.turns(time(repeat: true))),
      (l.guideMoves, l.guideFields(stats.speed)),
      (l.guideHits, '${stats.hp}'),
      (l.guideDamage, '${stats.damage}'),
      if (stats.fuel case final fuel?) (l.guideFuel, l.turns(fuel)),
      if (stats.hosts case final guest?)
        (l.guideCargo, '${stats.capacity} × ${l.unitName(guest)}'),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.unitGuide)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    for (final t in _rules.types)
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _choice(l, t),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(l.unitName(_type), style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(l.guideText(_type)),
                const SizedBox(height: 16),
                for (final (name, value) in facts)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Expanded(child: Text(name)),
                        Text(value, style: theme.textTheme.titleSmall),
                      ],
                    ),
                  ),
                const SizedBox(height: 24),
                Text(l.guideChances, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(l.guideChancesHint, style: theme.textTheme.bodySmall),
                const SizedBox(height: 12),
                _chances(l, theme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _choice(AppLocalizations l, UnitType t) => Tooltip(
    message: l.unitName(t),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _type = t),
      child: Semantics(
        selected: t == _type,
        button: true,
        label: l.unitName(t),
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              width: 2,
              color: t == _type ? brass : Colors.transparent,
            ),
          ),
          child: UnitBadge(t, widget.color, size: 40),
        ),
      ),
    ),
  );

  Widget _chances(AppLocalizations l, ThemeData theme) {
    double? odds(UnitType a, UnitType d) =>
        _rules.canAttack(a, d) ? winChance(_rules, a, _rules[a].hp, d) : null;
    final stats = _rules[_type];
    final city = stats.capturesCities
        ? _rules.captureChance
        : stats.bombsCities
        ? _rules.bombChance
        : null;
    Widget head(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 6, left: 4),
      child: Text(
        text,
        textAlign: TextAlign.end,
        style: theme.textTheme.labelMedium,
      ),
    );
    Widget value(double? chance) => Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        chance == null ? '–' : l.percent(chance),
        textAlign: TextAlign.end,
        style: theme.textTheme.titleSmall?.copyWith(
          color: chance == null ? null : chanceColor(chance, theme.brightness),
        ),
      ),
    );
    TableRow row(Widget icon, String name, double? attack, double? defense) =>
        TableRow(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  icon,
                  const SizedBox(width: 8),
                  Expanded(child: Text(name)),
                ],
              ),
            ),
            value(attack),
            value(defense),
          ],
        );
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(2),
        1: FlexColumnWidth(),
        2: FlexColumnWidth(),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          children: [
            const SizedBox(),
            head(l.guideAttacking),
            head(l.guideDefending),
          ],
        ),
        for (final other in _rules.types)
          row(
            UnitBadge(other, widget.color, size: 28),
            l.unitName(other),
            odds(_type, other),
            switch (odds(other, _type)) {
              final chance? => 1 - chance,
              null => null,
            },
          ),
        row(
          const SizedBox.square(
            dimension: 28,
            child: Icon(Icons.location_city),
          ),
          l.city,
          city == null ? null : city / 100,
          null,
        ),
      ],
    );
  }
}
