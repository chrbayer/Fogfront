import 'dart:async';
import 'dart:math';

import 'package:empire_core/empire_core.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../map/terrain_art.dart';
import '../online/create_screen.dart';
import '../online/link_screen.dart';
import '../online/online_store.dart';
import '../online/scanner.dart';
import '../online/work_share.dart';
import '../session/campaign.dart';
import '../session/files.dart';
import '../session/game_session.dart';
import '../session/new_session.dart';
import '../session/save_store.dart';
import '../session/workshop.dart';
import '../texts.dart';
import 'campaign_screen.dart';
import 'dialogs.dart';
import 'draft_form.dart';
import 'draft_view.dart';
import 'editor_screen.dart';
import 'manual_screen.dart';
import 'map_form.dart';
import 'mission_scenery.dart';
import 'new_game_screen.dart';
import 'play.dart';
import 'rules_form.dart';

/// What the player has made, and the way to more of it.
class WorkshopPage extends StatefulWidget {
  const WorkshopPage(this.store, {super.key, this.online});
  final SaveStore store;
  final OnlineStore? online;

  @override
  State<WorkshopPage> createState() => _WorkshopPageState();
}

class _WorkshopPageState extends State<WorkshopPage> with Missions {
  @override
  SaveStore get store => widget.store;
  List<OwnWork>? _works;

  @override
  Future<void> load() async {
    final works = await store.workshop.list();
    if (!mounted) return;
    _works = works;
    await super.load();
  }

  Future<void> _new() async {
    final work = await Navigator.push(
      context,
      MaterialPageRoute<OwnWork>(builder: (_) => NewWorkScreen(store)),
    );
    if (work == null || !mounted) return;
    await store.workshop.save(work);
    if (mounted) await _edit(work);
  }

