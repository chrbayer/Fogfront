import 'dart:math';

import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../session/campaign.dart';
import '../session/game_session.dart';
import '../session/guide.dart';
import '../session/known_lessons.dart';
import '../session/save_store.dart';
import '../texts.dart';
import 'dialogs.dart';
import 'guided_sheet.dart';
import 'manual_screen.dart';
import 'mission_scenery.dart';
import 'play.dart';

const starColor = Color(0xFFC58A12);

/// Missions are always kept in the same place, so there is one of each.
String _saveId(MissionId id) => 'mission-${id.name}';

LocalSession beginMission(MissionId id, MissionLevel level) {
  final mission = Mission.of(id);
  final (state, tags) = mission.begin(Random().nextInt(0x7FFFFFFF));
  return LocalSession.start(
    id: _saveId(id),
    names: id.part.teaches
        ? const ['Lindhaven', 'Team Rot']
        : const ['Halmar', 'Varn'],
    computers: [null, level.computerOf(mission)],
    state: state,
    mission: MissionRun(id, level, tags),
    guide: mission.lessons.isEmpty
        ? null
        : Guide(known: {...Lesson.values}.difference(mission.lessons)),
  );
}

/// All there is to play with a goal, and what comes with hints.
class CampaignsScreen extends StatefulWidget {
  const CampaignsScreen(this.store, {super.key});
  final SaveStore store;

  static Future<void> open(BuildContext context, SaveStore store) =>
      Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => CampaignsScreen(store)),
      );

  @override
  State<CampaignsScreen> createState() => _CampaignsScreenState();
}

class _CampaignsScreenState extends State<CampaignsScreen> {
  Map<MissionId, MissionResult>? _results;
  bool _preparing = false;

