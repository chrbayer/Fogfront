import 'dart:convert';

import 'package:empire_ai/empire_ai.dart';
import 'package:empire_app/frame.dart' show FrameLocalizations, RulesLine;
import 'package:empire_app/city_names.dart';
import 'package:empire_app/l10n/app_localizations.dart';
import 'package:empire_app/main.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/screens/campaign_screen.dart';
import 'package:empire_app/screens/mission_scenery.dart';
import 'package:empire_app/session/backup.dart';
import 'package:empire_app/session/campaign.dart';
import 'package:empire_app/session/career.dart';
import 'package:empire_app/session/game_session.dart';
import 'package:empire_app/session/missions.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_app/session/courses.dart';
import 'package:empire_app/session/scenarios.dart';
import 'package:empire_app/session/stories.dart';
import 'package:empire_app/session/training.dart';
import 'package:empire_app/coach.dart';
import 'package:empire_app/game_controller.dart';
import 'package:empire_app/session/guide.dart';
import 'package:empire_app/texts.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  (GameState, MissionRun) begin(
    MissionId id, [
    MissionLevel level = MissionLevel.normal,
  ]) {
    final (state, tags) = Mission.of(id).begin(1);
    return (state, MissionRun(id, level, tags));
  }

  MissionRun run(MissionId id, {required bool won, Set<int>? stars}) =>
      MissionRun.fromJson({
        'id': id.name,
        'level': 'normal',
        'won': won,
        'tags': <String, dynamic>{},
        'stars': [...?stars],
      });

  group('the missions', () {
    test('are in order and fit together', () async {
      expect([
        for (final m in [
          ...training,
          ...missions,
          ...advancedCourse,
          ...expertCourse,
          ...highlands,
          ...stormPetrel,
          ...scenarios,
        ])
          m.id,
      ], MissionId.values);
      final de = await AppLocalizations.delegate.load(const Locale('de'));
      final en = await AppLocalizations.delegate.load(const Locale('en'));
      for (final m in [for (final id in MissionId.values) Mission.of(id)]) {
        final (state, tags) = m.begin(1);
        final grid = state.grid;
        expect(m.map.map((r) => r.length).toSet(), hasLength(1));
        expect(m.names.keys.toSet(), state.cities.keys.toSet());
        for (final u in state.units.values) {
          // Whoever is aboard is where the carrier is.
          final outer = state.units[u.host] ?? u;
          final sea = state.rules[outer.type].domain == Domain.sea;
          final onSea = state.terrain[u.pos] == Terrain.sea;
          if (state.cities.containsKey(u.pos)) continue;
          expect(sea ? onSea : !onSea, isTrue, reason: '${m.id} ${u.type}');
        }
        // Eisental is the only one that lies inland on purpose.
        for (final c in state.cities.keys) {
          if (m.names[c] == 'Eisental' || m.rules.usesGround) continue;
          // So that it can be cut off on all sides.
          if (m.id == MissionId.encircle && m.names[c] == 'Rotburg') continue;
          expect(
            grid.neighbors(c).any((n) => state.terrain[n] == Terrain.sea),
            isTrue,
            reason: m.names[c],
          );
        }
        if (m.goal is Sink) {
          expect(
            tags[Tag.target],
            hasLength(switch (m.id) {
              MissionId.crow || MissionId.carrierDuel => 1,
              MissionId.lookout => 3,
              MissionId.besieged => 5,
              _ => 2,
            }),
          );
        }
        if (m.bonuses.any((b) => b is Keep)) expect(tags[Tag.keep], isNotEmpty);
        if (m.bonuses.any((b) => b is Hunt)) expect(tags[Tag.hunt], isNotEmpty);
        for (final l in [de, en]) {
          final texts = l.missionText(m.id);
          expect(texts.bonuses, hasLength(m.bonuses.length));
          expect(
            m.bonuses,
            hasLength((m.id as MissionId).part.teaches ? 0 : 2),
          );
          expect(m.lessons.isEmpty, !(m.id as MissionId).part.teaches);
          if (m.goal case Conquer(:final cities)) {
            for (final c in cities) {
              expect('${texts.goal} ${l.sandvikGoal}', contains(m.cities[c]));
            }
          }
        }
      }
      expect(begin(MissionId.convoy).$2.tags[Tag.keep], hasLength(10));
      expect(begin(MissionId.convoy).$2.tags[Tag.hunt], hasLength(2));
      expect(begin(MissionId.brennholm).$2.tags[Tag.hunt], hasLength(2));
    });

    test('begin open: nothing is decided, and goals are known', () {
      for (final id in MissionId.values) {
        final (state, run) = begin(id);
        run.judge(state);
        expect(run.won, isNull, reason: id.name);
        final view = viewFor(state, 0);
        for (final pos in run.goalsOf(view)) {
          expect(view.knownCities, contains(pos));
        }
      }
      final (state, _) = begin(MissionId.crow);
      expect(
        viewFor(state, 0).sightings.values.map((s) => s.type),
        contains(UnitType.battleship),
      );
    });

    test('conquering takes all cities at once, in time', () {
      final (state, run) = begin(MissionId.sandvik);
      final m = run.mission;
      final all = [for (final f in (m.goal as Conquer).cities) m.posOf(f)];
      state.cities[all[0]]!.owner = 0;
      state.cities[all[1]]!.owner = 0;
      run.judge(state);
      expect(run.won, isNull);
      state.cities[all[2]]!.owner = 0;
      state.turn = 18;
      run.judge(state);
      expect(run.won, isTrue);
      expect(run.stars, {0, 1, 2});
      final (late, second) = begin(MissionId.sandvik);
      late.turn = 30;
      second.judge(late);
      expect(second.won, isNull);
      late.turn = 31;
      second.judge(late);
      expect(second.won, isFalse);
      expect(second.stars, isEmpty);
    });

    test('a bonus is lost with the ship', () {
      final (state, run) = begin(MissionId.sandvik);
      for (final f in (run.mission.goal as Conquer).cities) {
        state.cities[run.mission.posOf(f)]!.owner = 0;
      }
      state.units.remove(run.tags[Tag.keep]!.first);
      state.turn = 19;
      run.judge(state);
      expect(run.stars, {0});
    });

    test('defending ends with the city or the time', () {
      final (state, run) = begin(MissionId.brennholm);
      state.turn = 30;
      run.judge(state);
      expect(run.won, isNull);
      state.turn = 31;
      run.judge(state);
      expect(run.won, isTrue);
      expect(run.stars, {0, 1});
      final (lost, second) = begin(MissionId.brennholm);
      lost.cities[second.mission.posOf((14, 8))]!.owner = 1;
      second.judge(lost);
      expect(second.won, isFalse);
      expect(
        MissionLevel.hard.roundsOf(second.mission),
        greaterThan(MissionLevel.easy.roundsOf(second.mission)!),
      );
    });

    test('the convoy counts who is ashore on the right island', () {
      final (state, run) = begin(MissionId.convoy);
      final m = run.mission;
      final island = m.posOf((41, 6));
      final armies = run.tags[Tag.keep]!.toList();
      final beach = [
        for (final p in state.grid.within(island, 2))
          if (state.terrain[p] == Terrain.land && p != island) p,
      ];
      for (var i = 0; i < 6; i++) {
        run.judge(state);
        expect(run.won, isNull);
        expect(run.ashoreOf(viewFor(state, 0)), i);
        state.units[armies[i]]!
          ..host = null
          ..pos = beach[i];
      }
      run.judge(state);
      expect(run.won, isTrue);
      expect(run.stars, {0, 1});
      final (lost, second) = begin(MissionId.convoy);
      second.tags[Tag.keep]!.take(5).forEach(lost.units.remove);
      second.judge(lost);
      expect(second.won, isFalse);
    });

    test('only the marked battleship counts', () {
      final (state, run) = begin(MissionId.crow);
      final ship = run.tags[Tag.target]!.single;
      expect(state.units[ship]!.hp, 7);
      state.units.remove(ship);
      run.judge(state);
      expect(run.won, isTrue);
      expect(run.stars, {0, 1, 2});
    });

    test('can be saved in the middle and always come to an end', () {
      for (final id in CampaignPart.fogWar.missions) {
        for (final level in [MissionLevel.easy, MissionLevel.hard]) {
          var (state, run) = begin(id, level);
          while (run.won == null) {
            final turn = ComputerTurn(state, level.computerOf(run.mission));
            while (!turn.isOver) {
              turn.step();
            }
            state = turn.state;
            run = MissionRun.fromJson(
              jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>,
            )..judge(state);
          }
          expect(state.turn, lessThanOrEqualTo(run.rounds! + 1));
        }
      }
    });
  });

  group('the progress', () {
    test('opens the next mission after a victory or two defeats', () async {
      final c = Campaign(MemoryStorage());
      Future<List<bool>> open() async {
        final r = await c.results();
        return [
          for (final id in CampaignPart.fogWar.missions) Campaign.isOpen(id, r),
        ];
      }

      expect(await open(), [true, false, false, false, false, false]);
      await c.add(run(MissionId.sandvik, won: true, stars: {0}));
      expect((await open()).take(3), [true, true, false]);
      await c.add(run(MissionId.brennholm, won: false));
      expect((await open())[2], isFalse);
      await c.add(run(MissionId.brennholm, won: false));
      expect((await open()).take(4), [true, true, true, false]);
    });

    test('collects stars and takes the best from a backup', () async {
      final c = Campaign(MemoryStorage());
      await c.add(run(MissionId.sandvik, won: true, stars: {0, 1}));
      await c.add(run(MissionId.sandvik, won: true, stars: {0, 2}));
      expect((await c.results())[MissionId.sandvik]!.stars, {0, 1, 2});
      final saves = SaveStore(MemoryStorage());
      final online = OnlineStore(MemoryStorage());
      await saves.campaign.add(run(MissionId.sandvik, won: true, stars: {0}));
      final text = await backupOf(saves, online).write();
      final other = SaveStore(MemoryStorage());
      await other.campaign.add(run(MissionId.sandvik, won: false));
      await backupOf(other, online).read(text);
      final result = (await other.campaign.results())[MissionId.sandvik]!;
      expect(result.stars, {0});
      expect(result.failed, 1);
      // Backups from before there was a campaign, and damaged ones.
      await other.campaign.import(null);
      await other.campaign.import({'sandvik': 5});
      expect((await other.campaign.results()), hasLength(1));
    });
  });

  test(
    'a session ends with the goal and does not count for the career',
    () async {
      final session = beginMission(MissionId.brennholm, MissionLevel.easy);
      await session.unlock();
      expect(session.goals, {Mission.of(MissionId.brennholm).posOf((14, 8))});
      expect(await session.send(const Resign()), isNull);
      expect(session.isOver, isTrue);
      expect(session.humanWon, isFalse);
      expect(session.mission!.gaveUp, isTrue);
      expect(session.view.isMyTurn, isFalse);
      expect(Outcome.of(session), isNull);
      final again = LocalSession.fromJson(
        jsonDecode(jsonEncode(session.toJson())) as Map<String, dynamic>,
      );
      expect(again.mission!.won, isFalse);
    },
  );

  LocalSession start(MissionId id) => beginMission(id, MissionLevel.normal);

  group('the training', () {
    test('tells what each exercise is about, and nothing else', () async {
      for (final (id, first) in [
        (MissionId.steps, Lesson.move),
        (MissionId.town, Lesson.production),
        (MissionId.overseas, Lesson.sail),
        (MissionId.contact, Lesson.damaged),
        (MissionId.fog, Lesson.fighter),
        (MissionId.depths, Lesson.submarine),
        (MissionId.capitals, Lesson.capital),
        (MissionId.encircle, Lesson.encircle),
        (MissionId.besieged, Lesson.besieged),
        (MissionId.carrier, Lesson.carrier),
      ]) {
        final session = start(id);
        final controller = GameController(session, advanceDelay: Duration.zero);
        final coach = Coach(controller, session, session.guide!);
        await controller.startTurn(newMap: true);
        expect(coach.lesson, first, reason: id.name);
        final told = <Lesson>{};
        while (coach.lesson != null) {
          told.add(coach.lesson!);
          coach.dismiss();
        }
        expect(Mission.of(id).lessons, containsAll(told));
        coach.dispose();
        controller.dispose();
      }
    });

    test('every exercise has its place on the chart', () {
      for (final part in CampaignPart.values) {
        if (part.kind == CampaignKind.scenario) continue;
        expect(CampaignChart.placesOf(part), part.missions.length);
      }
    });

    test('has no limit, is open from the begin and leads to the war', () async {
      final (state, run) = begin(MissionId.steps);
      state.turn = 500;
      run.judge(state);
      expect(run.won, isNull);
      for (final id in CampaignPart.training.missions) {
        expect(Campaign.isOpen(id, const {}), isTrue);
      }
      expect(starsOf(CampaignPart.training, const {}), (0, 10));
      expect(starsOf(CampaignPart.fogWar, const {}), (0, 18));
    });

    test('a hidden city is not given away', () {
      final (state, run) = begin(MissionId.fog);
      final view = viewFor(state, 0);
      expect(
        view.knownCities.keys,
        isNot(contains(run.mission.posOf((20, 6)))),
      );
      expect(run.goalsOf(view), isEmpty);
      state.players.first.knownCities[run.mission.posOf((20, 6))] = 1;
      expect(run.goalsOf(viewFor(state, 0)), hasLength(1));
    });

    test('nobody offers to give up, and turns go on', () async {
      final session = start(MissionId.town);
      await session.unlock();
      for (final f in [(11, 5), (9, 9)]) {
        expect(
          session.view.knownCities,
          contains(session.mission!.mission.posOf(f)),
        );
      }
      for (var i = 0; i < 3; i++) {
        expect(await session.send(const EndTurn()), isNull);
        await session.unlock();
        expect(session.view.surrenderOffers, isEmpty);
        expect(session.isOver, isFalse);
      }
    });
  });

  group('the courses', () {
    const courses = [CampaignPart.advanced, CampaignPart.expert];

    test('belong to their rules, with a mission for each option', () {
      expect(CampaignPart.training.rules, {RuleSet.basic, RuleSet.standard});
      expect(CampaignPart.fogWar.rules, {RuleSet.standard});
      expect(CampaignPart.advanced.rules, {RuleSet.advanced});
      expect(CampaignPart.expert.rules, {RuleSet.expert});
      // Taught early, as the original rules can have it too.
      expect(MissionId.capitals.mission.rules.options, {RuleOption.capital});
      for (final id in [MissionId.encircle, MissionId.besieged]) {
        expect(id.mission.rules.options, {
          RuleOption.capital,
          RuleOption.siege,
        });
      }
      // What needs another option comes with it.
      expect([
        for (final m in expertCourse) ?m.rules.options.lastOrNull,
      ], RuleOption.values.where((o) => !o.early));
    });

    test('put ground, workshops and oil in their places', () {
      final (state, run) = begin(MissionId.workshops);
      final m = run.mission;
      expect(state.cities[m.posOf((10, 4))]!.specialty, UnitType.tank);
      expect(state.cities[m.posOf((13, 8))]!.efficiency, 70);
      final (pass, _) = begin(MissionId.passes);
      expect(pass.ground, containsAll([Ground.peak, Ground.mountain]));
      final (oil, gold) = begin(MissionId.blackGold);
      for (final f in gold.mission.resources) {
        expect(oil.terrain[gold.mission.posOf(f)], Terrain.land);
      }
      expect(oil.resources, hasLength(2));
      final (sea, _) = begin(MissionId.stalking);
      expect(sea.ground, contains(Ground.deep));
    });

    test('tell something from the first turn, and nothing else', () async {
      for (final id in [for (final c in courses) ...c.missions]) {
        final session = start(id);
        final controller = GameController(session, advanceDelay: Duration.zero);
        final coach = Coach(controller, session, session.guide!);
        await controller.startTurn(newMap: true);
        final told = <Lesson>{};
        while (coach.lesson != null) {
          told.add(coach.lesson!);
          coach.dismiss();
        }
        expect(told, isNotEmpty, reason: id.name);
        expect(Mission.of(id).lessons, containsAll(told));
        expect(Campaign.isOpen(id, const {}), isTrue);
        coach.dispose();
        controller.dispose();
      }
    });

    test('count what was built, and only in the right place', () {
      final (state, run) = begin(MissionId.outpost);
      final m = run.mission;
      final army = state.unitsOf(0).firstWhere((u) => u.type == UnitType.army);
      void base(int id, Field at) => state.units[id] = Unit(
        id: id,
        owner: 0,
        type: UnitType.airbase,
        pos: m.posOf(at),
        hp: 1,
        movesLeft: 0,
      );
      base(army.id, (3, 7));
      run.judge(state);
      expect(run.won, isNull);
      base(army.id, (19, 8));
      expect(run.haveOf(viewFor(state, 0)), 1);
      run.judge(state);
      expect(run.won, isTrue);
    });

    test('a city that is gone is lost to the opponent', () {
      final (state, run) = begin(MissionId.fallout);
      run.judge(state);
      expect(run.won, isNull);
      state.cities.remove(run.mission.posOf((13, 7)));
      run.judge(state);
      expect(run.won, isTrue);
    });

    test('guns on land have to be found', () {
      final (state, run) = begin(MissionId.orbiting);
      final view = viewFor(state, 0);
      expect(view.sightings, isEmpty);
      for (final id in run.tags[Tag.target]!) {
        state.units.remove(id);
      }
      run.judge(state);
      expect(run.won, isTrue);
    });

    for (final (name, won, shown) in [
      ('one exercise', [MissionId.values.firstWhere((m) => m.part.teaches)], 0),
      (
        'all exercises',
        [
          for (final m in MissionId.values)
            if (m.part.teaches) m,
        ],
        1,
      ),
      ('a mission', [MissionId.sandvik], 1),
      ('a scenario', [MissionId.archipelago], 0),
    ]) {
      testWidgets('after $name, area $shown comes first', (tester) async {
        final store = SaveStore(MemoryStorage());
        for (final id in won) {
          await store.campaign.add(run(id, won: true, stars: {0}));
        }
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: const [
              FrameLocalizations.delegate,
              ...AppLocalizations.localizationsDelegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('de'),
            home: CampaignsScreen(store),
          ),
        );
        await tester.pumpAndSettle();
        final tabs = tester.element(find.byType(TabBar));
        expect(DefaultTabController.of(tabs).index, shown);
      });
    }

    testWidgets('campaigns tell their rules and can be filtered', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(400, 3000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            FrameLocalizations.delegate,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('de'),
          home: CampaignsScreen(SaveStore(MemoryStorage())),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> chip(String rules) async {
        final chip = find.widgetWithText(ChoiceChip, rules);
        await tester.ensureVisible(chip);
        await tester.tap(chip);
      }

      // Whoever is new sees the exercises first.
      expect(find.byType(RulesLine), findsNWidgets(3));
      expect(find.text('Regeln: Basis, Original'), findsOneWidget);
      await chip('Original');
      await tester.pumpAndSettle();
      expect(find.byType(RulesLine), findsOneWidget);
      await chip('Experte');
      await tester.pumpAndSettle();
      expect(find.text('Meisterlehrgang'), findsOneWidget);
      expect(find.byType(RulesLine), findsOneWidget);

      // The filter holds in all areas, and can be seen there.
      await tester.tap(find.text('Kampagnen'));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.widgetWithText(ChoiceChip, 'Experte')).right,
        lessThanOrEqualTo(400),
      );
      expect(find.text('Sturmvogel'), findsOneWidget);
      expect(find.byType(RulesLine), findsOneWidget);
      await chip('Basis');
      await tester.pumpAndSettle();
      expect(find.textContaining('noch nichts'), findsOneWidget);
      await tester.tap(find.text('Szenarien'));
      await tester.pumpAndSettle();
      expect(find.text('Das Archipel'), findsOneWidget);
      expect(find.text('Die Mauer'), findsNothing);
      await chip('Alle');
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.lock), findsNothing);
      expect(
        find.textContaining('Regeln: '),
        findsNWidgets(CampaignPart.scenarios.missions.length),
      );
    });

    test('stories open one by one, scenarios are all open', () {
      for (final part in CampaignPart.values) {
        for (final id in part.missions) {
          expect(
            Campaign.isOpen(id, const {}),
            part.kind != CampaignKind.story || id.number == 1,
            reason: id.name,
          );
        }
      }
      // Every set of rules has a scenario, a course and something to play.
      final played = {
        for (final id in CampaignPart.scenarios.missions)
          Mission.of(id).rules.plain,
      };
      expect(played, RuleSet.all.toSet());
    });

    test('any six cities of the archipelago will do', () {
      final (state, run) = begin(MissionId.archipelago);
      final cities = state.cities.values.toList();
      for (final c in cities.take(5)) {
        c.owner = 0;
      }
      run.judge(state);
      expect(run.won, isNull);
      cities.last.owner = 0;
      run.judge(state);
      expect(run.won, isTrue);
    });

    test('roads of a mission are there and known', () {
      for (final id in [MissionId.northRoad, MissionId.theWall]) {
        final (state, run) = begin(id);
        final roads = {for (final f in run.mission.roads) run.mission.posOf(f)};
        expect(roads, isNotEmpty);
        expect(state.roads, roads);
        expect(viewFor(state, 0).roads, containsAll(roads));
      }
    });

    test('the last city may be taken or destroyed', () {
      for (final razed in [false, true]) {
        final (state, run) = begin(MissionId.petrel);
        final pos = run.mission.posOf((37, 14));
        razed ? state.cities.remove(pos) : state.cities[pos]!.owner = 0;
        run.judge(state);
        expect(run.won, isTrue);
        // Only a city that still stands earns the star.
        expect(run.stars.contains(1), !razed);
      }
    });
  });

  for (final (size, scale) in const [
    (Size(400, 860), 1.0),
    (Size(360, 640), 1.6),
    (Size(740, 360), 1.0),
  ]) {
    testWidgets('a mission from the start page to its end, $size x $scale', (
      tester,
    ) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final store = SaveStore(MemoryStorage());
      await tester.pumpWidget(
        EmpireApp(
          store: store,
          online: OnlineStore(MemoryStorage()),
          locale: const Locale('de'),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(milliseconds: 600));
      }

      Future<void> find_(Finder finder) => tester.scrollUntilVisible(
        finder,
        100,
        scrollable: find.byType(Scrollable).last,
      );

      Future<void> giveUp() async {
        await tap(find.byType(PopupMenuButton<VoidCallback>));
        await tap(find.text('Aufgeben'));
        expect(find.textContaining('KI'), findsNothing);
        await tap(find.widgetWithText(FilledButton, 'Aufgeben'));
        await tester.pump(const Duration(seconds: 1));
      }

      await tap(find.text('Missionen'));
      await tap(find.text('Kampagnen'));
      await find_(find.text('Der Nebelkrieg'));
      await tap(find.text('Der Nebelkrieg'));
      await find_(find.text('Nebel über Sandvik'));
      await tap(find.text('Nebel über Sandvik'));
      await find_(find.text('Beginnen'));
      await tap(find.text('Beginnen'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('Städte: 0 von 3'), findsOneWidget);
      expect(find.textContaining('noch 30 Züge'), findsOneWidget);
      final m = Mission.of(MissionId.sandvik);
      expect(cityName(m.posOf((17, 5))), 'Sandvik');
      await tap(find.textContaining('Städte: 0 von 3'));
      expect(find.textContaining('Frist: 30'), findsOneWidget);
      await tap(find.text('Schließen'));
      await tester.pump(const Duration(seconds: 2));

      // It can be left and goes on.
      await tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .maybePop();
      await tester.pumpAndSettle();
      expect(find.textContaining('Begonnen: Zug 1'), findsOneWidget);
      expect(cityName(m.posOf((17, 5))), isNot('Sandvik'));
      await find_(find.text('Nebel über Sandvik'));
      await tap(find.text('Nebel über Sandvik'));
      await find_(find.textContaining('Weiterspielen'));
      await tap(find.textContaining('Weiterspielen'));
      await tester.pump(const Duration(seconds: 1));
      await giveUp();
      expect(find.text('Auftrag gescheitert'), findsOneWidget);
      expect(find.textContaining('abgebrochen'), findsOneWidget);
      expect(find.text('Nächste Mission'), findsNothing);
      expect(await store.list(), isEmpty);

      // After the second defeat the next one is open.
      await tap(find.text('Noch einmal'));
      await find_(find.text('Beginnen'));
      await tap(find.text('Beginnen'));
      await tester.pumpAndSettle();
      expect(cityName(m.posOf((17, 5))), 'Sandvik');
      await giveUp();
      expect(find.textContaining('trotzdem offen'), findsOneWidget);
      await tap(find.text('Nächste Mission'));
      expect(find.textContaining('Haltet Brennholm'), findsWidgets);
      await find_(find.text('Beginnen'));
      await tap(find.text('Beginnen'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Brennholm halten'), findsOneWidget);
      expect((await store.career.games()), isEmpty);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  }
}