  Future<void> _edit(OwnWork work) async {
    if (work.kind == WorkKind.campaign) {
      await Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => CampaignForm(store, work)),
      );
    } else {
      await EditorScreen.open(context, store, work, work.draft);
    }
    await load();
  }

  Future<void> _open(OwnWork work) async {
    if (work.kind == WorkKind.campaign) {
      if (work.drafts.isEmpty) return _edit(work);
      await Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => OwnCampaignScreen(store, work)),
      );
      return load();
    }
    final problems = work.draft.problems(work.kind);
    if (problems.isNotEmpty) {
      await showProblems(context, problems);
      if (mounted) await _edit(work);
      return;
    }
    if (work.kind == WorkKind.scenario) return play(work.missions.single);
    final session = await Navigator.push(
      context,
      MaterialPageRoute<LocalSession>(
        builder: (_) => NewGameScreen(own: work.draft),
      ),
    );
    if (session == null) return;
    if (!mounted) return session.dispose();
    await playGame(context, store, session);
    await load();
  }

  Future<void> _playOnline(OnlineStore online, OwnWork work) async {
    final problems = work.draft.problems(work.kind);
    if (problems.isNotEmpty) return showProblems(context, problems);
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CreateScreen(store: online, own: work.draft),
      ),
    );
  }

  Future<void> _copy(OwnWork work) async {
    final l = AppLocalizations.of(context);
    final copy = work.copy();
    final name = l.copyOf(work.title.isEmpty ? l.unnamed : work.title);
    final short = name.length > Draft.maxName
        ? name.substring(0, Draft.maxName)
        : name;
    if (work.kind == WorkKind.campaign) {
      copy.name = short;
    } else {
      copy.draft.name = short;
    }
    await store.workshop.save(copy);
    await load();
  }

  Future<void> _delete(OwnWork work) async {
    final l = AppLocalizations.of(context);
    final online = widget.online;
    final published = await store.workshop.published(work.id);
    if (!mounted) return;
    final isPublished = online != null && published?.code != null;
    final sure = await confirm(
      context,
      title: l.deleteWork,
      text: [
        l.deleteWorkQuestion(work.titleIn(l)),
        if (isPublished) l.deleteLinkToo,
      ].join('\n\n'),
      action: l.delete,
    );
    if (!sure || !mounted) return;
    if (isPublished && !await unpublish(context, online, work.id)) {
      if (!mounted) return;
      final anyway = await confirm(
        context,
        title: l.deleteWork,
        text: l.deleteAnyway,
        action: l.delete,
      );
      if (!anyway) return;
      await store.workshop.setPublished(work.id, null);
    }
    await store.workshop.delete(work.id);
    await store.campaign.forget(work.missions);
    await load();
  }

  Future<void> _publish(OnlineStore online, OwnWork work) async {
    final problems = [for (final d in work.drafts) ...d.problems(work.kind)];
    if (problems.isNotEmpty) return showProblems(context, problems);
    if (work.drafts.isEmpty) {
      return showMessage(context, AppLocalizations.of(context).notPlayable);
    }
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => PublishScreen(work, store: online),
      ),
    );
  }

  Future<void> _share(OwnWork work) => showDialog<void>(
    context: context,
    builder: (context) {
      final l = AppLocalizations.of(context);
      return AlertDialog(
        scrollable: true,
        title: Text(l.shareWork),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            if (widget.online case final online?) ...[
              FilledButton.icon(
                icon: const Icon(Icons.qr_code),
                label: Text(l.asLink),
                onPressed: () {
                  Navigator.pop(context);
                  _publish(online, work);
                },
              ),
              const Divider(),
            ],
            Text(l.shareWorkHint),
            OutlinedButton.icon(
              icon: const Icon(Icons.save_alt),
              label: Text(l.asFile),
              onPressed: () async {
                final name = work.title
                    .replaceAll(RegExp(r'[^\w\-äöüÄÖÜß ]'), '')
                    .trim();
                try {
                  final saved = await saveTextFile(
                    'fogfront-${name.isEmpty ? work.id : name}.json',
                    work.toFile(),
                  );
                  if (saved && context.mounted) Navigator.pop(context);
                } on Object catch (e) {
                  debugPrint('OwnWork: $e');
                  if (context.mounted) showMessage(context, l.saveFailed);
                }
              },
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.copy),
              label: Text(l.asText),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: work.toCode()));
                if (context.mounted) showMessage(context, l.copied);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.close),
          ),
        ],
      );
    },
  );

  Future<void> _import() async {
    final l = AppLocalizations.of(context);
    final text = await showDialog<String>(
      context: context,
      builder: (_) => const _ImportDialog(),
    );
    if (text == null || !mounted) return;
    if (widget.online case final online?) {
      if (workRoute(text, online) case final route?) {
        await Navigator.push(context, route);
        return load();
      }
    }
    try {
      final work = await store.workshop.add(OwnWork.read(text));
      await load();
      if (mounted) {
        showMessage(
          context,
          l.workAdded(work.title.isEmpty ? l.unnamed : work.title),
        );
      }
    } on FormatException catch (e) {
      debugPrint('OwnWork: $e');
      if (mounted) showMessage(context, l.workUnreadable);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final works = _works;
    if (works == null || results == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          key: const PageStorageKey('workshop'),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Text(l.workshopHint),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _new,
                  icon: const Icon(Icons.add),
                  label: Text(l.newWork),
                ),
                OutlinedButton.icon(
                  onPressed: _import,
                  icon: const Icon(Icons.file_open_outlined),
                  label: Text(l.importWork),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final work in works) _card(l, work),
            if (works.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(l.noWorks, textAlign: TextAlign.center),
              ),
          ],
        ),
      ),
    );
  }

  Widget _card(AppLocalizations l, OwnWork work) {
    final text = Theme.of(context).textTheme;
    final isReady =
        work.drafts.isNotEmpty &&
        work.drafts.every((d) => d.problems(work.kind).isEmpty);
    int earned = 0, all = 0;
    for (final m in work.missions) {
      earned += results![m]?.stars.length ?? 0;
      all += m.draft.bonuses.length + 1;
    }
    final running = work.kind == WorkKind.scenario
        ? runningOf(work.missions.single)
        : null;
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: () => _open(work),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 130,
              child: switch (work.missions) {
                _ when work.kind == WorkKind.map => ColoredBox(
                  color: TerrainArt.fog,
                  child: Center(child: DraftOverview(work.draft)),
                ),
                [final first, ...] => MissionScenery(first),
                _ => ColoredBox(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: const Icon(Icons.flag_outlined, size: 48),
                ),
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(
                          work.title.isEmpty ? l.unnamed : work.title,
                          style: text.titleLarge,
                        ),
                        Text(l.workDetails(work)),
                        if (!isReady)
                          Text(
                            l.notPlayable,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          )
                        else if (work.kind != WorkKind.map)
                          Row(
                            spacing: 6,
                            children: [
                              const Icon(
                                Icons.star,
                                size: 20,
                                color: starColor,
                              ),
                              Flexible(
                                child: Text(l.missionStars(earned, all)),
                              ),
                            ],
                          ),
                        if (running != null)
                          Text(l.missionRunning(running.turn)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit),
                    tooltip: l.editWork,
                    onPressed: () => _edit(work),
                  ),
                  PopupMenuButton<VoidCallback>(
                    onSelected: (action) => action(),
                    itemBuilder: (_) => [
                      if (widget.online case final online?
                          when work.kind == WorkKind.map)
                        PopupMenuItem(
                          value: () => _playOnline(online, work),
                          child: Text(l.playOnline),
                        ),
                      PopupMenuItem(
                        value: () => _share(work),
                        child: Text(l.shareWork),
                      ),
                      PopupMenuItem(
                        value: () => _copy(work),
                        child: Text(l.copyWork),
                      ),
                      PopupMenuItem(
                        value: () => _delete(work),
                        child: Text(l.delete),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks for a file or a text with something that somebody else has made.
class _ImportDialog extends StatefulWidget {
  const _ImportDialog();

  @override
  State<_ImportDialog> createState() => _ImportDialogState();
}

class _ImportDialogState extends State<_ImportDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _file() async {
    final l = AppLocalizations.of(context);
    try {
      final text = await openTextFile();
      if (text != null && mounted) Navigator.pop(context, text);
    } on Object catch (e) {
      debugPrint('OwnWork: $e');
      if (mounted) showMessage(context, l.workUnreadable);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l.importWork),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(l.importWorkHint),
          if (canScan)
            ScanButton(
              onPressed: () async {
                final text = await scanText(context, prompt: l.scan);
                if (text != null && context.mounted) {
                  Navigator.pop(context, text);
                }
              },
            ),
          OutlinedButton.icon(
            onPressed: _file,
            icon: const Icon(Icons.file_open_outlined),
            label: Text(l.openFile),
          ),
          TextField(
            controller: _text,
            minLines: 2,
            maxLines: 4,
            autocorrect: false,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: l.pasteWork,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: _text.text.trim().isEmpty
              ? null
              : () => Navigator.pop(context, _text.text),
          child: Text(l.importNow),
        ),
      ],
    );
  }
}

/// Where a new map comes from.
enum _Origin { empty, rolled, mission, own }

/// Begins a map, a scenario or a campaign; returns it.
class NewWorkScreen extends StatefulWidget {
  const NewWorkScreen(this.store, {super.key, this.forCampaign = false});
  final SaveStore store;

  /// Only a mission is wanted, to be added to a campaign.
  final bool forCampaign;

  @override
  State<NewWorkScreen> createState() => _NewWorkScreenState();
}

class _NewWorkScreenState extends State<NewWorkScreen> {
  late WorkKind _kind = widget.forCampaign ? WorkKind.scenario : WorkKind.map;
  _Origin _origin = _Origin.rolled;
  MapOptions _map = const MapOptions(size: MapSize.small);
  int _players = 2;
  String _name = '';
  MissionId _mission = MissionId.sandvik;
  List<OwnWork> _own = const [];
  Draft? _from;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final works = await widget.store.workshop.list();
    if (mounted) setState(() => _own = works);
  }

  Future<void> _create() async {
    final l = AppLocalizations.of(context);
    if (_kind == WorkKind.campaign) {
      return Navigator.pop(context, OwnWork(_kind, name: _name));
    }
    setState(() => _busy = true);
    // Lets the button show that something happens.
    await Future<void>.delayed(const Duration(milliseconds: 30));
    if (!mounted) return;
    final Draft draft;
    switch (_origin) {
      case _Origin.empty:
        draft = Draft(
          width: _map.size.width,
          height: _map.size.height,
          rules: _map.rules,
          sight: usualSight(_map.rules),
        );
      case _Origin.rolled:
        final config = await rollMap(
          GameConfig(
            seed: 0,
            players: _kind == WorkKind.map ? _players : 2,
            width: _map.size.width,
            height: _map.size.height,
            landPercent: _map.land,
            rules: _map.rules,
            sight: usualSight(_map.rules),
          ),
        );
        if (!mounted) return;
        if (config == null) {
          setState(() => _busy = false);
          return showMessage(context, l.mapFailed);
        }
        draft = Draft.rolled(config);
      case _Origin.mission:
        final texts = l.missionText(_mission);
        draft = Draft.of(
          _mission,
          name: texts.name,
          before: texts.before,
          after: texts.after,
          sides: sidesOf(_mission),
        );
      case _Origin.own:
        draft = _from!.copy(asNew: true);
    }
    if (_name.isNotEmpty) draft.name = _name;
    Navigator.pop(context, OwnWork(_kind, drafts: [draft]));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final drafts = [
      for (final w in _own)
        for (final d in w.drafts) (w, d),
    ];
    final needsMap = _kind != WorkKind.campaign;
    final makes = _origin == _Origin.empty || _origin == _Origin.rolled;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.forCampaign ? l.addMission : l.newWork),
        actions: const [ManualButton()],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              children: [
                if (!widget.forCampaign) ...[
                  SegmentedButton<WorkKind>(
                    showSelectedIcon: false,
                    segments: [
                      for (final kind in WorkKind.values)
                        ButtonSegment(
                          value: kind,
                          label: FittedBox(child: Text(l.workKind(kind))),
                        ),
                    ],
                    selected: {_kind},
                    onSelectionChanged: (s) => setState(() {
                      _kind = s.single;
                      if (_kind == WorkKind.map && _origin == _Origin.mission) {
                        _origin = _Origin.rolled;
                      }
                    }),
                  ),
                  const SizedBox(height: 8),
                  Text(switch (_kind) {
                    WorkKind.map => l.workMapHint,
                    WorkKind.scenario => l.workScenarioHint,
                    WorkKind.campaign => l.workCampaignHint,
                  }, style: text.bodySmall),
                  const SizedBox(height: 16),
                ],
                TextBox(
                  label: l.nameLabel,
                  value: _name,
                  longest: Draft.maxName,
                  onChanged: (v) => _name = v.trim(),
                ),
                if (needsMap) ...[
                  FormHeading(l.originHeading),
                  RadioGroup<_Origin>(
                    groupValue: _origin,
                    onChanged: (o) => setState(() {
                      _origin = o!;
                      if (o == _Origin.own) _from ??= drafts.first.$2;
                    }),
                    child: Column(
                      children: [
                        for (final (origin, name, hint) in [
                          (_Origin.rolled, l.originRolled, l.originRolledHint),
                          (_Origin.empty, l.originEmpty, l.originEmptyHint),
                          if (_kind == WorkKind.scenario)
                            (
                              _Origin.mission,
                              l.originMission,
                              l.originMissionHint,
                            ),
                          if (drafts.isNotEmpty)
                            (_Origin.own, l.originOwn, l.originOwnHint),
                        ])
                          RadioListTile(
                            contentPadding: EdgeInsets.zero,
                            value: origin,
                            title: Text(name),
                            subtitle: Text(hint),
                          ),
                      ],
                    ),
                  ),
                  if (_origin == _Origin.mission) ...[
                    const SizedBox(height: 8),
                    DropdownButtonFormField<MissionId>(
                      initialValue: _mission,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final id in MissionId.values)
                          DropdownMenuItem(
                            value: id,
                            child: Text(
                              '${l.partText(id.part).name}: '
                              '${l.missionText(id).name}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (id) => setState(() => _mission = id!),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        height: 110,
                        child: MissionScenery(_mission),
                      ),
                    ),
                  ],
                  if (_origin == _Origin.own) ...[
                    const SizedBox(height: 8),
                    DropdownButtonFormField<Draft>(
                      initialValue: _from,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final (w, d) in drafts)
                          DropdownMenuItem(
                            value: d,
                            child: Text(
                              [
                                if (w.kind == WorkKind.campaign) w.name,
                                d.name.isEmpty ? l.unnamed : d.name,
                              ].join(': '),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (d) => setState(() => _from = d),
                    ),
                  ],
                  if (makes) ...[
                    FormHeading(l.rules),
                    RulesChoice(
                      _map.rules,
                      onChanged: (r) =>
                          setState(() => _map = _map.copyWith(rules: r)),
                    ),
                    FormHeading(l.mapSize),
                    SegmentedButton<MapSize>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: MapSize.small,
                          label: OneLine(l.sizeSmall),
                        ),
                        ButtonSegment(
                          value: MapSize.medium,
                          label: OneLine(l.sizeMedium),
                        ),
                        ButtonSegment(
                          value: MapSize.large,
                          label: OneLine(l.sizeLarge),
                        ),
                      ],
                      selected: {_map.size},
                      onSelectionChanged: (s) =>
                          setState(() => _map = _map.copyWith(size: s.single)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${l.mapFields(_map.size.width, _map.size.height)}. '
                      '${l.sizeLater}',
                      style: text.bodySmall,
                    ),
                  ],
                  if (_origin == _Origin.rolled) ...[
                    FormHeading(l.landShare),
                    SegmentedButton<int>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(value: 25, label: OneLine(l.landLow)),
                        ButtonSegment(value: 35, label: OneLine(l.landMedium)),
                        ButtonSegment(value: 50, label: OneLine(l.landHigh)),
                      ],
                      selected: {_map.land},
                      onSelectionChanged: (s) =>
                          setState(() => _map = _map.copyWith(land: s.single)),
                    ),
                    if (_kind == WorkKind.map) ...[
                      FormHeading(l.players),
                      SegmentedButton<int>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(value: 2, label: Text('2')),
                          ButtonSegment(value: 3, label: Text('3')),
                          ButtonSegment(value: 4, label: Text('4')),
                        ],
                        selected: {_players},
                        onSelectionChanged: (s) =>
                            setState(() => _players = s.single),
                      ),
                    ],
                  ],
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _busy ? null : _create,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  child: Text(l.createWork),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The frame of a campaign and the order of its missions. Every change is kept
/// at once.
class CampaignForm extends StatefulWidget {
  const CampaignForm(this.store, this.work, {super.key});
  final SaveStore store;
  final OwnWork work;

