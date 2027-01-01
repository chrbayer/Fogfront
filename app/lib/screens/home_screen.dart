import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../online/legal_screen.dart';
import '../online/online_games.dart';
import '../online/online_store.dart';
import '../session/career.dart';
import '../session/backup.dart';
import '../session/files.dart';
import '../session/game_session.dart';
import '../session/save_store.dart';
import '../settings.dart';
import '../sound/sounds.dart';
import '../texts.dart';
import '../theme.dart';
import 'dialogs.dart';
import 'campaign_screen.dart';
import 'career_screen.dart';
import 'manual_screen.dart';
import 'new_game_screen.dart';
import 'play.dart';
import 'scenery.dart';
import 'settings_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store, required this.online});

  final SaveStore store;
  final OnlineStore online;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<SaveInfo>? _saves;

  @override
  void initState() {
    super.initState();
    SaveStore.saved.addListener(_refresh);
    _refresh();
  }

  @override
  void dispose() {
    SaveStore.saved.removeListener(_refresh);
    super.dispose();
  }

  Future<void> _refresh() async {
    final saves = await widget.store.list();
    final stars = await widget.store.campaign.results();
    final games = await widget.store.career.games();
    if (!mounted) return;
    setState(() {
      _saves = saves;
      _hasStars = stars.isNotEmpty;
      _awards = Award.reachedIn(games, stars);
    });
  }

  /// Whether any mission was tried.
  bool _hasStars = false;

  Set<Award> _awards = const {};

  Future<void> _career({bool showNumbers = false}) async {
    await CareerScreen.open(context, widget.store, showNumbers: showNumbers);
    // Older games may have been counted there.
    await _refresh();
  }

  Future<void> _play(LocalSession session) async {
    await playGame(context, widget.store, session);
    await _refresh();
  }

  Future<void> _newGame() async {
    final session = await Navigator.push(
      context,
      MaterialPageRoute<LocalSession>(builder: (_) => const NewGameScreen()),
    );
    if (session != null && mounted) await _play(session);
  }

  Future<void> _load(SaveInfo info) async {
    final session = await widget.store.load(info.id);
    if (!mounted) return;
    if (session == null) {
      showMessage(context, AppLocalizations.of(context).loadFailed);
    } else {
      await _play(session);
    }
  }

  Future<void> _campaign() async {
    await CampaignsScreen.open(context, widget.store, online: widget.online);
    await _refresh();
  }

  String _titleOf(SaveInfo info) {
    final l = AppLocalizations.of(context);
    return switch (info) {
      SaveInfo(:final mission?) => l.missionTitle(mission),
      SaveInfo(:final own?) => own.isEmpty ? l.unnamed : own,
      _ => info.names.join(', '),
    };
  }

  /// Null for games saved by older or newer versions.
  RuleSet? _rulesOf(SaveInfo info) {
    try {
      return info.rules == null ? null : RuleSet.byId(info.rules!);
    } on Object {
      return null;
    }
  }

  Future<void> _delete(SaveInfo info) async {
    final l = AppLocalizations.of(context);
    final sure = await confirm(
      context,
      title: l.deleteGameQuestion,
      text: _titleOf(info),
      action: l.delete,
    );
    if (!sure) return;
    await widget.store.delete(info.id);
    await _refresh();
  }

  Future<void> _backUp() async {
    final l = AppLocalizations.of(context);
    if ((await widget.online.tickets()).isNotEmpty) {
      if (!mounted) return;
      final sure = await confirm(
        context,
        title: l.backUp,
        text: l.backUpWarning,
        action: l.backUp,
      );
      if (!sure) return;
    }
    try {
      final text = await writeBackup(widget.store, widget.online);
      final day = DateTime.now().toIso8601String().substring(0, 10);
      final saved = await saveTextFile('fogfront-$day.json', text);
      if (saved && mounted) showMessage(context, l.backUpDone);
    } on Object catch (e) {
      debugPrint('Backup: $e');
      if (mounted) showMessage(context, l.backUpFailed);
    }
  }

  Future<void> _restore() async {
    final l = AppLocalizations.of(context);
    try {
      final text = await openTextFile();
      if (text == null) return;
      final count = await readBackup(text, widget.store, widget.online);
      await _refresh();
      if (mounted) showMessage(context, l.restored(count));
    } on Object catch (e) {
      debugPrint('Backup: $e');
      if (mounted) showMessage(context, l.restoreFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final saves = _saves;
    // The one played last, if it can go on.
    final last = saves?.where((s) => !s.isOver).firstOrNull;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        children: [
          TitleBanner(
            l.appTitle,
            leading: const ManualButton(color: paper),
            action: ListenableBuilder(
              listenable: Listenable.merge([sounds, settings]),
              builder: (_, _) {
                final music = sounds.on && settings[Setting.music];
                return Column(
                  children: [
                    IconButton(
                      icon: Icon(
                        sounds.on ? Icons.volume_up : Icons.volume_off,
                      ),
                      color: paper,
                      tooltip: l.sound,
                      isSelected: sounds.on,
                      onPressed: sounds.toggle,
                    ),
                    IconButton(
                      icon: Icon(music ? Icons.music_note : Icons.music_off),
                      color: paper,
                      disabledColor: paper.withValues(alpha: 0.4),
                      tooltip: l.music,
                      isSelected: music,
                      onPressed: sounds.on
                          ? () => settings.toggle(Setting.music)
                          : null,
                    ),
                  ],
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OnlineGames(
                        store: widget.online,
                        // One of them may have been taken home.
                        onReturn: _refresh,
                        menu: [
                          if (last != null) ...[
                            FilledButton.icon(
                              onPressed: () => _load(last),
                              icon: const Icon(Icons.play_arrow),
                              label: Column(
                                children: [
                                  Text(l.resumeGame),
                                  Text(
                                    '${_titleOf(last)} · '
                                    '${l.turnN(last.turn)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.bodySmall?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(64),
                              ),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: _newGame,
                              icon: const Icon(Icons.add),
                              label: Text(l.newGame),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                              ),
                            ),
                          ] else
                            FilledButton.icon(
                              onPressed: _newGame,
                              icon: const Icon(Icons.add),
                              label: Text(l.newGame),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(56),
                              ),
                            ),
                          const SizedBox(height: 12),
                          _CampaignButton(
                            onPressed: _campaign,
                            isNew: saves != null && saves.isEmpty && !_hasStars,
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                      const SizedBox(height: 16),
                      AwardStrip(_awards, onTap: _career),
                      const SizedBox(height: 24),
                      Text(l.savedGames, style: text.titleMedium),
                      const SizedBox(height: 8),
                      if (saves != null && saves.isEmpty) Text(l.noSavedGames),
                      for (final info in saves ?? const <SaveInfo>[])
                        Card(
                          child: ListTile(
                            title: Text(_titleOf(info)),
                            subtitle: Text(
                              [
                                if (_rulesOf(info) case final rules?)
                                  l.rulesName(rules),
                                info.isOver ? l.finished : l.turnN(info.turn),
                                MaterialLocalizations.of(context)
                                    .formatShortDate(info.savedAt),
                              ].join(' · '),
                            ),
                            onTap: () => _load(info),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              tooltip: l.deleteGame,
                              onPressed: () => _delete(info),
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        children: [
                          TextButton.icon(
                            icon: const Icon(Icons.menu_book),
                            label: Text(l.manual),
                            onPressed: () => ManualScreen.open(context),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.bar_chart),
                            label: Text(l.career),
                            onPressed: () => _career(showNumbers: true),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.settings),
                            label: Text(l.settings),
                            onPressed: () => SettingsSheet.open(context),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.save_alt),
                            label: Text(l.backUp),
                            onPressed: _backUp,
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.settings_backup_restore),
                            label: Text(l.restore),
                            onPressed: _restore,
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.policy_outlined),
                            label: Text(l.legal),
                            onPressed: () => LegalScreen.open(
                              context,
                              OnlineStore.usualServer,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Leads to the campaign, and invites whoever has not played yet.
class _CampaignButton extends StatelessWidget {
  const _CampaignButton({required this.onPressed, required this.isNew});
  final VoidCallback onPressed;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    const icon = Icon(Icons.flag_outlined);
    if (!isNew) {
      return OutlinedButton.icon(
        onPressed: onPressed,
        icon: icon,
        label: Text(l.missions),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.tonalIcon(
          onPressed: onPressed,
          icon: icon,
          label: Text(l.missions),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
        ),
        const SizedBox(height: 4),
        Text(
          l.campaignNew,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
