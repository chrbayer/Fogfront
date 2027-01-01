import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

enum MapSize {
  small(30, 24),
  medium(60, 40),
  large(80, 60);

  const MapSize(this.width, this.height);
  final int width;
  final int height;
}

/// What the map and the pace of a new game are like.
class MapOptions {
  const MapOptions({
    this.size = MapSize.medium,
    this.land = 35,
    this.skipIdle = true,
    this.sight = Sight.fog,
    this.rules = RuleSet.standard,
  });

  /// What [toJson] wrote. Throws for anything else.
  factory MapOptions.fromJson(Map<String, dynamic> j) => MapOptions(
    size: MapSize.values.byName(j['size'] as String),
    land: j['land'] as int,
    skipIdle: j['skipIdle'] as bool,
    sight: Sight.values.byName(j['sight'] as String),
    rules: RuleSet.byId(j['rules'] as String),
  );

  Map<String, dynamic> toJson() => {
    'size': size.name,
    'land': land,
    'skipIdle': skipIdle,
    'sight': sight.name,
    'rules': rules.id,
  };

  final MapSize size;
  final int land;
  final bool skipIdle;
  final Sight sight;
  final RuleSet rules;

  MapOptions copyWith({
    MapSize? size,
    int? land,
    bool? skipIdle,
    Sight? sight,
    RuleSet? rules,
  }) => MapOptions(
    size: size ?? this.size,
    land: land ?? this.land,
    skipIdle: skipIdle ?? this.skipIdle,
    // Other rules bring along what they are meant for.
    sight:
        sight ??
        (rules == null || rules.plain == this.rules.plain
            ? this.sight
            : usualSight(rules)),
    rules: rules ?? this.rules,
  );
}

class FormHeading extends StatelessWidget {
  const FormHeading(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 8),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// A single word that rather shrinks than breaks.
class OneLine extends StatelessWidget {
  const OneLine(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));
}

class MapForm extends StatelessWidget {
  const MapForm({super.key, required this.options, required this.onChanged});

  final MapOptions options;
  final ValueChanged<MapOptions> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormHeading(l.mapSize),
        SegmentedButton<MapSize>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: MapSize.small, label: OneLine(l.sizeSmall)),
            ButtonSegment(value: MapSize.medium, label: OneLine(l.sizeMedium)),
            ButtonSegment(value: MapSize.large, label: OneLine(l.sizeLarge)),
          ],
          selected: {options.size},
          onSelectionChanged: (s) => onChanged(options.copyWith(size: s.first)),
        ),
        FormHeading(l.landShare),
        SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: 25, label: OneLine(l.landLow)),
            ButtonSegment(value: 35, label: OneLine(l.landMedium)),
            ButtonSegment(value: 50, label: OneLine(l.landHigh)),
          ],
          selected: {options.land},
          onSelectionChanged: (s) => onChanged(options.copyWith(land: s.first)),
        ),
        FormHeading(l.sight),
        SegmentedButton<Sight>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: Sight.fog, label: Text(l.sightFog)),
            ButtonSegment(value: Sight.map, label: Text(l.sightMap)),
            ButtonSegment(value: Sight.all, label: Text(l.sightAll)),
          ],
          selected: {options.sight},
          onSelectionChanged: (s) =>
              onChanged(options.copyWith(sight: s.first)),
        ),
        const SizedBox(height: 8),
        Text(switch (options.sight) {
          Sight.fog => l.sightFogHint,
          Sight.map => l.sightMapHint,
          Sight.all => l.sightAllHint,
        }, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 16),
        SkipIdleSwitch(
          options.skipIdle,
          onChanged: (v) => onChanged(options.copyWith(skipIdle: v)),
        ),
      ],
    );
  }
}

class SkipIdleSwitch extends StatelessWidget {
  const SkipIdleSwitch(this.value, {super.key, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(l.skipIdle),
      subtitle: Text(l.skipIdleHint),
      value: value,
      onChanged: onChanged,
    );
  }
}

/// What the map is like unless the player wants something else.
Sight usualSight(RuleSet rules) => rules.explores ? Sight.fog : Sight.all;
