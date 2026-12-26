import 'package:empire_core/empire_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'rules_form.dart';
import 'unit_guide.dart';

/// Everything worth knowing about the game, by chapter. Tells only what is
/// true for the chosen rules.
class ManualScreen extends StatefulWidget {
  const ManualScreen({super.key, this.rules = RuleSet.standard});

  /// Those of the current game, if there is one.
  final RuleSet rules;

  static Future<void> open(BuildContext context, {RuleSet? rules}) =>
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => ManualScreen(rules: rules ?? RuleSet.standard),
        ),
      );

  @override
  State<ManualScreen> createState() => _ManualScreenState();
}

class _ManualScreenState extends State<ManualScreen> {
  late RuleSet _rules = widget.rules;

  static bool get _hasKeyboard =>
      kIsWeb ||
      defaultTargetPlatform != TargetPlatform.android &&
          defaultTargetPlatform != TargetPlatform.iOS;

  void _openUnits() => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => UnitGuide(rules: _rules, color: colorOf(0)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final air = _rules.has(UnitType.fighter);
    final chapters = [
      (Icons.flag_outlined, l.manualGoal, [l.manualGoalText]),
      (
        Icons.location_city,
        l.manualCities,
        [l.manualCitiesText, if (_rules.fasterRepeats) l.manualRepeat],
      ),
      (Icons.route, l.helpOrders, [l.helpOrdersText, if (air) l.manualHome]),
      (Icons.gps_fixed, l.manualFights, [l.manualFightsText]),
      (
        Icons.directions_boat_outlined,
        l.helpShips,
        [
          l.helpShipsText,
          if (_rules.has(UnitType.submarine)) l.manualSubmarines,
        ],
      ),
      if (air) (Icons.flight, l.helpFighters, [l.helpFightersText]),
      (Icons.visibility_outlined, l.sight, [l.manualSightText]),
      (Icons.map_outlined, l.helpMap, [l.helpMapText, if (air) l.manualReach]),
      (Icons.smart_toy_outlined, l.manualComputers, [l.manualComputersText]),
      (Icons.group_outlined, l.manualOthers, [l.manualOthersText]),
      (Icons.history, l.manualAfter, [l.manualAfterText]),
      if (_hasKeyboard)
        (Icons.keyboard_outlined, l.manualKeys, [l.manualKeysText]),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.manual)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: RulesChoice(
                    _rules,
                    onChanged: (r) => setState(() => _rules = r),
                  ),
                ),
                for (final (i, (icon, title, texts)) in chapters.indexed) ...[
                  ExpansionTile(
                    key: ValueKey(title),
                    leading: Icon(icon),
                    title: Text(title),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text(texts.join('\n\n'))],
                  ),
                  // Right after the cities, which build them.
                  if (i == 1)
                    ListTile(
                      leading: const Icon(Icons.military_tech_outlined),
                      title: Text(l.unitGuide),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _openUnits,
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the manual from a title bar.
class ManualButton extends StatelessWidget {
  const ManualButton({super.key, this.rules, this.color});
  final RuleSet? rules;
  final Color? color;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: const Icon(Icons.menu_book),
    color: color,
    tooltip: AppLocalizations.of(context).manual,
    onPressed: () => ManualScreen.open(context, rules: rules),
  );
}
