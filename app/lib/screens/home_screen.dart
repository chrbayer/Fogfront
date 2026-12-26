import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../online/online_games.dart';
import '../online/online_store.dart';
import '../session/backup.dart';
import '../session/files.dart';
import '../session/game_session.dart';
import '../session/save_store.dart';
import '../sound/sounds.dart';
import '../theme.dart';
import 'dialogs.dart';
import 'game_screen.dart';
import 'new_game_screen.dart';
import 'scenery.dart';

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
    _refresh();
  }

  Future<void> _refresh() async {
    final saves = await widget.store.list();
    if (mounted) setState(() => _saves = saves);
  }

  Future<void> _play(LocalSession session) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(session: session, store: widget.store),
      ),
    );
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

  Future<void> _delete(SaveInfo info) async {
    final l = AppLocalizations.of(context);
    final sure = await confirm(
      context,
      title: l.deleteGameQuestion,
      text: info.names.join(', '),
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
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        children: [
          TitleBanner(
            l.appTitle,
            action: ListenableBuilder(
              listenable: sounds,
              builder: (_, _) => IconButton(
                icon: Icon(sounds.on ? Icons.volume_up : Icons.volume_off),
                color: paper,
                tooltip: l.sound,
                isSelected: sounds.on,
                onPressed: sounds.toggle,
              ),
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
                      FilledButton.icon(
                        onPressed: _newGame,
                        icon: const Icon(Icons.add),
                        label: Text(l.newGame),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                        ),
                      ),
                      const SizedBox(height: 12),
                      OnlineGames(store: widget.online),
                      const SizedBox(height: 32),
                      Text(l.savedGames, style: text.titleMedium),
                      const SizedBox(height: 8),
                      if (saves != null && saves.isEmpty) Text(l.noSavedGames),
                      for (final info in saves ?? const <SaveInfo>[])
                        Card(
                          child: ListTile(
                            title: Text(info.names.join(', ')),
                            subtitle: Text(
                              [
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
                            icon: const Icon(Icons.save_alt),
                            label: Text(l.backUp),
                            onPressed: _backUp,
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.settings_backup_restore),
                            label: Text(l.restore),
                            onPressed: _restore,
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