  @override
  State<CampaignForm> createState() => _CampaignFormState();
}

class _CampaignFormState extends State<CampaignForm> {
  OwnWork get _work => widget.work;
  Timer? _saving;

  @override
  void dispose() {
    if (_saving?.isActive ?? false) unawaited(_store());
    _saving?.cancel();
    super.dispose();
  }

  Future<void> _store() => widget.store.workshop.save(_work);

  void _changed() {
    _saving?.cancel();
    _saving = Timer(const Duration(milliseconds: 600), _store);
  }

  Future<void> _add() async {
    final made = await Navigator.push(
      context,
      MaterialPageRoute<OwnWork>(
        builder: (_) => NewWorkScreen(widget.store, forCampaign: true),
      ),
    );
    if (made == null || !mounted) return;
    setState(() => _work.drafts.add(made.draft));
    await _store();
    await _edit(made.draft);
  }

  Future<void> _edit(Draft draft) async {
    await EditorScreen.open(context, widget.store, _work, draft);
    if (mounted) setState(() {});
  }

  Future<void> _remove(Draft draft) async {
    final l = AppLocalizations.of(context);
    final sure = await confirm(
      context,
      title: l.removeMission,
      text: l.deleteWorkQuestion(draft.name.isEmpty ? l.unnamed : draft.name),
      action: l.delete,
    );
    if (!sure || !mounted) return;
    setState(() => _work.drafts.remove(draft));
    await _store();
    await widget.store.campaign.forget([OwnMission(draft)]);
  }

