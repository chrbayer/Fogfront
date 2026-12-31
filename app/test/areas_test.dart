import 'package:empire_app/game_controller.dart';
import 'package:empire_app/main.dart';
import 'package:empire_app/map/camera.dart';
import 'package:empire_app/map/map_view.dart';
import 'package:empire_app/online/online_store.dart';
import 'package:empire_app/session/game_session.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_core/empire_core.dart';
import 'package:empire_core/src/engine.dart' show updateKnowledge;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

int _at(int x, int y) => y * 20 + x;
final _city = _at(2, 2);

/// Land in the west with an own city, the sea in the middle, and the enemy in
/// the east. Six armies stand in the north and a transport lies at the coast.
LocalSession _session() {
  const grid = Grid(20, 16);
  final game = GameState(
    rules: RuleSet.standard,
    grid: grid,
    terrain: [
      for (var p = 0; p < grid.size; p++)
        grid.x(p) < 8 || grid.x(p) > 13 ? Terrain.land : Terrain.sea,
    ],
    cities: {
      _city: City(pos: _city, owner: 0, production: UnitType.army),
      _at(17, 8): City(pos: _at(17, 8), owner: 1, production: UnitType.cruiser),
    },
    units: {},
    players: [
      for (var i = 0; i < 2; i++)
        PlayerState(explored: Uint8List(grid.size)..fillRange(0, grid.size, 1)),
    ],
    rng: Rng(1),
  );
  for (final (type, pos) in [
    for (var x = 1; x < 7; x++) (UnitType.army, _at(x, 4)),
    (UnitType.transport, _at(8, 12)),
    (UnitType.fighter, _city),
  ]) {
    final id = game.players[0].nextUnit++ * GameState.maxPlayers;
    game.units[id] = Unit(
      id: id,
      owner: 0,
      type: type,
      pos: pos,
      hp: game.rules[type].hp,
      movesLeft: game.rules[type].speed,
      fuel: game.rules[type].fuel,
    );
  }
  updateKnowledge(game);
  return LocalSession.start(id: 'test', names: ['Anna', 'Ben'], state: game);
}

