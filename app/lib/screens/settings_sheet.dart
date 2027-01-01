import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../frame.dart';
import '../game_controller.dart';
import '../l10n/app_localizations.dart';
import '../settings.dart';
import '../sound/sounds.dart';
import '../sound/vibration.dart';
import '../version.dart';

/// What the player likes to see and hear on this device. With a [game], also
/// what is settled there and not on the device.
Future<void> openSettings(BuildContext context, {GameController? game}) =>
    SettingsSheet.open(
      context,
      changes: Listenable.merge([settings, ?game]),
      sections: (context) => _sections(context, game),
    );

List<SettingsSection> _sections(BuildContext context, GameController? game) {
  final l = AppLocalizations.of(context);
  Widget option(Setting s, String title, [String? hint]) =>
      SettingSwitch(settings, s, title: title, hint: hint);
  Widget volume(Volume v, {required bool on}) => SettingSlider(
    settings,
    v,
    name: l.volume,
    enabled: on,
    onDone: v == Volume.effects ? () => sounds.play(Sound.built) : null,
  );
  final on = settings[Setting.sound];
  return [
    SettingsSection(l.settingsMap, [
      option(Setting.overview, l.showOverview, l.showOverviewHint),
      option(Setting.cityNames, l.showCityNames),
      option(Setting.liveMap, l.liveMap, l.liveMapHint),
      option(Setting.signs, l.showSigns, l.showSignsHint),
    ]),
    SettingsSection(l.settingsTurns, [
      option(Setting.reach, l.showReach, l.showReachHint),
      option(Setting.odds, l.showOdds),
      option(Setting.enemyMoves, l.showEnemyMoves, l.showEnemyMovesHint),
      if (game != null && !game.session.locked && game.view.isMyTurn)
        SwitchListTile(
          title: Text(l.autoCargo),
          subtitle: Text(l.autoCargoHint),
          value: game.view.autoCargo,
          onChanged: (on) => game.send(SetAutoCargo(on)),
        ),
    ]),
    SettingsSection(l.settingsSound, [
      option(Setting.sound, l.sound),
      volume(Volume.effects, on: on),
      for (final (setting, v, title, hint) in [
        (Setting.music, Volume.music, l.music, l.musicHint),
        (Setting.ambience, Volume.ambience, l.ambience, l.ambienceHint),
      ]) ...[
        // Without any sound it would change nothing that can be heard.
        SwitchListTile(
          title: Text(title),
          subtitle: Text(hint),
          value: on && settings[setting],
          onChanged: on ? (_) => settings.toggle(setting) : null,
        ),
        volume(v, on: on && settings[setting]),
      ],
      if (canVibrate) option(Setting.vibration, l.vibration, l.vibrationHint),
    ]),
    ...AlertSwitch.section(context),
    SettingsSection(l.settingsApp, [
      LicensesTile(
        name: l.appTitle,
        version: appVersion,
        legalese: l.legalese(sourceCode),
        hint: l.licensesHint,
      ),
    ]),
  ];
}
