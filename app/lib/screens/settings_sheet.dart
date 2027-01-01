import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../frame.dart';
import '../game_controller.dart';
import '../l10n/app_localizations.dart';
import '../settings.dart';
import '../sound/sounds.dart';
import '../sound/vibration.dart';
import '../version.dart';

/// What the player likes to see and hear on this device.
class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key, this.game});

  /// The game that is open, for what is settled there and not on the device.
  final GameController? game;

  static Future<void> open(BuildContext context, {GameController? game}) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        constraints: BoxConstraints(
          maxWidth: 640,
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        builder: (_) => SettingsSheet(game: game),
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
    Widget heading(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Semantics(
        header: true,
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
    Widget volume(Volume v, {required bool on}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Slider(
        value: settings.level(v),
        min: Level.min,
        divisions: 9,
        label: '${(100 * settings.level(v)).round()} %',
        semanticFormatterCallback: (x) => '${l.volume} ${(100 * x).round()} %',
        onChanged: on ? (x) => settings.setLevel(v, x) : null,
        onChangeEnd: v == Volume.effects
            ? (_) => sounds.play(Sound.built)
            : null,
      ),
    );
    return SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge([settings, ?game]),
        builder: (context, _) => ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(
                l.settings,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            heading(l.settingsMap),
            option(Setting.overview, l.showOverview, l.showOverviewHint),
            option(Setting.cityNames, l.showCityNames),
            option(Setting.liveMap, l.liveMap, l.liveMapHint),
            option(Setting.signs, l.showSigns, l.showSignsHint),
            heading(l.settingsTurns),
            option(Setting.reach, l.showReach, l.showReachHint),
            option(Setting.odds, l.showOdds),
            option(Setting.enemyMoves, l.showEnemyMoves, l.showEnemyMovesHint),
            if (game case final game?
                when !game.session.locked && game.view.isMyTurn)
              SwitchListTile(
                title: Text(l.autoCargo),
                subtitle: Text(l.autoCargoHint),
                value: game.view.autoCargo,
                onChanged: (on) => game.send(SetAutoCargo(on)),
              ),
            heading(l.settingsSound),
            SwitchListTile(
              title: Text(l.sound),
              value: settings[Setting.sound],
              onChanged: (_) => settings.toggle(Setting.sound),
            ),
            volume(Volume.effects, on: settings[Setting.sound]),
            for (final (setting, v, title, hint) in [
              (Setting.music, Volume.music, l.music, l.musicHint),
              (Setting.ambience, Volume.ambience, l.ambience, l.ambienceHint),
            ]) ...[
              SwitchListTile(
                title: Text(title),
                subtitle: Text(hint),
                value: settings[Setting.sound] && settings[setting],
                onChanged: settings[Setting.sound]
                    ? (_) => settings.toggle(setting)
                    : null,
              ),
              volume(v, on: settings[Setting.sound] && settings[setting]),
            ],
            if (canVibrate)
              option(Setting.vibration, l.vibration, l.vibrationHint),
            heading(l.settingsApp),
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
