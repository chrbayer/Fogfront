import 'package:empire_ai/empire_ai.dart';
import 'package:empire_app/coach.dart';
import 'package:empire_app/game_controller.dart';
import 'package:empire_app/l10n/app_localizations.dart';
import 'package:empire_app/main.dart';
import 'package:empire_app/map/camera.dart';
import 'package:empire_app/map/map_view.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/screens/lesson_card.dart';
import 'package:empire_app/screens/guided_sheet.dart';
import 'package:empire_app/session/game_session.dart';
import 'package:empire_app/session/guide.dart';
import 'package:empire_app/session/known_lessons.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_app/session/stand_in.dart';
import 'package:empire_core/empire_core.dart';
import 'package:empire_core/src/engine.dart' show updateKnowledge;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

LocalSession guided({
  int seed = 1,
  Guide? guide,
  RuleSet rules = RuleSet.standard,
}) => LocalSession.start(
  id: 'test',
  names: ['Anna', 'Computer'],
  computers: const [null, ComputerLevel.easy],
  state: guidedGame((seed: seed, rules: rules)),
  guide: guide ?? Guide(),
);

Future<void> openCampaign(WidgetTester tester, String what) async {
  await tester.ensureVisible(find.text('Kampagne'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Kampagne'));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.text(what),
    100,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.ensureVisible(find.text(what));
  await tester.pumpAndSettle();
  await tester.tap(find.text(what));
  await tester.pumpAndSettle();
}

Future<void> openPractice(WidgetTester tester) =>
    openCampaign(tester, 'Lehrpartien');

void main() {
  setUp(knownLessons.clear);

  test('the map leaves room to learn', () {
    for (var seed = 0; seed < 20; seed++) {
      final state = guidedGame((
        seed: seed * 1000003,
        rules: RuleSet.all[seed % 4],
      ));
      expect(state.players, hasLength(2));
      expect(state.cities.values.where((c) => c.owner == 0), hasLength(1));
    }
  });

  test('hints follow what the player does', () async {
    final session = guided();
    final controller = GameController(session, advanceDelay: Duration.zero);
    final coach = Coach(controller, session, session.guide!);
    expect(coach.lesson, isNull);
    await controller.startTurn(newMap: true);
    expect(coach.lesson, Lesson.production);

    await controller.send(
      SetProduction(session.view.ownCities.keys.first, UnitType.army),
    );
    expect(coach.lesson, Lesson.endTurn);
    await controller.endTurn();
    await controller.startTurn();
    expect(session.guide!.done, contains(Lesson.endTurn));
    expect(coach.lesson, anyOf(Lesson.move, Lesson.capture));
    final before = coach.lesson;
    coach.dismiss();
    expect(coach.lesson, isNot(before));
    coach.toggle();
    expect(coach.lesson, isNull);
    final army = controller.selected!;
    final to = session.view.grid
        .neighbors(army.pos)
        .firstWhere(
          (n) =>
              session.view.terrain[n] == Terrain.land &&
              !session.view.knownCities.containsKey(n),
        );
    await controller.move(to);
    expect(session.guide!.done, contains(Lesson.move));

    final again = LocalSession.fromJson(session.toJson()).guide!;
    expect(again.on, isFalse);
    expect(again.done, session.guide!.done);
    coach.dispose();
    controller.dispose();
  });

  test('fast forward and ships are explained when they help', () async {
    final session = guided();
    final controller = GameController(session, advanceDelay: Duration.zero);
    final coach = Coach(controller, session, session.guide!);
    await controller.startTurn(newMap: true);
    final home = session.view.ownCities.keys.first;
    await controller.send(SetProduction(home, UnitType.army));
    await controller.endTurn();
    await controller.startTurn();
    session.guide!.done.addAll({Lesson.move, Lesson.capture});
    await controller.order(const Explore());
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(session.guide!.done, contains(Lesson.explore));
    expect(coach.lesson, Lesson.fastForward);
    coach.dispose();
    controller.dispose();

    final json = session.toJson();
    final state = GameState.fromJson(json['state'] as Map<String, dynamic>);
    for (final c in state.cities.values.where((c) => c.owner == null).take(2)) {
      c
        ..owner = 0
        ..production = UnitType.army;
    }
    final rich = LocalSession.start(
      id: 'test',
      names: session.names,
      computers: session.computers,
      state: state,
      guide: session.guide,
    );
    final other = GameController(rich, advanceDelay: Duration.zero);
    final guide = Coach(other, rich, rich.guide!);
    await other.startTurn();
    expect(guide.lesson, Lesson.ship);
    await other.send(SetProduction(guide.place!, UnitType.transport));
    expect(guide.lesson, isNot(Lesson.ship));
    guide.dispose();
    other.dispose();
  });

  test(
    'the expert game tells of artillery, and of options if chosen',
    () async {
      for (final options in [
        <RuleOption>{},
        {...RuleOption.values},
      ]) {
        final rules = RuleSet.expertWith(options);
        final session = guided(
          rules: rules,
          // Whoever played the games before.
          guide: Guide(
            known: Lesson.values.where((l) => l.index < Lesson.fire.index),
          ),
        );
        final state = GameState.fromJson(
          session.toJson()['state'] as Map<String, dynamic>,
        );
        for (final c
            in state.cities.values.where((c) => c.owner == null).take(1)) {
          c
            ..owner = 0
            ..production = UnitType.army;
        }
        final rich = LocalSession.start(
          id: 'test',
          names: session.names,
          computers: session.computers,
          state: state,
          guide: session.guide,
        );
        final controller = GameController(rich, advanceDelay: Duration.zero);
        final coach = Coach(controller, rich, rich.guide!);
        await controller.startTurn();
        final told = <Lesson>[];
        while (coach.lesson != null && told.length < 40) {
          told.add(coach.lesson!);
          coach.dismiss();
        }
        expect(told, contains(Lesson.arsenal));
        for (final (option, lesson) in [
          (RuleOption.airborne, Lesson.airborne),
          (RuleOption.deepSea, Lesson.deepSea),
          (RuleOption.building, Lesson.building),
          (RuleOption.missiles, Lesson.missiles),
          (RuleOption.nukes, Lesson.nukes),
          (RuleOption.economy, Lesson.economy),
        ]) {
          expect(told.contains(lesson), options.contains(option));
        }
        expect(told, isNot(contains(Lesson.construct)));
        coach.dispose();
        controller.dispose();
      }
    },
  );

  test('a computer moves until there is something new', () async {
    final play = runStandIn;
    runStandIn = (task) async => playForPlayer(task);
    addTearDown(() => runStandIn = play);
    final session = LocalSession.start(
      id: 'test',
      names: ['Anna', 'Computer'],
      computers: const [null, ComputerLevel.easy],
      state: guidedGame((seed: 100003, rules: RuleSet.expert)),
      guide: Guide(
        known: Lesson.values.where((l) => l != Lesson.fire && l != Lesson.dig),
        skips: true,
      ),
    );
    final controller = GameController(session, advanceDelay: Duration.zero);
    final coach = Coach(controller, session, session.guide!);
    await controller.startTurn();
    expect(coach.skipsAtOnce, isTrue);
    Future<bool> skip() => coach.skip(onTurn: (_) {}, cancelled: () => false);

    expect(await skip(), isTrue);
    expect(coach.lesson, Lesson.dig);
    expect(coach.canSkip, isFalse);
    expect(controller.canDigIn, isTrue);
    coach.dismiss();
    expect(coach.canSkip, isTrue);

    // Artillery is of no use in a city, so there is a word about it first.
    expect(await skip(), isTrue);
    expect(coach.newUnit, UnitType.lightArtillery);
    expect(controller.selected!.type, UnitType.lightArtillery);
    expect(controller.waiting.map((u) => u.id), [controller.selected!.id]);
    coach.dismiss();
    expect(coach.newUnit, isNull);

    // Survives saving.
    final again = LocalSession.fromJson(session.toJson()).guide!;
    expect(again.skips, isTrue);
    expect(again.shown, contains(UnitType.lightArtillery));

    expect(await skip(), isTrue);
    expect(coach.lesson, Lesson.fire);
    expect(session.view.canFire(controller.selected!), isTrue);
    coach.dismiss();
    expect(coach.canSkip, isFalse);
    coach.dispose();
    controller.dispose();
  });

  test('the army next to a free city is the one to go on with', () async {
    final play = runStandIn;
    runStandIn = (task) async => playForPlayer(task);
    addTearDown(() => runStandIn = play);
    for (var seed = 1; seed < 6; seed++) {
      final session = LocalSession.start(
        id: 'test',
        names: ['Anna', 'Computer'],
        computers: const [null, ComputerLevel.easy],
        state: guidedGame((seed: seed * 1009, rules: RuleSet.standard)),
        guide: Guide(
          known: Lesson.values.where((l) => l != Lesson.capture),
          skips: true,
        ),
      );
      final controller = GameController(session, advanceDelay: Duration.zero);
      final coach = Coach(controller, session, session.guide!);
      await controller.startTurn();
      await coach.skip(onTurn: (_) {}, cancelled: () => false);
      expect(coach.lesson, Lesson.capture);
      final army = controller.selected!;
      expect(session.view.rules[army.type].capturesCities, isTrue);
      expect(army.order, isNull);
      expect(session.view.grid.distance(army.pos, coach.place!), lessThan(12));
      coach.dispose();
      controller.dispose();
    }
  });

  test('what the computer did is not taken for learned', () async {
    final play = runStandIn;
    runStandIn = (task) async => playForPlayer(task);
    addTearDown(() => runStandIn = play);
    final session = LocalSession.start(
      id: 'test',
      names: ['Anna', 'Computer'],
      computers: const [null, ComputerLevel.easy],
      state: guidedGame((seed: 100003, rules: RuleSet.advanced)),
      guide: Guide(
        known: Lesson.values.where((l) => l != Lesson.airbase),
        skips: true,
      ),
    );
    final controller = GameController(session, advanceDelay: Duration.zero);
    final coach = Coach(controller, session, session.guide!);
    await controller.startTurn();
    var rounds = 0;
    await coach.skip(onTurn: (_) => rounds++, cancelled: () => rounds >= 20);
    expect(session.guide!.done, isNot(contains(Lesson.airbase)));
    expect(session.report, isEmpty);
    coach.dispose();
    controller.dispose();
  });

  testWidgets('options can be added to the guided expert game', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    GuidedChoice? choice;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => choice = await GuidedSheet.choose(context),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bauen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Experte'));
    await tester.pumpAndSettle();
    expect(choice!.rules, same(RuleSet.expertWith({RuleOption.building})));
    expect(choice!.skips, isTrue);
  });

  test('one guided game builds on the other', () async {
    // Everything is in sight, so there is no word about fog or the enemy.
    final first = guided(rules: RuleSet.basic);
    final controller = GameController(first, advanceDelay: Duration.zero);
    final coach = Coach(controller, first, first.guide!);
    final told = <Lesson>{};
    void note() {
      if (coach.lesson case final l?) told.add(l);
    }

    coach.addListener(note);
    await controller.startTurn(newMap: true);
    expect(first.view.terrain, isNot(contains(null)));
    await controller.send(
      SetProduction(first.view.ownCities.keys.first, UnitType.army),
    );
    await controller.endTurn();
    await controller.startTurn();
    while (coach.lesson != null) {
      coach.dismiss();
    }
    expect(told, contains(Lesson.production));
    expect(told, contains(Lesson.move));
    expect(told, contains(Lesson.journey));
    for (final l in [Lesson.fog, Lesson.explore, Lesson.enemy, Lesson.repeat]) {
      expect(told, isNot(contains(l)));
    }
    coach.dispose();
    controller.dispose();

    // The next one begins with what is new.
    final second = guided(guide: Guide(known: knownLessons.all));
    final other = GameController(second, advanceDelay: Duration.zero);
    final next = Coach(other, second, second.guide!);
    await other.startTurn(newMap: true);
    expect(next.lesson, isNull);
    await other.send(
      SetProduction(second.view.ownCities.keys.first, UnitType.army),
    );
    await other.endTurn();
    await other.startTurn();
    expect(next.lesson, Lesson.fog);
    next.dismiss();
    expect(next.lesson, anyOf(Lesson.explore, Lesson.capture));
    next.dispose();
    other.dispose();
  });

  test('the last guided game explains the advanced rules', () async {
    final known = Lesson.values.where(
      (l) => l.index < Lesson.tank.index || l == Lesson.capture,
    );
    final session = guided(
      rules: RuleSet.advanced,
      guide: Guide(
        known: [
          ...known,
          Lesson.captured,
          Lesson.enemy,
          Lesson.move,
          Lesson.ship,
        ],
      ),
    );
    final json = session.toJson();
    final state = GameState.fromJson(json['state'] as Map<String, dynamic>);
    final home = state.cities.values.firstWhere((c) => c.owner == 0);
    final special = state.cities.values.firstWhere(
      (c) =>
          c.owner == null &&
          c.specialty != null &&
          state.grid.distance(c.pos, home.pos) <= 10,
    );
    special
      ..owner = 0
      ..efficiency = 81;
    final field = state.grid
        .neighbors(home.pos)
        .followedBy(state.grid.within(home.pos, 4))
        .firstWhere(
          (p) =>
              state.terrain[p] == Terrain.land &&
              state.groundAt(p) == Ground.clear &&
              !state.cities.containsKey(p),
        );
    void add(int id, UnitType type, int pos, {bool guards = false}) =>
        state.units[id] = Unit(
          id: id,
          owner: 0,
          type: type,
          pos: pos,
          hp: state.rules[type].hp,
          movesLeft: state.rules[type].speed,
          fuel: state.rules[type].fuel,
          order: guards ? const Sentry() : null,
        );
    add(1000, UnitType.army, field);
    add(1004, UnitType.tank, home.pos, guards: true);
    add(1008, UnitType.bomber, home.pos, guards: true);
    for (var i = 0; i < 12; i++) {
      add(1100 + 4 * i, UnitType.army, home.pos, guards: true);
    }
    updateKnowledge(state);
    final rich = LocalSession.start(
      id: 'test',
      names: session.names,
      computers: session.computers,
      state: state,
      guide: session.guide,
    );
    final controller = GameController(rich, advanceDelay: Duration.zero);
    final coach = Coach(controller, rich, rich.guide!);
    final told = <Lesson>[];
    coach.addListener(() {
      if (coach.lesson case final l? when !told.contains(l)) told.add(l);
    });
    await controller.startTurn();
    controller.select(1000);
    while (coach.lesson != null) {
      coach.dismiss();
    }
    expect(
      told,
      containsAllInOrder([
        Lesson.tank,
        Lesson.bomber,
        Lesson.airbase,
        Lesson.specialty,
        Lesson.quality,
        Lesson.ground,
        Lesson.crowd,
      ]),
    );
    expect(told, isNot(contains(Lesson.graduate)));
    coach.dispose();
    controller.dispose();
  });

  testWidgets('what was learned can be forgotten again', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final storage = MemoryStorage();
    await knownLessons.start(storage);
    addTearDown(() => knownLessons.start(MemoryStorage()));
    knownLessons.addAll([Lesson.move, Lesson.capture]);
    await tester.pumpWidget(
      EmpireApp(
        store: SaveStore(MemoryStorage()),
        online: OnlineStore(MemoryStorage()),
        locale: const Locale('de'),
      ),
    );
    await tester.pumpAndSettle();
    await openPractice(tester);
    await tester.scrollUntilVisible(
      find.text('Von vorn beginnen'),
      100,
      scrollable: find
          .descendant(
            of: find.byType(GuidedSheet),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Nur Neues erklären'), findsOneWidget);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Von vorn beginnen'));
    await tester.pumpAndSettle();
    expect(find.text('Nur Neues erklären'), findsNothing);
    expect(find.textContaining('Zurückgesetzt'), findsOneWidget);
    expect(knownLessons.all, isEmpty);
    // Also after the next start.
    final again = KnownLessons();
    await again.start(storage);
    expect(again.all, isEmpty);
    expect(tester.takeException(), isNull);
  });

  test('going on with an old game does not undo starting over', () async {
    final session = guided(guide: Guide(known: [Lesson.ship, Lesson.fog]));
    final controller = GameController(session, advanceDelay: Duration.zero);
    final coach = Coach(controller, session, session.guide!);
    await controller.startTurn(newMap: true);
    await controller.send(
      SetProduction(session.view.ownCities.keys.first, UnitType.army),
    );
    expect(knownLessons.all, {Lesson.production});
    coach.dispose();
    controller.dispose();
  });

  test('what was learned is remembered on the device', () async {
    final storage = MemoryStorage();
    final known = KnownLessons();
    await known.start(storage);
    known.addAll([Lesson.move, Lesson.land]);
    await Future<void>.delayed(Duration.zero);
    final again = KnownLessons();
    await again.start(storage);
    expect(again.all, {Lesson.move, Lesson.land});
  });

  test('nothing over the map hides its first row', () {
    final grid = Grid(36, 28);
    final camera = MapCamera(grid)
      ..coveredTop = (() => 220)
      ..resize(const Size(320, 400));
    for (final pos in [grid.at(5, 0), grid.at(5, 14), grid.at(5, 27)]) {
      camera.moveTo(camera.focusOf(pos));
      final y = camera.toScreen(0, grid.y(pos) + 0.5).dy;
      expect(y, inInclusiveRange(220 + camera.tile / 2, 400));
    }
  });

  test('a game without a guide stays without', () {
    final json = newSession().toJson();
    expect(json.containsKey('guide'), isFalse);
    expect(LocalSession.fromJson(json).guide, isNull);
  });

  for (final (size, scale) in [
    (const Size(400, 860), 1.0),
    (const Size(320, 568), 1.3),
    (const Size(740, 360), 1.0),
  ]) {
    testWidgets('the first city in the training at $size', (tester) async {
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
      await openCampaign(tester, 'Grundausbildung');
      for (final step in ['Die eigene Stadt', 'Mission beginnen']) {
        await tester.scrollUntilVisible(
          find.text(step),
          100,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(find.text(step));
        await tester.pumpAndSettle();
        await tester.tap(find.text(step));
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
      }
      for (var i = 0; i < 100 && find.byType(MapView).evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 400));
      }
      await tester.pumpAndSettle();
      expect(find.textContaining('Das ist deine erste Stadt'), findsOneWidget);

      // The city is in the middle of the map and not covered.
      final wide = size.width > size.height;
      final card = tester.getRect(find.byType(LessonCard));
      final map = tester.getRect(find.byType(MapView));
      expect(card.overlaps(map), !wide);
      final view = tester.widget<MapView>(find.byType(MapView));
      final grid = view.controller.view.grid;
      final city = view.controller.view.ownCities.keys.first;
      final at =
          map.topLeft +
          view.camera.toScreen(grid.x(city) + 0.5, grid.y(city) + 0.5);
      expect(card.contains(at), isFalse);
      await tester.tapAt(at);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Armee'));
      await tester.tap(find.text('Armee'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Die Stadt baut jetzt'), findsOneWidget);

      await tester.tap(find.text('Keine Hinweise'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(LessonCard),
          matching: find.byType(Card),
        ),
        findsNothing,
      );
      await tester.tap(find.byType(PopupMenuButton<VoidCallback>));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Hinweise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hinweise'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Die Stadt baut jetzt'), findsOneWidget);

      await tester.tap(find.byType(PopupMenuButton<VoidCallback>));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Anleitung'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Anleitung'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Karte'), 80);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Karte'));
      await tester.pumpAndSettle();
      expect(find.textContaining('zoome mit zweien'), findsOneWidget);
    });
  }
}
