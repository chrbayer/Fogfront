import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// How to play, by topic.
class HelpSheet extends StatelessWidget {
  const HelpSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            title: Text(
              l.help,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          for (final (icon, title, text) in [
            (Icons.map_outlined, l.helpMap, l.helpMapText),
            (Icons.route, l.helpOrders, l.helpOrdersText),
            (Icons.location_city, l.helpFights, l.helpFightsText),
            (Icons.directions_boat_outlined, l.helpShips, l.helpShipsText),
            (Icons.flight, l.helpFighters, l.helpFightersText),
          ])
            ExpansionTile(
              leading: Icon(icon),
              title: Text(title),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(text)],
            ),
        ],
      ),
    );
  }
}
