import 'dart:math';

import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../frame.dart';
import '../l10n/app_localizations.dart';
import '../online/online_store.dart';
import '../session/campaign.dart';
import '../session/game_session.dart';
import '../session/guide.dart';
import '../session/save_store.dart';
import '../session/workshop.dart';
import '../texts.dart';
import 'manual_screen.dart';
import 'mission_scenery.dart';
import 'play.dart';
import 'workshop_screen.dart';

/// Missions are always kept in the same place, so there is one of each.
String _saveId(MissionRef id) => 'mission-${id.key}';

LocalSession beginMission(MissionRef id, MissionLevel level) {
  final mission = id.mission;
  final (state, tags) = mission.begin(Random().nextInt(0x7FFFFFFF));
  return LocalSession.start(
    id: _saveId(id),
    names: sidesOf(id),
    computers: [null, level.computerOf(mission)],
    state: state,
    mission: MissionRun(id, level, tags),
    guide: mission.lessons.isEmpty
        ? null
        : Guide(known: {...Lesson.values}.difference(mission.lessons)),
  );
}

/// How the player and the opponent are called.
List<String> sidesOf(MissionRef id) => switch (id) {
  OwnMission(:final draft) => [
    for (final (i, name) in draft.sides.indexed)
      name.trim().isEmpty ? const ['Halmar', 'Varn'][i] : name,
  ],
  MissionId(part: CampaignPart.highlands || CampaignPart.stormPetrel) => const [
    'Halmar',
    'Corvin',
  ],
  MissionId(part: CampaignPart.fogWar || CampaignPart.scenarios) => const [
    'Halmar',
    'Varn',
  ],
  _ => const ['Lindhaven', 'Team Rot'],
};

/// Knows how far the player has come and starts missions.
mixin Missions<T extends StatefulWidget> on State<T> {
  SaveStore get store;
  Map<MissionRef, MissionResult>? results;
  Map<String, SaveInfo> _running = const {};
  SaveInfo? runningOf(MissionRef id) => _running[_saveId(id)];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final all = await store.campaign.results();
    final saves = await store.list();
    if (!mounted) return;
    setState(() {
      results = all;
      _running = {
        for (final s in saves)
          if (!s.isOver) s.id: s,
      };
    });
  }

  Future<void> _start(LocalSession? session) async {
    if (!mounted) return session?.dispose();
    if (session == null) {
      return showMessage(context, AppLocalizations.of(context).loadFailed);
    }
    await playGame(context, store, session);
    await load();
  }

  Future<void> play(MissionRef id) =>
      MissionSheet.open(context, entryOf(id, isOpen: true));

  MissionEntry entryOf(MissionRef id, {bool? isOpen, String? rules}) {
    final running = runningOf(id);
    return missionEntry(
      AppLocalizations.of(context),
      id,
      result: results?[id],
      turn: running?.turn,
      isOpen: isOpen ?? Campaign.isOpen(id as MissionId, results!),
      rules: rules ?? (id is MissionId ? _rulesToTell(id) : null),
      onStart: (level) => _start(beginMission(id, level)),
      onResume: () async => _start(await store.load(running!.id)),
    );
  }

  String? _rulesToTell(MissionId id) {
    final l = AppLocalizations.of(context);
    final rules = id.mission.rules;
    if (id.part.kind == CampaignKind.scenario) {
      return l.rulesOf(l.rulesTitle(rules));
    }
    // Only worth telling if they are not the same for all.
    return {for (final m in id.part.missions) m.mission.rules}.length > 1
        ? l.rulesShort(rules)
        : null;
  }
}

/// All there is to play with a goal: stories, scenarios and courses.
class CampaignsScreen extends StatefulWidget {
  const CampaignsScreen(
    this.store, {
    super.key,
    this.online,
    this.beginsWithOwn = false,
  });
  final SaveStore store;

  /// For playing on own maps with others.
  final OnlineStore? online;

  /// Whether the page with what players have made is shown first.
  final bool beginsWithOwn;

  static Future<void> open(
    BuildContext context,
    SaveStore store, {
    OnlineStore? online,
  }) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => CampaignsScreen(store, online: online),
    ),
  );

  @override
  State<CampaignsScreen> createState() => _CampaignsScreenState();
}

class _CampaignsScreenState extends State<CampaignsScreen> with Missions {
  @override
  SaveStore get store => widget.store;

  /// Only what is played with these rules is shown, unless null.
  RuleSet? _rules;