  /// Only campaigns with these rules are shown, unless null.
  RuleSet? _rules;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final results = await widget.store.campaign.results();
    if (mounted) setState(() => _results = results);
  }

  Future<void> _open(CampaignPart part) async {
    await CampaignScreen.open(context, widget.store, part);
    if (mounted) await _load();
  }

  Future<void> _practice() async {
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
      await playGame(
        context,
        widget.store,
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final results = _results;
    return Scaffold(
      appBar: AppBar(title: Text(l.campaign), actions: const [ManualButton()]),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: results == null
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    children: [
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final rules in [null, ...RuleSet.all])
                            ChoiceChip(
                              label: Text(
                                rules == null
                                    ? l.allCampaigns
                                    : l.rulesName(rules),
                              ),
                              showCheckmark: false,
                              selected: _rules == rules,
                              onSelected: (_) => setState(() => _rules = rules),
                            ),
                        ],
                      ),
                      for (final part in CampaignPart.values)
                        if (_rules == null || part.rules.contains(_rules))
                          _card(l, part, results),
                      if (_rules == null || GuidedSheet.rules.contains(_rules))
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: ListTile(
                            leading: const Icon(Icons.lightbulb_outline),
                            title: Text(l.guidedGames),
                            subtitle: Text(l.practiceHint),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: _practice,
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _card(
    AppLocalizations l,
    CampaignPart part,
    Map<MissionId, MissionResult> results,
  ) {
    final text = Theme.of(context).textTheme;
    final texts = l.partText(part);
    final (earned, all) = starsOf(part, results);
    // Whoever has been in the war needs no training.
    final isNew = part == CampaignPart.training && results.isEmpty;
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: () => _open(part),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 150,
              child: MissionScenery(switch (part) {
                CampaignPart.training => MissionId.carrier,
                CampaignPart.fogWar => MissionId.crow,
                CampaignPart.advanced => MissionId.bombing,
                CampaignPart.expert => MissionId.orbiting,
              }),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(texts.name, style: text.titleLarge),
                  const SizedBox(height: 4),
                  RulesOf(part),
                  const SizedBox(height: 4),
                  Text(texts.short),
                  const SizedBox(height: 8),
                  if (isNew)
                    Text(l.trainingStart, style: text.titleSmall)
                  else
                    Row(
                      spacing: 6,
                      children: [
                        const Icon(Icons.star, size: 20, color: starColor),
                        Flexible(child: Text(l.missionStars(earned, all))),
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

/// Which rules a campaign is played with.
class RulesOf extends StatelessWidget {
  const RulesOf(this.part, {super.key});
  final CampaignPart part;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Row(
      spacing: 6,
      children: [
        Icon(Icons.rule, size: 18, color: scheme.primary),
        Flexible(
          child: Text(
            l.rulesOf(part.rules.map(l.rulesName).join(', ')),
            style: TextStyle(color: scheme.primary),
          ),
        ),
      ],
    );
  }
}

/// How many stars of a part were earned, and how many there are.
(int, int) starsOf(CampaignPart part, Map<MissionId, MissionResult> results) {
  var earned = 0, all = 0;
  for (final id in part.missions) {
    earned += results[id]?.stars.length ?? 0;
    all += Mission.of(id).stars;
  }
  return (earned, all);
}

/// The missions of one part and how far the player has come.
class CampaignScreen extends StatefulWidget {
  const CampaignScreen(this.store, this.part, {super.key});
  final SaveStore store;
  final CampaignPart part;

  static Future<void> open(
    BuildContext context,
    SaveStore store,
    CampaignPart part,
  ) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => CampaignScreen(store, part)),
  );

  @override
  State<CampaignScreen> createState() => _CampaignScreenState();
}

class _CampaignScreenState extends State<CampaignScreen> {
  Map<MissionId, MissionResult>? _results;
  Map<MissionId, SaveInfo> _running = const {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final results = await widget.store.campaign.results();
    final saves = await widget.store.list();
    if (!mounted) return;
    setState(() {
      _results = results;
      _running = {
        for (final s in saves)
          if (s.mission case final id? when !s.isOver) id: s,
      };
    });
  }

  Future<void> _open(MissionId id) async {
    final l = AppLocalizations.of(context);
    final running = _running[id];
    final choice = await MissionSheet.open(
      context,
      id,
      result: _results?[id],
      running: running,
    );
    if (choice == null || !mounted) return;
    LocalSession? session;
    if (choice.level case final level?) {
      if (running != null &&
          !await confirm(
            context,
            title: l.missionRestart,
            text: l.missionRestartQuestion,
            action: l.missionRestart,
          )) {
        return;
      }
      session = beginMission(id, level);
    } else {
      session = await widget.store.load(running!.id);
    }
    if (!mounted) return session?.dispose();
    if (session == null) return showMessage(context, l.loadFailed);
    await playGame(context, widget.store, session);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final results = _results;
    final part = widget.part, texts = l.partText(part);
    bool won(MissionId id) => results?[id]?.won ?? false;
    final done = part.missions.every(won);
    return Scaffold(
      appBar: AppBar(title: Text(texts.name), actions: const [ManualButton()]),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: results == null
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    children: [
                      CampaignChart(
                        part,
                        isOpen: (id) => Campaign.isOpen(id, results),
                        isWon: won,
                      ),
                      const SizedBox(height: 16),
                      RulesOf(part),
                      const SizedBox(height: 8),
                      Text(texts.intro),
                      if (done) ...[
                        const SizedBox(height: 8),
                        Text(texts.done, style: text.titleSmall),
                      ],
                      const SizedBox(height: 16),

                      for (final id in part.missions) _tile(l, id, results),
                      const SizedBox(height: 12),

                      Text(texts.hint, style: text.bodySmall),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _tile(
    AppLocalizations l,
    MissionId id,
    Map<MissionId, MissionResult> results,
  ) {
    final open = Campaign.isOpen(id, results);
    final running = _running[id];
    // Only worth telling if they are not the same for all.
    final varied =
        {for (final m in id.part.missions) Mission.of(m).rules}.length > 1;
    final tile = ListTile(
      enabled: open,
      leading: CircleAvatar(
        child: open ? Text('${id.number}') : const Icon(Icons.lock),
      ),
      title: Text(l.missionText(id).name),
      subtitle: !open
          ? Text(l.missionLocked)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (varied) Text(l.rulesShort(Mission.of(id).rules)),
                if (running != null) Text(l.missionRunning(running.turn)),

                Stars(
                  results[id]?.stars ?? const {},
                  all: Mission.of(id).stars,
                ),
              ],
            ),
      trailing: open ? const Icon(Icons.chevron_right) : null,
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: open ? () => _open(id) : null,
        child: Column(
          children: [
            SizedBox(
              height: 112,
              child: open
                  ? MissionScenery(id)
                  // Only a hint of what is to come.
                  : Opacity(
                      opacity: 0.45,
                      child: ColorFiltered(
                        colorFilter: const ColorFilter.mode(
                          Color(0xFF8A8F92),
                          BlendMode.saturation,
                        ),
                        child: MissionScenery(id),
                      ),
                    ),
            ),
            tile,
          ],
        ),
      ),
    );
  }
}

/// The stars of a mission, those  that were earned filled.
class Stars extends StatelessWidget {
  const Stars(this.earned, {super.key, required this.all, this.size = 20});
  final Set<int> earned;
  final int all;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).missionStars(earned.length, all),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < all; i++)
          Icon(
            i < earned.length ? Icons.star : Icons.star_border,
            size: size,
            color: starColor,
          ),
      ],
    ),
  );
}

/// What a mission is about: its goal, the time and what else earns a star.
class MissionTasks extends StatelessWidget {
  const MissionTasks(this.id, {super.key, this.earned, this.level});
  final MissionId id;

  /// Null if nothing is to be said about it yet.
  final Set<int>? earned;

