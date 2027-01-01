import 'dart:async';

import 'package:empire_app/game_controller.dart';
import 'package:empire_app/main.dart';
import 'package:empire_app/map/map_view.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/passages.dart';
import 'package:empire_app/screens/result_screen.dart';
import 'package:empire_app/screens/scenery.dart';
import 'package:empire_app/session/game_session.dart';
import 'package:empire_app/session/highlights.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_app/settings.dart';
import 'package:empire_app/sound/sounds.dart';
import 'package:empire_core/empire_core.dart';
import 'package:empire_core/src/engine.dart' show updateKnowledge;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const _grid = Grid(20, 16);
final _home = _grid.at(2, 2), _target = _grid.at(5, 8);

/// Land in the west with a city of Anna and one of nobody, sea in the east.
(GameState, Unit Function(int, UnitType, int, int)) _world({int seed = 1}) {
  final game = GameState(
    rules: RuleSet.standard,
    grid: _grid,
    terrain: [
      for (var p = 0; p < _grid.size; p++)
        _grid.x(p) < 8 ? Terrain.land : Terrain.sea,
    ],
    cities: {
      _home: City(pos: _home, owner: 0, production: UnitType.army),
      _target: City(pos: _target),
      _grid.at(5, 14): City(
        pos: _grid.at(5, 14),
        owner: 1,
        production: UnitType.army,
      ),
    },
    units: {},
    players: [
      for (var i = 0; i < 2; i++)
        PlayerState(
          explored: Uint8List(_grid.size)..fillRange(0, _grid.size, 1),
        ),
    ],
    rng: Rng(seed),
  );
  Unit add(int owner, UnitType type, int x, int y) {
    final id = game.players[owner].nextUnit++ * GameState.maxPlayers + owner;
    return game.units[id] = Unit(
      id: id,
      owner: owner,
      type: type,
      pos: _grid.at(x, y),
      hp: game.rules[type].hp,
      movesLeft: game.rules[type].speed,
      fuel: game.rules[type].fuel,
    );
  }

  return (game, add);
}

LocalSession _session(GameState game, [List<GameEvent> events = const []]) {
  updateKnowledge(game);
  final j = LocalSession.start(
    id: 'test',
    names: ['Anna', 'Ben'],
    state: game,
  ).toJson();
  j['pending'] = [
    [for (final e in events) e.toJson()],
    <dynamic>[],
  ];
  return LocalSession.fromJson(j);
}

Future<MapView> _open(
  WidgetTester tester,
  LocalSession session, {
  Size size = const Size(400, 800),
  bool settle = true,
  double textScale = 1,
}) async {
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = SaveStore(MemoryStorage());
  await store.save(session);
  await tester.pumpWidget(
    EmpireApp(
      store: store,
      online: OnlineStore(MemoryStorage()),
      locale: const Locale('de'),
    ),
  );
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.textContaining('Anna').last);
  await tester.pumpAndSettle();
  await tester.tap(find.textContaining('Anna').last);
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Zug beginnen'));
  await tester.tap(find.text('Zug beginnen'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 500));
  if (settle) await tester.pumpAndSettle();
  return tester.widget<MapView>(find.byType(MapView));
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 10));
}

/// Where the field ([x], [y]) is on the screen.
Offset _at(WidgetTester tester, MapView map, int x, int y) =>
    tester.getTopLeft(find.byType(MapView)) +
    map.camera.toScreen(x + 0.5, y + 0.5);

Frame _frame(int turn, List<int> cities) => Frame(turn, const [], const [], [
  for (final c in cities) (cities: c, units: 0, losses: 0),
]);

