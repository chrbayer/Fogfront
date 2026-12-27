import 'dart:math' as math;

import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../map/glyphs.dart';
import '../texts.dart';
import '../theme.dart';

/// One kind of unit in the manual: its values at a glance, and unfolded what
/// it can do and how it fares against the others.
class UnitDetails extends StatelessWidget {
  const UnitDetails(
    this.type, {
    super.key,
    required this.rules,
    this.color,
    this.production = Efficiency.normal,
    this.unfolded = false,
  });

  final UnitType type;
  final RuleSet rules;

  /// That of the player, or of the first one outside of a game.
  final Color? color;

  /// Of the player, as it changes how long building takes.
  final int production;
  final bool unfolded;

  Color get _color => color ?? colorOf(0);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final stats = rules[type];
    int time({required bool repeat}) =>
        rules.buildTime(type, repeat: repeat, production: production);
    final guests = stats.hosts.where(rules.has);
    final facts = [
      if (rules.buildable.contains(type)) ...[
        (l.guideBuildTime, l.turns(time(repeat: false))),
        if (rules.fasterRepeats && !stats.nuclear)
          (l.repeatBuild, l.turns(time(repeat: true))),
      ],
      if (stats.speed > 0) (l.guideMoves, l.guideFields(stats.speed)),
      if (!stats.goods) ...[
        (l.guideHits, '${stats.hp}'),
        (l.guideDamage, '${stats.damage}'),
      ],
      if (stats.fireRange > 0) ...[
        (l.guideRange, l.guideFields(stats.fireRange)),
        (l.guideFireDamage, '${stats.fireDamage}'),
      ],
      if (stats.fuel case final fuel?) (l.guideFuel, l.turns(fuel)),
      if (stats.capacity > 50 && guests.length > 3)
        (l.guideCargo, l.guideEverything)
      else
        for (final guest in guests)
          (
            l.guideCargo,
            stats.capacity > 50
                ? l.guideAnyNumber(l.unitName(guest))
                : '${math.min(stats.capacity ~/ rules[guest].weight, stats.maxGuests ?? 99)} × ${l.unitName(guest)}',
          ),
      if (!stats.goods &&
          (stats.sight != rules.citySight && rules.citySight > 1 ||
              stats.sight > 1))
        (l.sight, l.guideFields(stats.sight)),
    ];
    return ExpansionTile(
      key: PageStorageKey('unit.${type.name}'),
      initiallyExpanded: unfolded,
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 16),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      leading: UnitBadge(type, _color, size: 40),
      title: Text(l.unitName(type)),
      subtitle: Text(
        stats.goods
            ? l.turns(time(repeat: false))
            : l.guideSummary(stats.speed, stats.hp, stats.damage),
        style: theme.textTheme.bodySmall,
      ),
      children: [
        Text(l.guideText(type, rules)),
        const SizedBox(height: 12),
        for (final (name, value) in facts)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Expanded(child: Text(name)),
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ],
            ),
          ),
        if (!stats.goods) ...[
          const SizedBox(height: 16),
          Text(l.guideChances, style: theme.textTheme.titleSmall),
          Text(l.guideChancesHint, style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          _chances(l, theme),
        ],
      ],
    );
  }

  Widget _chances(AppLocalizations l, ThemeData theme) {
    double? odds(UnitType a, UnitType d) =>
        rules[a].explodes && rules[d].domain != Domain.orbit
        ? rules[a].nuclear
              ? rules.nukeChanceFor(Efficiency.normal) / 100
              : rules[d].deep
              ? null
              : salvoChance(rules, a, d)
        : !rules[a].assaults
        ? rules.canFireAt(a, d) ||
                  // As soon as it comes down.
                  rules[d].explodes && rules.canFireAtFlight(a, Flight.reentry)
              ? salvoChance(rules, a, d)
              : null
        : rules[a].speed > 0 && rules.canAttack(a, d)
        ? winChance(rules, a, rules[a].hp, d)
        : null;
    final stats = rules[type];
    final city = stats.capturesCities
        ? rules.winCityChance(type, stats.hp, Efficiency.normal)
        : stats.nuclear
        ? rules.nukeChanceFor(Efficiency.normal) / 100
        : stats.bombsCities || stats.shellsCities || stats.explodes
        ? rules.bombChance / 100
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
        for (final other in rules.types.where((t) => !rules[t].goods))
          row(
            UnitBadge(other, _color, size: 28),
            l.unitName(other),
            odds(type, other),
            switch (odds(other, type)) {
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
          city,
          null,
        ),
      ],
    );
  }
}