  /// Null leaves out the time limit.
  final MissionLevel? level;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final texts = l.missionText(id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, task) in [texts.goal, ...texts.bonuses].indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Icon(
                  earned?.contains(i) ?? false ? Icons.star : Icons.star_border,
                  color: starColor,
                ),
                Expanded(
                  child: Text(
                    task,
                    style: i == 0
                        ? const TextStyle(fontWeight: FontWeight.bold)
                        : null,
                  ),
                ),
              ],
            ),
          ),

        if (level?.roundsOf(Mission.of(id)) case final rounds?)
          Row(
            spacing: 12,
            children: [
              const Icon(Icons.hourglass_bottom),
              Expanded(child: Text(l.missionLimit(rounds))),
            ],
          ),
      ],
    );
  }
}

/// The orders before a mission. No level means to go on with the one that was
/// begun.
class MissionSheet extends StatefulWidget {
  const MissionSheet(
    this.id, {
    super.key,
    this.result,
    this.running,
    this.level,
  });
  final MissionId id;
  final MissionResult? result;
  final SaveInfo? running;

  /// Selected at first.
  final MissionLevel? level;

  static Future<({MissionLevel? level})?> open(
    BuildContext context,
    MissionId id, {
    MissionResult? result,
    SaveInfo? running,
    MissionLevel? level,
  }) => showModalBottomSheet<({MissionLevel? level})>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (_) =>
        MissionSheet(id, result: result, running: running, level: level),
  );

  @override
  State<MissionSheet> createState() => _MissionSheetState();
}

class _MissionSheetState extends State<MissionSheet> {
  late MissionLevel _level =
      widget.level ?? widget.result?.level ?? MissionLevel.normal;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final texts = l.missionText(widget.id);

    final running = widget.running;
    final isTraining = widget.id.part.teaches;
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: (MediaQuery.sizeOf(context).height * 0.24).clamp(90, 200),
              child: MissionScenery(widget.id),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l.missionN(widget.id.number, texts.name),
            style: text.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            l.rulesOf(l.rulesTitle(Mission.of(widget.id).rules)),
            style: text.bodySmall,
          ),
          const SizedBox(height: 12),
          Text(texts.before),
          const SizedBox(height: 20),
          MissionTasks(widget.id, earned: widget.result?.stars, level: _level),

          if (widget.result?.level case final level? when !isTraining) ...[
            const SizedBox(height: 12),
            Text(
              l.missionWonOn(l.missionLevelName(level)),
              style: text.bodySmall,
            ),
          ],
          const SizedBox(height: 20),
          if (running != null) ...[
            FilledButton.icon(
              onPressed: () => Navigator.pop(context, (level: null)),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              icon: const Icon(Icons.play_arrow),
              label: Text('${l.missionContinue} · ${l.turnN(running.turn)}'),
            ),
            const SizedBox(height: 20),
          ],
          if (!isTraining) ...[
            Text(l.missionLevel, style: text.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<MissionLevel>(
              showSelectedIcon: false,
              segments: [
                for (final level in MissionLevel.values)
                  ButtonSegment(
                    value: level,
                    label: Text(l.missionLevelName(level)),
                  ),
              ],
              selected: {_level},
              onSelectionChanged: (s) => setState(() => _level = s.single),
            ),
            const SizedBox(height: 16),
          ],
          if (running == null)
            FilledButton(
              onPressed: () => Navigator.pop(context, (level: _level)),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              child: Text(l.missionStart),
            )
          else
            OutlinedButton(
              onPressed: () => Navigator.pop(context, (level: _level)),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: Text(l.missionRestart),
            ),
        ],
      ),
    );
  }
}

/// The goal above the map, how far it is reached and how much time is left.
class GoalBar extends StatelessWidget {
  const GoalBar(this.session, {super.key});
  final LocalSession session;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final run = session.mission!, view = session.view;
    final mission = run.mission;
    final state = switch (mission.goal) {
      Conquer(secret: true) when run.goalsOf(view).isEmpty => l.goalFind,
      Conquer(:final cities) => l.goalCities(
        cities.length - run.goalsOf(view).length,
        cities.length,
      ),
      Defend(:final city) => l.goalHold(mission.cities[city]!),
      Ashore(:final count) => l.goalAshore(run.ashoreOf(view), count),

      Sink() => switch (run.id) {
        MissionId.crow => l.goalSink,
        MissionId.orbiting => l.goalSinkGuns,
        _ => l.goalSinkAll,
      },
      Have(:final type, :final count) => l.goalHave(
        l.unitName(type),
        run.haveOf(view),
        count,
      ),
      Raze(:final city) => l.goalRaze(mission.cities[city]!),
    };

    final left = switch (run.rounds) {
      final last? => ' · ${l.missionLeft(max(1, last - view.turn + 1))}',
      null => '',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.black.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _explain(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                const Icon(Icons.star, size: 18, color: Color(0xFFFFD166)),
                Flexible(
                  child: Text(
                    '$state$left',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _explain(BuildContext context) {
    final l = AppLocalizations.of(context);
    final run = session.mission!;
    final texts = l.missionText(run.id);
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(texts.name),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(texts.before),
            const SizedBox(height: 16),

            MissionTasks(run.id, level: run.level),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.close),
          ),
        ],
      ),
    );
  }
}
