import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../session/known_lessons.dart';
import '../texts.dart';

/// Which guided game to play, and whether hints already known are left out.
typedef GuidedChoice = ({RuleSet rules, bool onlyNew});

/// The guided games, which build on each other.
class GuidedSheet extends StatefulWidget {
  const GuidedSheet({super.key});

  static Future<GuidedChoice?> choose(BuildContext context) =>
      showModalBottomSheet<GuidedChoice>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        constraints: const BoxConstraints(maxWidth: 640),
        builder: (_) => const GuidedSheet(),
      );

  @override
  State<GuidedSheet> createState() => _GuidedSheetState();
}

class _GuidedSheetState extends State<GuidedSheet> {
  bool _hasLearned = knownLessons.all.isNotEmpty;
  bool _onlyNew = true;
  bool _wasReset = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          ListTile(
            title: Text(
              l.guidedGames,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            subtitle: Text(l.guidedGameHint),
          ),
          for (final (i, rules) in RuleSet.finished.indexed)
            ListTile(
              leading: CircleAvatar(child: Text('${i + 1}')),
              title: Text(l.rulesName(rules)),
              subtitle: Text(l.guidedHint(rules)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pop(context, (
                rules: rules,
                onlyNew: _hasLearned && _onlyNew,
              )),
            ),
          if (_hasLearned)
            SwitchListTile(
              title: Text(l.guidedOnlyNew),
              subtitle: Text(l.guidedOnlyNewHint),
              value: _onlyNew,
              onChanged: (on) => setState(() => _onlyNew = on),
            ),
          if (_hasLearned)
            ListTile(
              leading: const Icon(Icons.restart_alt),
              title: Text(l.guidedReset),
              subtitle: Text(l.guidedResetHint),
              onTap: () => setState(() {
                knownLessons.clear();
                _hasLearned = false;
                _wasReset = true;
              }),
            ),
          if (_wasReset)
            ListTile(
              leading: const Icon(Icons.check),
              title: Text(l.guidedResetDone),
            ),
        ],
      ),
    );
  }
}
