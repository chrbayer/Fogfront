import 'dart:convert';

import 'package:empire_ai/empire_ai.dart';
import 'package:empire_app/game_controller.dart';
import 'package:empire_app/session/game_session.dart';
import 'package:empire_app/session/save_store.dart';
import 'package:empire_app/texts.dart';
import 'package:empire_core/empire_core.dart';
// ignore: implementation_imports
import 'package:empire_core/src/engine.dart' show updateKnowledge;
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  test('the device is locked between two turns', () async {
    final s = newSession();
    expect(s.locked, isTrue);
    expect(await s.send(const EndTurn()), Violation.notYourTurn);
    await s.unlock();
    expect(s.view.player, 0);
    await s.send(const EndTurn());
    expect(s.locked, isTrue);
    expect(s.view.player, 1);
    expect(s.report, isEmpty);
  });

  test('a report survives saving and is shown only to its player', () async {
    final storage = MemoryStorage();
    final store = SaveStore(storage);
    final s = newSession();
    while (true) {
      await s.unlock();
      if (s.view.units.isNotEmpty) break;
      final city = s.view.ownCities.keys.first;
      await s.send(SetProduction(city, UnitType.army));
      await s.send(const EndTurn());
      if (s.turn == 7) break;
    }
    expect(s.locked, isTrue);
    await store.save(s);
    final loaded = (await store.load('test'))!;
    expect(loaded.locked, isTrue);
    await loaded.unlock();
    expect(loaded.report.whereType<UnitBuilt>(), hasLength(1));
    expect(loaded.view.units, hasLength(1));
  });

  test('a player whose opponent has nothing to do keeps the device', () async {
    final s = newSession();
    await s.unlock();
    await s.send(SetProduction(s.view.ownCities.keys.first, UnitType.army));
    await s.send(const EndTurn());
    await s.unlock();
    await s.send(SetProduction(s.view.ownCities.keys.first, UnitType.fighter));
    await s.send(const EndTurn());
    expect((s.turn, s.view.player, s.locked), (7, 0, true));
    await s.unlock();
    expect(s.report.whereType<UnitBuilt>(), hasLength(1));
    expect(s.report.whereType<TurnsSkipped>().single.count, 5);
    await s.send(const EndTurn());
    expect((s.turn, s.view.player, s.locked), (8, 0, false));
    expect(s.report.whereType<UnitBuilt>(), isEmpty);
    expect(s.view.units, hasLength(1));
  });

  test('every discovered city is in the report of that very turn', () async {
    var discovered = 0;
    for (var seed = 0; seed < 6; seed++) {
      final s = newSession(seed: seed);
      final known = [<int>{}, <int>{}];
      while (s.turn < 40) {
        await s.unlock();
        for (final c in s.view.ownCities.values) {
          known[s.view.player].add(c.pos);
          if (c.production == null) {
            await s.send(SetProduction(c.pos, UnitType.army));
          }
        }
        for (final u in s.view.units.values) {
          if (u.order == null) await s.send(SetOrder(u.id, const Explore()));
        }
        final reported = [
          for (final e in s.report.whereType<CityDiscovered>()) e.city,
        ];
        final fresh = s.view.knownCities.keys
            .where(known[s.view.player].add)
            .toList();
        expect(reported, unorderedEquals(fresh));
        discovered += fresh.length;
        await s.send(EndTurn(untilEvent: seed.isOdd));
      }
    }
    expect(discovered, greaterThan(10));
  });

  group('computer players', () {
    Future<void> build(LocalSession s) async {
      for (final c in s.view.ownCities.values) {
        if (c.production == null) {
          await s.send(SetProduction(c.pos, UnitType.army));
        }
      }
    }

    test('move in the background while nothing else is possible', () async {
      final s = newSession(computers: [null, ComputerLevel.normal]);
      expect(s.isSolo, isTrue);
      await s.unlock();
      await build(s);
      final done = s.send(const EndTurn());
      expect((s.busy, s.locked), (true, false));
      expect(await s.send(const EndTurn()), Violation.notYourTurn);
      await done;
      expect((s.busy, s.locked, s.view.player), (false, false, 0));
      expect(s.view.isMyTurn, isTrue);
      expect(s.turn, 7);
    });

    test('hide the map between two humans', () async {
      final s = newSession(
        players: 3,
        computers: [null, ComputerLevel.easy, null],
      );
      await s.unlock();
      await build(s);
      final done = s.send(const EndTurn());
      expect((s.busy, s.locked), (true, true));
      await done;
      expect((s.busy, s.locked, s.view.player), (false, true, 2));
    });

    test('continue after the app was closed during their turn', () async {
      final s = newSession(
        players: 3,
        computers: [ComputerLevel.normal, null, ComputerLevel.easy],
      );
      final json = jsonEncode(s.toJson());
      final loaded = LocalSession.fromJson(
        jsonDecode(json) as Map<String, dynamic>,
      );
      expect(loaded.computers, s.computers);
      await loaded.resume();
      expect(
        (loaded.view.player, loaded.locked, loaded.busy),
        (1, true, false),
      );
      await loaded.unlock();
      expect(loaded.view.isMyTurn, isTrue);
      // Nobody but humans can read a report.
      expect((loaded.toJson()['pending'] as List).first, isEmpty);
    });

    test('win or go on alone when the last human gives up', () async {
      final s = newSession(
        players: 3,
        computers: [null, ComputerLevel.normal, ComputerLevel.normal],
      );
      await s.unlock();
      await s.send(const Resign());
      expect((s.isOver, s.humanWon, s.busy), (true, false, false));
      expect(s.view.player, 0);
    });

    test('games from before still load', () {
      final json = newSession().toJson()..remove('computers');
      final s = LocalSession.fromJson(
        jsonDecode(jsonEncode(json)) as Map<String, dynamic>,
      );
      expect(s.computers, [null, null]);
      expect(s.isSolo, isFalse);
    });
  });

  test('saved games are listed, damaged ones cannot be loaded', () async {
    final storage = MemoryStorage();
    final store = SaveStore(storage);
    final s = newSession(players: 3);
    await store.save(s);
    expect((await store.list()).single.names, ['Anna', 'Ben', 'Cleo']);
    final again = (await store.load('test'))!;
    expect(jsonEncode(again.toJson()), jsonEncode(s.toJson()));

    storage.values['game.test'] = '{"id":"test"}';
    storage.values['info.other'] = 'nonsense';
    expect(await store.load('test'), isNull);
    expect(await store.list(), hasLength(1));
    await store.delete('test');
    expect(await store.list(), isEmpty);
  });

  group('taps', () {
    test('next to the unit move it, further away preview a route', () async {
      final s = newSession();
      await playUntilArmy(s);
      final c = GameController(s, advanceDelay: Duration.zero);
      addTearDown(c.dispose);
      expect(c.selectNext(), isTrue);
      final army = c.selected!;
      final view = s.view;
      final near = view.grid
          .neighbors(army.pos)
          .firstWhere(
            (p) =>
                view.terrain[p] == Terrain.land &&
                !view.knownCities.containsKey(p),
          );
      final far = [
        for (var p = 0; p < view.grid.size; p++)
          if (view.grid.distance(p, army.pos) == 3 && view.terrain[p] == null)
            p,
      ].firstWhere((p) => view.routes.route(army, p) != null);

      await c.tap(far);
      expect(c.preview!.target, far);
      expect(s.view.units[army.id]!.pos, army.pos);
      await c.tap(near);
      expect(s.view.units[army.id]!.pos, near);
    });

    test('a second tap on the target starts the journey', () async {
      final s = newSession();
      await playUntilArmy(s);
      final c = GameController(s, advanceDelay: Duration.zero);
      addTearDown(c.dispose);
      c.selectNext();
      final army = c.selected!;
      final far = [
        for (var p = 0; p < s.view.grid.size; p++)
          if (s.view.grid.distance(p, army.pos) == 4) p,
      ].firstWhere((p) => s.view.routes.route(army, p) != null);
      await c.tap(far);
      final first = c.preview!.path!.first;
      expect(c.preview!.turns, c.preview!.path!.length - 1);
      await c.tap(far);
      expect(s.view.units[army.id]!.pos, first);
    });

    test('a foreign city is approached but not attacked', () async {
      final s = newSession();
      await playUntilArmy(s);
      final c = GameController(s, advanceDelay: Duration.zero);
      addTearDown(c.dispose);
      c.selectNext();
      await c.order(const Explore());
      // Explore until some other city is at least two steps away.
      while (true) {
        await s.send(const EndTurn());
        await s.unlock();
        if (s.view.player != 0 || s.view.units.isEmpty) continue;
        final army = s.view.units.values.first;
        c.select(army.id);
        for (final city in s.view.knownCities.keys) {
          if (s.view.ownCities.containsKey(city)) continue;
          if (s.view.grid.distance(city, army.pos) < 2) continue;
          await c.tap(city);
          final stop = c.preview!.destination;
          if (stop == null) continue;
          expect(c.preview!.target, city);
          expect(s.view.grid.distance(stop, city), 1);
          await c.tap(city);
          expect(c.preview, isNull);
          return;
        }
        if (army.order == null) await c.order(const Explore());
        expect(s.turn, lessThan(100));
      }
    });

    test('nothing reacts while the device is locked', () async {
      final s = newSession();
      final c = GameController(s);
      addTearDown(c.dispose);
      var opened = false;
      c.onOpenCity = (_) => opened = true;
      final city = s.view.ownCities.keys.first;
      await c.tap(city);
      c.open(city);
      expect(opened, isFalse);
      expect(c.waiting, isNotNull);
    });
  });

  group('control', () {
    Future<(LocalSession, GameController)> harbour({
      Duration delay = Duration.zero,
    }) async {
      final s = harbourSession();
      final c = GameController(s, advanceDelay: delay);
      addTearDown(c.dispose);
      await c.startTurn();
      return (s, c);
    }

    List<Unit> idleArmies(LocalSession s) => [
      for (final u in s.view.units.values)
        if (u.type == UnitType.army && u.host == null && u.order == null) u,
    ];
    int landNextTo(LocalSession s, int pos) => s.view.grid
        .neighbors(pos)
        .firstWhere((n) => s.view.terrain[n] == Terrain.land);

    test('taps meant for the last unit do not reach the next one', () async {
      final (s, c) = await harbour(delay: const Duration(milliseconds: 50));
      final army = idleArmies(s).first;
      c.select(army.id, led: true);
      final to = landNextTo(s, army.pos);
      await c.tap(to);
      expect(s.view.units[army.id]!.pos, to);
      expect(c.isSwitching, isTrue);
      await c.tap(army.pos);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(c.selected!.id, isNot(army.id));
      expect(c.isSwitching, isTrue);
      final before = s.view.units[c.selected!.id]!.pos;
      await c.tap(to);
      expect(c.preview, isNull);
      expect(c.selected!.pos, before);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(c.isSwitching, isFalse);
    });

    test('a unit without moves plans the way to the next field', () async {
      final (s, c) = await harbour();
      final army = idleArmies(s).first;
      final home = army.pos;
      c.select(army.id);
      await c.tap(landNextTo(s, home));
      c.select(army.id);
      expect(c.selected!.movesLeft, 0);
      await c.tap(home);
      expect(c.preview!.path, [home]);
      expect(c.preview!.turns, 1);
      await c.go();
      expect(s.view.units[army.id]!.order, isA<GoTo>());
    });

    test('a unit can be left alone without skipping it', () async {
      final (s, c) = await harbour();
      final [last, ...others] = c.waiting;
      for (final u in others) {
        c.select(u.id);
        await c.send(SetOrder(u.id, const Sentry()));
      }
      c.selectNext();
      expect((c.selected!.id, c.openIssues), (last.id, 1));

      // Next takes it away and brings it back, it goes on waiting.
      c.next();
      expect((c.selected, c.openIssues), (null, 1));
      c.next();
      expect(c.selected!.id, last.id);

      // Whoever chooses a unit is not taken back to the last one.
      final guard = others.firstWhere((u) => u.type == UnitType.army);
      c.select(guard.id);
      final from = s.view.units[guard.id]!.pos;
      await c.send(SetOrder(guard.id, null));
      final to = landNextTo(s, from);
      await c.tap(to);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(s.view.units[guard.id]!.pos, to);
      expect(c.selected, isNull);

      // Now it stands alone, and a tap on itself leaves it.
      await c.tap(to);
      expect(c.selected!.id, guard.id);
      await c.tap(to);
      expect(c.selected, isNull);
      var opened = 0;
      c.onOpenCity = (_) => opened++;
      await c.tap(from);
      expect(opened, 1);
    });

    test('units in a city next to it can be chosen instead', () async {
      final (s, c) = await harbour();
      final army = idleArmies(s).first, city = army.pos;
      final to = landNextTo(s, city);
      c.select(army.id);
      await c.tap(to);
      for (var i = 0; i < 2; i++) {
        await s.send(const EndTurn());
        await s.unlock();
      }
      c.select(army.id);
      expect(c.selected!.movesLeft, 1);
      await c.tap(city);
      expect(s.view.units[army.id]!.pos, to);
      expect(c.preview!.kind, PlanKind.step);
      final others = c.othersAt(city);
      expect(others, hasLength(greaterThan(3)));
      expect(others.any((u) => u.host != null), isTrue);
      c.select(others.last.id);
      expect((c.preview, c.selected!.id), (null, others.last.id));
      c.select(army.id);
      await c.tap(city);
      await c.tap(city);
      expect(s.view.units[army.id]!.pos, city);
    });

    test(
      'next goes through all waiting units before it starts again',
      () async {
        final (s, c) = await harbour();
        final all = {for (final u in c.waiting) u.id};
        expect(all.length, greaterThan(2));
        await c.send(SetProduction(s.view.ownCities.keys.first, null));
        final opened = <int>[];
        c.onOpenCity = opened.add;
        for (var round = 0; round < 3; round++) {
          final seen = <int>{if (round == 0) c.selected!.id};
          while (seen.length < all.length) {
            c.next();
            expect(seen.add(c.selected!.id), isTrue, reason: 'round $round');
          }
          expect(seen, all);
          // The idle city follows once, after the first round.
          if (round == 0) c.next();
          expect(opened, hasLength(1));
        }
      },
    );

    test('next leads to units, then once to each idle city', () async {
      final (s, c) = await harbour();
      final city = s.view.ownCities.keys.first;
      await c.send(SetProduction(city, null));
      final opened = <int>[];
      c.onOpenCity = opened.add;
      expect(c.openIssues, c.waiting.length + 1);
      for (final u in c.waiting) {
        c.select(u.id);
        await c.send(SetOrder(u.id, const Sentry()));
      }
      expect(c.openIssues, 1);
      c.next();
      expect(opened, [city]);
      expect((c.openIssues, c.warnings.cities), (0, 1));
      c.showWarning();
      expect(opened, [city, city]);
    });

    test('loading leaves guards alone, who can board one by one', () async {
      final (s, c) = await harbour();
      final ship = c.selected!;
      final guard = s.view.units.values.firstWhere((u) => u.order is Sentry);
      for (final u in idleArmies(s).skip(1)) {
        await c.send(SetOrder(u.id, const Sentry()));
      }
      c.select(ship.id);
      await c.loadAll();
      expect(c.cargoOf(ship), hasLength(3));
      expect(c.loadable(ship), isEmpty);
      c.select(guard.id);
      await c.board();
      expect(s.view.units[guard.id]!.host, ship.id);

      c.select(ship.id);
      await c.unloadAll();
      expect(c.boardingOnDeparture(s.view.units[ship.id]!), 0);
      expect(c.loadable(s.view.units[ship.id]!), hasLength(4));
    });

    test('a rally point is shown until something else is selected', () async {
      final (s, c) = await harbour();
      final city = s.view.ownCities.keys.first;
      var told = 0;
      c.onRallySet = () => told++;
      c.chooseRallyPoint(city);
      final to = landNextTo(s, city);
      await c.tap(to);
      expect(told, 0);
      await c.tap(to);
      expect(s.view.ownCities[city]!.rallyPoint, to);
      expect((told, c.rallyShown, c.mode), (1, city, TapMode.normal));
      c.next();
      expect(c.rallyShown, isNull);
      c.showRallyPoint(city);
      expect(c.rallyShown, city);
    });

    test('the report survives closing the app during a turn', () async {
      final s = newSession();
      await playUntilArmy(s);
      final built = s.report.whereType<UnitBuilt>().length;
      expect(built, 1);
      final again = LocalSession.fromJson(
        jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
      );
      expect(again.report, isEmpty);
      await again.unlock();
      expect(again.report.whereType<UnitBuilt>(), hasLength(built));
    });
  });

  test('showing a place leaves no other unit active', () async {
    final s = harbourSession();
    final c = GameController(s, advanceDelay: Duration.zero);
    addTearDown(c.dispose);
    int? shown;
    c.onFocus = (pos, {center = false}) => shown = pos;
    await c.startTurn();
    final ship = c.selected!;
    final army = s.view.units.values.last;
    c.show(ship.pos, unit: army.id);
    expect((c.selected!.id, shown), (army.id, army.pos));

    // Only a place: the next tap there must not send anyone.
    c.show(0);
    expect((c.selected, shown), (null, 0));
    await c.tap(0);
    expect(s.view.units.values.every((u) => u.pos == ship.pos), isTrue);

    // A unit that is gone.
    c.show(3, unit: 99999);
    expect((c.selected, shown), (null, 3));
  });

  test(
    'troops on board ask only to attack or after an order to land',
    () async {
      // The start city of the first player, a ship next to it and two armies.
      final state = newSession().toJson()['state'] as Map<String, dynamic>;
      final game = GameState.fromJson(state);
      final grid = game.grid;
      final coast = [
        for (var p = 0; p < grid.size; p++)
          if (game.terrain[p] == Terrain.sea &&
              grid.neighbors(p).any((n) => game.terrain[n] == Terrain.land) &&
              grid.neighbors(p).every((n) => !game.cities.containsKey(n)))
            p,
      ].first;
      game.players[0].nextUnit = 10;
      Unit unit(int id, UnitType type, {int? host}) => Unit(
        id: id * GameState.maxPlayers,
        owner: 0,
        type: type,
        pos: coast,
        hp: game.rules[type].hp,
        movesLeft: game.rules[type].speed,
        host: host,
      );
      final ship = unit(1, UnitType.transport);
      for (final u in [
        ship,
        unit(2, UnitType.army, host: ship.id),
        unit(3, UnitType.army, host: ship.id)..order = const Sentry(),
      ]) {
        game.units[u.id] = u;
      }
      updateKnowledge(game);
      final s = LocalSession.start(
        id: 'test',
        names: ['Anna', 'Ben'],
        state: game,
      );
      final c = GameController(s, advanceDelay: Duration.zero);
      addTearDown(c.dispose);
      await c.startTurn();
      expect(c.waiting.map((u) => u.id), [ship.id]);
      expect(c.selected!.id, ship.id);
      await c.land();
      expect(c.waiting, hasLength(3));
      expect(c.selected!.type, UnitType.army);
      c.skip();
      expect(c.selected!.type, UnitType.army);
      c.skip();
      expect(c.selected!.id, ship.id);

      // A foreign city next to the ship is worth asking at once.
      final shore = grid
          .neighbors(coast)
          .firstWhere((n) => game.terrain[n] == Terrain.land);
      game.cities[shore] = City(pos: shore, owner: 1);
      updateKnowledge(game);
      final near = GameController(
        LocalSession.start(id: 'test', names: ['Anna', 'Ben'], state: game),
        advanceDelay: Duration.zero,
      );
      addTearDown(near.dispose);
      await near.startTurn();
      expect(near.waiting.map((u) => u.type), [
        UnitType.transport,
        UnitType.army,
      ]);
    },
  );

  group('a turn starts at', () {
    late LocalSession s;
    late GameController c;
    late int city;

    void start(int seed) {
      s = newSession(seed: seed, computers: [null, ComputerLevel.easy]);
      c = GameController(s, advanceDelay: Duration.zero);
      addTearDown(c.dispose);
      city = s.view.ownCities.keys.first;
    }

    test('a city without production, then a waiting unit', () async {
      start(0);
      expect(await c.startTurn(newMap: true), city);
      await s.send(SetProduction(city, UnitType.army));
      await s.send(const EndTurn(untilEvent: true));
      final pos = await c.startTurn();
      expect(c.selected, isNotNull);
      expect(pos, c.selected!.pos);
    });

    test('an incident, or nowhere if all goes as planned', () async {
      var incidents = 0;
      var quiet = 0;
      for (var seed = 0; seed < 5; seed++) {
        start(seed);
        await c.startTurn(newMap: true);
        await s.send(SetProduction(city, UnitType.army));
        await s.send(const EndTurn(untilEvent: true));
        await c.startTurn();
        await s.send(SetProduction(city, UnitType.battleship));
        await c.order(const Explore());
        while (s.turn < 40 && !s.isOver) {
          await s.send(const EndTurn());
          final pos = await c.startTurn();
          if (c.selected != null) {
            expect(pos, c.selected!.pos);
            await c.order(const Sentry());
            continue;
          }
          final places = [
            for (final e in s.report)
              if (e is! UnitMoved && e is! UnitBuilt) ?positionOf(e),
          ];
          if (places.isNotEmpty) {
            incidents++;
            expect(pos, places.last);
          } else if (s.view.units.values.every((u) => u.order != null)) {
            quiet++;
            expect(pos, isNull);
          }
        }
      }
      expect(incidents, greaterThan(0));
      expect(quiet, greaterThan(0));
    });
  });

  test('ending a turn warns about idle units and cities', () async {
    final s = newSession();
    final c = GameController(s, advanceDelay: Duration.zero);
    addTearDown(c.dispose);
    await c.startTurn();
    expect(c.warnings, (units: 0, cities: 1, fighters: 0));
    await playUntilArmy(s);
    expect(c.warnings.units, 1);
    c.selectNext();
    c.skip();
    expect(c.warnings.units, 0);
  });
}
