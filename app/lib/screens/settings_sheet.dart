import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../settings.dart';
import '../sound/sounds.dart';
import '../sound/vibration.dart';

/// What the player likes to see and hear on this device.
class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget option(Setting s, String title, [String? hint]) => SwitchListTile(
      title: Text(title),
      subtitle: hint == null ? null : Text(hint),
      value: settings[s],
      onChanged: (_) => settings.toggle(s),
    );
    return SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge([settings, sounds]),
        builder: (context, _) => ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(
                l.settings,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            option(Setting.overview, l.showOverview, l.showOverviewHint),
            option(Setting.reach, l.showReach, l.showReachHint),
            option(Setting.odds, l.showOdds),
            option(Setting.signs, l.showSigns, l.showSignsHint),
            SwitchListTile(
              title: Text(l.sound),
              value: sounds.on,
              onChanged: (_) => sounds.toggle(),
            ),
            SwitchListTile(
              title: Text(l.music),
              subtitle: Text(l.musicHint),
              value: sounds.on && settings[Setting.music],
              onChanged: sounds.on
                  ? (_) => settings.toggle(Setting.music)
                  : null,
            ),
            if (canVibrate)
              option(Setting.vibration, l.vibration, l.vibrationHint),
          ],
        ),
      ),
    );
  }
}
