import 'dart:convert';

import 'package:empire_core/empire_core.dart';
import 'package:test/test.dart';

import 'helpers.dart';

/// What the original manual by Interstel says about the units.
void main() {
  const r = RuleSet.standard;

  test('attack and defense factors', () {
    int p(UnitType a, UnitType d) => r.hitChanceFor(a, d);
    expect(p(UnitType.destroyer, UnitType.cruiser), 50);
    expect(p(UnitType.transport, UnitType.destroyer), 33);
    expect(p(UnitType.destroyer, UnitType.transport), 67);
    expect(p(UnitType.transport, UnitType.transport), 50);
    expect(p(UnitType.carrier, UnitType.destroyer), 33);
    expect(p(UnitType.destroyer, UnitType.carrier), 50);
    expect(p(UnitType.submarine, UnitType.destroyer), 50);
    expect(p(UnitType.destroyer, UnitType.submarine), 67);
    expect(p(UnitType.cruiser, UnitType.army), 67);
    expect(p(UnitType.army, UnitType.army), 50);
    expect(p(UnitType.fighter, UnitType.army), 50);
  });

  test('build times', () {
    const times = {
      UnitType.army: (6, 5),
      UnitType.fighter: (12, 10),
      UnitType.destroyer: (24, 20),
      UnitType.submarine: (24, 20),
      UnitType.transport: (30, 25),
      UnitType.cruiser: (35, 30),
      UnitType.carrier: (48, 40),
      UnitType.battleship: (60, 50),
    };
    for (final MapEntry(key: type, value: (first, next)) in times.entries) {
      expect(r.buildTime(type, repeat: false), first);
      expect(r.buildTime(type, repeat: true), next);
    }
  });

  test('ships that are half destroyed make one move', () {
    int slowBelow(UnitType t) => [
      for (var hp = 1; hp <= r[t].hp; hp++)
        if (r.speed(t, hp) == 1) hp,
    ].length;
    expect(slowBelow(UnitType.cruiser), 4);
    expect(slowBelow(UnitType.battleship), 6);
    expect(slowBelow(UnitType.destroyer), 1);
    expect(slowBelow(UnitType.submarine), 1);
    expect(slowBelow(UnitType.fighter), 0);

    final g = TestGame('0${'.' * 20}1');
    final ship = g.add(0, UnitType.cruiser, 3, 0, hp: 4);
    g.endRound();
    g.run(MoveUnit(ship, 2));
    g.reject(MoveUnit(ship, 3), Violation.noMovesLeft);
    // Repaired above half, it is as fast as before.
    g.endRound();
    g.run(MoveUnit(ship, 1));
    g.endRound();
    g.run(MoveUnit(ship, 0));
    g.endRound();
    expect((g.unit(ship).hp, g.unit(ship).movesLeft), (4, 1));
    g.endRound();
    expect((g.unit(ship).hp, g.unit(ship).movesLeft), (5, 2));
  });

  test('damage costs moves at once', () {
    var slowed = 0;
    for (var seed = 0; seed < 60; seed++) {
      final g = TestGame('0${'.' * 20}1', seed: seed);
      final ship = g.add(0, UnitType.destroyer, 3, 0);
      final prey = g.add(1, UnitType.destroyer, 4, 0);
      g.run(MoveUnit(ship, 4));
      for (final id in [ship, prey]) {
        if (!g.exists(id)) continue;
        final hp = g.unit(id).hp;
        final used = id == ship ? 1 : 0;
        expect(g.unit(id).movesLeft, (hp == 1 ? 1 : 3) - used);
        if (hp == 1) slowed++;
      }
    }
    expect(slowed, greaterThan(0));
  });

  test('armies neither attack submarines nor learn of them', () {
    final g = TestGame('0#..1');
    final army = g.add(0, UnitType.army, 1, 0);
    final sub = g.add(1, UnitType.submarine, 2, 0);
    g.reject(MoveUnit(army, 2), Violation.impassable);
    g.unit(sub).pos = 3;
    g.reject(MoveUnit(army, 2), Violation.impassable);
    g.unit(sub).pos = 2;
    g.add(0, UnitType.destroyer, 3, 0);
    g.reject(MoveUnit(army, 2), Violation.cannotAttack);
    expect(r.canAttack(UnitType.army, UnitType.battleship), isTrue);
    expect(r.canAttack(UnitType.fighter, UnitType.submarine), isTrue);
  });

  test('of all ships, only cruisers and battleships bombard armies', () {
    const bombarding = {UnitType.cruiser, UnitType.battleship};
    for (final type in RuleSet.standard.types) {
      if (r[type].domain != Domain.sea) continue;
      // From a city as well as from the open sea.
      for (final x in [0, 1]) {
        final g = TestGame('0.1\n###');
        final ship = g.add(0, type, x, 0);
        final army = g.add(1, UnitType.army, 0, 1);
        final shot = MoveUnit(ship, g.at(0, 1));
        if (!bombarding.contains(type)) {
          g.reject(shot, Violation.cannotAttack);
          continue;
        }
        g.run(shot);
        expect(g.exists(army), isFalse);
        expect(g.unit(ship).pos, x, reason: 'does not go ashore');
        expect(g.unit(ship).movesLeft, r[type].speed - 1);
      }
    }
    expect(r.canAttack(UnitType.fighter, UnitType.army), isTrue);
    expect(r.canAttack(UnitType.army, UnitType.army), isTrue);
  });

  test('orders wait next to a new city, but only once', () {
    final g = TestGame('0###*#####1\n###########');
    final army = g.add(0, UnitType.army, 1, 0);
    g.run(SetOrder(army, GoTo(g.at(8, 1))));
    for (var i = 0; i < 2; i++) {
      g.endRound();
      g.run(const RunOrders());
    }
    expect((g.unit(army).pos % 11, g.unit(army).order), (3, null));
    g.run(SetOrder(army, GoTo(g.at(8, 1))));
    for (var i = 0; i < 8; i++) {
      g.endRound();
    }
    expect(g.unit(army).pos, g.at(8, 1));
  });

  test('games with the former rules go on with these', () {
    final g = TestGame('0${'.' * 20}1');
    final fresh = g.add(0, UnitType.cruiser, 3, 0, hp: 4);
    final moved = g.add(0, UnitType.cruiser, 5, 0, hp: 4);
    final sound = g.add(0, UnitType.cruiser, 7, 0);
    g.unit(fresh).movesLeft = 2;
    g.unit(moved).movesLeft = 1;
    g.state.cities[0]!
      ..production = UnitType.cruiser
      ..progress = 35;
    final old = jsonDecode(jsonEncode(g.state.toJson())) as Map<String, dynamic>
      ..['rules'] = 'standard-1';
    g.state = GameState.fromJson(old);
    expect(
      [
        for (final u in [fresh, moved, sound]) g.unit(u).movesLeft,
      ],
      [1, 0, 2],
    );
    expect(g.state.cities[0]!.turnsLeft(r, UnitType.cruiser), 1);
    expect(g.state.toJson()['rules'], 'standard-2');
    g.endRound();
    expect(g.events<UnitBuilt>(0).single.type, UnitType.cruiser);
  });
}
