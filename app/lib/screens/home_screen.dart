import 'dart:math';

import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../online/legal_screen.dart';
import '../online/online_games.dart';
import '../online/online_store.dart';
import '../session/backup.dart';
import '../session/files.dart';
import '../session/game_session.dart';
import '../session/guide.dart';
import '../session/known_lessons.dart';
import '../session/save_store.dart';
import '../settings.dart';
import '../sound/sounds.dart';
import '../texts.dart';
import '../theme.dart';
import 'dialogs.dart';
import 'campaign_screen.dart';
import 'career_screen.dart';
import 'guided_sheet.dart';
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
    if (mounted) setState(() => _saves = saves);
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

  bool _preparing = false;

  Future<void> _guidedGame() async {
    if (_preparing) return;
    final choice = await GuidedSheet.choose(context);
    if (choice == null || !mounted) return;
    final l = AppLocalizations.of(context);
    _preparing = true;
    try {
      final state = await compute(guidedGame, (
        seed: Random().nextInt(0x7FFFFFFF),
        rules: choice.rules,
      ));
      if (!mounted) return;
      await _play(
        LocalSession.start(
          id: '${DateTime.now().microsecondsSinceEpoch}',
          names: [l.playerN(1), l.computerN(2)],
          computers: const [null, ComputerLevel.easy],
          state: state,
          guide: Guide(
            known: choice.onlyNew ? knownLessons.all : const [],
            skips: choice.skips,
          ),
        ),
      );
    } finally {
      _preparing = false;
    }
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
    await CampaignScreen.open(context, widget.store);
    await _refresh();
  }

  String _titleOf(SaveInfo info) {
    final l = AppLocalizations.of(context);
    return switch (info.mission) {
      final id? => l.missionN(id.index + 1, l.missionText(id).name),
      null => info.names.join(', '),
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
                      OutlinedButton.icon(
                        onPressed: _campaign,
                        icon: const Icon(Icons.flag_outlined),
                        label: Text(l.campaign),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
                      // Later it is found further down.
                      if (saves != null && saves.isEmpty)
                        _FirstGame(onStart: _guidedGame),
                      const SizedBox(height: 12),
                      OnlineGames(
                        // Keeps its state when the entry above goes.
                        key: const ValueKey('online'),
                        store: widget.online,
                        // One of them may have been taken home.
                        onReturn: _refresh,
                      ),
                      const SizedBox(height: 32),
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
                                  info.isGuided
                                      ? l.guidedGame(l.rulesName(rules))
                                      : l.rulesName(rules),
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
                            icon: const Icon(Icons.military_tech),
                            label: Text(l.career),
                            onPressed: () =>
                                CareerScreen.open(context, widget.store),
                          ),
                          if (saves != null && saves.isNotEmpty)
                            TextButton.icon(
                              icon: const Icon(Icons.lightbulb_outline),
                              label: Text(l.guidedGames),
                              onPressed: _guidedGame,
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

/// Invites whoever has not played yet.
class _FirstGame extends StatelessWidget {
  const _FirstGame({required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        FilledButton.tonalIcon(
          onPressed: onStart,
          icon: const Icon(Icons.lightbulb_outline),
          label: Text(l.guidedGames),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
        ),
        const SizedBox(height: 4),
        Text(
          l.guidedGameHint,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
