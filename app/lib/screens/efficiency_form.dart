import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../theme.dart';

/// How well each player builds and fights. Closed at first, as it is only for
/// uneven games.
class EfficiencyForm extends StatelessWidget {
  const EfficiencyForm({
    super.key,
    required this.names,
    required this.values,
    required this.onChanged,
  });

  final List<String> names;
  final List<Efficiency> values;
  final void Function(int player, Efficiency value) onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final uneven = [
      for (final (i, name) in names.indexed)
        if (!values[i].isNormal)
          '$name: ${l.efficiencyOf(values[i].production, values[i].combat)}',
    ];
    Widget slider(String label, int value, ValueChanged<int> onChanged) => Row(
      children: [
        SizedBox(width: 88, child: Text(label)),
        Expanded(
          child: Slider(
            value: value.toDouble(),
            min: Efficiency.min.toDouble(),
            max: Efficiency.max.toDouble(),
            divisions: (Efficiency.max - Efficiency.min) ~/ 5,
            label: '$value %',
            semanticFormatterCallback: (v) => '$label ${v.round()} %',
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
        SizedBox(width: 52, child: Text('$value %', textAlign: TextAlign.end)),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        shape: const Border(),
        title: Text(l.efficiency),
        subtitle: Text(uneven.isEmpty ? l.efficiencyEven : uneven.join('\n')),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.efficiencyHint, style: theme.textTheme.bodySmall),
          for (final (i, name) in names.indexed) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.flag, color: playerColors[i]),
                const SizedBox(width: 8),
                Expanded(child: Text(name, style: theme.textTheme.titleSmall)),
              ],
            ),
            slider(
              l.production,
              values[i].production,
              (v) => onChanged(
                i,
                Efficiency(production: v, combat: values[i].combat),
              ),
            ),
            slider(
              l.combat,
              values[i].combat,
              (v) => onChanged(
                i,
                Efficiency(production: values[i].production, combat: v),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
