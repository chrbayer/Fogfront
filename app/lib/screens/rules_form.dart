import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../texts.dart';

/// Chooses one of the rule sets.
class RulesChoice extends StatelessWidget {
  const RulesChoice(this.value, {super.key, required this.onChanged});

  final RuleSet value;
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
                selected: r == value,
                showCheckmark: false,
                onSelected: (_) => onChanged(r),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(l.rulesHint(value), style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
