import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:empire_ai/empire_ai.dart';
import 'package:empire_app/frame.dart';
import 'package:empire_app/l10n/app_localizations.dart';
import 'package:empire_app/main.dart';
import 'package:empire_app/map/camera.dart';
import 'package:empire_app/online/link_screen.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/online/work_share.dart';
import 'package:empire_app/screens/campaign_screen.dart';
import 'package:empire_app/screens/draft_view.dart';
import 'package:empire_app/screens/editor_screen.dart';
import 'package:empire_app/screens/game_screen.dart';
import 'package:empire_app/screens/mission_scenery.dart';
import 'package:empire_app/session/backup.dart';
import 'package:empire_app/session/campaign.dart';
import 'package:empire_app/session/career.dart';
import 'package:empire_app/session/game_session.dart';
import 'package:empire_app/session/new_session.dart';
import 'package:empire_app/session/picture.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_app/session/workshop.dart';
import 'package:empire_app/texts.dart';
import 'package:empire_core/empire_core.dart';
import 'package:empire_protocol/client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

Draft copyOf(MissionId id) => Draft.of(
  id,
  name: id.name,
  before: 'Vorher „so“',
  after: '',
  sides: const ['Wir', 'Sie'],
);

/// Two islands, each with a city, and a free one between them.
Draft islands() {
  final d = Draft(width: 20, height: 12, name: 'Inseln');
  for (var y = 3; y < 9; y++) {
    for (final x in [2, 3, 4, 5, 9, 10, 14, 15, 16, 17]) {
      d.paint((x, y), Draft.land);
    }
  }
  d
    ..paint((5, 5), '0')
    ..paint((10, 6), '*')
    ..paint((14, 5), '1')
    ..goal = const Conquer([(14, 5)]);
  return d;
}

Object? json(Object? value) => jsonDecode(jsonEncode(value));

