import 'dart:convert';

import 'package:empire_core/empire_core.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  // Two continents, each with an own city.
  const map =
      '0########..#######\n'
      '#########..#######\n'
      '#########..#######\n'
      '#########..######0\n'
      '#########..######1';

  /// Areas only make use of what the player knows.
  TestGame known() {
    final g = TestGame(map);
    for (final p in g.state.players) {
      p.explored.fillRange(0, p.explored.length, 1);
      for (final c in g.state.cities.values) {
        p.knownCities[c.pos] = c.owner;
      }
    }
    return g;
  }

  SetArea area(TestGame g, int x, int y, {int radius = 1, int? calls}) =>
      SetArea(center: g.at(x, y), radius: radius, calls: calls);

  /// Lets the city at [pos] finish a unit of [type] at the start of the next
  /// turn, and returns it.
  Unit build(TestGame g, int pos, [UnitType type = UnitType.army]) {
    final before = g.state.unitsOf(0).map((u) => u.id).toSet();
    g.state.cities[pos]!
      ..production = type
      ..progress = 500;
    g.endRound();
    g.state.cities[pos]!.production = null;
    return g.state.unitsOf(0).singleWhere((u) => !before.contains(u.id));
  }

  test('new units go to the nearest area on their own continent', () {
    final g = known();
    g.run(area(g, 5, 2));
    g.run(area(g, 13, 1));
    expect(viewFor(g.state, 0).areas.map((a) => a.name), ['A', 'B']);
    for (final (city, center) in [
      (g.at(0, 0), g.at(5, 2)),
      (g.at(17, 3), g.at(13, 1)),
    ]) {
      final army = build(g, city);
      expect(army.order, isA<Gather>());
      expect((army.order! as Gather).spot, center);
      for (var i = 0; i < 8; i++) {
        g.endRound();
      }
      expect(g.unit(army.id).pos, center);
      expect(g.unit(army.id).order, isA<Sentry>());
    }
  });

  test('a full area passes others on to the next one', () {
    final g = known();
    g.run(area(g, 3, 2));
    g.run(area(g, 7, 2));
    for (var i = 0; i < 10; i++) {
      expect(build(g, g.at(0, 0)).order, isA<Gather>());
      final spots = [
        for (final u in g.state.unitsOf(0))
          if (u.order case Gather(:final spot)) spot else u.pos,
      ];
      expect(spots.toSet(), hasLength(i + 1), reason: 'one field for each');
    }
    for (var i = 0; i < 15; i++) {
      g.endRound();
    }
    final units = g.state.unitsOf(0).toList();
    expect({for (final u in units) u.pos}, hasLength(10));
    expect(units.every((u) => u.order is Sentry), isTrue);
    int inside(int x) => units
        .where((u) => g.state.grid.distance(u.pos, g.at(x, 2)) <= 1)
        .length;
    // Whoever comes by while the last field is just being crossed goes on.
    expect(inside(3), greaterThan(7));
    expect(inside(3) + inside(7), 10);
  });

  test('without room or a way, new units stay and ask', () {
    final g = known();
    g.run(area(g, 13, 1));
    expect(build(g, g.at(0, 0)).order, isNull);
    final army = g.add(0, UnitType.army, 1, 1);
    g.reject(SetOrder(army, const Gather()), Violation.invalidTarget);
  });

  test('unexplored land is no place to wait', () {
    final g = TestGame(map);
    g.run(area(g, 5, 2));
    expect(build(g, g.at(0, 0)).order, isNull);
  });

  test('cities can keep their units or have a rally point of their own', () {
    final g = known();
    final city = g.at(0, 0);
    g.run(area(g, 5, 2));
    g.run(KeepUnits(city, true));
    expect(viewFor(g.state, 0).ownCities[city]!.keeps, isTrue);
    expect(build(g, city).order, isNull);
    g.run(SetRallyPoint(city, g.at(3, 3)));
    expect(g.state.cities[city]!.keeps, isFalse);
    expect((build(g, city).order! as GoTo).target, g.at(3, 3));
    g.run(KeepUnits(city, true));
    expect(g.state.cities[city]!.rallyPoint, isNull);
    g.run(KeepUnits(city, false));
    expect(build(g, city).order, isA<Gather>());
    g.reject(KeepUnits(g.at(17, 4), true), Violation.unknownCity);
  });

  test('can be for troops or ships only', () {
    for (final only in [Domain.land, Domain.sea]) {
      final g = known();
      final port = g.at(8, 0);
      g.state.cities[port] = City(pos: port, owner: 0);
      g.run(SetArea(center: g.at(8, 3), radius: 1, calls: 1, only: only));
      final planner = viewFor(g.state, 0).routes;
      final room = planner.roomIn(g.state.players[0].areas.single);
      expect(
        (room.troops > 0, room.ships > 0),
        (only == Domain.land, only == Domain.sea),
      );
      final army = build(g, port), ship = build(g, port, UnitType.transport);
      final (sent, asks) = only == Domain.land ? (army, ship) : (ship, army);
      expect(sent.order, isA<Gather>());
      expect(asks.order, isNull);
      g.reject(SetOrder(asks.id, const Gather()), Violation.invalidTarget);
      final saved = RallyArea.fromJson(
        g.state.players[0].areas.single.toJson(),
      );
      expect(saved.only, only);
    }
    final g = known();
    g.reject(
      SetArea(center: g.at(8, 3), radius: 1, only: Domain.air),
      Violation.invalidTarget,
    );
  });

  test('at the coast, troops and ships gather on their own side', () {
    final g = known();
    final port = g.at(8, 0);
    g.state.cities[port] = City(pos: port, owner: 0);
    g.run(area(g, 8, 3));
    final army = build(g, port), ship = build(g, port, UnitType.transport);
    final spots = [
      for (final u in [army, ship]) (u.order! as Gather).spot!,
    ];
    expect(g.state.terrain[spots[0]], Terrain.land);
    expect(g.state.terrain[spots[1]], Terrain.sea);
    for (var i = 0; i < 5; i++) {
      g.endRound();
    }
    expect([g.unit(army.id).pos, g.unit(ship.id).pos], spots);
  });

  test('aircraft do not gather', () {
    final g = known();
    g.run(area(g, 5, 2));
    expect(build(g, g.at(0, 0), UnitType.fighter).order, isNull);
    final fighter = g.add(0, UnitType.fighter, 1, 1);
    g.reject(SetOrder(fighter, const Gather()), Violation.invalidTarget);
  });

  test('those under way follow if an area is moved, and stop without one', () {
    final g = known();
    g.run(area(g, 7, 2));
    final army = g.add(0, UnitType.army, 1, 2);
    g.run(SetOrder(army, const Gather()));
    expect(g.unit(army).pos, g.at(2, 2));
    g.run(SetArea(id: 0, center: g.at(2, 4), radius: 1));
    g.endRound();
    g.run(const RunOrders());
    expect(g.unit(army).order, isNot(isNull));
    for (var i = 0; i < 3; i++) {
      g.endRound();
    }
    expect(g.unit(army).pos, g.at(2, 4));

    final other = g.add(0, UnitType.army, 7, 0);
    g.run(SetOrder(other, const Gather()));
    g.run(const RemoveArea(0));
    expect(viewFor(g.state, 0).areas, isEmpty);
    g.endRound();
    g.run(const RunOrders());
    expect(g.unit(other).order, isNull);
    g.reject(const RemoveArea(0), Violation.invalidTarget);
  });

  test('the player is told once enough have gathered', () {
    final g = known();
    g.run(area(g, 4, 2, calls: 2));
    final ready = <AreaReady>[];
    final armies = [
      g.add(0, UnitType.army, 2, 1),
      g.add(0, UnitType.army, 2, 2),
      g.add(0, UnitType.army, 2, 3),
    ];
    for (final id in armies) {
      g.run(SetOrder(id, const Gather()));
      ready.addAll(g.events<AreaReady>(0));
    }
    for (var i = 0; i < 4; i++) {
      g.run(const RunOrders());
      ready.addAll(g.events<AreaReady>(0));
      g.run(const EndTurn());
      ready.addAll(g.events<AreaReady>(0));
      g.run(const EndTurn(), player: 1);
      ready.addAll(g.events<AreaReady>(0));
      expect(g.events<AreaReady>(1), isEmpty);
    }
    expect(ready, hasLength(1));
    expect((ready.single.area, ready.single.count), (0, 2));
    final copy = GameEvent.fromJson(
      jsonDecode(jsonEncode(ready.single.toJson())) as Map<String, dynamic>,
    );
    expect(copy.toJson(), ready.single.toJson());
  });

  test('letters of removed areas are used again, sizes are checked', () {
    final g = known();
    g.run(area(g, 2, 2));
    g.run(area(g, 5, 2));
    g.run(const RemoveArea(0));
    g.run(area(g, 7, 2, radius: 4, calls: 6));
    final areas = viewFor(g.state, 0).areas;
    expect([for (final a in areas) (a.name, a.radius)], [('A', 4), ('B', 1)]);
    for (final radius in [0, 5]) {
      g.reject(area(g, 2, 2, radius: radius), Violation.invalidTarget);
    }
    g.reject(area(g, 2, 2, calls: 0), Violation.invalidTarget);
    g.reject(
      SetArea(id: 7, center: g.at(2, 2), radius: 1),
      Violation.invalidTarget,
    );
    expect(viewFor(g.state, 1).areas, isEmpty);
  });

  test('areas survive saving and sending, old games have none', () {
    final g = known();
    g.run(area(g, 5, 2, calls: 3));
    g.run(KeepUnits(g.at(17, 3), true));
    g.run(SetOrder(g.add(0, UnitType.army, 0, 1), const Gather()));
    Map<String, dynamic> through(Object? json) =>
        jsonDecode(jsonEncode(json)) as Map<String, dynamic>;
    final json = g.state.toJson();
    expect(GameState.fromJson(through(json)).toJson(), json);
    final view = viewFor(g.state, 0).toJson();
    expect(PlayerView.fromJson(through(view)).toJson(), view);
    for (final c in [
      area(g, 5, 2, calls: 3),
      const SetArea(center: 3, radius: 1, only: Domain.sea),
      const RemoveArea(1),
      KeepUnits(3, true),
      const SetOrder(1, Gather(4)),
    ]) {
      expect(Command.fromJson(through(c.toJson())).toJson(), c.toJson());
    }
    for (final p in json['players'] as List) {
      (p as Map<String, dynamic>).remove('areas');
    }
    expect(GameState.fromJson(through(json)).players[0].areas, isEmpty);
  });

  group('sending a whole group', () {
    test('each gets a field of its own around the target', () {
      final g = known();
      final ids = [
        for (var y = 0; y < 4; y++) g.add(0, UnitType.army, 1, y + 1),
      ];
      final view = viewFor(g.state, 0);
      final to = view.routes.spread([
        for (final id in ids) view.units[id]!,
      ], g.at(6, 2));
      expect(to.keys.toSet(), ids.toSet());
      expect(to.values.toSet(), hasLength(4));
      expect(to.values, contains(g.at(6, 2)));
      for (final pos in to.values) {
        expect(g.state.grid.distance(pos, g.at(6, 2)), lessThan(2));
      }
    });

    test('a ship takes as many as fit, others wait next to it', () {
      final g = known();
      final ship = g.add(0, UnitType.transport, 9, 2);
      final ids = [
        for (var i = 0; i < 8; i++) g.add(0, UnitType.army, 5 + i % 2, i ~/ 2),
      ];
      final view = viewFor(g.state, 0);
      final to = view.routes.spread([
        for (final id in ids) view.units[id]!,
      ], g.unit(ship).pos);
      expect(to.values.where((p) => p == g.unit(ship).pos), hasLength(6));
      expect(to, hasLength(8));
    });

    test('they line up next to a foreign city and stay on their continent', () {
      final g = known();
      final near = g.add(0, UnitType.army, 14, 2);
      final far = g.add(0, UnitType.army, 1, 1);
      final view = viewFor(g.state, 0);
      final to = view.routes.spread([
        view.units[near]!,
        view.units[far]!,
      ], g.at(17, 4));
      expect(to.keys, [near]);
      expect(g.state.grid.distance(to[near]!, g.at(17, 4)), 1);
    });
  });
}
