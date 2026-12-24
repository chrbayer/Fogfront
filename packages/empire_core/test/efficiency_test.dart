import 'dart:convert';

import 'package:empire_core/empire_core.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  const r = RuleSet.standard;

  /// A small game with these efficiencies.
  TestGame game(String map, List<Efficiency> efficiencies, {int seed = 1}) {
    final g = TestGame(map, seed: seed);
    final json =
        jsonDecode(jsonEncode(g.state.toJson())) as Map<String, dynamic>;
    for (final (i, e) in efficiencies.indexed) {
      ((json['players'] as List)[i] as Map)['efficiency'] = e.toJson();
    }
    g.state = GameState.fromJson(json);
    return g;
  }

  test('50 percent changes nothing', () {
    for (final a in UnitType.values) {
      for (final repeat in [false, true]) {
        final time = r[a].buildTime;
        expect(r.buildTime(a, repeat: repeat), repeat ? time * 5 ~/ 6 : time);
      }
      for (final d in UnitType.values) {
        final ship = r[a].domain == Domain.sea && r[d].domain == Domain.air;
        for (final e in [25, 50, 75, 100]) {
          final p = r.hitChanceFor(a, d, attack: e, defense: e);
          expect(p, ship ? 33 : 50);
        }
      }
    }
    expect((r.captureChanceFor(50), r.bombChanceFor(50)), (50, 50));
    final state = newGame(const GameConfig(seed: 1));
    expect(jsonEncode(state.toJson()), isNot(contains('efficiency')));
  });

  test('production as in the examples of the original manual', () {
    int fighter(int e) =>
        r.buildTime(UnitType.fighter, repeat: true, production: e);
    expect([fighter(25), fighter(50), fighter(100)], [20, 10, 5]);
    for (final e in [25, 100]) {
      final g = game('0##\n##1', [Efficiency(production: e)]);
      g.run(const SetProduction(0, UnitType.army));
      final city = g.state.cities[0]!;
      final left = city.turnsLeft(r, UnitType.army, efficiency: e);
      expect(left, e == 25 ? 12 : 3);
      var rounds = 0;
      while (g.state.units.isEmpty) {
        g.endRound();
        rounds++;
      }
      expect(rounds, left);
    }
  });

  test('the ratio of the combat efficiencies decides', () {
    int p(int a, int d) =>
        r.hitChanceFor(UnitType.army, UnitType.army, attack: a, defense: d);
    expect([p(75, 50), p(50, 75), p(100, 25)], [60, 40, 80]);
    expect(
      r.hitChanceFor(
        UnitType.cruiser,
        UnitType.fighter,
        attack: 100,
        defense: 50,
      ),
      50,
    );
    expect(r.captureChanceFor(100), 67);
    expect(r.captureChanceFor(25), 33);
  });

  test('fights and captures follow the chances', () {
    const strong = [Efficiency(combat: 100), Efficiency(combat: 25)];
    final wins = share((seed) {
      final g = game('0####1', strong, seed: seed);
      final army = g.add(0, UnitType.army, 2, 0);
      g.add(1, UnitType.army, 3, 0);
      g.run(MoveUnit(army, 3));
      return g.exists(army);
    });
    expect(wins, closeTo(80, 4));
    final captured = share((seed) {
      final g = game('0*###1', strong, seed: seed);
      g.run(MoveUnit(g.add(0, UnitType.army, 2, 0), 1));
      return g.state.cities[1]!.owner == 0;
    });
    expect(captured, closeTo(67, 4));
  });

  test('are set up with a game and known to everyone', () {
    const e = [Efficiency(production: 75), Efficiency(combat: 30)];
    final state = newGame(
      const GameConfig(seed: 1, players: 3, efficiencies: e),
    );
    final view = PlayerView.fromJson(
      jsonDecode(jsonEncode(viewFor(state, 1).toJson()))
          as Map<String, dynamic>,
    );
    expect(
      [for (final x in view.efficiencies) (x.production, x.combat)],
      [(75, 50), (50, 30), (50, 50)],
    );
    expect(view.efficiency.combat, 30);
    for (final bad in [0, 24, 101]) {
      expect(
        () => newGame(
          GameConfig(seed: 1, efficiencies: [Efficiency(combat: bad)]),
        ),
        throwsArgumentError,
      );
    }
  });
}
