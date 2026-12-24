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
  });

  final MapSize size;
  final int land;
  final bool skipIdle;

  MapOptions copyWith({MapSize? size, int? land, bool? skipIdle}) => MapOptions(
    size: size ?? this.size,
    land: land ?? this.land,
    skipIdle: skipIdle ?? this.skipIdle,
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
          segments: [
            ButtonSegment(value: MapSize.small, label: Text(l.sizeSmall)),
            ButtonSegment(value: MapSize.medium, label: Text(l.sizeMedium)),
            ButtonSegment(value: MapSize.large, label: Text(l.sizeLarge)),
          ],
          selected: {options.size},
          onSelectionChanged: (s) => onChanged(options.copyWith(size: s.first)),
        ),
        FormHeading(l.landShare),
        SegmentedButton<int>(
          segments: [
            ButtonSegment(value: 25, label: Text(l.landLow)),
            ButtonSegment(value: 35, label: Text(l.landMedium)),
            ButtonSegment(value: 50, label: Text(l.landHigh)),
          ],
          selected: {options.land},
          onSelectionChanged: (s) => onChanged(options.copyWith(land: s.first)),
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.skipIdle),
          subtitle: Text(l.skipIdleHint),
          value: options.skipIdle,
          onChanged: (v) => onChanged(options.copyWith(skipIdle: v)),
        ),
      ],
    );
  }
}
