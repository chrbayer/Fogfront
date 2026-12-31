import 'package:empire_app/game_controller.dart';
import 'package:empire_app/main.dart';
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

const _city = 2 * 20 + 2, _enemyCity = 14 * 20 + 18;

/// A transport with an escort south of it that has just stopped, and foreign
/// ships at [foes]. An army of the same player waits for an order as well.
(LocalSession, int, int) _session(Map<int, UnitType> foes) {
  const grid = Grid(20, 16);
  final game = GameState(
    rules: RuleSet.standard,
    grid: grid,
    terrain: [
      for (var p = 0; p < grid.size; p++)
        grid.x(p) < 4 || grid.x(p) > 16 ? Terrain.land : Terrain.sea,
    ],
    cities: {
      _city: City(pos: _city, owner: 0, production: UnitType.battleship),
      _enemyCity: City(
        pos: _enemyCity,
        owner: 1,
        production: UnitType.battleship,
      ),
    },
    units: {},
    players: [
      for (var i = 0; i < 2; i++) PlayerState(explored: Uint8List(grid.size)),
    ],
    rng: Rng(1),
  );
  Unit add(int owner, UnitType type, int pos) {
    final id = game.players[owner].nextUnit++ * GameState.maxPlayers + owner;
    return game.units[id] = Unit(
      id: id,
      owner: owner,
      type: type,
      pos: pos,
      hp: game.rules[type].hp,
      movesLeft: game.rules[type].speed,
    );
  }

  add(0, UnitType.army, _city + 1);
  final ship = add(0, UnitType.transport, _at(8, 7))..order = const Sentry();
  final guard = add(0, UnitType.destroyer, _at(8, 8));
  foes.forEach((pos, type) => add(1, type, pos));
  // Nobody is surprised any more.
  updateKnowledge(game);
  ship.order = const Sentry();
  guard
    ..order = null
    ..guards = ship.id;
  return (
    LocalSession.start(id: 'test', names: ['Anna', 'Ben'], state: game),
    ship.id,
    guard.id,
  );
}

int _at(int x, int y) => y * 20 + x;

Future<(LocalSession, GameController, int)> _start(
  Map<int, UnitType> foes,
) async {
  final (s, _, guard) = _session(foes);
  final c = GameController(s, advanceDelay: const Duration(hours: 1));
  addTearDown(c.dispose);
  await c.startTurn();
  return (s, c, guard);
}

void main() {
  test('a threatened escort comes first and suggests to attack', () async {
    final (s, c, guard) = await _start({_at(9, 7): UnitType.transport});
    expect(c.selected?.id, guard);
    expect((c.preview?.target, c.preview?.kind), (_at(9, 7), PlanKind.step));
    final before = s.view.units[guard]!;
    expect(before.movesLeft, 3, reason: 'nothing happens by itself');
    await c.go();
    expect(s.view.contacts.contains(_at(9, 7)), isFalse);
    await c.session.send(const EndTurn());
    await c.startTurn();
    expect(s.names, hasLength(2));
  });

  test('whoever is next to the ship is more important', () async {
    final (_, c, _) = await _start({
      _at(8, 9): UnitType.transport,
      _at(9, 7): UnitType.battleship,
    });
    expect(c.preview?.target, _at(9, 7));
  });

  test('without anybody to attack it only asks', () async {
    final (_, c, guard) = await _start({_at(9, 6): UnitType.destroyer});
    expect((c.selected?.id, c.preview), (guard, null));
    // Closer, the enemy can be attacked.
    await c.move(_at(9, 7));
    expect(c.preview?.target, _at(9, 6));
  });

  test('left alone, it no longer counts as waiting', () async {
    final (s, c, guard) = await _start({_at(9, 7): UnitType.destroyer});
    expect(c.waiting.map((u) => u.id), contains(guard));
    c.next();
    expect(c.selected?.type, UnitType.army);
    expect(c.waiting.map((u) => u.id), isNot(contains(guard)));
    c.select(guard);
    await c.order(null);
    expect(s.view.units[guard]!.guards, isNull);
    expect(c.waiting.map((u) => u.id), contains(guard));
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.6),
    (const Size(400, 860), 1.0),
    (const Size(740, 360), 1.0),
    (const Size(1280, 800), 1.0),
  ]) {
    testWidgets('one tap attacks at $size x$scale', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final (s, _, guard) = _session({_at(9, 7): UnitType.destroyer});
      final store = SaveStore(MemoryStorage());
      await store.save(s);
      await tester.pumpWidget(
        EmpireApp(
          store: store,
          online: OnlineStore(MemoryStorage()),
          locale: const Locale('de'),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> press(Finder what) async {
        await tester.ensureVisible(what);
        await tester.pumpAndSettle();
        await tester.tap(what);
        await tester.pumpAndSettle();
      }

      await press(find.textContaining('Anna').last);
      await press(find.text('Zug beginnen'));
      final c = tester.widget<MapView>(find.byType(MapView)).controller;
      expect(c.selected?.id, guard);
      expect(find.textContaining('50 %'), findsWidgets);
      if (const bool.fromEnvironment('shots')) {
        await expectLater(
          find.byType(EmpireApp),
          matchesGoldenFile('escort_${size.width.toInt()}_$scale.png'),
        );
      }
      await press(find.text('Abbrechen'));
      expect(find.textContaining('zurück ins Geleit'), findsOneWidget);
      await c.tap(_at(9, 7), precise: false);
      await tester.pumpAndSettle();
      await press(find.text('Los'));
      await tester.pumpAndSettle(const Duration(seconds: 2));
      final own = c.view.units[guard];
      expect(own == null || !c.view.contacts.contains(_at(9, 7)), isTrue);
      expect(tester.takeException(), isNull);
    });
  }
}
