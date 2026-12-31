import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../settings.dart';
import '../sound/sounds.dart';
import '../sound/vibration.dart';
import '../version.dart';

/// What the player likes to see and hear on this device.
class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key});

  static Future<void> open(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: BoxConstraints(
      maxWidth: 640,
      maxHeight: MediaQuery.sizeOf(context).height * 0.8,
    ),
    builder: (_) => const SettingsSheet(),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget option(Setting s, String title, [String? hint]) => SwitchListTile(
      title: Text(title),
      subtitle: hint == null ? null : Text(hint),
      value: settings[s],
      onChanged: (_) => settings.toggle(s),
    );
    Widget volume(Volume v, {required bool on}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Slider(
        value: settings.volume(v),
        min: Volume.min,
        divisions: 9,
        label: '${(100 * settings.volume(v)).round()} %',
        semanticFormatterCallback: (x) => '${l.volume} ${(100 * x).round()} %',
        onChanged: on ? (x) => settings.setVolume(v, x) : null,
        onChangeEnd: v == Volume.effects
            ? (_) => sounds.play(Sound.built)
            : null,
      ),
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
            option(Setting.cityNames, l.showCityNames),
            option(Setting.liveMap, l.liveMap, l.liveMapHint),
            option(Setting.reach, l.showReach, l.showReachHint),
            option(Setting.odds, l.showOdds),
            option(Setting.enemyMoves, l.showEnemyMoves, l.showEnemyMovesHint),
            option(Setting.signs, l.showSigns, l.showSignsHint),
            SwitchListTile(
              title: Text(l.sound),
              value: sounds.on,
              onChanged: (_) => sounds.toggle(),
            ),
            volume(Volume.effects, on: sounds.on),
            for (final (setting, v, title, hint) in [
              (Setting.music, Volume.music, l.music, l.musicHint),
              (Setting.ambience, Volume.ambience, l.ambience, l.ambienceHint),
            ]) ...[
              SwitchListTile(
                title: Text(title),
                subtitle: Text(hint),
                value: sounds.on && settings[setting],
                onChanged: sounds.on ? (_) => settings.toggle(setting) : null,
              ),
              volume(v, on: sounds.on && settings[setting]),
            ],
            if (canVibrate)
              option(Setting.vibration, l.vibration, l.vibrationHint),
            ListTile(
              title: Text(l.licenses),
              subtitle: Text(l.licensesHint),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showLicensePage(
                context: context,
                applicationName: l.appTitle,
                applicationVersion: appVersion,
                applicationLegalese: l.legalese(sourceCode),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
