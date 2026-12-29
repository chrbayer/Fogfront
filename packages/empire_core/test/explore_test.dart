import 'package:empire_core/empire_core.dart';
import 'package:test/test.dart';

import 'helpers.dart';

/// Player 0 has a city at the left end of [width] fields of sea.
TestGame _sea(int width, {int height = 9}) => TestGame(
  [
    for (var y = 0; y < height; y++)
      [
        for (var x = 0; x < width; x++)
          y == height ~/ 2 && x == 0
              ? '0'
              : y == 0 && x == width - 1
              ? '1'
              : '.',
      ].join(),
  ].join('\n'),
);

void main() {
  test('a fighter explores, refuels by itself and says when it is done', () {
    final g = _sea(60);
    final id = g.add(0, UnitType.fighter, 0, 4);
    final tank = g.unit(id).fuel!;
    g.run(SetOrder(id, const Explore()));
    var refuelled = 0, before = tank;
    final halts = <OrderHalted>[];
    for (var i = 0; i < 80 && g.unit(id).order != null; i++) {
      g.run(const EndTurn());
      halts.addAll(g.events<OrderHalted>(0));
      expect(g.exists(id), isTrue, reason: 'turn $i');
      if (g.unit(id).fuel! > before) refuelled++;
      before = g.unit(id).fuel!;
      g.run(const EndTurn());
      halts.addAll(g.events<OrderHalted>(0));
    }
    expect(refuelled, greaterThan(1));
    expect(g.unit(id).order, isNull);
    expect(g.unit(id).pos, g.at(0, 4));
    expect(halts.map((h) => h.reason), {HaltReason.nothingToExplore});
    expect(halts, hasLength(1));
    // It got about as far as it can go and come back.
    final speed = g.state.rules[UnitType.fighter].speed;
    final seen = viewFor(g.state, 0).terrain;
    expect(seen[g.at(tank * speed ~/ 2 - 1, 4)], isNotNull);
    expect(seen[g.at(59, 4)], isNull);
  });

  test('the order stays while it waits for fuel', () {
    final g = _sea(60);
    final id = g.add(0, UnitType.fighter, 0, 4);
    g.unit(id)
      ..fuel = 1
      ..movesLeft = 1;
    g.run(SetOrder(id, const Explore()));
    expect(g.unit(id).order, isA<Explore>());
    expect(g.unit(id).pos, g.at(0, 4));
    expect(viewFor(g.state, 0).routes.explore(g.unit(id)).path, isEmpty);
    g.run(const EndTurn());
    expect(g.unit(id).fuel, g.state.rules[UnitType.fighter].fuel);
  });

  test('without a base in reach it asks at once', () {
    final g = _sea(60);
    final id = g.add(0, UnitType.fighter, 50, 4);
    g.unit(id).fuel = 1;
    g.run(SetOrder(id, const Explore()));
    expect(g.unit(id).order, isNull);
    expect(g.events<OrderHalted>(0).single.reason, HaltReason.noRoute);
  });

  test('a carrier serves as well as a city', () {
    final g = _sea(90);
    final ship = g.add(0, UnitType.carrier, 45, 4);
    final id = g.add(0, UnitType.fighter, 45, 4, host: ship);
    g.run(SetOrder(id, const Explore()));
    for (var i = 0; i < 80 && g.unit(id).order != null; i++) {
      g.endRound();
      expect(g.exists(id), isTrue, reason: 'round $i');
    }
    expect(g.unit(id).order, isNull);
    expect(g.unit(id).host, ship);
  });

  test('own ships below do not make it crash', () {
    final g = _sea(40);
    for (var x = 2; x < 34; x += 2) {
      for (var y = 0; y < 9; y += 2) {
        g.add(0, UnitType.destroyer, x, y);
      }
    }
    final ids = [for (var i = 0; i < 4; i++) g.add(0, UnitType.fighter, 0, 4)];
    for (final id in ids) {
      g.run(SetOrder(id, const Explore()));
    }
    for (var i = 0; i < 40; i++) {
      g.endRound();
      expect(ids.where(g.exists), hasLength(4), reason: 'round $i');
    }
  });

  test('refuelling does not interrupt the fast-forward', () {
    final g = _sea(60, height: 25);
    g.state.cities[g.at(0, 12)]!.production = UnitType.battleship;
    final id = g.add(0, UnitType.fighter, 0, 12);
    g.run(SetOrder(id, const Explore()));
    g.run(const EndTurn(untilEvent: true));
    var rounds = 0;
    while (g.state.currentPlayer == 1) {
      g.run(const EndTurn());
      rounds++;
    }
    expect(g.exists(id), isTrue);
    expect(rounds, greaterThan(g.state.rules[UnitType.fighter].fuel!));
  });

  test('other orders still stop when the fuel gets low, and it gets home', () {
    final g = _sea(90);
    final id = g.add(0, UnitType.fighter, 0, 4);
    g.run(SetOrder(id, GoTo(g.at(80, 4))));
    final halts = <OrderHalted>[];
    for (var i = 0; i < 8; i++) {
      g.run(const EndTurn());
      halts.addAll(g.events<OrderHalted>(0));
      g.run(const EndTurn());
      if (halts.isEmpty) continue;
      expect(g.exists(id), isTrue);
      if (g.unit(id).pos == g.at(0, 4)) break;
      if (g.unit(id).order == null) g.run(SetOrder(id, const GoHome()));
    }
    expect(halts.map((h) => h.reason), [HaltReason.lowFuel]);
    expect(g.unit(id).pos, g.at(0, 4));
  });

  test('an enemy at the end of a turn does not cost the way home', () {
    for (var x = 3; x < 20; x++) {
      final g = _sea(60);
      g.add(1, UnitType.destroyer, x, 4);
      final id = g.add(0, UnitType.fighter, 0, 4);
      g.run(SetOrder(id, const Explore()));
      for (var i = 0; i < 30; i++) {
        g.endRound();
        expect(g.exists(id), isTrue, reason: 'ship at $x, round $i');
        if (g.unit(id).order != null) continue;
        // The player is asked while there is still time to go home.
        if (g.unit(id).pos == g.at(0, 4)) break;
        g.run(SetOrder(id, const GoHome()));
      }
    }
  });

  test('explorers go different ways and stick to them', () {
    final g = _sea(61, height: 41);
    final a = g.add(0, UnitType.destroyer, 30, 20);
    final b = g.add(0, UnitType.destroyer, 30, 20);
    g.unit(b).pos = g.at(31, 20);
    g.run(SetOrder(a, const Explore()));
    g.run(SetOrder(b, const Explore()));
    int target(int id) => (g.unit(id).order! as Explore).target!;
    for (var i = 0; i < 6; i++) {
      g.endRound();
    }
    expect(
      g.state.grid.distance(g.unit(a).pos, g.unit(b).pos),
      greaterThan(10),
    );
    expect(target(a), isNot(target(b)));
  });

  test('nobody stays behind because all is taken', () {
    final g = TestGame('0${'#' * 29}1\n${'#' * 31}\n${'#' * 31}');
    final ids = [for (var i = 0; i < 3; i++) g.add(0, UnitType.army, 0, i)];
    for (final id in ids) {
      g.run(SetOrder(id, const Explore()));
      expect(g.unit(id).order, isA<Explore>());
    }
  });

  test('a target from outside does not count', () {
    final g = _sea(61);
    final id = g.add(0, UnitType.destroyer, 30, 4);
    g.run(SetOrder(id, Explore(g.at(60, 8))));
    expect((g.unit(id).order! as Explore).target, isNot(g.at(60, 8)));
    final order = g.unit(id).order! as Explore;
    expect((Order.fromJson(order.toJson()) as Explore).target, order.target);
    expect((Order.fromJson({'order': 'explore'}) as Explore).target, isNull);
  });

  /// A strip of sea with cities of player 0 at [xs], known up to [known].
  TestGame strip(List<int> xs, int known) {
    final row = [for (var x = 0; x < 90; x++) xs.contains(x) ? '0' : '.'];
    final g = TestGame(
      [
        for (var y = 0; y < 9; y++)
          y == 4 ? row.join() : '${'.' * 89}${y == 0 ? 1 : '.'}',
      ].join('\n'),
    );
    for (var pos = 0; pos < g.state.grid.size; pos++) {
      if (pos % 90 <= known) g.state.players[0].explored[pos] = 1;
    }
    return g;
  }

  test('a fighter moves on to where there is something left', () {
    // It takes two hops to get there.
    final g = strip([0, 14, 28], 36);
    final id = g.add(0, UnitType.fighter, 0, 4);
    g.run(SetOrder(id, const Explore()));
    expect((g.unit(id).order! as Explore).via, g.at(14, 4));
    final halts = <HaltReason>[];
    for (var i = 0; i < 60 && g.unit(id).order != null; i++) {
      for (var p = 0; p < 2; p++) {
        g.run(const EndTurn());
        halts.addAll(g.events<OrderHalted>(0).map((e) => e.reason));
      }
      expect(g.exists(id), isTrue, reason: 'round $i');
    }
    expect(halts, [HaltReason.nothingToExplore]);
    expect(g.unit(id).pos, g.at(28, 4));
    expect(viewFor(g.state, 0).terrain[g.at(34, 4)], isNotNull);
  });

  test('fighters from one city spread over the others in reach', () {
    // Known around the middle, unknown beyond both cities at the ends.
    final g = strip([30, 44, 58], 0);
    for (var pos = 0; pos < g.state.grid.size; pos++) {
      final x = pos % 90;
      g.state.players[0].explored[pos] = x >= 26 && x <= 62 ? 1 : 0;
    }
    final ids = [for (var i = 0; i < 2; i++) g.add(0, UnitType.fighter, 44, 4)];
    for (final id in ids) {
      g.run(SetOrder(id, const Explore()));
    }
    expect(
      {for (final id in ids) (g.unit(id).order! as Explore).via},
      {g.at(30, 4), g.at(58, 4)},
    );
    final order = g.unit(ids.first).order! as Explore;
    expect((Order.fromJson(order.toJson()) as Explore).via, order.via);
  });

  test('it plans anew if the base it was heading for is lost', () {
    final g = strip([0, 14, 28], 36);
    final id = g.add(0, UnitType.fighter, 0, 4);
    g.run(SetOrder(id, const Explore()));
    g.state.cities[g.at(14, 4)]!.owner = 1;
    g.state.players[0].knownCities[g.at(14, 4)] = 1;
    for (var i = 0; i < 4; i++) {
      g.endRound();
      expect(g.exists(id), isTrue);
    }
    expect(g.unit(id).pos, g.at(0, 4));
    expect(g.unit(id).order, isNull);
  });

  for (final rules in [
    ...RuleSet.all,
    RuleSet.expertWith(RuleOption.values.toSet()),
  ]) {
    final types = [
      for (final t in rules.units.keys)
        if (rules[t].domain == Domain.air && rules[t].fuel != null) t,
    ];
    if (types.isEmpty) continue;
    test('no explorer runs out of fuel: ${rules.id}', () {
      var landed = 0;
      for (var seed = 1; seed <= 6; seed++) {
        final g = TestGame('0..1')
          ..state = newGame(
            GameConfig(width: 60, height: 40, seed: seed, rules: rules),
          );
        final home = g.state.cities.values.firstWhere((c) => c.owner == 0).pos;
        final (x, y) = (home % 60, home ~/ 60);
        // Half of the time there are other bases to move to.
        for (final c in g.state.cities.values) {
          if (seed.isEven && c.owner == null && c.pos % 3 == 0) c.owner = 0;
        }
        final ids = [
          for (final t in types)
            for (var i = 0; i < 6 ~/ types.length + 1; i++) g.add(0, t, x, y),
        ];
        // Own units all over the place, where nobody can land.
        final rng = Rng(seed);
        for (var i = 0; i < 60; i++) {
          final pos = rng.nextInt(g.state.grid.size);
          if (g.state.cities.containsKey(pos) ||
              g.state.unitsAt(pos).isNotEmpty) {
            continue;
          }
          final sea = g.state.terrain[pos] == Terrain.sea;
          g.add(
            0,
            sea ? UnitType.destroyer : UnitType.army,
            pos % 60,
            pos ~/ 60,
          );
        }
        final done = <int>{};
        for (var turn = 0; turn < 40; turn++) {
          for (final id in ids) {
            if (!g.exists(id) || done.contains(id)) continue;
            if (g.unit(id).order != null) continue;
            // Found a city or an enemy: go on.
            g.run(SetOrder(id, const Explore()));
            for (final h in g.events<OrderHalted>(0)) {
              expect(h.reason, isNot(HaltReason.noRoute), reason: '$seed');
              if (h.reason == HaltReason.nothingToExplore) done.add(h.unit);
            }
          }
          for (var p = 0; p < 2; p++) {
            final fuel = {
              for (final id in ids)
                if (g.exists(id)) id: g.unit(id).fuel!,
            };
            g.run(const EndTurn());
            for (final e in g.events<UnitLost>(0)) {
              expect(
                ids.contains(e.unit) &&
                    (e.reason == LossReason.outOfFuel ||
                        e.reason == LossReason.noLandingSpace),
                isFalse,
                reason: 'seed $seed turn $turn ${e.toJson()}',
              );
            }
            for (final MapEntry(:key, :value) in fuel.entries) {
              if (g.exists(key) && g.unit(key).fuel! > value) landed++;
            }
          }
        }
      }
      expect(landed, greaterThan(10));
    });
  }
}