void main() {
  test('a drawn map keeps the capitals that were chosen', () {
    final d = Draft(
      width: 12,
      height: 10,
      rules: RuleSet.standard.withOptions(const {RuleOption.capital}),
    );
    for (final f in d.cells.indexed) {
      d.cells[f.$1] = Draft.land;
    }
    d
      ..paint((0, 0), '0')
      ..paint((3, 0), '0')
      ..paint((9, 9), '1')
      ..capitals.add((3, 0));
    final back = Draft.fromJson(d.toJson());
    expect(back.capitals, {(3, 0)});
    expect(back.begin(1).players.map((p) => p.capital), [3, 9 * 12 + 9]);
    // A game without any choice takes the safest.
    final free = back.copy()..capitals.clear();
    expect(free.begin(1).players.first.capital, 0);
    // Whoever gets the city does not get it as their capital.
    back
      ..paint((3, 0), '1')
      ..tidy();
    expect(back.capitals, isEmpty);
  });

  final de = lookupAppLocalizations(const Locale('de'));
  final en = lookupAppLocalizations(const Locale('en'));

  test('a rolled map can be played at once, also as a scenario', () {
    final draft = Draft.rolled(
      GameConfig(
        seed: 4,
        players: 2,
        width: 30,
        height: 24,
        landPercent: 35,
        rules: RuleSet.advanced,
      ),
    );
    expect(draft.problems(WorkKind.map), isEmpty);
    expect(draft.problems(WorkKind.scenario), isEmpty);
  });

  group('a copy of a mission', () {
    for (final id in MissionId.values) {
      test('${id.name} begins exactly like the original', () {
        final draft = copyOf(id);
        final again = Draft.fromJson(
          json(draft.toJson())! as Map<String, dynamic>,
        );
        expect(json(again.toJson()), json(draft.toJson()));
        final (own, ownTags) = OwnMission(again).mission.begin(5);
        final (state, tags) = id.mission.begin(5);
        expect(json(own.toJson()), json(state.toJson()));
        expect(ownTags, tags);
        expect(again.problems(WorkKind.scenario), isEmpty);
        expect(again.players, 2);
        for (final l in [de, en]) {
          final texts = l.missionText(OwnMission(again));
          expect(texts.goal, isNot(contains('?')));
          expect(texts.bonuses, hasLength(id.mission.bonuses.length));
        }
      });
    }
  });

  group('drawing', () {
    test('drops whoever cannot stand there any more', () {
      final d = islands();
      expect(d.canPlace(0, UnitType.army, (3, 4)), isTrue);
      expect(d.canPlace(0, UnitType.army, (0, 0)), isFalse);
      expect(d.canPlace(0, UnitType.destroyer, (0, 0)), isTrue);
      // Only in one's own city, and ships only by the sea.
      expect(d.canPlace(0, UnitType.destroyer, (5, 5)), isTrue);
      expect(d.canPlace(1, UnitType.army, (5, 5)), isFalse);
      expect(d.canPlace(0, UnitType.bomber, (5, 5)), isFalse);
      d.units.addAll(const [
        Setup(0, UnitType.army, (3, 4)),
        Setup(0, UnitType.army, (5, 5)),
        Setup(0, UnitType.army, (5, 5)),
        Setup(1, UnitType.transport, (12, 5), cargo: UnitType.army, count: 9),
      ]);
      expect(d.canPlace(0, UnitType.army, (3, 4)), isFalse);
      expect(d.tidy(), 0);
      expect(d.units.last.count, 6, reason: 'no more fit on board');
      d.paint((3, 4), Draft.sea);
      expect(d.tidy(), 1);
      d.paint((5, 5), '1');
      expect(d.tidy(), 2);
    });

    test('a city that goes takes everything with it', () {
      final d = islands()
        ..names[(14, 5)] = 'Ostheim'
        ..bonuses.add(const Owns((10, 6), (14, 5)));
      expect(de.goalText(d), 'Erobere Ostheim.');
      d
        ..paint((14, 5), Draft.land)
        ..tidy();
      expect(d.names, isEmpty);
      expect((d.goal as Conquer).cities, isEmpty);
      expect((d.bonuses.single as Owns).second, isNull);
      expect(
        d.problems(WorkKind.scenario).map((p) => p.kind),
        containsAll([ProblemKind.nobody, ProblemKind.goalCities]),
      );
    });

    test('other rules leave out what they do not know', () {
      final d = copyOf(MissionId.oilRush);
      expect(d.resources, isNotEmpty);
      d.rules = RuleSet.standard;
      expect(d.tidy(), greaterThan(0));
      expect(d.resources, isEmpty);
      expect(d.supply, 0);
      d.begin(1);
    });

    test('a new size moves everything along', () {
      final d = islands()
        ..names[(5, 5)] = 'Westheim'
        ..units.add(const Setup(0, UnitType.army, (3, 4)))
        ..resize(left: 3, top: 2, right: -4, bottom: 1);
      expect((d.width, d.height), (19, 15));
      expect(d.cells, hasLength(19 * 15));
      expect(d.names, {(8, 7): 'Westheim'});
      expect(d.units.single.field, (6, 6));
      expect((d.goal as Conquer).cities, [(17, 7)]);
      d.resize(right: -3);
      expect((d.goal as Conquer).cities, isEmpty);
      expect(d.cities, hasLength(2));
    });
  });

  test('a goal has to make sense', () {
    void expectProblem(void Function(Draft) change, ProblemKind? kind) {
      final d = islands();
      change(d);
      expect(d.problems(WorkKind.scenario).map((p) => p.kind), [?kind]);
      for (final p in d.problems(WorkKind.scenario)) {
        expect(de.problem(p), isNotEmpty);
      }
    }

    expectProblem((_) {}, null);
    expectProblem((d) => d.goal = const Conquer([(5, 5)]), .goalCities);
    expectProblem((d) => d.goal = const Defend((5, 5)), null);
    expectProblem((d) => d.goal = const Defend((14, 5)), .goalOwnCity);
    expectProblem((d) {
      d
        ..goal = const Defend((5, 5))
        ..rounds = null;
    }, .goalNeedsTime);
    expectProblem((d) => d.goal = const Raze((14, 5)), null);
    expectProblem((d) => d.goal = const Raze((10, 6)), .goalEnemyCity);
    expectProblem((d) => d.goal = const Ashore((0, 0), 2), .goalCity);
    expectProblem((d) => d.goal = const Sink(), .goalTargets);
    expectProblem((d) => d.goal = const Own(3), null);
    expectProblem((d) => d.goal = const Own(4), .goalCount);
    expectProblem((d) => d.goal = const Own(1), .goalCount);
    expectProblem((d) => d.goal = const Have(UnitType.army, 3), null);
    expectProblem((d) => d.goal = const Have(UnitType.tank, 3), .goalType);
    expectProblem((d) => d.bonuses.add(const Keep()), .bonusKeep);
    expectProblem((d) => d.bonuses.add(const Hunt()), .bonusHunt);
    expectProblem((d) => d.bonuses.add(const Within(60)), .bonusWithin);
    expectProblem((d) => d.paint((2, 3), '2'), .tooMany);
  });

  group('passing on', () {
    test('works as a file and as a text', () {
      final work = OwnWork(
        WorkKind.campaign,
        name: 'Zwei „Inseln“',
        drafts: [islands(), copyOf(MissionId.lastKeep)],
      )..intro = 'Ä\nö';
      expect(json(OwnWork.read(work.toFile()).toJson()), json(work.toJson()));
      final code = work.toCode();
      // Messengers may break lines and put words around it.
      final sent =
          'Schau mal:\n${code.substring(0, 50)}\n${code.substring(50)}\n';
      expect(json(OwnWork.read(sent).toJson()), json(work.toJson()));
    });

    test('anything else is turned down', () {
      final work = OwnWork(WorkKind.scenario, drafts: [islands()]);
      for (final text in [
        '',
        'Hallo',
        '{}',
        '[]',
        '{"fogfront":1}',
        'FOGFRONT:abc',
        'FOGFRONT:${'x' * 77}',
        work.toFile().substring(0, 300),
      ]) {
        expect(() => OwnWork.read(text), throwsFormatException, reason: text);
      }
      void broken(void Function(Map<String, dynamic> draft) change) {
        final data = jsonDecode(work.toFile()) as Map<String, dynamic>;
        change((data['drafts'] as List).single as Map<String, dynamic>);
        expect(() => OwnWork.read(jsonEncode(data)), throwsFormatException);
      }

      broken((d) => d['width'] = 100000);
      broken((d) => d['width'] = 21);
      broken((d) => d['map'] = '999999999#');
      broken((d) => d['map'] = '240!');
      broken((d) => d['id'] = '../../x');
      broken((d) => d['rules'] = 'nonsense');
      broken(
        (d) => d['goal'] = {
          'kind': 'conquer',
          'cities': [
            [99, 1],
          ],
        },
      );
      broken(
        (d) => d['names'] = [
          [
            [1, 1],
            5,
          ],
        ],
      );
      broken((d) {
        d['units'] = [
          {
            'owner': 7,
            'type': 'army',
            'at': [3, 4],
          },
        ];
      });
    });

    test('damaged files never do more than fail', () {
      final dice = Random(3);
      final text = OwnWork(
        WorkKind.scenario,
        drafts: [copyOf(MissionId.gusher)],
      ).toFile();
      for (var i = 0; i < 400; i++) {
        final at = dice.nextInt(text.length);
        final broken =
            text.substring(0, at) +
            String.fromCharCode(32 + dice.nextInt(94)) +
            text.substring(at + 1);
        try {
          final work = OwnWork.read(broken);
          if (work.draft.problems(WorkKind.scenario).isEmpty) {
            work.missions.single.mission.begin(1);
          }
        } on FormatException {
          continue;
        }
      }
    });
  });

  group('a map for ordinary games', () {
    test('is played by computers under all rules', () {
      final all = [
        ...RuleSet.all,
        RuleSet.expertWith({...RuleOption.values}),
      ];
      for (final (i, rules) in all.indexed) {
        final draft = Draft.rolled(
          GameConfig(
            seed: 4 + i,
            players: 2 + i % 3,
            width: 36,
            height: 28,
            landPercent: 40,
            rules: rules,
          ),
        );
        expect(draft.players, 2 + i % 3);
        expect(draft.problems(WorkKind.map), isEmpty);
        final again = Draft.fromJson(
          json(draft.toJson())! as Map<String, dynamic>,
        );
        final first = again.begin(1);
        expect(first.players, hasLength(draft.players));
        final state = playOn((
          state: first,
          level: ComputerLevel.normal,
          rounds: 12,
        ));
        expect(state.turn, greaterThan(10));
      }
    });

    test('keeps its names and starts again, but earns no medals', () async {
      final map = islands()..names[(5, 5)] = 'Westheim';
      final session = startOwnMap(
        map,
        names: const ['Anna', 'Computer'],
        computers: const [null, ComputerLevel.easy],
        efficiencies: const [Efficiency(production: 80), Efficiency()],
      );
      final again = LocalSession.fromJson(
        json(session.toJson())! as Map<String, dynamic>,
      );
      expect(again.places![5 * 20 + 5], 'Westheim');
      expect(again.map!.id, map.id);
      expect(again.view.efficiencies.first.production, 80);
      await again.unlock();
      await again.send(const Resign());
      expect(again.isOver, isTrue);
      expect(Outcome.of(again), isNull);
    });
  });

  group('the workshop', () {
    late SaveStore store;
    setUp(() => store = SaveStore(MemoryStorage()));

    test('keeps both if something of the same origin comes in', () async {
      final work = OwnWork(WorkKind.scenario, drafts: [islands()]);
      await store.workshop.add(work);
      work.draft.name = 'Anders';
      final second = await store.workshop.add(OwnWork.read(work.toCode()));
      expect(second.id, isNot(work.id));
      expect(second.draft.id, isNot(work.draft.id));
      expect(await store.workshop.list(), hasLength(2));
    });

    test('is part of the backup, and the newer one stays', () async {
      final online = OnlineStore(MemoryStorage());
      final work = OwnWork(WorkKind.map, drafts: [islands()]);
      await store.workshop.save(work);
      final backup = await backupOf(store, online).write();
      final other = SaveStore(MemoryStorage());
      await backupOf(other, online).read(backup);
      expect((await other.workshop.list()).single.title, 'Inseln');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      work.draft.name = 'Neuer';
      await other.workshop.save(work);
      await backupOf(other, online).read(backup);
      expect((await other.workshop.list()).single.title, 'Neuer');
    });

    test('stars are kept apart from those of the game', () async {
      final work = OwnWork(
        WorkKind.campaign,
        drafts: [islands(), islands(), islands()],
      );
      final [first, second, third] = work.missions;
      final run = MissionRun(first, MissionLevel.normal, const {});
      final (state, _) = first.mission.begin(1);
      state.cities[first.mission.posOf((14, 5))]!.owner = 0;
      run.judge(state);
      expect(run.won, isTrue);
      await store.campaign.add(run);
      var results = await store.campaign.results();
      expect(results[first]!.won, isTrue);
      expect(Campaign.isNext(work.missions, 1, results), isTrue);
      expect(Campaign.isNext(work.missions, 2, results), isFalse);
      expect(results[second], isNull);
      expect(results[third], isNull);
      // Also after it went through a file.
      final other = SaveStore(MemoryStorage());
      await other.campaign.import(await store.campaign.export());
      expect((await other.campaign.results())[first]!.won, isTrue);
      await store.campaign.forget([first]);
      results = await store.campaign.results();
      expect(results, isEmpty);
    });

    test('a game goes on after its scenario is gone', () async {
      final work = OwnWork(WorkKind.scenario, drafts: [islands()]);
      await store.workshop.save(work);
      final session = beginMission(work.missions.single, MissionLevel.hard);
      await store.save(session);
      await store.workshop.delete(work.id);
      final info = (await store.list()).single;
      expect(info.own, 'Inseln');
      expect(info.mission, isNull);
      final again = (await store.load(info.id))!;
      expect(again.names, ['Halmar', 'Varn']);
      expect(again.mission!.id, work.missions.single);
      expect(again.mission!.rounds, 48);
      expect(again.goals, {5 * 20 + 14});
    });
  });

  group('by link', () {
    late SaveStore store;
    late OnlineStore online;
    late Map<String, Object?> Function(String action) answer;
    late List<(String, Map<String, dynamic>)> requests;
    final server = Uri.parse('http://desk/');
    const code = 'ABCDEFGH2345';

    setUp(() {
      requests = [];
      openApi = (server) => ServerApi(
        server,
        client: MockClient((request) async {
          final action = request.url.pathSegments.last;
          requests.add((
            action,
            jsonDecode(request.body) as Map<String, dynamic>,
          ));
          final body = answer(action);
          return http.Response.bytes(
            utf8.encode(jsonEncode(body)),
            body.containsKey('error') ? 400 : 200,
          );
        }),
      );
      answer = (action) => switch (action) {
        'info' => {'password': false},
        'publish' => {'code': code},
        _ => {'ok': true},
      };
    });

    Future<void> open(
      WidgetTester tester, {
      String? link,
      Size size = const Size(400, 1400),
      double textScale = 1,
    }) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        EmpireApp(
          store: store,
          online: online,
          navigator: navigator,
          locale: const Locale('de'),
        ),
      );
      await tester.pumpAndSettle();
      if (link != null) {
        unawaited(navigator.currentState!.push(linkRoute(link, online)!));
        await tester.pumpAndSettle();
      }
    }

    void begin() {
      final storage = MemoryStorage();
      store = SaveStore(storage);
      online = OnlineStore(storage);
    }

    Future<void> tap(WidgetTester tester, Finder what) async {
      await tester.ensureVisible(what.first);
      await tester.pumpAndSettle();
      await tester.tap(what.first);
      await tester.pumpAndSettle();
    }

    Future<void> openOwn(WidgetTester tester) async {
      await tap(tester, find.text('Missionen'));
      await tap(tester, find.text('Eigene'));
    }

    for (final (size, scale) in const [
      (Size(400, 1400), 1.0),
      (Size(320, 1400), 1.6),
      (Size(860, 1000), 1.0),
    ]) {
      testWidgets('a work is published, changed and taken back at $size', (
        tester,
      ) async {
        begin();
        await online.remember(server, 'Anna');
        final work = OwnWork(WorkKind.map, drafts: [islands()]);
        await store.workshop.save(work);
        await open(tester, size: size, textScale: scale);
        await openOwn(tester);
        await tap(tester, find.byType(PopupMenuButton<VoidCallback>));
        await tap(tester, find.text('Weitergeben'));
        await tap(tester, find.text('Link und QR-Code'));
        // The answer gets lost, and the next attempt uses the same key.
        final before = answer;
        answer = (action) =>
            action == 'publish' ? {'error': 'internal'} : before(action);
        await tap(tester, find.text('Link erstellen'));
        expect(find.byType(QrView), findsNothing);
        answer = before;
        await tester.pump(const Duration(seconds: 10));
        await tester.pumpAndSettle();
        await tap(tester, find.text('Link erstellen'));
        expect(find.text('http://desk/#/work/$code'), findsOneWidget);
        expect(find.byType(QrView), findsOneWidget);
        expect(tester.takeException(), isNull);
        final sent = [
          for (final (action, body) in requests)
            if (action == 'publish') body,
        ];
        expect(sent, hasLength(2));
        expect(sent.first['key'], sent.last['key']);
        expect(isWork(sent.last['work']), isTrue);
        // The key is nothing for others.
        expect(
          jsonEncode(sent.last['work']),
          isNot(contains(sent.last['key'])),
        );
        expect(find.text('Neue Fassung hochladen'), findsNothing);

        final shared = <String>[];
        shareText = (text) async => shared.add(text);
        await tap(tester, find.text('Teilen'));
        expect(shared.single, contains('„Inseln“'));
        expect(WorkLink.parse(shared.single)!.code, code);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        final changed = (await store.workshop.list()).single
          ..draft.name = 'Neue Inseln';
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await store.workshop.save(changed);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await openOwn(tester);
        await tap(tester, find.byType(PopupMenuButton<VoidCallback>));
        await tap(tester, find.text('Weitergeben'));
        await tap(tester, find.text('Link und QR-Code'));
        await tap(tester, find.text('Neue Fassung hochladen'));
        expect(requests.last.$2['key'], sent.first['key']);
        expect(find.text('Neue Fassung hochladen'), findsNothing);
        expect(find.text('http://desk/#/work/$code'), findsOneWidget);

        await tester.pump(const Duration(seconds: 10));
        await tester.pumpAndSettle();
        await tap(tester, find.text('Link löschen'));
        await tap(tester, find.widgetWithText(FilledButton, 'Link löschen'));
        expect(requests.last.$1, 'unpublish');
        expect(find.text('Link erstellen'), findsOneWidget);
        expect(await store.workshop.published(work.id), isNull);
        expect(tester.takeException(), isNull);
      }, variant: TargetPlatformVariant.only(TargetPlatform.android));
    }

    testWidgets('a link is opened, known again and replaced', (tester) async {
      begin();
      final work = OwnWork(WorkKind.scenario, drafts: [islands()]);
      answer = (action) => {'work': work.toShared()};
      await open(tester, link: 'http://desk/#/work/$code');
      expect(find.text('Inseln'), findsOneWidget);
      expect(find.text('Weitergegeben über desk'), findsOneWidget);
      await tap(tester, find.text('Zu meinen hinzufügen'));
      // It shows where it went.
      expect(find.byType(CampaignsScreen), findsOneWidget);
      expect(find.text('Inseln'), findsOneWidget);
      expect((await store.workshop.list()).single.id, work.id);

      await open(
        tester,
        link: 'fogfront://open/work/$code?server=http://desk/',
      );
      expect(find.text('Genau das hast du schon.'), findsOneWidget);
      work.draft
        ..name = 'Andere'
        ..goal = const Conquer([(10, 6)]);
      await open(tester, link: 'http://desk/#/work/$code');
      await tap(tester, find.text('Beide behalten'));
      expect(await store.workshop.list(), hasLength(2));
      await open(tester, link: 'http://desk/#/work/$code');
      await tap(tester, find.text('Durch diese ersetzen'));
      expect(await store.workshop.list(), hasLength(2));
      expect((await store.workshop.load(work.id))!.title, 'Andere');
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('what is wrong with a link is told', (tester) async {
      for (final (reply, text) in [
        ({'error': 'unknownWork'}, 'Diesen Link gibt es nicht mehr.'),
        ({'error': 'blocked'}, 'Dieser Inhalt wurde gemeldet'),
        (
          {
            'work': {'kind': 'map'},
          },
          'Darin steckt keine Karte',
        ),
      ]) {
        begin();
        answer = (_) => reply;
        await open(tester, link: 'http://desk/#/work/$code');
        expect(find.textContaining(text), findsOneWidget);
        expect(find.text('Noch einmal versuchen'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a work can be reported', (tester) async {
      begin();
      final work = OwnWork(WorkKind.map, drafts: [islands()]);
      answer = (action) =>
          action == 'work' ? {'work': work.toShared()} : {'ok': true};
      await open(tester, link: 'http://desk/#/work/$code');
      await tap(tester, find.text('Inhalt melden'));
      await tap(tester, find.widgetWithText(FilledButton, 'Melden'));
      expect(requests.last.$1, 'report');
      expect(requests.last.$2['code'], code);
      expect(await store.workshop.list(), isEmpty);
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('a pasted link is opened, too', (tester) async {
      begin();
      final work = OwnWork(WorkKind.map, drafts: [islands()]);
      answer = (action) => {'work': work.toShared()};
      await open(tester);
      await openOwn(tester);
      await tap(tester, find.text('Einlesen'));
      await tester.enterText(
        find.byType(TextField),
        '„Inseln“ für Fogfront: http://desk/#/work/$code',
      );
      await tester.pumpAndSettle();
      await tap(tester, find.widgetWithText(FilledButton, 'Übernehmen'));
      expect(find.byType(WorkScreen), findsOneWidget);
      expect(find.text('Inseln'), findsOneWidget);
    });

    testWidgets('deleting a work deletes its link', (tester) async {
      begin();
      final work = OwnWork(WorkKind.map, drafts: [islands()]);
      await store.workshop.save(work);
      await store.workshop.setPublished(
        work.id,
        Published(server, 'k' * 32, code: code, at: work.changed),
      );
      answer = (_) => {'error': 'internal'};
      await open(tester);
      await openOwn(tester);
      await tap(tester, find.byType(PopupMenuButton<VoidCallback>));
      await tap(tester, find.text('Löschen'));
      expect(find.textContaining('Der Link dazu'), findsOneWidget);
      await tap(tester, find.widgetWithText(FilledButton, 'Löschen'));
      expect(find.textContaining('ließ sich nicht löschen'), findsOneWidget);
      await tap(tester, find.text('Abbrechen'));
      expect(await store.workshop.list(), hasLength(1));
      answer = (_) => {'ok': true};
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      await tap(tester, find.byType(PopupMenuButton<VoidCallback>));
      await tap(tester, find.text('Löschen'));
      await tap(tester, find.widgetWithText(FilledButton, 'Löschen'));
      expect(requests.last.$1, 'unpublish');
      expect(await store.workshop.list(), isEmpty);
      expect(await store.workshop.allPublished(), isEmpty);
    });

    test('the key to a link is in the backup', () async {
      begin();
      final at = DateTime.fromMillisecondsSinceEpoch(5000);
      await store.workshop.setPublished(
        'abcdefgh',
        Published(server, 'k' * 32, code: code, at: at),
      );
      final backup = await backupOf(store, online).write();
      final other = SaveStore(MemoryStorage());
      await backupOf(other, OnlineStore(MemoryStorage())).read(backup);
      final again = (await other.workshop.published('abcdefgh'))!;
      expect((again.key, again.code, again.at), ('k' * 32, code, at));
    });
  });

  group('a picture', () {
    test('is suggested, always the same for the same draft', () {
      final d = islands();
      final first = Picture.suggest(d);
      expect(Picture.suggest(d).toJson(), first.toJson());
      expect(Picture.fromJson(first.toJson()).toJson(), first.toJson());
      expect(copyOf(MissionId.petrel).shown.like, MissionId.petrel);
    });

    testWidgets('can be painted with everything there is', (tester) async {
      final dice = Random(1);
      T any<T>(List<T> of) => of[dice.nextInt(of.length)];
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            children: [
              for (var i = 0; i < 160; i++)
                SizedBox(
                  width: 80,
                  height: 30,
                  child: PictureView(
                    Picture(
                      time: PictureTime.values[i % 4],
                      place: PicturePlace.values[i % 8],
                      sky: any(PictureSky.values),
                      extras: {
                        any(PictureExtra.values),
                        any(PictureExtra.values),
                      },
                      front: UnitType.values[i % UnitType.values.length],
                      back: any(UnitType.values),
                      seed: i,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('on screen', () {
    late SaveStore store;
    setUp(() => store = SaveStore(MemoryStorage()));

    Future<void> openOwn(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(400, 860)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        EmpireApp(
          store: store,
          online: OnlineStore(MemoryStorage()),
          locale: const Locale('de'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Missionen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eigene'));
      await tester.pumpAndSettle();
    }

    Future<void> press(WidgetTester tester, Finder what) async {
      if (what.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          what,
          120,
          scrollable: find
              .descendant(
                of: find.byType(ListView).last,
                matching: find.byType(Scrollable),
              )
              .first,
        );
      }
      await tester.ensureVisible(what.first);
      await tester.pumpAndSettle();
      await tester.tap(what.first);
      await tester.pumpAndSettle();
    }

    MapCamera cameraOf(WidgetTester tester) => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((p) => p.painter)
        .whereType<DraftPainter>()
        .single
        .camera;

    Offset placeOf(WidgetTester tester, Field f) {
      final map = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is DraftPainter,
      );
      return tester.getTopLeft(map) +
          cameraOf(tester).toScreen(f.$1 + 0.5, f.$2 + 0.5);
    }

    testWidgets('a map is played online from its menu', (tester) async {
      await store.workshop.save(OwnWork(WorkKind.map, drafts: [islands()]));
      await openOwn(tester);
      await press(tester, find.byType(PopupMenuButton<VoidCallback>));
      await press(tester, find.text('Online spielen'));
      expect(find.text('Online-Partie erstellen'), findsOneWidget);
      expect(find.text('Inseln'), findsOneWidget);
      expect(find.textContaining('Du spielst die Farbe'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a scenario cannot be played online', (tester) async {
      await store.workshop.save(
        OwnWork(WorkKind.scenario, drafts: [islands()]),
      );
      await openOwn(tester);
      await press(tester, find.byType(PopupMenuButton<VoidCallback>));
      expect(find.text('Online spielen'), findsNothing);
    });

    testWidgets('a scenario is drawn, tried out and played', (tester) async {
      await openOwn(tester);
      expect(find.textContaining('Noch nichts da'), findsOneWidget);
      await press(tester, find.text('Neu'));
      await press(tester, find.text('Szenario'));
      await tester.enterText(find.byType(TextField).first, 'Mein Anfang');
      await press(tester, find.text('Leeres Meer'));
      await press(tester, find.text('Anlegen'));
      expect(find.byType(EditorScreen), findsOneWidget);
      final camera = cameraOf(tester);
      final (cx, cy) = (camera.center.dx.floor(), camera.center.dy.floor());

      // It begins with the brush; a stroke becomes land.
      final stroke = await tester.startGesture(placeOf(tester, (cx - 3, cy)));
      await tester.pump(const Duration(milliseconds: 500));
      for (var i = 1; i <= 6; i++) {
        await stroke.moveTo(placeOf(tester, (cx - 3 + i, cy)));
        await tester.pump(const Duration(milliseconds: 20));
      }
      await stroke.up();
      await tester.pumpAndSettle();
      Future<OwnWork> saved() async {
        await tester.pump(const Duration(seconds: 1));
        return (await store.workshop.list()).single;
      }

      var draft = (await saved()).draft;
      expect([
        for (var x = cx - 3; x <= cx + 3; x++) draft[(x, cy)],
      ], everyElement(Draft.land));

      await press(tester, find.byIcon(Icons.play_arrow));
      expect(find.text('Du hast weder Stadt noch Einheit.'), findsOneWidget);
      await press(tester, find.text('Schließen'));

      await press(tester, find.text('Stadt'));
      await press(tester, find.text('Du'));
      await tester.tapAt(placeOf(tester, (cx - 2, cy)));
      await tester.pump(const Duration(milliseconds: 400));
      await press(tester, find.text('Gegner'));
      await tester.tapAt(placeOf(tester, (cx + 2, cy)));
      await tester.pump(const Duration(milliseconds: 400));
      // A second tap opens it, and it becomes the goal.
      await tester.tapAt(placeOf(tester, (cx + 2, cy)));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Ostheim');
      await press(tester, find.text('Gehört zum Ziel'));
      await tester.tapAt(const Offset(200, 40));
      await tester.pumpAndSettle();
      await press(tester, find.text('Einheit'));
      await tester.tapAt(placeOf(tester, (cx, cy)));
      await tester.pumpAndSettle();
      draft = (await saved()).draft;
      expect(draft.names[(cx + 2, cy)], 'Ostheim');
      expect((draft.goal as Conquer).cities, [(cx + 2, cy)]);
      expect(draft.units.single.type, UnitType.army);

      // Taken back and done again.
      await press(tester, find.byIcon(Icons.undo));
      expect((await saved()).draft.units, isEmpty);
      await press(tester, find.byIcon(Icons.redo));
      expect((await saved()).draft.units, hasLength(1));

      await press(tester, find.byIcon(Icons.play_arrow));
      expect(find.byType(GameScreen), findsOneWidget);
      expect(await store.list(), isEmpty, reason: 'only tried out');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Mein Anfang'), findsOneWidget);
      await press(tester, find.text('Mein Anfang'));
      expect(find.text('Erobere Ostheim.'), findsOneWidget);
      await press(tester, find.text('Mission beginnen'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(GameScreen), findsOneWidget);
      final session =
          tester.widget<GameScreen>(find.byType(GameScreen)).session
              as LocalSession;
      expect(session.mission!.mission.names.values, contains('Ostheim'));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('two fingers move the map without drawing', (tester) async {
      final work = OwnWork(WorkKind.map, drafts: [islands()]);
      await store.workshop.save(work);
      await openOwn(tester);
      await press(tester, find.byIcon(Icons.edit));
      await press(tester, find.text('Gelände'));
      final before = jsonEncode(work.draft.cells);
      final a = await tester.startGesture(placeOf(tester, (7, 6)), pointer: 7);
      await a.moveBy(const Offset(30, 0));
      await tester.pump(const Duration(milliseconds: 50));
      final b = await tester.startGesture(placeOf(tester, (12, 6)), pointer: 8);
      await a.moveBy(const Offset(40, 0));
      await b.moveBy(const Offset(40, 0));
      await tester.pump();
      await b.up();
      await a.moveBy(const Offset(40, 0));
      await tester.pump();
      await a.up();
      await tester.pump(const Duration(seconds: 2));
      final now = (await store.workshop.list()).single.draft;
      expect(jsonEncode(now.cells), before);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('an own campaign leads from one to the next', (tester) async {
      final work = OwnWork(
        WorkKind.campaign,
        name: 'Zwei Inseln',
        drafts: [islands()..name = 'Eins', islands()..name = 'Zwei'],
      )..intro = 'Es war einmal.';
      await store.workshop.save(work);
      await openOwn(tester);
      await press(tester, find.text('Zwei Inseln'));
      expect(find.text('Es war einmal.'), findsOneWidget);
      expect(find.text('Noch verschlossen'), findsOneWidget);
      await press(tester, find.text('Eins'));
      await press(tester, find.text('Mission beginnen'));
      await tester.pump(const Duration(seconds: 2));
      final session =
          tester.widget<GameScreen>(find.byType(GameScreen)).session
              as LocalSession;
      expect(session.mission!.id, work.missions.first);
      await tester.runAsync(() async {
        session.mission!.gaveUp = false;
        await session.send(const Resign());
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
      expect(find.text('Auftrag gescheitert'), findsOneWidget);
      final results = await store.campaign.results();
      expect(results[work.missions.first]!.failed, 1);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('a map is set up and played by three', (tester) async {
      final d = islands()..paint((10, 6), '2');
      await store.workshop.save(OwnWork(WorkKind.map, drafts: [d]));
      await openOwn(tester);
      await press(tester, find.text('Inseln'));
      expect(find.text('Neues Spiel'), findsOneWidget);
      expect(find.textContaining('3 Spieler'), findsOneWidget);
      await press(tester, find.text('Spiel starten'));
      await tester.pump(const Duration(seconds: 2));
      final session =
          tester.widget<GameScreen>(find.byType(GameScreen)).session
              as LocalSession;
      expect(session.names, hasLength(3));
      expect(session.map!.id, d.id);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('comes in as a text and goes again', (tester) async {
      final code = OwnWork(WorkKind.scenario, drafts: [islands()]).toCode();
      await openOwn(tester);
      await press(tester, find.text('Einlesen'));
      await tester.enterText(find.byType(TextField), 'Unsinn');
      await press(tester, find.text('Übernehmen'));
      expect(find.textContaining('Darin steckt keine Karte'), findsOneWidget);
      await press(tester, find.text('Einlesen'));
      await tester.enterText(find.byType(TextField), code);
      await press(tester, find.text('Übernehmen'));
      expect(find.text('Inseln'), findsOneWidget);
      expect(await store.workshop.list(), hasLength(1));
      await press(tester, find.byType(PopupMenuButton<VoidCallback>));
      await press(tester, find.text('Löschen'));
      await press(tester, find.widgetWithText(FilledButton, 'Löschen'));
      expect(await store.workshop.list(), isEmpty);
    });
  });
}
