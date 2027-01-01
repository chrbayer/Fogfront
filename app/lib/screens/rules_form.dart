import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../texts.dart';
import 'manual_screen.dart';

/// Chooses one of the rule sets.
class RulesChoice extends StatelessWidget {
  const RulesChoice(
    this.value, {
    super.key,
    required this.onChanged,
    this.withOptions = true,
  });

  final RuleSet value;

  /// Whether options can be added.
  final bool withOptions;
  final ValueChanged<RuleSet> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Four names do not fit side by side on every phone.
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final r in RuleSet.all)
              ChoiceChip(
                label: Text(l.rulesName(r)),
                selected: r == value.plain,
                showCheckmark: false,
                // A second tap must not take the options away.
                onSelected: (_) => r == value.plain
                    ? null
                    : onChanged(r.withOptions(value.options)),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(l.rulesHint(value), style: Theme.of(context).textTheme.bodySmall),
        if (withOptions && value.possible.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(l.options, style: Theme.of(context).textTheme.titleSmall),
          Text(l.optionsHint, style: Theme.of(context).textTheme.bodySmall),
          for (final o in value.possible)
            Row(
              children: [
                if (o.needs != null) const SizedBox(width: 24),
                Expanded(
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.optionName(o)),
                    subtitle: Text(l.optionHint(o)),
                    value: value.options.contains(o),
                    onChanged:
                        o.needs != null && !value.options.contains(o.needs)
                        ? null
                        : (on) => onChanged(
                            value.withOptions(
                              on
                                  ? {...value.options, o}
                                  : ({...value.options}..remove(o)),
                            ),
                          ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.menu_book),
                  tooltip: l.aboutOption(l.optionName(o)),
                  onPressed: () =>
                      ManualScreen.open(context, rules: value, option: o),
                ),
              ],
            ),
        ],
      ],
    );
  }
}