  void _move(int from, int to) => setState(() {
    final draft = _work.drafts.removeAt(from);
    _work.drafts.insert(min(to, _work.drafts.length), draft);
    _changed();
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final drafts = _work.drafts;
    return Scaffold(
      appBar: AppBar(title: Text(l.editCampaign)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              children: [
                TextBox(
                  label: l.nameLabel,
                  value: _work.name,
                  longest: Draft.maxName,
                  onChanged: (v) {
                    _work.name = v.trim();
                    _changed();
                  },
                ),
                const SizedBox(height: 12),
                TextBox(
                  label: l.campaignIntroLabel,
                  value: _work.intro,
                  longest: Draft.maxText,
                  lines: 3,
                  onChanged: (v) {
                    _work.intro = v.trim();
                    _changed();
                  },
                ),
                const SizedBox(height: 12),
                TextBox(
                  label: l.campaignDoneLabel,
                  value: _work.done,
                  longest: Draft.maxText,
                  lines: 2,
                  onChanged: (v) {
                    _work.done = v.trim();
                    _changed();
                  },
                ),
                FormHeading(l.missions),
                if (drafts.isEmpty) Text(l.noMissionsYet),
                for (final (i, d) in drafts.indexed)
                  Card(
                    key: ValueKey(d.id),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _edit(d),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 84,
                            height: 84,
                            child: MissionScenery(OwnMission(d)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${i + 1}. '
                                  '${d.name.isEmpty ? l.unnamed : d.name}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (d.problems(WorkKind.scenario).isNotEmpty)
                                  Text(
                                    l.notPlayable,
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .error,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          // Buttons are easier to find than to drag, and work
                          // with a screen reader.
                          Column(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.keyboard_arrow_up),
                                tooltip: l.moveUp,
                                onPressed: i == 0
                                    ? null
                                    : () => _move(i, i - 1),
                              ),
                              IconButton(
                                icon: const Icon(Icons.keyboard_arrow_down),
                                tooltip: l.moveDown,
                                onPressed: i == drafts.length - 1
                                    ? null
                                    : () => _move(i, i + 1),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            tooltip: l.removeMission,
                            onPressed: () => _remove(d),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                if (drafts.length < OwnWork.maxMissions)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: _add,
                      icon: const Icon(Icons.add),
                      label: Text(l.addMission),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A campaign made by a player, ready to be played.
class OwnCampaignScreen extends StatefulWidget {
  const OwnCampaignScreen(this.store, this.work, {super.key});
  final SaveStore store;
  final OwnWork work;

  @override
  State<OwnCampaignScreen> createState() => _OwnCampaignScreenState();
}

class _OwnCampaignScreenState extends State<OwnCampaignScreen> with Missions {
  @override
  SaveStore get store => widget.store;
  late final List<OwnMission> _all = widget.work.missions;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final work = widget.work;
    final results = this.results;
    bool isReady(OwnMission m) => m.draft.problems(WorkKind.scenario).isEmpty;
    bool isOpen(MissionRef m) =>
        isReady(m as OwnMission) &&
        Campaign.isNext(_all, _all.indexOf(m), results!);
    bool isWon(MissionRef m) => results?[m]?.won ?? false;
    return Scaffold(
      appBar: AppBar(
        title: Text(work.name.isEmpty ? l.unnamed : work.name),
        actions: const [ManualButton()],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: results == null
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    children: [
                      CampaignChart.own(_all, isOpen: isOpen, isWon: isWon),
                      const SizedBox(height: 16),
                      if (work.intro.isNotEmpty) Text(work.intro),
                      if (_all.every(isWon) && work.done.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          work.done,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ],
                      const SizedBox(height: 16),
                      for (final m in _all)
                        tileOf(
                          m,
                          isOpen: isOpen(m),
                          rules: l.rulesShort(m.draft.rules),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
