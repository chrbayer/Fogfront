import 'package:empire_ai/empire_ai.dart';
import 'package:empire_app/coach.dart';
import 'package:empire_app/game_controller.dart';
import 'package:empire_app/main.dart';
import 'package:empire_app/map/camera.dart';
import 'package:empire_app/map/map_view.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/screens/lesson_card.dart';
import 'package:empire_app/session/game_session.dart';
import 'package:empire_app/session/guide.dart';
import 'package:empire_app/session/save_store.dart';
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
  state: learningGame((seed: seed, rules: rules)),
  guide: guide ?? Guide(),
);

Future<void> openCampaign(WidgetTester tester, String what) async {
  await tester.ensureVisible(find.text('Missionen'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Missionen'));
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

void main() {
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

  test('fast forward is explained when it helps', () async {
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
  });

  test('what is known is not told again', () async {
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
    final second = guided(guide: Guide(known: first.guide!.done));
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

  test('the advanced rules are explained', () async {
    final known = Lesson.values.where(
      (l) => l.index < Lesson.tank.index || l == Lesson.capture,
    );
    final session = guided(
      rules: RuleSet.advanced,
      guide: Guide(
        known: [...known, Lesson.captured, Lesson.enemy, Lesson.move],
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
      ]),
    );
    coach.dispose();
    controller.dispose();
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

  test('practice games of older versions still open', () async {
    final json = guided(rules: RuleSet.advanced).toJson();
    json['guide'] = {
      'on': true,
      'done': ['production', 'graduate', 'ship'],
      'skips': true,
      'byComputer': ['move'],
      'shown': ['tank'],
    };
    final session = LocalSession.fromJson(json);
    expect(session.guide!.done, {Lesson.production});
    final controller = GameController(session, advanceDelay: Duration.zero);
    final coach = Coach(controller, session, session.guide!);
    await controller.startTurn(newMap: true);
    expect(session.isOver, isFalse);
    coach.dispose();
    controller.dispose();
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
