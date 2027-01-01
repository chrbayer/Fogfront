import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../frame.dart';
import '../l10n/app_localizations.dart';
import '../online/online_games.dart';
import '../online/online_store.dart';
import '../session/campaign.dart';
import '../session/career.dart';
import '../session/backup.dart';
import '../session/game_session.dart';
import '../session/save_store.dart';
import '../settings.dart';
import '../texts.dart';
import '../theme.dart';
import 'campaign_screen.dart';
import 'career_screen.dart';
import 'manual_screen.dart';
import 'new_game_screen.dart';
import 'play.dart';
import 'scenery.dart';
import 'settings_sheet.dart';
import '../skirmish/start_screen.dart';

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
    final missions = await widget.store.campaign.results();
    final games = await widget.store.career.games();
    if (!mounted) return;
    setState(() {
      _saves = saves;
      _missions = missions;
      _games = games;
    });
  }

  Map<MissionRef, MissionResult> _missions = const {};

  /// Those that are over.
  List<Outcome> _games = const [];

  Future<void> _career({bool showNumbers = false}) async {
    await openCareer(context, widget.store, showNumbers: showNumbers);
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
    await widget.store.delete(info.id);
    await _refresh();
  }

  Backup get _backup => backupOf(widget.store, widget.online);

  Future<void> _backUp() async {
    final isSecret = (await widget.online.tickets()).isNotEmpty;
    if (mounted) await _backup.save(context, isSecret: isSecret);
  }

  Future<void> _restore() async {
    await _backup.restore(context);
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), f = FrameLocalizations.of(context);
    final saves = _saves;
    // The one played last, if it can go on.
    final last = saves?.where((s) => !s.isOver).firstOrNull;
    final isNew = saves != null && saves.isEmpty && _missions.isEmpty;
    return StartPage(
      banner: const GameBanner(
        leading: ManualButton(color: paper),
        action: _SoundButton(),
      ),
      play: OnlineGameList(
        store: widget.online,
        // One of them may have been taken home.
        onReturn: _refresh,
        menu: [
          PlayButtons(
            onNew: _newGame,
            last: last == null ? null : _saved(l, last),
          ),
          const SizedBox(height: 12),
          MenuButton(
            icon: Icons.flag_outlined,
            label: l.missions,
            invitation: isNew ? l.campaignNew : null,
            onPressed: _campaign,
          ),
          const SizedBox(height: 12),
          MenuButton(
            icon: Icons.local_fire_department_outlined,
            label: l.skirmish,
            onPressed: () => SkirmishStart.open(context, widget.store),
          ),
          const SizedBox(height: 12),
        ],
      ),
      awards: AwardStrip(awardGroups(l, _games, _missions), onTap: _career),
      saved: SavedGames(
        saves == null ? null : [for (final info in saves) _saved(l, info)],
      ),
      links: PageLinks([
        (Icons.menu_book, f.manual, () => ManualScreen.open(context)),
        (Icons.bar_chart, f.career, () => _career(showNumbers: true)),
        (Icons.settings, f.settings, () => openSettings(context)),
        (Icons.save_alt, f.backUp, _backUp),
        (Icons.settings_backup_restore, f.restore, _restore),
        (
          Icons.policy_outlined,
          f.legal,
          () => LegalScreen.open(context, widget.online.usualServer),
        ),
      ]),
    );
  }

  SavedGame _saved(AppLocalizations l, SaveInfo info) => SavedGame(
    title: _titleOf(info),
    details: [if (_rulesOf(info) case final rules?) l.rulesName(rules)],
    progress: l.turnN(info.turn),
    isOver: info.isOver,
    savedAt: info.savedAt,
    onOpen: () => _load(info),
    onDelete: () => _delete(info),
  );
}

class _SoundButton extends StatelessWidget {
  const _SoundButton();

  @override
  Widget build(BuildContext context) =>
      SoundButton(settings, Setting.sound, music: Setting.music, color: paper);
}
