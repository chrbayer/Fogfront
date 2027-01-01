import 'dart:ui' show PictureRecorder;

import 'package:empire_ai/empire_ai.dart';
import 'package:empire_app/frame.dart';
import 'package:empire_app/game_controller.dart';
import 'package:empire_app/main.dart';
import 'package:empire_app/map/glyphs.dart';
import 'package:empire_app/map/traces.dart';
import 'package:empire_app/map/water.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/screens/game_screen.dart';
import 'package:empire_app/screens/new_game_screen.dart';
import 'package:empire_app/session/backup.dart';
import 'package:empire_app/session/campaign.dart';
import 'package:empire_app/session/career.dart';
import 'package:empire_app/session/game_session.dart';
import 'package:empire_app/session/map_code.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_app/settings.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

Outcome outcome(
  String id, {
  bool won = true,
  Rival rival = Rival.normal,
  RuleSet rules = RuleSet.standard,
  int opponents = 1,
  int turns = 200,
  int fields = 2400,
  int captured = 0,
  int cityLost = 1,
}) => Outcome(
  id: id,
  at: DateTime(2026, 12, 31),
  rules: rules,
  won: won,
  rival: rival,
  opponents: opponents,
  turns: turns,
  fields: fields,
  captured: captured,
  cityLost: cityLost,
  units: const {UnitType.army: (won: 3, lost: 1)},
);