void main() {
  group('several units', () {
    testWidgets('a frame takes those without an order', (tester) async {
      final (game, add) = _world();
      final a = add(0, UnitType.army, 1, 4), b = add(0, UnitType.army, 2, 5);
      final busy = add(0, UnitType.army, 3, 4)..order = GoTo(_grid.at(7, 12));
      final far = add(0, UnitType.army, 6, 11);
      final map = await _open(tester, _session(game));
      final c = map.controller;
      map.camera.moveTo(const Offset(4, 7));
      await tester.pumpAndSettle();
      // Held and then drawn further, all with one finger.
      final finger = await tester.startGesture(_at(tester, map, 1, 4));
      await tester.pump(const Duration(milliseconds: 700));
      expect(c.mode, TapMode.normal);
      await finger.moveTo(_at(tester, map, 4, 6));
      await tester.pump();
      expect(c.framed.map((u) => u.id), unorderedEquals([a.id, b.id]));
      await finger.up();
      await tester.pumpAndSettle();
      expect(c.mode, TapMode.pick);
      expect(c.picked.map((u) => u.id), unorderedEquals([a.id, b.id]));
      expect(find.textContaining('2 gewählt'), findsOneWidget);
      // It went on when the turn began.
      final pos = c.view.units[busy.id]!.pos;
      final where = _at(tester, map, _grid.x(pos), _grid.y(pos));
      // Those with an order can still be added by hand, and left out again.
      await tester.tapAt(where);
      await tester.pumpAndSettle();
      expect(c.picked.map((u) => u.id), contains(busy.id));
      await tester.tapAt(where);
      await tester.pumpAndSettle();
      expect(c.picked, hasLength(2));
      await tester.tap(find.text('Wache'));
      await tester.pumpAndSettle();
      expect(c.view.units[a.id]!.order, isA<Sentry>());
      expect(c.view.units[b.id]!.order, isA<Sentry>());
      expect(c.view.units[busy.id]!.order, isA<GoTo>());
      expect(c.view.units[far.id]!.order, isNull);
      expect(c.mode, TapMode.normal);
      await _close(tester);
    });

    testWidgets('two fingers move the map, one draws', (tester) async {
      final (game, add) = _world();
      add(0, UnitType.army, 1, 4);
      add(0, UnitType.army, 2, 5);
      final map = await _open(tester, _session(game));
      map.controller.pickUnits();
      map.camera.moveTo(const Offset(8, 8));
      await tester.pumpAndSettle();
      final before = map.camera.center;
      await tester.dragFrom(_at(tester, map, 7, 6), const Offset(60, 60));
      await tester.pumpAndSettle();
      expect(map.camera.center, before);
      final one = await tester.startGesture(_at(tester, map, 7, 6));
      final two = await tester.startGesture(_at(tester, map, 9, 6));
      for (var i = 0; i < 5; i++) {
        await one.moveBy(const Offset(0, -20));
        await two.moveBy(const Offset(0, -20));
        await tester.pump();
      }
      await one.up();
      await two.up();
      await tester.pumpAndSettle();
      expect(map.camera.center, isNot(before));
      expect(map.controller.picked, isEmpty);
      expect(map.controller.frame, isNull);
      await _close(tester);
    });

    testWidgets('equal units share a row that unfolds', (tester) async {
      final (game, add) = _world();
      final armies = [for (var x = 1; x < 4; x++) add(0, UnitType.army, x, 4)];
      // Somewhere else, or doing something else, it is not the same.
      final map = await _open(
        tester,
        _session(game),
        size: const Size(400, 1400),
      );
      final c = map.controller;
      final units = c.view.units.values.toList();
      expect(units, hasLength(greaterThanOrEqualTo(3)));
      await tester.tap(find.byTooltip('Einheiten'));
      await tester.pumpAndSettle();
      final group = find.textContaining('3 × Armee');
      expect(group, findsOneWidget);
      final one = find.textContaining(RegExp('^Armee'));
      final before = one.evaluate().length;
      await tester.tap(group);
      await tester.pumpAndSettle();
      expect(one, findsNWidgets(before + 3));
      await tester.tap(one.last);
      await tester.pumpAndSettle();
      expect(armies.map((u) => u.id), contains(c.selected?.id));

      // Chosen together, or without one of them.
      await tester.tap(find.byTooltip('Einheiten'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mehrere'));
      await tester.pumpAndSettle();
      final box = find.descendant(
        of: find.ancestor(of: group, matching: find.byType(ListTile)),
        matching: find.byType(Checkbox),
      );
      await tester.ensureVisible(group);
      await tester.pumpAndSettle();
      await tester.tap(group);
      await tester.pumpAndSettle();
      expect(tester.widget<Checkbox>(box).value, isTrue);
      await tester.tap(find.byTooltip('Einzeln zeigen'));
      await tester.pumpAndSettle();
      await tester.tap(one.last);
      await tester.pumpAndSettle();
      expect(tester.widget<Checkbox>(box).value, isNull);
      await tester.tap(find.byTooltip('Zusammenfassen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Auf der Karte'));
      await tester.pumpAndSettle();
      expect(c.picked, hasLength(2));
      await _close(tester);
    });

    testWidgets('the mouse drags rows that are too wide', (tester) async {
      final (game, add) = _world();
      add(0, UnitType.army, 1, 4);
      add(0, UnitType.fighter, 2, 4);
      add(0, UnitType.transport, 9, 4);
      add(0, UnitType.destroyer, 10, 4);
      await _open(tester, _session(game), size: const Size(360, 800));
      await tester.tap(find.byTooltip('Einheiten'));
      await tester.pumpAndSettle();
      final chip = find.text('Mehrere');
      final before = tester.getCenter(chip);
      await tester.dragFrom(
        before,
        const Offset(-80, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(tester.getCenter(chip).dx, lessThan(before.dx));
      await _close(tester);
    });

    testWidgets('transports load by themselves, or not', (tester) async {
      final (game, add) = _world();
      add(0, UnitType.army, 1, 4);
      final map = await _open(tester, _session(game));
      final before = map.controller.view.autoCargo;
      await tester.tap(find.byType(PopupMenuButton<VoidCallback>));
      await tester.pumpAndSettle();
      expect(find.textContaining('Transporter automatisch'), findsNothing);
      await tester.tap(find.text('Einstellungen'));
      await tester.pumpAndSettle();
      final option = find.textContaining('Transporter automatisch');
      await tester.scrollUntilVisible(
        option,
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(option);
      await tester.pumpAndSettle();
      expect(map.controller.view.autoCargo, !before);
      await _close(tester);
    });

    for (final (size, scale) in const [
      (Size(360, 640), 1.0),
      (Size(360, 640), 1.6),
      (Size(740, 360), 1.0),
      (Size(740, 360), 1.6),
    ]) {
      testWidgets('from the list they are sent off together, $size x$scale', (
        tester,
      ) async {
        final (game, add) = _world();
        final a = add(0, UnitType.army, 1, 4), b = add(0, UnitType.army, 2, 5);
        final map = await _open(
          tester,
          _session(game),
          size: size,
          textScale: scale,
        );
        final c = map.controller;
        await tester.tap(find.byTooltip('Einheiten'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mehrere'));
        await tester.pumpAndSettle();
        await tester.dragUntilVisible(
          find.text('Alle'),
          find.byType(ListView).last,
          const Offset(0, -40),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Alle').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Losschicken'));
        await tester.pumpAndSettle();
        expect(c.mode, TapMode.group);
        await c.tap(_grid.at(6, 6));
        await tester.pumpAndSettle();
        await c.go();
        await tester.pumpAndSettle();
        final goals = {
          for (final u in [a, b])
            if (c.view.units[u.id] case Unit(:final pos, :final order))
              order is GoTo ? order.target : pos,
        };
        expect(goals, hasLength(2));
        for (final pos in goals) {
          expect(_grid.distance(pos, _grid.at(6, 6)), lessThan(2));
        }
        await _close(tester);
      });
    }
  });

  group('captured cities', () {
    Future<(GameController, City)> capture(WidgetTester tester) async {
      addTearDown(() => settings.captured = null);
      for (var seed = 1; ; seed++) {
        final (game, add) = _world(seed: seed);
        final army = add(0, UnitType.army, 4, 8);
        final c = (await _open(tester, _session(game))).controller;
        c.select(army.id);
        await c.move(_target);
        await tester.pumpAndSettle();
        if (c.view.ownCities[_target] case final city?) return (c, city);
        await _close(tester);
      }
    }

    testWidgets('build what was chosen for them', (tester) async {
      settings.captured = 'fighter';
      final (_, city) = await capture(tester);
      expect(city.production, UnitType.fighter);
      expect(find.textContaining('baut jetzt: Jäger'), findsOneWidget);
      await _close(tester);
    });

    testWidgets('build no ships inland', (tester) async {
      settings.captured = 'destroyer';
      final (_, city) = await capture(tester);
      expect(city.production, isNull);
      await _close(tester);
    });

    testWidgets('are asked for by default', (tester) async {
      final (_, city) = await capture(tester);
      expect(city.production, isNull);
      await _close(tester);
    });
  });

  group('mouse and keyboard', () {
    testWidgets('the other button sends off, or gives up', (tester) async {
      final (game, add) = _world();
      final army = add(0, UnitType.army, 1, 5);
      final map = await _open(tester, _session(game));
      final c = map.controller;
      map.camera.moveTo(const Offset(4, 7));
      c.select(army.id);
      await tester.pumpAndSettle();
      await tester.tapAt(
        _at(tester, map, 5, 6),
        buttons: kSecondaryButton,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(c.view.units[army.id]!.order, isA<GoTo>());
      expect(c.preview, isNull);
      c.pickUnits();
      await tester.tapAt(
        _at(tester, map, 5, 6),
        buttons: kSecondaryButton,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(c.mode, TapMode.normal);
      await _close(tester);
    });

    testWidgets('without fuel for the way back there is a plan first', (
      tester,
    ) async {
      final (game, add) = _world();
      final fighter = add(0, UnitType.fighter, 2, 3);
      final c = (await _open(tester, _session(game))).controller;
      c.select(fighter.id);
      await c.command(_grid.at(18, 14));
      await tester.pumpAndSettle();
      expect(c.view.units[fighter.id]!.order, isNull);
      expect(c.view.units[fighter.id]!.pos, _grid.at(2, 3));
      expect(c.preview, isNotNull);
      await _close(tester);
    });

    testWidgets('a resting pointer is told what is there', (tester) async {
      final (game, add) = _world();
      add(0, UnitType.army, 1, 5);
      final map = await _open(
        tester,
        _session(game),
        size: const Size(1000, 700),
      );
      map.camera.moveTo(const Offset(4, 5));
      await tester.pumpAndSettle();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: _at(tester, map, 4, 4));
      addTearDown(mouse.removePointer);
      await mouse.moveTo(_at(tester, map, 2, 2));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.textContaining('Armee: '), findsNothing);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.textContaining('Armee: '), findsOneWidget);
      await mouse.moveTo(_at(tester, map, 5, 4));
      await tester.pump();
      expect(find.textContaining('Armee: '), findsNothing);
      await _close(tester);
    });

    testWidgets('keys zoom, choose several and move the map', (tester) async {
      final (game, add) = _world();
      add(0, UnitType.army, 1, 5);
      final map = await _open(tester, _session(game));
      final tile = map.camera.tile;
      await tester.sendKeyEvent(LogicalKeyboardKey.numpadAdd);
      expect(map.camera.tile, greaterThan(tile));
      await tester.sendKeyEvent(LogicalKeyboardKey.keyM);
      await tester.pumpAndSettle();
      expect(map.controller.mode, TapMode.pick);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      map.controller.select(null);
      await tester.pumpAndSettle();
      map.camera.moveTo(const Offset(8, 8));
      final before = map.camera.center;
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      expect(map.camera.center.dx, greaterThan(before.dx));
      await _close(tester);
    });
  });

  group('enemy moves', () {
    final way = [for (var x = 12; x > 8; x--) _grid.at(x, 5)];
    List<GameEvent> sail([int owner = 1]) => [
      for (final (i, pos) in way.indexed)
        UnitMoved(owner, UnitType.cruiser, i == 0 ? null : way[i - 1], pos),
    ];
    (GameState, List<GameEvent>) seen() {
      final (game, add) = _world();
      add(0, UnitType.army, 7, 5);
      add(1, UnitType.cruiser, 9, 5);
      return (
        game,
        [
          ...sail(),
          Combat(
            pos: _grid.at(7, 5),
            attackerOwner: 1,
            attacker: UnitType.cruiser,
            defenderOwner: 0,
            defender: UnitType.army,
            attackerWon: true,
            survivorHp: 6,
          ),
        ],
      );
    }

    testWidgets('are shown before the fights, a tap goes on', (tester) async {
      final (game, events) = seen();
      final map = await _open(tester, _session(game, events), settle: false);
      final c = map.controller;
      expect(find.textContaining('Tippen überspringt'), findsOneWidget);
      expect(c.ahead.single.path, way);
      expect(find.text('Bericht'), findsNothing);
      await tester.tapAt(const Offset(200, 500));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(c.ahead, isEmpty);
      expect(c.replayed, isA<Combat>());
      await tester.tapAt(const Offset(200, 500));
      await tester.pumpAndSettle();
      expect(find.text('Bericht'), findsOneWidget);
      await _close(tester);
    });

    testWidgets('can be switched off', (tester) async {
      settings.toggle(Setting.enemyMoves);
      addTearDown(() => settings.toggle(Setting.enemyMoves));
      final (game, events) = seen();
      final map = await _open(tester, _session(game, events), settle: false);
      expect(map.controller.ahead, isEmpty);
      expect(map.controller.replayed, isA<Combat>());
      await _close(tester);
    });

    test('close ones move together, those far away on their own', () {
      Passage pass(int x, int y) => passagesOf(
        [
          UnitMoved(1, UnitType.cruiser, null, _grid.at(x, y)),
          UnitMoved(1, UnitType.cruiser, _grid.at(x, y), _grid.at(x + 1, y)),
        ],
        _grid,
        0,
      ).single;
      final a = pass(1, 1), b = pass(3, 2), c = pass(17, 14);
      List<List<Passage>> scenes(int most) => scenesOf(
        [a, b, c],
        _grid,
        across: 6,
        down: 6,
        ours: [_grid.at(18, 15)],
        most: most,
      );
      expect(scenes(4), [
        [a, b],
        [c],
      ]);
      // If there is too much to tell, what is close matters.
      expect(scenes(1), [
        [c],
      ]);
    });
  });

  group('the end', () {
    test('the turning point is the last change of the lead', () {
      expect(
        turningPoint([
          _frame(1, [1, 1]),
          _frame(2, [2, 1]),
          _frame(3, [2, 3]),
          _frame(4, [4, 3]),
          _frame(5, [6, 0]),
        ]),
        (turn: 4, player: 0),
      );
      expect(
        turningPoint([
          _frame(1, [1, 1]),
          _frame(2, [2, 2]),
        ]),
        isNull,
      );
      expect(
        turningPoint([
          _frame(1, [2, 1]),
          _frame(2, [3, 1]),
        ]),
        (turn: 1, player: 0),
      );
    });

    testWidgets('has a tune once the last fight is over', (tester) async {
      final heard = <Sound>[];
      sounds.output = heard.add;
      addTearDown(() => sounds.output = null);
      final (game, add) = _world();
      add(0, UnitType.army, 1, 5);
      final map = await _open(tester, _session(game));
      // Ben is at the table as well, so somebody wins.
      unawaited(map.controller.send(const Resign()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(ResultScreen), findsOneWidget);
      expect(heard, isNot(contains(Sound.victory)));
      await tester.pump(const Duration(seconds: 1));
      expect(heard.where((s) => s == Sound.victory), hasLength(1));
      expect(heard, isNot(contains(Sound.defeat)));
      expect(
        tester.widget<Scenery>(find.byType(Scenery).last).mood,
        Mood.victory,
      );
      await tester.pumpAndSettle();
      expect(find.text('Ben gewinnt'), findsOneWidget);
      await _close(tester);
    });
  });
}