void main() {
  Future<(LocalSession, GameController)> start() async {
    final s = _session();
    final c = GameController(s, advanceDelay: Duration.zero);
    addTearDown(c.dispose);
    await c.startTurn();
    return (s, c);
  }

  Future<void> round(LocalSession s, GameController c) async {
    await c.endTurn();
    await s.unlock();
    await s.send(const EndTurn());
    await c.startTurn();
  }

  test('an area is marked, resized, saved, changed and removed', () async {
    final (s, c) = await start();
    var told = 0;
    c.onAreaSet = () => told++;
    c.chooseArea();
    expect((c.mode, c.preview), (TapMode.area, null));
    await c.tap(_at(4, 10));
    expect(c.areaDraft!.radius, 1);
    c
      ..adjustArea(radius: 2)
      ..adjustArea(calls: 6);
    await c.tap(_at(5, 10));
    expect(
      (c.areaDraft!.center, c.areaDraft!.radius, c.areaDraft!.calls),
      (_at(5, 10), 2, 6),
    );
    expect(s.view.areas, isEmpty);
    // A second tap confirms, as with everything that is planned.
    await c.tap(_at(5, 10));
    expect((told, c.mode, c.areaDraft), (1, TapMode.normal, null));
    expect((s.view.areas.single.name, s.view.areas.single.calls), ('A', 6));

    c.chooseArea(s.view.areas.single);
    c.adjustArea(calls: 0);
    c.cancelMode();
    expect((c.areaDraft, s.view.areas.single.calls), (null, 6));
    c.chooseArea(s.view.areas.single);
    c
      ..adjustArea(calls: 0)
      ..adjustArea(radius: 9);
    await c.go();
    expect(s.view.areas, hasLength(1));
    expect((s.view.areas.single.calls, s.view.areas.single.radius), (null, 4));
    await c.send(const RemoveArea(0));
    expect(s.view.areas, isEmpty);
  });

  test('units are sent there, wait, and go on together', () async {
    final (s, c) = await start();
    final armies = [
      for (final u in s.view.units.values)
        if (u.type == UnitType.army) u.id,
    ];
    final ship = s.view.units.values
        .firstWhere((u) => u.type == UnitType.transport)
        .id;
    c.select(armies.first);
    expect(c.canGather, isFalse);
    await c.send(SetArea(center: _at(6, 7), radius: 1));
    final area = s.view.areas.single;
    for (final id in armies) {
      c.select(id);
      expect(c.canGather, isTrue);
      await c.gather();
    }
    expect(c.comingTo(area), 6);
    c.select(armies.first);
    expect(c.planned!.target, isNot(s.view.units[armies.first]!.pos));
    // Ships find no water there.
    var full = 0;
    c
      ..onNoRoom = (() => full++)
      ..select(ship);
    await c.gather();
    expect((full, s.view.units[ship]!.order), (1, null));
    for (var i = 0; i < 8; i++) {
      await round(s, c);
    }
    final there = c.gatheredIn(area, ships: false);
    expect({for (final u in there) u.id}, containsAll(armies));
    expect(c.gatheredIn(area, ships: true), isEmpty);
    expect(c.waiting.where((u) => armies.contains(u.id)), isEmpty);

    // All of them board the ship at once.
    c.chooseGroupTarget([for (final id in armies) s.view.units[id]!]);
    expect((c.mode, c.groupSize), (TapMode.group, 6));
    await c.tap(s.view.units[ship]!.pos);
    expect(c.groupPlan.values.toSet(), {s.view.units[ship]!.pos});
    await c.go();
    expect(c.mode, TapMode.normal);
    expect(c.groupPlan, isEmpty);
    for (var i = 0; i < 9; i++) {
      await round(s, c);
    }
    expect(s.view.units.values.where((u) => u.host == ship), hasLength(6));
  });

  test('all can be woken at once', () async {
    final (s, c) = await start();
    await c.send(SetArea(center: _at(3, 4), radius: 2));
    final area = s.view.areas.single;
    for (final u in c.gatheredIn(area)) {
      await c.send(SetOrder(u.id, const Sentry()));
    }
    final units = c.gatheredIn(area);
    expect(units, hasLength(5));
    await c.wake(units);
    expect(units.map((u) => s.view.units[u.id]!.order), everyElement(isNull));
    expect(units.map((u) => u.id), contains(c.selected!.id));
  });

  test('holding an empty field opens the area', () async {
    final (s, c) = await start();
    final opened = <int>[], looked = <int>[];
    c
      ..onOpenArea = opened.add
      ..onInspect = looked.add;
    await c.send(SetArea(center: _at(5, 10), radius: 1));
    c
      ..select(null)
      ..hold(_at(5, 11))
      ..hold(_at(5, 13));
    expect(opened, [0]);
    expect(looked, [_at(5, 13)]);
    expect(s.view.areas, hasLength(1));
  });

  test('a long press marks an area, or manages the one there', () async {
    final (s, c) = await start();
    final opened = <int>[], looked = <int>[], cities = <int>[];
    c
      ..onOpenArea = opened.add
      ..onInspect = looked.add
      ..onOpenCity = cities.add;
    final army = s.view.units.values.first.id;
    c
      ..select(army)
      ..hold(_at(5, 10));
    expect((c.mode, c.areaDraft?.center), (TapMode.area, _at(5, 10)));
    expect((c.selected, looked.single), (null, _at(5, 10)));
    // Another one moves it, and the unit is active again afterwards.
    c.hold(_at(5, 11));
    expect(c.areaDraft?.center, _at(5, 11));
    c.cancelMode();
    expect((c.selected?.id, c.areaDraft), (army, null));
    c.hold(_at(4, 4));
    expect((c.mode, c.selected?.pos), (TapMode.normal, _at(4, 4)));
    c.hold(_city);
    expect(cities, [_city]);
    c
      ..select(army)
      ..hold(_at(4, 5));
    await c.go();
    expect((s.view.areas.single.center, c.selected?.id), (_at(4, 5), army));
    // A tap still tells about the ground.
    c
      ..select(null)
      ..open(_at(4, 6));
    expect((looked.last, opened.length), (_at(4, 6), 0));
    // Units there do not get in the way, cities do.
    c.hold(_at(4, 4));
    expect(opened, [0]);
    c.hold(_city);
    expect(cities, [_city, _city]);
  });

  test('all there are put on guard, those passing by are not', () async {
    final (s, c) = await start();
    await c.send(SetArea(center: _at(4, 5), radius: 1));
    final area = s.view.areas.single;
    final passing = s.view.units.values.firstWhere((u) => u.pos == _at(5, 4));
    await c.send(SetOrder(passing.id, GoTo(_at(4, 12))));
    final units = c.gatheredIn(area);
    expect(units.map((u) => u.pos), {_at(3, 4), _at(4, 4)});
    await c.guard(units);
    expect(c.gatheredIn(area).map((u) => u.order), everyElement(isA<Sentry>()));
    expect(s.view.units[passing.id]!.order, isA<GoTo>());
  });

  testWidgets('holding and dragging marks an area of any size', (tester) async {
    late final LocalSession s;
    late final GameController c;
    await tester.runAsync(() async => (s, c) = await start());
    final camera = MapCamera(s.view.grid);
    await tester.pumpWidget(
      MaterialApp(
        home: MapView(controller: c, camera: camera),
      ),
    );
    camera.moveTo(camera.centerOf(_at(5, 10)));
    await tester.pumpAndSettle();
    final finger = await tester.startGesture(camera.toScreen(5.5, 10.5));
    await tester.pump(const Duration(milliseconds: 700));
    expect((c.areaDraft?.center, c.areaDraft?.radius), (_at(5, 10), 1));
    await finger.moveBy(Offset(camera.tile * 2.6, 0));
    await tester.pump();
    expect((c.areaDraft?.center, c.areaDraft?.radius), (_at(5, 10), 2));
    await finger.moveBy(Offset(camera.tile * 9, 0));
    await finger.up();
    await tester.pumpAndSettle();
    expect((c.areaDraft?.center, c.areaDraft?.radius), (_at(5, 10), 4));
    // Everywhere else, a drag still moves the map.
    c.adjustArea(radius: 1);
    await tester.pumpAndSettle();
    final before = camera.center;
    await tester.dragFrom(camera.toScreen(9.5, 10.5), const Offset(0, 60));
    await tester.pumpAndSettle();
    expect(camera.center, isNot(before));
    expect((c.areaDraft?.center, c.areaDraft?.radius), (_at(5, 10), 1));
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.6),
    (const Size(400, 860), 1.0),
    (const Size(740, 360), 1.0),
    (const Size(1280, 800), 1.0),
    (const Size(800, 1280), 1.0),
  ]) {
    testWidgets('by hand at $size x$scale', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      Future<void> shot(String name) async {
        if (!const bool.fromEnvironment('shots')) return;
        await expectLater(
          find.byType(EmpireApp),
          matchesGoldenFile('${name}_${size.width.toInt()}_$scale.png'),
        );
      }

      Future<void> press(Finder what) async {
        // Lists only build what is close to being seen.
        if (what.evaluate().isEmpty) {
          await tester.scrollUntilVisible(
            what,
            60,
            scrollable: find.byType(Scrollable).last,
          );
        }
        await tester.ensureVisible(what);
        await tester.pumpAndSettle();
        await tester.tap(what);
        await tester.pumpAndSettle();
      }

      final store = SaveStore(MemoryStorage());
      await store.save(_session());
      await tester.pumpWidget(
        EmpireApp(
          store: store,
          online: OnlineStore(MemoryStorage()),
          locale: const Locale('de'),
        ),
      );
      await tester.pumpAndSettle();
      await press(find.textContaining('Anna').last);
      await press(find.text('Zug beginnen'));
      final c = tester.widget<MapView>(find.byType(MapView)).controller;

      await press(find.byTooltip('Sammelflächen'));
      await press(find.text('Sammelfläche anlegen'));
      expect(find.textContaining('Tippe auf die Mitte'), findsOneWidget);
      expect(find.text('Speichern'), findsNothing);
      await c.tap(_at(7, 5));
      await tester.pumpAndSettle();
      expect(find.textContaining('6 an Land'), findsOneWidget);
      final map = find.byType(MapView);
      final camera = tester.widget<MapView>(map).camera;
      Offset at(int x, int y) =>
          tester.getTopLeft(map) + camera.toScreen(x + 0.5, y + 0.5);
      Future<void> drag(Offset from, Offset by, {bool wait = false}) async {
        final finger = await tester.startGesture(from);
        if (wait) await tester.pump(const Duration(milliseconds: 700));
        for (var i = 0; i < 10; i++) {
          await finger.moveBy(by / 10);
          await tester.pump();
        }
        await finger.up();
        await tester.pumpAndSettle();
      }

      // On a phone, the map is first moved and made smaller.
      camera
        ..zoom(22 / camera.tile, Offset.zero)
        ..moveTo(camera.centerOf(_at(7, 5)));
      await tester.pumpAndSettle();
      final t = camera.tile, before = camera.center;
      (int, int) draft() => (c.areaDraft!.center, c.areaDraft!.radius);
      // The middle moves it, whether the finger waits first or not.
      await drag(at(7, 5), Offset(-t, 0));
      expect(draft(), (_at(6, 5), 1));
      await drag(at(6, 5), Offset(t, 0), wait: true);
      expect(draft(), (_at(7, 5), 1));
      // Its border changes the size, also from a corner and back.
      final edge = Offset(t * 1.45, 0);
      await drag(at(7, 5) - edge, Offset(-t * 2, 0));
      expect(draft(), (_at(7, 5), 3));
      await drag(at(7, 5) - Offset(t * 3.4, 0), Offset(t, 0));
      expect(draft(), (_at(7, 5), 2));
      expect(camera.center, before, reason: 'the map stays');
      expect(find.textContaining('5 × 5 Felder'), findsOneWidget);
      for (var i = 0; i < 2; i++) {
        await press(find.byTooltip('Mehr'));
      }
      expect(
        find.text('Bescheid geben, sobald 2 Einheiten da sind'),
        findsOneWidget,
      );
      await shot('mark');
      await press(find.text('Nur Wasser'));
      expect(find.textContaining('an Land'), findsNothing);
      await press(find.text('Nur Land'));
      expect(find.textContaining('auf dem Wasser'), findsNothing);
      await press(find.text('Speichern'));
      expect(c.view.areas.single.calls, 2);
      expect(c.view.areas.single.only, Domain.land);

      c.show(_at(7, 5));
      await tester.pumpAndSettle();
      await shot('map');
      c.hold(_at(7, 7));
      await tester.pumpAndSettle();
      expect(find.text('Sammelfläche A'), findsOneWidget);
      expect(find.text('2 × Armee'), findsOneWidget);
      expect(find.text('Wecken'), findsNothing);
      await press(find.text('Alle auf Wache'));
      expect(find.text('Wecken'), findsOneWidget);
      expect(find.text('Alle auf Wache'), findsNothing);
      await shot('area');
      await press(find.text('Losschicken'));
      expect(find.textContaining('Ziel für 2 Einheiten'), findsOneWidget);
      await c.tap(_at(4, 9));
      await tester.pumpAndSettle();
      expect(find.textContaining('2 von 2 Einheiten'), findsOneWidget);
      await shot('group');
      await press(find.text('Los'));
      expect(c.view.units.values.where((u) => u.order is GoTo), hasLength(2));

      c.onOpenCity!(_city);
      await tester.pumpAndSettle();
      final stay = find.text('Jedes Mal fragen');
      await tester.scrollUntilVisible(
        stay,
        80,
        scrollable: find.byType(Scrollable).last,
      );
      await press(stay);
      expect(c.view.ownCities[_city]!.keeps, isTrue);
      expect(find.textContaining('auf deinen Befehl'), findsOneWidget);
      await shot('city');
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle(const Duration(seconds: 6));
    });
  }
}