void main() {
  tearDown(() {
    for (final s in Setting.values) {
      if (settings[s] != s.initially) settings.toggle(s);
    }
  });

  Future<void> start(
    WidgetTester tester, {
    SaveStore? store,
    Size size = const Size(400, 860),
    double textScale = 1,
    bool german = true,
  }) async {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      EmpireApp(
        store: store ?? SaveStore(MemoryStorage()),
        online: OnlineStore(MemoryStorage()),
        locale: Locale(german ? 'de' : 'en'),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.pumpAndSettle();
    await tester.tap(what);
    await tester.pumpAndSettle();
  }

  const sizes = [
    (Size(360, 640), 1.0),
    (Size(740, 360), 1.0),
    (Size(360, 640), 1.6),
  ];

  group('the code of a map', () {
    final configs = [
      const GameConfig(seed: 0, width: 30, height: 24),
      GameConfig(
        seed: 0x7FFFFFFF,
        players: 4,
        width: 80,
        height: 60,
        landPercent: 50,
        cities: 44,
        rules: RuleSet.fullExpert,
        skipIdle: false,
        sight: Sight.all,
        efficiencies: const [
          Efficiency(production: 25, combat: 100),
          Efficiency(production: 60),
        ],
      ),
      GameConfig(
        seed: 123456789,
        players: 3,
        rules: RuleSet.expertWith(const {RuleOption.deepSea}),
        sight: Sight.map,
      ),
      for (final r in RuleSet.all) GameConfig(seed: 65536, rules: r),
      GameConfig(
        seed: 7,
        rules: RuleSet.standard.withOptions(const {RuleOption.capital}),
      ),
      for (final r in [RuleSet.standard, RuleSet.advanced, RuleSet.expert])
        GameConfig(
          seed: 7,
          rules: r.withOptions(const {RuleOption.capital, RuleOption.siege}),
        ),
      GameConfig(
        seed: 7,
        rules: RuleSet.expertWith(const {
          RuleOption.nukes,
          RuleOption.missiles,
          RuleOption.woodland,
        }),
      ),
    ];

    test('codes of older versions stay what they are', () {
      for (final (code, rules) in [
        ('CAAA-AAHD-2WJ4-JAD6', RuleSet.standard),
        (
          'EAAA-AAHD-2WJ8-J2SH-D',
          RuleSet.expertWith(const {
            RuleOption.nukes,
            RuleOption.missiles,
            RuleOption.woodland,
          }),
        ),
      ]) {
        expect(MapCode.read(code)?.rules, same(rules));
        expect(MapCode.write(GameConfig(seed: 7, rules: rules)), code);
      }
    });

    test('holds everything the game begins with', () {
      for (final c in configs) {
        final read = MapCode.read(MapCode.write(c))!;
        expect(
          (read.seed, read.players, read.width, read.height),
          (c.seed, c.players, c.width, c.height),
        );
        expect(
          (read.landPercent, read.cities, read.skipIdle, read.sight),
          (c.landPercent, c.cities, c.skipIdle, c.sight),
        );
        expect(read.rules.id, c.rules.id);
        for (var i = 0; i < c.players; i++) {
          Efficiency of(GameConfig c) =>
              c.efficiencies.elementAtOrNull(i) ?? const Efficiency();
          expect(of(read).toJson(), of(c).toJson());
        }
      }
      expect(MapCode.write(configs.first).length, lessThan(25));
    });

    test('is found in links and however it is typed', () {
      final code = MapCode.write(configs.first);
      for (final text in [
        ' ${code.toLowerCase()} ',
        code.replaceAll('-', ' '),
        code.replaceAll('-', ''),
        MapCode.link(OnlineStore.publicServer, configs.first),
        'fogfront://open/map/$code',
        '/map/$code',
      ]) {
        expect(MapCode.read(text)?.seed, 0, reason: text);
      }
    });

    test('notices every typing error', () {
      final code = MapCode.write(configs.first).replaceAll('-', '');
      for (var i = 0; i < code.length; i++) {
        for (final c in 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'.split('')) {
          if (c == code[i]) continue;
          final wrong = code.replaceRange(i, i + 1, c);
          expect(MapCode.read(wrong), isNull, reason: wrong);
        }
        if (i > 0 && code[i] != code[i - 1]) {
          final wrong = code.replaceRange(i - 1, i + 1, code[i] + code[i - 1]);
          expect(MapCode.read(wrong), isNull, reason: wrong);
        }
      }
      for (final text in ['', 'ABC234', 'x' * 200, '#/join/ABC234', '0' * 20]) {
        expect(MapCode.read(text), isNull);
      }
    });

    // If this fails, maps are made in another way than before: codes that are
    // around would lead to other maps, so they need a new version.
    test('leads to the same map in every version of the app', () {
      final all = StringBuffer();
      for (final r in [
        RuleSet.standard,
        RuleSet.advanced,
        RuleSet.fullExpert,
      ]) {
        final s = newGame(
          GameConfig(seed: 4711, width: 44, height: 32, rules: r),
        );
        var sum = 1;
        void add(int v) => sum = (sum * 31 + v) % 1000003;
        for (final t in s.terrain) {
          add(t.index);
        }
        for (final g in s.ground) {
          add(g.index);
        }
        for (final c in s.cities.values) {
          add(c.pos);
          add(c.owner ?? 9);
          add(c.efficiency);
          add(c.specialty?.index ?? 99);
        }
        s.resources.forEach(add);
        all.write('$sum ');
      }
      expect('$all', '379171 652402 131475 ');
    });
  });

  group('a shared map', () {
    testWidgets('is taken over from a code', (tester) async {
      final code = MapCode.write(
        GameConfig(
          seed: 4711,
          players: 3,
          width: 30,
          height: 24,
          landPercent: 50,
          rules: RuleSet.advanced,
          sight: Sight.map,
          efficiencies: const [Efficiency(), Efficiency(production: 80)],
        ),
      );
      await start(tester);
      await tap(tester, find.text('Neues Spiel'));
      await tap(tester, find.text('Karte von Freunden'));
      await tester.enterText(find.byType(TextField).last, 'ABCD');
      await tap(tester, find.text('Übernehmen'));
      expect(find.textContaining('kein Karten-Code'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, code);
      await tap(tester, find.text('Übernehmen'));
      expect(find.text('Karte $code'), findsOneWidget);
      expect(find.textContaining('3 Spieler · 30 × 24'), findsOneWidget);
      // Only names and opponents are left to choose.
      expect(find.text('Klein'), findsNothing);
      expect(find.byType(TextField), findsNWidgets(3));
      await tester.ensureVisible(find.text('Spiel starten'));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text('Spiel starten'));
        await Future<void>.delayed(const Duration(seconds: 2));
      });
      await tester.pumpAndSettle();
      final session =
          tester.widget<GameScreen>(find.byType(GameScreen)).session
              as LocalSession;
      expect(MapCode.write(session.config!), code);
      expect(session.view.efficiencies[1].production, 80);
      // Not while the game goes on.
      expect(find.text('Karte teilen'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('can be rolled and exchanged for another', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      await start(tester, size: const Size(400, 1300));
      await tap(tester, find.text('Neues Spiel'));
      await tap(tester, find.text('Klein'));
      await tester.ensureVisible(find.text('Karte für Freunde würfeln'));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text('Karte für Freunde würfeln'));
        await Future<void>.delayed(const Duration(seconds: 2));
      });
      await tester.pumpAndSettle();
      await tap(tester, find.text('Code kopieren'));
      final map = MapCode.read(copied!)!;
      expect((map.width, map.height), (30, 24));
      final shared = <String>[];
      final before = shareText;
      shareText = (text) async => shared.add(text);
      addTearDown(() => shareText = before);
      await tap(tester, find.text('Teilen'));
      expect(shared.single, contains(copied!));
      await tap(tester, find.text('Schließen'));
      expect(find.text('Karte $copied'), findsOneWidget);
      await tap(tester, find.text('Andere Karte'));
      expect(find.text('Karte $copied'), findsNothing);
      expect(find.text('Klein'), findsOneWidget);
    });

    testWidgets('opens from a link and leads back to the start page', (
      tester,
    ) async {
      final code = MapCode.write(
        const GameConfig(seed: 0, width: 30, height: 24, landPercent: 50),
      );
      final store = SaveStore(MemoryStorage());
      await start(tester, store: store);
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      // As Android hands it over.
      navigator.pushNamed('/map/$code').ignore();
      await tester.pumpAndSettle();
      expect(find.byType(NewGameScreen), findsOneWidget);
      await tester.ensureVisible(find.text('Spiel starten'));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text('Spiel starten'));
        await Future<void>.delayed(const Duration(seconds: 2));
      });
      await tester.pumpAndSettle();
      expect(find.byType(GameScreen), findsOneWidget);
      await store.save(
        tester.widget<GameScreen>(find.byType(GameScreen)).session
            as LocalSession,
      );
      // The game was started in real time, so it also ends there.
      await tester.runAsync(() async {
        navigator.pop();
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      expect(find.byType(NewGameScreen), findsNothing);
      // The new game is there without starting the app again.
      expect(find.text('Weiterspielen'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('the career', () {
    LocalSession finished({
      String id = 'one',
      bool won = true,
      GameConfig? config,
      List<ComputerLevel?> computers = const [null, ComputerLevel.hard],
      int production = 50,
      int? gaveUp,
    }) {
      final used =
          config ??
          GameConfig(
            seed: 0,
            width: 30,
            height: 24,
            landPercent: 50,
            efficiencies: [
              const Efficiency(),
              Efficiency(production: production),
            ],
          );
      final state = newGame(used);
      for (final c in state.cities.values) {
        if (c.owner == (won ? 1 : 0)) c.owner = won ? 0 : 1;
      }
      state.players[won ? 1 : 0].alive = false;
      state.winner = won ? 0 : 1;
      final j = LocalSession.start(
        id: id,
        names: ['Anna', 'Computer 2'],
        computers: computers,
        state: state,
        config: used,
      ).toJson();
      if (gaveUp != null) j['gaveUp'] = gaveUp;
      return LocalSession.fromJson(j);
    }

    test('counts games of a single player', () {
      final won = Outcome.of(finished())!;
      expect((won.won, won.rival, won.opponents), (true, Rival.hard, 1));
      expect(Outcome.of(finished(won: false))!.won, isFalse);
      expect(Outcome.of(finished(production: 60))!.rival, Rival.veryHard);
      // Whoever has it played to its end has lost, whatever comes of it.
      final gave = Outcome.of(finished(gaveUp: 7))!;
      expect((gave.won, gave.turns), (false, 7));
      // Several people on one device, or a game that goes on.
      expect(Outcome.of(finished(computers: const [null, null])), isNull);
      expect(
        Outcome.of(newSession(computers: [null, ComputerLevel.easy])),
        isNull,
      );
      final again = Outcome.fromJson(won.toJson());
      expect(again.toJson(), won.toJson());
    });

    test('knows what is new, and every game only once', () async {
      final career = Career(MemoryStorage());
      expect(await career.add(outcome('a', won: false, captured: 2)), {
        Award.firstCity,
      });
      expect(await career.add(outcome('b', rival: Rival.veryHard)), {
        Award.firstWin,
        Award.hardWin,
        Award.veryHardWin,
      });
      expect(await career.add(outcome('b', turns: 5)), isEmpty);
      expect(await career.games(), hasLength(2));
    });

    test('awards need what they say', () {
      expect(
        Award.reachedIn([
          outcome(
            'a',
            won: false,
            rival: Rival.human,
            opponents: 3,
            fields: 4800,
            turns: 9,
            cityLost: 0,
          ),
        ]),
        isEmpty,
      );
      for (final (award, game) in [
        (Award.humanWin, outcome('a', rival: Rival.human)),
        (Award.threeRivals, outcome('a', opponents: 3)),
        (Award.largeMap, outcome('a', fields: 4800)),
        (Award.quickWin, outcome('a', turns: 100)),
        (Award.noCityLost, outcome('a', cityLost: 0)),
      ]) {
        expect(Award.reachedIn([game]), {Award.firstWin, award});
      }
      final rules = [
        for (final r in RuleSet.all) outcome(r.id, rules: r, captured: 30),
      ];
      expect(Award.allRules.progress(rules.take(3)), 3);
      expect(Award.reachedIn(rules), {
        Award.firstCity,
        Award.firstWin,
        Award.allRules,
        Award.hundredCities,
      });
    });

    test('awards for missions follow from their stars', () {
      MissionResult result(
        MissionId id, {
        MissionLevel level = MissionLevel.normal,
        bool all = false,
      }) => MissionResult(
        stars: all ? {for (var i = 0; i < id.mission.stars; i++) i} : {0},
        level: level,
      );
      Set<Award> reached(Map<MissionRef, MissionResult> missions) =>
          Award.reachedIn(const [], missions);

      expect(reached(const {}), isEmpty);
      // Every number that is asked for fits to what there is.
      final everything = {
        for (final id in MissionId.values)
          id: result(id, level: MissionLevel.hard, all: true),
      };
      expect(reached(everything), {
        for (final a in Award.values)
          if (a.isForMissions) a,
      });
      for (final (award, part) in [
        (Award.training, CampaignPart.training),
        (Award.fogWar, CampaignPart.fogWar),
        (Award.highlands, CampaignPart.highlands),
        (Award.stormPetrel, CampaignPart.stormPetrel),
        (Award.allScenarios, CampaignPart.scenarios),
      ]) {
        expect(award.goal, part.missions.length, reason: award.name);
        final won = <MissionRef, MissionResult>{
          for (final id in part.missions) id: result(id),
        };
        expect(reached(won), {
          award,
          if (part != CampaignPart.training) Award.firstMission,
        });
        won[part.missions.last] = MissionResult(failed: 2);
        expect(reached(won), isNot(contains(award)));
        expect(award.progress(const [], won), award.goal - 1);
      }
      expect(
        Award.allCourses.goal,
        MissionId.values.where((id) => id.part.teaches).length,
      );
      // One that is hard is enough for the one award, but not for the other.
      final story = <MissionRef, MissionResult>{
        for (final id in CampaignPart.fogWar.missions)
          id: result(id, level: MissionLevel.hard),
      };
      expect(reached(story), {
        Award.firstMission,
        Award.fogWar,
        Award.hardMission,
        Award.hardCampaign,
      });
      story[CampaignPart.fogWar.missions.first] = result(
        CampaignPart.fogWar.missions.first,
      );
      expect(reached(story), isNot(contains(Award.hardCampaign)));
    });

    test('goes along with a backup', () async {
      final saves = SaveStore(MemoryStorage());
      final online = OnlineStore(MemoryStorage());
      await saves.career.add(outcome('a'));
      final text = await backupOf(saves, online).write();
      final other = SaveStore(MemoryStorage());
      await other.career.add(outcome('b'));
      await backupOf(other, OnlineStore(MemoryStorage())).read(text);
      await backupOf(other, OnlineStore(MemoryStorage())).read(text);
      expect({for (final g in await other.career.games()) g.id}, {'a', 'b'});
      // Backups from before there was a career.
      await backupOf(other, online).read('{"fogfront":1}');
    });

    for (final (size, scale) in sizes) {
      testWidgets('is shown at $size x $scale', (tester) async {
        final store = SaveStore(MemoryStorage());
        // From before games were counted.
        await store.save(finished(id: 'old'));
        await store.career.add(
          outcome('b', won: false, rules: RuleSet.advanced, captured: 12),
        );
        await start(tester, store: store, size: size, textScale: scale);
        // The older game is only counted once the page was open.
        expect(find.text('1 von 22 erreicht'), findsOneWidget);
        await tap(tester, find.text('Bilanz'));
        expect(find.byType(CareerPage), findsOneWidget);
        expect(find.text('1 Sieg, 1 Niederlage'), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        final strip = find.byType(AwardStrip);
        expect(find.text('1 von 22 erreicht'), findsNothing);
        await tap(tester, strip);
        expect(find.text('Erster Sieg'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('12/100'),
          200,
          scrollable: find
              .descendant(
                of: find.descendant(
                  of: find.byType(CareerPage),
                  matching: find.byType(ListView),
                ),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('grows with the end of a game at $size x $scale', (
        tester,
      ) async {
        final store = SaveStore(MemoryStorage());
        await store.save(finished());
        await start(tester, store: store, size: size, textScale: scale);
        await tap(tester, find.text('Anna, Computer 2'));
        await tester.pumpAndSettle();
        expect(find.text('Erster Sieg'), findsOneWidget);
        expect(await store.career.games(), hasLength(1));
        await tap(tester, find.text('Karte teilen'));
        expect(find.text('Code kopieren'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }
  });

  group('the living map', () {
    PlayerView at(int turn, {int player = 0}) {
      final j = newSession().toJson()['state'] as Map<String, dynamic>;
      return viewFor(GameState.fromJson({...j, 'turn': turn}), player);
    }

    const fight = Combat(
      pos: 77,
      attackerOwner: 0,
      attacker: UnitType.army,
      defenderOwner: 1,
      defender: UnitType.army,
      attackerWon: true,
      survivorHp: 1,
    );

    test('shows traces for three turns, and only to who saw the fight', () {
      final traces = Traces()..note(at(5), const [fight]);
      expect(traces.of(at(5)), {77: 1});
      expect(traces.of(at(6))[77], closeTo(2 / 3, 0.01));
      expect(traces.of(at(7))[77], closeTo(1 / 3, 0.01));
      expect(traces.of(at(8)), isEmpty);
      expect(traces.of(at(5, player: 1)), isEmpty);
      traces.note(at(6), const [
        CityAttacked(9, 0, UnitType.army, null, CityAttackResult.repelled),
      ]);
      expect(traces.of(at(6)).keys, [77]);
    });

    test('cities grow with what they get done', () {
      expect(CitySize.of(20), CitySize.small);
      expect(CitySize.of(100), CitySize.normal);
      expect(CitySize.of(110), CitySize.large);
    });

    testWidgets('water moves until nobody looks, or it is switched off', (
      tester,
    ) async {
      final store = SaveStore(MemoryStorage());
      await store.save(newSession());
      await start(tester, store: store);
      await tap(tester, find.textContaining('Anna').last);
      await tap(tester, find.text('Zug beginnen'));
      double time() => tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((p) => p.painter)
          .whereType<WaterPainter>()
          .single
          .time
          .value;
      Future<bool> moves() async {
        final before = time();
        await tester.pump(const Duration(seconds: 1));
        return time() > before;
      }

      expect(await moves(), isTrue);
      settings.toggle(Setting.liveMap);
      await tester.pump();
      expect(await moves(), isFalse);
      settings.toggle(Setting.liveMap);
      await tester.pump();
      expect(await moves(), isTrue);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      expect(await moves(), isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(await moves(), isTrue);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('smoke curls, on land, at sea and in cities', (tester) async {
      Future<List<int>> at(double time) async {
        final recorder = PictureRecorder();
        paintSmoke(
          Canvas(recorder),
          const Rect.fromLTWH(0, 0, 40, 40),
          1,
          time,
        );
        final image = recorder.endRecording().toImageSync(40, 40);
        final data = await image.toByteData();
        return data!.buffer.asUint8List();
      }

      await tester.runAsync(() async {
        expect(await at(0), await at(0));
        expect(await at(0), isNot(await at(0.5)));
      });
    });

    testWidgets('water stands still while the phone saves power', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('fogfront/power'),
        (_) async => true,
      );
      expect(await isSavingPower(), isTrue);
      debugDefaultTargetPlatformOverride = null;
    });
  });

  test('the map marks fights from the report', () async {
    final j = newSession().toJson();
    j['pending'] = [
      [
        const Combat(
          pos: 77,
          attackerOwner: 1,
          attacker: UnitType.army,
          defenderOwner: 0,
          defender: UnitType.army,
          attackerWon: true,
          survivorHp: 1,
        ).toJson(),
      ],
      <dynamic>[],
    ];
    final session = LocalSession.fromJson(j);
    final controller = GameController(session);
    addTearDown(controller.dispose);
    await session.unlock();
    expect(controller.traces, {77: 1});
  });
}
