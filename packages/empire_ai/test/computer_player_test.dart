import 'dart:convert';
import 'dart:typed_data';

import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';
import 'package:empire_core/src/engine.dart' show updateKnowledge;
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

  test('troops on board leave aircraft above the water alone', () {
    for (final level in ComputerLevel.values) {
      final s = small(3, land: 25);
      final near = [
        for (var pos = 0; pos < s.grid.size; pos++)
          if (s.grid.within(pos, 2).every((n) => s.terrain[n] == Terrain.sea))
            pos,
      ];
      final at = near.first;
      Unit put(int id, int owner, UnitType type, int pos, {int? host}) =>
          s.units[id] = Unit(
            id: id,
            owner: owner,
            type: type,
            pos: pos,
            hp: s.rules[type].hp,
            movesLeft: s.rules[type].speed,
            fuel: s.rules[type].fuel,
            host: host,
          );
      final army = put(1004, 0, UnitType.army, at, host: 1000);
      put(1000, 0, UnitType.transport, at);
      put(1001, 1, UnitType.fighter, s.grid.neighbors(at).first);
      updateKnowledge(s);
      expect(viewFor(s, 0).contacts, isNotEmpty);
      var fought = false, refused = 0;
      final turn = ComputerTurn(
        s,
        level,
        onApplied: (step) => fought |= step
            .eventsFor(0)
            .whereType<Combat>()
            .any((e) => e.attacker == army.type),
      );
      while (!turn.isOver) {
        final before = turn.state;
        turn.step();
        if (identical(before, turn.state)) refused++;
      }
      expect(fought, isFalse);
      expect(refused, 0, reason: level.name);
    }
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

  /// Everybody knows the map, and with [rich] all free cities belong to
  /// player 0.
  GameState known({required bool rich}) {
    final s = newGame(const GameConfig(seed: 3, landPercent: 30));
    for (final c in s.cities.values) {
      if (rich) c.owner ??= 0;
    }
    for (final p in s.players) {
      p.explored.fillRange(0, p.explored.length, 1);
      p.knownCities.addAll({for (final c in s.cities.values) c.pos: c.owner});
    }
    return s;
  }

  test('with plenty of cities, hard builds a carrier and air routes', () {
    final s = playComputerTurn(known(rich: true), ComputerLevel.hard);
    final cities = s.cities.values;
    expect(
      cities.where((c) => c.production == UnitType.carrier),
      hasLength(cities.length ~/ 12),
    );
    expect(cities.where((c) => c.airRoute != null), isNotEmpty);
  });

  test('a carrier takes its fighters to the enemy', () {
    var s = known(rich: false);
    final enemy = s.cities.values.firstWhere((c) => c.owner == 1).pos;
    final port = s.cities.values.firstWhere((c) => c.owner == 0).pos;
    int far(int pos) => s.grid.distance(pos, enemy);
    for (final (i, type) in [
      UnitType.carrier,
      for (var n = 0; n < 4; n++) UnitType.fighter,
    ].indexed) {
      s.units[1000 + 4 * i] = Unit(
        id: 1000 + 4 * i,
        owner: 0,
        type: type,
        pos: port,
        hp: s.rules[type].hp,
        movesLeft: s.rules[type].speed,
        fuel: s.rules[type].fuel,
      );
    }
    var nearest = far(port), aboard = 0;
    expect(nearest, greaterThan(15));
    while (s.winner == null && s.turn < 60 && nearest > 10) {
      s = playComputerTurn(s, ComputerLevel.hard);
      final ship = s.units[1000];
      if (ship == null) break;
      nearest = far(ship.pos);
      aboard = s.cargoOf(ship).length;
    }
    expect(nearest, lessThanOrEqualTo(10));
    expect(aboard, greaterThan(0));
  });

  test('all levels play by the basic rules', () {
    var refused = 0, applied = 0, finished = 0;
    for (var seed = 0; seed < 6; seed++) {
      var s = newGame(
        GameConfig(
          seed: seed,
          width: 30,
          height: 24,
          landPercent: 45,
          rules: RuleSet.basic,
          sight: Sight.values[seed % 3],
        ),
      );
      while (s.winner == null && s.turn < 400) {
        final turn = ComputerTurn(
          s,
          ComputerLevel.values[(seed + s.currentPlayer) % 3],
          onApplied: (_) => applied++,
        );
        while (!turn.isOver) {
          final before = turn.state;
          turn.step();
          if (identical(before, turn.state)) refused++;
        }
        s = turn.state;
        expect(s.units.values.every((u) => RuleSet.basic.has(u.type)), isTrue);
      }
      if (s.winner != null) finished++;
    }
    expect(refused * 100, lessThan(applied));
    expect(finished, greaterThan(3));
  });

  test('computers play with every choice of options', () {
    final bringUnits = RuleOption.values.where((o) => o.units.isNotEmpty);
    final others = RuleOption.values.where((o) => o.units.isEmpty);
    for (var i = 0; i < 1 << bringUnits.length; i++) {
      final wanted = {
        for (final (n, o) in bringUnits.indexed)
          if (i & 1 << n != 0) o,
        // All choices of these come along in turn.
        for (final (n, o) in others.indexed)
          if ((i + i ~/ 8) & 1 << n != 0) o,
      };
      final rules = RuleSet.expertWith(wanted);
      // Nothing new if something is missing that it needs.
      if (rules.options.length < wanted.length) continue;
      var refused = 0, applied = 0;
      var s = newGame(
        GameConfig(
          seed: 90 + i,
          width: 34,
          height: 28,
          landPercent: 45,
          rules: rules,
        ),
      );
      while (s.winner == null && s.turn < 120) {
        final turn = ComputerTurn(
          s,
          ComputerLevel.values[(i + s.currentPlayer) %
              ComputerLevel.values.length],
          onApplied: (_) => applied++,
        );
        while (!turn.isOver) {
          final before = turn.state;
          turn.step();
          if (identical(before, turn.state)) refused++;
        }
        s = turn.state;
        expect(s.units.values.every((u) => rules.has(u.type)), isTrue);
      }
      expect(applied, greaterThan(100), reason: rules.id);
      expect(refused * 50, lessThan(applied), reason: rules.id);
    }
  });

  test('computers use guns, batteries and trenches without trouble', () {
    var refused = 0, salvos = 0, answers = 0, trenches = 0;
    final built = <UnitType>{};
    // Batteries rarely get to fire; on these maps they do.
    for (final seed in [70, 78, 112]) {
      var s = newGame(
        GameConfig(
          seed: seed,
          width: 36,
          height: 28,
          landPercent: 50,
          rules: RuleSet.fullExpert,
        ),
      );
      while (s.winner == null && s.turn < 160) {
        final player = s.currentPlayer;
        final turn = ComputerTurn(
          s,
          ComputerLevel.hard,
          onApplied: (step) {
            for (final e in step.eventsFor(player).whereType<Shelled>()) {
              if (e.shooterOwner == player) salvos++;
              if (e.defensive) answers++;
            }
          },
        );
        while (!turn.isOver) {
          final before = turn.state;
          turn.step();
          if (identical(before, turn.state)) refused++;
        }
        s = turn.state;
        built.addAll(s.units.values.map((u) => u.type));
        trenches += s.units.values.where((u) => u.isDugIn).length;
      }
    }
    expect(refused, 0);
    expect(salvos, greaterThan(0));
    expect(answers, greaterThan(0));
    expect(trenches, greaterThan(0));
    expect(built, containsAll([UnitType.lightArtillery, UnitType.antiAir]));
  }, timeout: const Timeout(Duration(minutes: 3)));

  /// An own city in the west and neutral ones further away. `.` is sea.
  GameState drawn(List<String> map) {
    final cells = map.join().split('');
    final s = GameState(
      rules: RuleSet.fullExpert,
      grid: Grid(map.first.length, map.length),
      terrain: [for (final c in cells) c == '.' ? Terrain.sea : Terrain.land],
      ground: List.filled(cells.length, Ground.clear),
      cities: {
        for (final (i, c) in cells.indexed)
          if (c == '*' || int.tryParse(c) != null)
            i: City(pos: i, owner: int.tryParse(c)),
      },
      units: {},
      players: [
        for (var p = 0; p < 2; p++)
          PlayerState(
            explored: Uint8List(cells.length)..fillRange(0, cells.length, 1),
            nextUnit: 100,
          ),
      ],
      rng: Rng(5),
      resources: {
        for (final (i, c) in cells.indexed)
          if (c == 'o') i,
      },
    );
    for (final p in s.players) {
      p.knownCities.addAll({for (final c in s.cities.values) c.pos: c.owner});
    }
    return s;
  }

  int id = 8;
  Unit put(GameState s, UnitType type, int pos, {int owner = 0}) =>
      s.units[id += 8] = Unit(
        id: id + owner,
        owner: owner,
        type: type,
        pos: pos,
        hp: s.rules[type].hp,
        movesLeft: s.rules[type].speed,
        fuel: s.rules[type].fuel,
      );

  for (final type in [UnitType.helicopter, UnitType.airTransport]) {
    test('${type.name}s carry armies to other islands', () {
      // No port here, so nothing but aircraft can get there.
      var s = drawn([
        '#####.....####......#',
        '#####.....####......#',
        '##0##.....##*#......1',
        '#####.....####......#',
        '#####.....####......#',
      ]);
      final home = s.grid.at(2, 2), goal = s.grid.at(12, 2);
      put(s, type, home);
      for (var i = 0; i < 6; i++) {
        put(s, UnitType.army, home);
      }
      while (s.turn < 60 && s.cities[goal]!.owner != 0) {
        s = playComputerTurn(s, ComputerLevel.hard);
        s = (applyCommand(s, 1, const EndTurn()) as Applied).state;
      }
      expect(s.cities[goal]!.owner, 0);
    });
  }

  test('trucks take heavy guns to enemy cities', () {
    var s = drawn([
      '####################',
      '####################',
      '##0##############1##',
      '####################',
      '####################',
    ]);
    final home = s.grid.at(2, 2);
    put(s, UnitType.truck, home);
    put(s, UnitType.heavyArtillery, home);
    var fired = false;
    while (s.turn < 40 && !fired && s.winner == null) {
      final turn = ComputerTurn(
        s,
        ComputerLevel.hard,
        onApplied: (step) => fired |= step
            .eventsFor(0)
            .whereType<CityAttacked>()
            .any((e) => e.attacker == UnitType.heavyArtillery),
      );
      while (!turn.isOver) {
        turn.step();
      }
      s = turn.state;
      if (s.winner == null) {
        s = (applyCommand(s, 1, const EndTurn()) as Applied).state;
      }
    }
    expect(fired, isTrue);
  });

  /// Lets only the first player do something, until [done] or turn [last].
  GameState alone(GameState s, int last, bool Function(GameState) done) {
    while (s.turn < last && !done(s) && s.winner == null) {
      s = playComputerTurn(s, ComputerLevel.hard);
      if (s.winner == null) {
        s = (applyCommand(s, 1, const EndTurn()) as Applied).state;
      }
    }
    return s;
  }

  test('engineers lay mines around a city close to the enemy', () {
    var s = drawn([
      '###########',
      '###########',
      '##0#####1##',
      '###########',
      '###########',
    ]);
    final home = s.grid.at(2, 2);
    put(s, UnitType.engineer, home);
    s = alone(s, 30, (s) => s.mines.length >= 2);
    expect(s.mines.length, greaterThanOrEqualTo(2));
    for (final pos in s.mines.keys) {
      // Every other field stays free.
      expect((s.grid.x(pos) + s.grid.y(pos)).isEven, isTrue);
      expect(s.grid.distance(home, pos), 1);
    }
  });

  test('engineers build an oil field, once there are enough cities', () {
    for (final many in [true, false]) {
      var s = drawn([
        '################....',
        '#0##0##0##0##0##....',
        '#############o#...1#',
        many ? '#0##0##0##0##0##....' : '################....',
        '################....',
      ]);
      put(s, UnitType.engineer, s.grid.at(13, 1));
      s = alone(
        s,
        40,
        (s) => s.unitsOf(0).any((u) => u.type == UnitType.oilfield),
      );
      expect(
        s.unitsOf(0).any((u) => u.type == UnitType.oilfield),
        many,
        reason: '$many',
      );
    }
  });

  test('engineers build roads through difficult land', () {
    final ground = [
      '##########',
      '##ffffff##',
      '#0ffffff01',
      '##ffffff##',
      '##########',
    ].join();
    final flat = drawn([
      '##########',
      '##########',
      '#0######01',
      '##########',
      '##########',
    ]);
    final json = flat.toJson();
    var s = GameState.fromJson(
      jsonDecode(
        jsonEncode({
          ...json,
          'ground': [
            for (final c in ground.split(''))
              c == 'f' ? Ground.forest.index : 0,
          ].join(),
        }),
      ) as Map<String, dynamic>,
    );
    // Nobody could go around that many mines.
    final home = s.grid.at(1, 2), front = s.grid.at(8, 2);
    for (final pos in s.grid.neighbors(front)) {
      if (!s.cities.containsKey(pos)) {
        s.roads.add(pos);
        s.players[0].roads.add(pos);
      }
    }
    put(s, UnitType.engineer, home);
    int roads(GameState s) =>
        s.roads.where((p) => s.ground[p] == Ground.forest).length;
    final before = roads(s);
    s = alone(s, 80, (s) {
      // Otherwise the enemy would be beaten much too soon.
      s.units.removeWhere((_, u) => u.type != UnitType.engineer);
      return roads(s) >= before + 3;
    });
    expect(roads(s), greaterThanOrEqualTo(before + 3));
  });

  test('engineers build a fort in front of a city and an army moves in', () {
    var s = drawn([
      '##############',
      '##############',
      '#0#########1##',
      '##############',
      '##############',
    ]);
    final home = s.grid.at(1, 2);
    put(s, UnitType.engineer, home);
    Unit? fort(GameState s) =>
        s.unitsOf(0).where((u) => u.type == UnitType.fort).firstOrNull;
    bool manned(GameState s) =>
        s.unitsOf(0).any((u) => u.type == UnitType.army && u.host != null);
    s = alone(s, 80, (s) {
      // Otherwise the enemy would be beaten much too soon.
      s.units.removeWhere(
        (_, u) => u.type != UnitType.engineer && u.type != UnitType.fort,
      );
      return fort(s) != null;
    });
    expect(fort(s), isNotNull);
    expect(s.grid.distance(home, fort(s)!.pos), 2);
    // Its garrison only comes from those who have nothing to attack.
    final near = s.grid
        .neighbors(fort(s)!.pos)
        .firstWhere((p) => s.units.values.every((u) => u.pos != p));
    for (var i = 0; i < 8; i++) {
      put(s, UnitType.army, i == 0 ? near : home);
    }
    s = alone(s, s.turn + 12, manned);
    expect(manned(s), isTrue);
  });

  test('a port close to the enemy repairs ships', () {
    var s = drawn([
      '0##..............###',
      '###..............#1#',
      '###..............###',
      '###..............###',
    ]);
    final sea = s.grid.at(12, 1);
    put(s, UnitType.port, sea);
    final ship = put(s, UnitType.cruiser, s.grid.at(9, 1))..hp = 2;
    s = alone(s, 20, (s) => s.units[ship.id]?.pos == sea);
    expect(s.units[ship.id]!.host, isNotNull);
    s = alone(s, 40, (s) => s.units[ship.id]?.hp == s.rules[ship.type].hp);
    expect(s.units[ship.id]!.hp, s.rules[ship.type].hp);
  });

  test('a missile finds its way to a city and strikes', () {
    var s = drawn(['0#....................1##']);
    final city = s.grid.at(22, 0);
    s.players[0].knownCities[city] = 1;
    final missile = put(s, UnitType.longMissile, s.grid.at(0, 0));
    s = alone(s, 10, (s) => !s.units.containsKey(missile.id));
    // 22 fields are too many even for the long one, so nobody is wasted.
    expect(s.units[missile.id]!.flight, isNull);
    s = drawn(['0#...............1##....']);
    s.players[0].knownCities[s.grid.at(17, 0)] = 1;
    final long = put(s, UnitType.longMissile, s.grid.at(0, 0));
    final short = put(s, UnitType.shortMissile, s.grid.at(0, 0));
    s = alone(s, 10, (s) => !s.units.containsKey(long.id));
    expect(s.units.containsKey(long.id), isFalse);
    expect(s.turn, inInclusiveRange(4, 8));
    expect(s.units[short.id]!.flight, isNull);
  });

  test('missiles from one city do not stop each other', () {
    var s = drawn([
      '........................',
      '0#...............1##....',
      '........................',
    ]);
    final home = s.grid.at(0, 1);
    s.players[0].knownCities[s.grid.at(17, 1)] = 1;
    final all = [
      for (var i = 0; i < 4; i++) put(s, UnitType.longMissile, home).id,
    ];
    var strikes = 0, wasted = 0;
    while (s.turn < 14 && s.winner == null) {
      final turn = ComputerTurn(
        s,
        ComputerLevel.hard,
        onApplied: (step) {
          for (final e in step.eventsFor(0)) {
            if (e is CityAttacked && e.attacker == UnitType.longMissile) {
              strikes++;
            }
            if (e is UnitLost && e.reason == LossReason.outOfFuel) wasted++;
          }
        },
      );
      while (!turn.isOver) {
        turn.step();
      }
      s = turn.state;
      if (s.winner == null) {
        s = (applyCommand(s, 1, const EndTurn()) as Applied).state;
      }
    }
    expect(all.where(s.units.containsKey), isEmpty);
    expect(wasted, 0);
    expect(strikes, 4);
  });

  test('only one city at a time builds satellites or missiles', () {
    var most = 0;
    for (final seed in [70, 78, 112]) {
      var s = newGame(
        GameConfig(
          seed: seed,
          width: 36,
          height: 28,
          landPercent: 50,
          rules: RuleSet.fullExpert,
        ),
      );
      while (s.winner == null && s.turn < 200) {
        final player = s.currentPlayer;
        s = playComputerTurn(s, ComputerLevel.hard);
        final busy = s.cities.values.where(
          (c) =>
              c.owner == player &&
              c.production != null &&
              s.rules[c.production!].domain == Domain.orbit,
        );
        if (busy.length > most) most = busy.length;
      }
    }
    expect(most, 1);
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('a scout satellite is launched and finds what is unknown', () {
    var s = drawn(['0#....................1##']);
    s.players[0].explored.fillRange(10, 25, 0);
    s.players[0].knownCities.clear();
    s.players[0].knownCities[0] = 0;
    final sat = put(s, UnitType.scoutSatellite, 0);
    s = alone(s, 15, (s) => s.players[0].knownCities.containsKey(22));
    expect(s.players[0].knownCities.containsKey(22), isTrue);
    expect(s.units[sat.id]!.flight, Flight.orbit);
  });

  test('computers use tanks and bombers without trouble', () {
    var refused = 0, applied = 0, crashed = 0;
    final built = <UnitType>{};
    for (var seed = 0; seed < 6; seed++) {
      var s = newGame(
        GameConfig(
          seed: 50 + seed,
          width: 36,
          height: 28,
          landPercent: 50,
          rules: RuleSet.advanced,
        ),
      );
      while (s.winner == null && s.turn < 160) {
        final player = s.currentPlayer;
        final turn = ComputerTurn(
          s,
          ComputerLevel.hard,
          onApplied: (step) {
            applied++;
            crashed += step
                .eventsFor(player)
                .whereType<UnitLost>()
                .where((e) => e.reason == LossReason.noLandingSpace)
                .length;
          },
        );
        while (!turn.isOver) {
          final before = turn.state;
          turn.step();
          if (identical(before, turn.state)) refused++;
        }
        s = turn.state;
        built.addAll(s.units.values.map((u) => u.type));
      }
    }
    expect(built, containsAll([UnitType.tank, UnitType.bomber]));
    expect(refused * 100, lessThan(applied));
    expect(crashed, lessThanOrEqualTo(1));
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
          .replaceAll(RegExp(r',"record":\{[^}]*\}'), '')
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

  group('in a siege,', () {
    /// Player 0 is the computer, whose units are at [own].
    GameState siege(
      List<String> map, {
      required (int, int) capital,
      required (int, int) other,
      List<(int, int)> own = const [],
      List<(int, int)> foes = const [],
      (int, int)? ship,
      int seed = 1,
    }) => StartMap(
      width: map.first.length,
      height: map.length,
      cells: map.join().split(''),
      rules: RuleSet.standard.withOptions(const {
        RuleOption.capital,
        RuleOption.siege,
      }),
      sight: Sight.all,
      capitals: {
        for (final (x, y) in [capital, other]) y * map.first.length + x,
      },
      units: [
        for (final (x, y) in own)
          StartUnit(0, UnitType.army, y * map.first.length + x),
        for (final (x, y) in foes)
          StartUnit(1, UnitType.army, y * map.first.length + x),
        if (ship case (final x, final y)?)
          StartUnit(0, UnitType.destroyer, y * map.first.length + x),
      ],
    ).place(seed);

    /// A turn of player 0, with whatever it attacked.
    (GameState, int) play(GameState s, ComputerLevel level) {
      var fights = 0;
      final turn = ComputerTurn(
        s,
        level,
        onApplied: (step) => fights += step
            .eventsFor(0)
            .where((e) => e is Combat || e is CityAttacked)
            .length,
      );
      while (!turn.isOver) {
        turn.step();
      }
      return (turn.state, fights);
    }

    const plain = [
      '############',
      '############',
      '0#######1###',
      '############',
      '############',
    ];

    test('it surrounds a capital first, unless it is easy', () {
      GameState begin([int seed = 1]) => siege(
        seed: seed,
        plain,
        capital: (0, 2),
        other: (8, 2),
        own: [(0, 2), (0, 2), (0, 2), (7, 1), (7, 2), (7, 3), (6, 2), (6, 1)],
        foes: [(8, 2), (8, 2)],
      );
      for (final level in [ComputerLevel.normal, ComputerLevel.hard]) {
        var s = begin();
        for (var i = 0; i < 4; i++) {
          final (next, fights) = play(s, level);
          expect(fights, 0);
          // The others wait.
          s = (applyCommand(next, 1, const EndTurn()) as Applied).state;
        }
        expect(s.ringAround(s.players[1].capital!).isClosed, isTrue);
      }
      var stormed = 0;
      for (var seed = 1; seed <= 5; seed++) {
        stormed += play(begin(seed), ComputerLevel.easy).$2;
      }
      expect(stormed, greaterThan(0));
    });

    test('it breaks the ring around its own', () {
      var broken = 0;
      for (var seed = 1; seed <= 20; seed++) {
        final s = siege(
          plain,
          capital: (0, 2),
          other: (8, 2),
          own: [(0, 2), (0, 2), (0, 2), (4, 2)],
          foes: [(0, 1), (1, 2), (0, 3), (8, 2)],
          seed: seed,
        );
        final capital = s.players[0].capital!;
        expect(s.ringAround(capital).isClosed, isTrue);
        final (after, fights) = play(s, ComputerLevel.hard);
        expect(fights, greaterThan(0));
        if (!after.ringAround(capital).isClosed) broken++;
      }
      // Three attempts, each as good as a coin.
      expect(broken, greaterThan(12));
    });

    test('it sends a ship to a harbour that is cut off', () {
      final s = siege(
        const [
          '............',
          '............',
          '..0#####1###',
          '..##########',
          '............',
        ],
        capital: (2, 2),
        other: (8, 2),
        foes: [(3, 2), (3, 3), (2, 3), (8, 2)],
        ship: (4, 0),
      );
      final (after, _) = play(s, ComputerLevel.hard);
      expect(after.ringAround(2 * 12 + 2).relief, isNotEmpty);
    });
  });
}
