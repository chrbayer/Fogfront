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

const starColor = Color(0xFFC58A12);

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

  Future<void> play(MissionRef id) async {
    final l = AppLocalizations.of(context);
    final begun = runningOf(id);
    final choice = await MissionSheet.open(
      context,
      id,
      result: results?[id],
      running: begun,
    );
    if (choice == null || !mounted) return;
    LocalSession? session;
    if (choice.level case final level?) {
      if (begun != null &&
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
      session = await store.load(begun!.id);
    }
    if (!mounted) return session?.dispose();
    if (session == null) return showMessage(context, l.loadFailed);
    await playGame(context, store, session);
    await load();
  }

  Widget tileOf(MissionRef id, {bool? isOpen, String? rules}) => _MissionTile(
    id,
    isOpen: isOpen ?? Campaign.isOpen(id as MissionId, results!),
    rules: rules ?? _rulesToTell(id as MissionId),
    stars: results![id]?.stars ?? const {},
    running: runningOf(id),
    onTap: () => play(id),
  );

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
          if (fits([Mission.of(id).rules.plain])) tileOf(id),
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
                CampaignPart.highlands => MissionId.lastKeep,
                CampaignPart.stormPetrel => MissionId.petrel,
                CampaignPart.scenarios => MissionId.archipelago,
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
    final text = Theme.of(context).textTheme;
    final results = this.results;
    final part = widget.part, texts = l.partText(part);
    bool won(MissionRef id) => results?[id]?.won ?? false;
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
                        isOpen: (id) =>
                            Campaign.isOpen(id as MissionId, results),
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

                      for (final id in part.missions) tileOf(id),
                      const SizedBox(height: 12),

                      Text(texts.hint, style: text.bodySmall),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// A mission with its picture, and what was reached there.
class _MissionTile extends StatelessWidget {
  const _MissionTile(
    this.id, {
    required this.isOpen,
    required this.rules,
    required this.stars,
    required this.running,
    required this.onTap,
  });
  final MissionRef id;
  final bool isOpen;

  /// Null if nothing is to be said about them.
  final String? rules;
  final Set<int> stars;
  final SaveInfo? running;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final number = numberOf(id);
    final tile = ListTile(
      enabled: isOpen,
      leading: number == null
          ? null
          : CircleAvatar(
              child: isOpen ? Text('$number') : const Icon(Icons.lock),
            ),
      title: Text(l.missionText(id).name),
      subtitle: !isOpen
          ? Text(l.missionLocked)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (rules case final rules?) Text(rules),
                if (running case final info?) Text(l.missionRunning(info.turn)),
                Stars(stars, all: id.mission.stars),
              ],
            ),
      trailing: isOpen ? const Icon(Icons.chevron_right) : null,
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: isOpen ? onTap : null,
        child: Column(
          children: [
            SizedBox(
              height: 112,
              child: isOpen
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
  final MissionRef id;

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

        if (level?.roundsOf(id.mission) case final rounds?)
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
  final MissionRef id;
  final MissionResult? result;
  final SaveInfo? running;

  /// Selected at first.
  final MissionLevel? level;

  static Future<({MissionLevel? level})?> open(
    BuildContext context,
    MissionRef id, {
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
    final isTraining = switch (widget.id) {
      MissionId(:final part) => part.teaches,
      _ => false,
    };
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
          Text(l.missionTitle(widget.id), style: text.headlineSmall),
          const SizedBox(height: 4),
          Text(
            l.rulesOf(l.rulesTitle(widget.id.mission.rules)),
            style: text.bodySmall,
          ),
          const SizedBox(height: 12),
          if (texts.before.isNotEmpty) Text(texts.before),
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