  Future<void> _open(CampaignPart part) async {
    await CampaignScreen.open(context, store, part);
    if (mounted) await load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final results = this.results;
    if (results == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.missions)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return DefaultTabController(
      length: CampaignKind.values.length + 1,
      // Whoever is new begins with the courses.
      initialIndex: widget.beginsWithOwn
          ? CampaignKind.values.length
          : results.isEmpty
          ? CampaignKind.course.index
          : 0,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.missions),
          actions: const [ManualButton()],
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            dividerColor: Colors.transparent,
            labelPadding: const EdgeInsets.symmetric(horizontal: 4),
            tabs: [
              for (final kind in CampaignKind.values)
                Tab(
                  child: FittedBox(
                    child: Text(switch (kind) {
                      CampaignKind.story => l.stories,
                      CampaignKind.scenario => l.scenarios,
                      CampaignKind.course => l.courses,
                    }),
                  ),
                ),
              Tab(child: FittedBox(child: Text(l.ownWorks))),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              for (final kind in CampaignKind.values) _page(l, kind, results),
              WorkshopPage(store, online: widget.online),
            ],
          ),
        ),
      ),
    );
  }

  Widget _page(
    AppLocalizations l,
    CampaignKind kind,
    Map<MissionRef, MissionResult> results,
  ) {
    bool fits(Iterable<RuleSet> rules) =>
        _rules == null || rules.contains(_rules);
    final parts = [
      for (final part in CampaignPart.values)
        if (part.kind == kind) part,
    ];
    final found = [
      if (kind == CampaignKind.scenario)
        for (final id in parts.single.missions)
          if (fits([Mission.of(id).rules.plain])) MissionCard(entryOf(id)),
      if (kind != CampaignKind.scenario)
        for (final part in parts)
          if (fits(part.rules)) _card(l, part, results),
    ];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          key: PageStorageKey(kind),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            _RulesFilter(
              _rules,
              onChanged: (rules) => setState(() => _rules = rules),
            ),
            const SizedBox(height: 8),
            Text(switch (kind) {
              CampaignKind.story => l.storiesHint,
              CampaignKind.scenario => l.scenariosHint,
              CampaignKind.course => l.coursesHint,
            }),
            const SizedBox(height: 4),
            ...found,
            if (found.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(l.noneWithRules, textAlign: TextAlign.center),
              ),
          ],
        ),
      ),
    );
  }

  Widget _card(
    AppLocalizations l,
    CampaignPart part,
    Map<MissionRef, MissionResult> results,
  ) {
    final text = Theme.of(context).textTheme;
    final texts = l.partText(part);
    final (earned, all) = starsOf(part, results);
    // Whoever has been in the war needs no training.
    final isNew = part == CampaignPart.training && results.isEmpty;
    return PictureCard(
      height: 150,
      picture: MissionScenery(switch (part) {
        CampaignPart.training => MissionId.carrier,
        CampaignPart.fogWar => MissionId.crow,
        CampaignPart.advanced => MissionId.bombing,
        CampaignPart.expert => MissionId.orbiting,
        CampaignPart.highlands => MissionId.lastKeep,
        CampaignPart.stormPetrel => MissionId.petrel,
        CampaignPart.scenarios => MissionId.archipelago,
      }),
      onTap: () => _open(part),
      child: Padding(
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
                  const Icon(Icons.star, size: 20, color: missionStarColor),
                  Flexible(child: Text(l.missionStars(earned, all))),
                ],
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
(int, int) starsOf(CampaignPart part, Map<MissionRef, MissionResult> results) {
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

class _CampaignScreenState extends State<CampaignScreen> with Missions {
  @override
  SaveStore get store => widget.store;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final results = this.results;
    final part = widget.part, texts = l.partText(part);
    bool won(MissionRef id) => results?[id]?.won ?? false;
    return MissionsPage(
      title: texts.name,
      actions: const [ManualButton()],
      header: [
        if (results != null)
          CampaignChart(
            part,
            isOpen: (id) => Campaign.isOpen(id as MissionId, results),
            isWon: won,
          ),
        const SizedBox(height: 16),
        RulesOf(part),
        const SizedBox(height: 8),
        Text(texts.intro),
        if (part.missions.every(won)) ...[
          const SizedBox(height: 8),
          Text(texts.done, style: Theme.of(context).textTheme.titleSmall),
        ],
        const SizedBox(height: 16),
      ],
      groups: results == null
          ? null
          : [
              MissionGroup(
                missions: [for (final id in part.missions) entryOf(id)],
              ),
            ],
      footer: texts.hint,
    );
  }
}

/// What a mission is about: its goal and what else earns a star. Nothing of it
/// is done as long as nobody knows what was [earned].
List<MissionTask> tasksOf(
  AppLocalizations l,
  MissionRef id, [
  Set<int> earned = const {},
]) {
  final texts = l.missionText(id);
  return [
    for (final (i, task) in [texts.goal, ...texts.bonuses].indexed)
      (text: task, isDone: earned.contains(i)),
  ];
}

String? _limitOf(AppLocalizations l, MissionRef id, MissionLevel level) =>
    switch (level.roundsOf(id.mission)) {
      null => null,
      final rounds => l.missionLimit(rounds),
    };

/// A mission for the list and the sheet before it. [turn] is how far it has
/// come, [level] the one to begin with.
MissionEntry missionEntry(
  AppLocalizations l,
  MissionRef id, {
  MissionResult? result,
  int? turn,
  MissionLevel? level,
  bool isOpen = true,
  String? rules,
  required ValueChanged<MissionLevel> onStart,
  VoidCallback? onResume,
}) {
  final texts = l.missionText(id);
  final isTraining = id is MissionId && id.part.teaches;
  final first = level ?? result?.level ?? MissionLevel.normal;
  final levels = isTraining ? [first] : MissionLevel.values;
  return MissionEntry(
    picture: MissionScenery(id),
    number: numberOf(id),
    title: texts.name,
    sheetTitle: l.missionTitle(id),
    note: rules,
    sheetNote: l.rulesOf(l.rulesTitle(id.mission.rules)),
    story: texts.before.isEmpty ? null : texts.before,
    tasks: tasksOf(l, id, result?.stars ?? const {}),
    hasStars: true,
    running: turn == null ? null : l.turnN(turn),
    locked: isOpen ? null : l.missionLocked,
    levels: [
      for (final level in levels)
        (name: l.missionLevelName(level), limit: _limitOf(l, id, level)),
    ],
    level: levels.indexOf(first),
    remark: switch (result?.level) {
      final level? when !isTraining => l.missionWonOn(
        l.missionLevelName(level),
      ),
      _ => null,
    },
    onStart: (i) => onStart(levels[i]),
    onResume: onResume ?? () {},
  );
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
        MissionId.orbiting || MissionId.lookout => l.goalSinkGuns,
        MissionId.nightRaid => l.goalSinkBases,
        MissionId.carrierDuel => l.goalSinkCarrier,
        OwnMission() => l.goalMarked(run.tags[Tag.target]?.length ?? 0),
        _ => l.goalSinkAll,
      },
      Have(:final type, :final count) => l.goalHave(
        l.unitName(type),
        run.haveOf(view),
        count,
      ),
      Own(:final count) => l.goalCities(view.ownCities.length, count),
      Raze(:final city) when run.id == MissionId.petrel => l.goalTake(
        mission.cities[city]!,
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
            if (texts.before.isNotEmpty) ...[
              Text(texts.before),
              const SizedBox(height: 16),
            ],

            MissionTasks(
              tasksOf(l, run.id),
              hasStars: true,
              limit: _limitOf(l, run.id, run.level),
            ),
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

/// One row, so that more of the missions is on screen.
class _RulesFilter extends StatefulWidget {
  const _RulesFilter(this.rules, {required this.onChanged});
  final RuleSet? rules;
  final ValueChanged<RuleSet?> onChanged;

  @override
  State<_RulesFilter> createState() => _RulesFilterState();
}

class _RulesFilterState extends State<_RulesFilter> {
  final _selected = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Chosen in another area, it must not hide beyond the edge.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_selected.currentContext case final chip?) {
        Scrollable.of(chip).position
            .ensureVisible(chip.findRenderObject()!, alignment: 0.5);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        spacing: 6,
        children: [
          for (final rules in [null, ...RuleSet.all])
            KeyedSubtree(
              key: rules == widget.rules ? _selected : null,
              child: ChoiceChip(
                label: Text(
                  rules == null ? l.allCampaigns : l.rulesName(rules),
                ),
                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                showCheckmark: false,
                selected: rules == widget.rules,
                onSelected: (_) => widget.onChanged(rules),
              ),
            ),
        ],
      ),
    );
  }
}
