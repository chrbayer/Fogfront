import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../session/known_lessons.dart';
import '../texts.dart';

/// Which guided game to play, whether hints already known are left out, and
/// whether a computer plays what lies between the topics.
typedef GuidedChoice = ({RuleSet rules, bool onlyNew, bool skips});

/// The guided games for the bigger rules. The others are taught in the
/// campaign.
class GuidedSheet extends StatefulWidget {
  const GuidedSheet({super.key});

  static final rules = [RuleSet.advanced, RuleSet.expert];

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
  bool _skips = true;
  bool _wasReset = false;
  Set<RuleOption> _options = const {};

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
          for (final rules in GuidedSheet.rules) ...[
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.lightbulb_outline)),
              title: Text(l.rulesName(rules)),
              subtitle: Text(l.guidedHint(rules)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pop(context, (
                rules: rules.isExpert ? RuleSet.expertWith(_options) : rules,
                onlyNew: _hasLearned && _onlyNew,
                skips: _skips,
              )),
            ),
            if (rules.isExpert)
              Padding(
                padding: const EdgeInsets.fromLTRB(72, 0, 16, 8),
                child: Wrap(
                  spacing: 8,
                  children: [
                    for (final o in RuleOption.values)
                      FilterChip(
                        label: Text(l.optionName(o)),
                        tooltip: l.optionHint(o),
                        selected: _options.contains(o),
                        onSelected:
                            o.needs != null && !_options.contains(o.needs)
                            ? null
                            : (on) => setState(
                                () => _options = RuleSet.expertWith(
                                  on
                                      ? {..._options, o}
                                      : ({..._options}..remove(o)),
                                ).options,
                              ),
                      ),
                  ],
                ),
              ),
          ],
          SwitchListTile(
            title: Text(l.guidedSkips),
            subtitle: Text(l.guidedSkipsHint),
            value: _skips,
            onChanged: (on) => setState(() => _skips = on),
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
