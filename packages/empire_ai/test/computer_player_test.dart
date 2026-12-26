import 'dart:convert';

import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';
import 'package:test/test.dart';

GameState small(int seed, {int players = 2, int land = 45}) => newGame(
  GameConfig(
    seed: seed,
    players: players,
    width: 30,
    height: 24,
    landPercent: land,
  ),
);

void main() {
  test('odds match the rules', () {
    const r = RuleSet.standard;
    double p(UnitType a, UnitType d) => winChance(r, a, r[a].hp, d);
    expect(p(UnitType.army, UnitType.army), 0.5);
    expect(p(UnitType.army, UnitType.transport), closeTo(0.3, 0.001));
    expect(p(UnitType.submarine, UnitType.battleship), closeTo(0.0625, 1e-9));
    expect(p(UnitType.battleship, UnitType.army), closeTo(1, 1e-5));
    expect(
      winChance(r, UnitType.army, 1, UnitType.transport, defenderHp: 1),
      0.67,
    );
    expect(p(UnitType.destroyer, UnitType.fighter), closeTo(0.699, 0.001));
  });

  test('games end, with and without ships', () {
    for (final (seed, players, land) in [
      (0, 2, 25), (1, 2, 25), (2, 2, 45), (3, 3, 45), (4, 4, 35), //
    ]) {
      var s = small(seed, players: players, land: land);
      while (s.winner == null && s.turn < 500) {
        s = playComputerTurn(s, ComputerLevel.normal);
      }
      expect(s.winner, isNotNull, reason: 'seed $seed');
    }
  });

  test('hardly any command is refused and hardly any fighter runs dry', () {
    var refused = 0, applied = 0, crashed = 0;
    for (var seed = 0; seed < 6; seed++) {
      var s = small(seed, land: 25);
      while (s.winner == null && s.turn < 150) {
        final player = s.currentPlayer;
        // Fighters whose base was captured cannot be saved.
        final view = viewFor(s, player);
        final doomed = {
          for (final u in view.units.values)
            if (u.type == UnitType.fighter &&
                !view.ownCities.keys.any(
                  (c) => s.grid.distance(c, u.pos) <= u.fuel! * 5,
                ))
              u.id,
        };
        final turn = ComputerTurn(
          s,
          ComputerLevel.values[seed % 3],
          onApplied: (step) {
            applied++;
            crashed += step
                .eventsFor(player)
                .whereType<UnitLost>()
                .where(
                  (e) =>
                      !doomed.contains(e.unit) &&
                      (e.reason == LossReason.outOfFuel ||
                          e.reason == LossReason.noLandingSpace),
                )
                .length;
          },
        );
        while (!turn.isOver) {
          final before = turn.state;
          turn.step();
          if (identical(before, turn.state)) refused++;
        }
        s = turn.state;
      }
    }
    expect(applied, greaterThan(5000));
    expect(refused * 100, lessThan(applied));
    // Rarely, enemies turn up and block the way back.
    expect(crashed, lessThanOrEqualTo(1));
  });

  test('normal beats easy most of the time', () {
    var normal = 0, easy = 0;
    for (var seed = 0; seed < 16; seed++) {
      var s = small(seed);
      final strong = seed % 2;
      while (s.winner == null && s.turn < 400) {
        s = playComputerTurn(
          s,
          s.currentPlayer == strong ? ComputerLevel.normal : ComputerLevel.easy,
        );
      }
      if (s.winner == strong) normal++;
      if (s.winner == 1 - strong) easy++;
    }
    expect(normal, greaterThan(easy * 2));
  });

  test('hard beats normal more often than not, with escorts', () {
    var hard = 0, normal = 0, escorts = 0;
    for (var seed = 0; seed < 40; seed++) {
      // Each map twice with changed sides.
      var s = small(100 + seed ~/ 2);
      final strong = seed % 2;
      while (s.winner == null && s.turn < 400) {
        s = playComputerTurn(
          s,
          s.currentPlayer == strong ? ComputerLevel.hard : ComputerLevel.normal,
        );
        for (final u in s.units.values) {
          if (u.order is! Escort) continue;
          expect(u.owner, strong);
          escorts++;
        }
      }
      if (s.winner == strong) hard++;
      if (s.winner == 1 - strong) normal++;
    }
    expect(hard, greaterThan(normal));
    expect(escorts, greaterThan(0));
  });

  test('a handicap decides between equal computers', () {
    var strong = 0, weak = 0;
    for (var seed = 0; seed < 8; seed++) {
      final better = seed % 2;
      const more = Efficiency(production: 75, combat: 60);
      var s = newGame(
        GameConfig(
          seed: seed,
          width: 30,
          height: 24,
          landPercent: 50,
          efficiencies: [
            for (var i = 0; i < 2; i++) i == better ? more : const Efficiency(),
          ],
        ),
      );
      while (s.winner == null && s.turn < 400) {
        s = playComputerTurn(s, ComputerLevel.normal);
      }
      if (s.winner == better) strong++;
      if (s.winner == 1 - better) weak++;
    }
    expect(strong, greaterThan(weak * 2));
  });

  test('a turn can be repeated and survives saving in between', () {
    var a = small(7), b = small(7);
    for (var i = 0; i < 120 && a.winner == null; i++) {
      a = playComputerTurn(a, ComputerLevel.normal);
      b = GameState.fromJson(
        jsonDecode(jsonEncode(b.toJson())) as Map<String, dynamic>,
      );
      b = playComputerTurn(b, ComputerLevel.normal);
    }
    expect(jsonEncode(b.toJson()), jsonEncode(a.toJson()));
    // What is only recorded for the review does not count.
    // The same number on every platform. Changes with the strategy.
    expect(
      jsonEncode(a.toJson(withHistory: false))
          .replaceAll(RegExp(r',"losses":\d+'), '')
          .codeUnits
          .fold<int>(7, (h, c) => (h * 31 + c) % 1000003),
      679565,
    );
  });

  test('a player without cities and hope gives up', () {
    var s = small(0);
    // The army of the second player stands alone on an island far away.
    s = playComputerTurn(s, ComputerLevel.normal);
    final json = jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>;
    for (final c in json['cities'] as List) {
      if ((c as Map)['owner'] == 1) c['owner'] = 0;
    }
    final city = s.cities.values.firstWhere((c) => c.owner == 1).pos;
    final field = s.grid
        .neighbors(city)
        .firstWhere((p) => s.terrain[p] == Terrain.land);
    json['units'] = [
      {
        'id': 9,
        'owner': 1,
        'type': 'army',
        'pos': field,
        'hp': 1,
        'moves': 1, //
      },
    ];
    (json['players'] as List)[1]['cities'] = <Object>[];
    s = GameState.fromJson(json);
    expect(s.currentPlayer, 1);
    s = playComputerTurn(s, ComputerLevel.normal);
    expect(s.winner, 0);
  });

  test('the last computer gives up when it has lost, not before', () {
    var offers = 0;
    for (var seed = 0; seed < 8; seed++) {
      var s = small(seed);
      final loser = seed.isEven ? 0 : 1;
      expect(surrenderOffer(s, [true, false]), isNull);
      while (s.winner == null && s.turn < 500) {
        // The other one is a much better player.
        s = playComputerTurn(
          s,
          s.currentPlayer == loser ? ComputerLevel.easy : ComputerLevel.normal,
        );
        final computers = [loser == 0, loser == 1];
        if (surrenderOffer(s, computers) case final offer?) {
          offers++;
          expect(offer.eventsFor(1 - loser).single, isA<SurrenderOffered>());
          expect(surrenderOffer(offer.state, computers), isNull);
          // Two humans or two computers never do.
          expect(surrenderOffer(s, [false, false]), isNull);
          expect(surrenderOffer(s, [true, true]), isNull);
          break;
        }
      }
    }
    expect(offers, greaterThan(4));
  });
}
