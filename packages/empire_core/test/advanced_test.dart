import 'dart:convert';

import 'package:empire_core/empire_core.dart';
import 'package:empire_core/src/engine.dart' show updateKnowledge;
import 'package:test/test.dart';

import 'helpers.dart' show share;

const _rules = RuleSet.advanced;

/// `.` sea, `#` clear, `f` forest, `s` swamp, `*` or a digit a city.
GameState _draw(String map, {int seed = 3}) {
  final rows = map.trim().split('\n').map((r) => r.trim()).toList();
  final cells = rows.join().split('');
  final base = newGame(
    const GameConfig(seed: 1, width: 20, height: 20, landPercent: 50),
  );
  final grid = Grid(rows.first.length, rows.length);
  final s = GameState(
    rules: _rules,
    grid: grid,
    terrain: [for (final c in cells) c == '.' ? Terrain.sea : Terrain.land],
    ground: [
      for (final c in cells)
        c == 'f' ? Ground.forest : (c == 's' ? Ground.swamp : Ground.clear),
    ],
    cities: {
      for (final (i, c) in cells.indexed)
        if (c == '*' || int.tryParse(c) != null)
          i: City(pos: i, owner: int.tryParse(c)),
    },
    units: {},
    players: [
      for (final p in base.players)
        p.clone()
          ..explored.fillRange(0, p.explored.length, 1)
          ..knownCities.clear()
          ..sightings.clear(),
    ],
    rng: Rng(seed),
  );
  updateKnowledge(s);
  return s;
}

Unit _put(
  GameState s,
  int owner,
  UnitType type,
  int x, {
  int y = 0,
  int? host,
}) {
  final id = 1000 + s.units.length * 4 + owner;
  final u = s.units[id] = Unit(
    id: id,
    owner: owner,
    type: type,
    pos: s.grid.at(x, y),
    hp: s.rules[type].hp,
    movesLeft: s.rules[type].speed,
    fuel: s.rules[type].fuel,
    host: host,
  );
  updateKnowledge(s);
  return u;
}

GameState _do(GameState s, Command c, {int player = 0}) =>
    switch (applyCommand(s, player, c)) {
      Applied(:final state) => state,
      Rejected(:final reason) => fail('${c.toJson()}: $reason'),
    };

Violation _no(GameState s, Command c) =>
    (applyCommand(s, 0, c) as Rejected).reason;

void main() {
  test('tanks take three of four cities, and half of them keep a crew', () {
    var crews = 0;
    final taken = share((seed) {
      var s = _draw('0##*#1', seed: seed);
      final tank = _put(s, 0, UnitType.tank, 2);
      s = _do(s, MoveUnit(tank.id, 3));
      expect(s.units.containsKey(tank.id), isFalse);
      final won = s.cities[3]!.owner == 0;
      final inside = s.unitsAt(3).toList();
      if (inside.isNotEmpty) {
        expect(won, isTrue);
        expect(inside.single.type, UnitType.army);
        expect(inside.single.movesLeft, 0);
        crews++;
      }
      return won;
    });
    expect(taken, closeTo(75, 3));
    expect(crews / 2000 * 100, closeTo(50, 3));
    final s = _draw('0##*#1');
    final tank = _put(s, 0, UnitType.tank, 2);
    expect(viewFor(s, 0).attackChance(tank, 3), 0.75);
    tank.hp = 1;
    // Badly damaged, it also fights worse.
    expect(viewFor(s, 0).attackChance(tank, 3), closeTo(0.43, 0.001));
  });

  test('an air base does not keep turns from being skipped', () {
    var s = _draw('0####1');
    s.cities[0]!.production = UnitType.battleship;
    s.cities[5]!.production = UnitType.battleship;
    _put(s, 0, UnitType.airbase, 2);
    final other = _put(s, 1, UnitType.army, 4)..order = const Sentry();
    s = _do(s, const EndTurn(untilEvent: true));
    s = _do(s, SetOrder(other.id, const Sentry()), player: 1);
    s = _do(s, const EndTurn(), player: 1);
    expect(s.currentPlayer, 1);
  });

  test('a tank needs two places on a ship', () {
    final s = _draw('0..#1');
    final ship = _put(s, 0, UnitType.transport, 1);
    for (var i = 0; i < 2; i++) {
      _put(s, 0, UnitType.tank, 1, host: ship.id);
    }
    expect(s.loadOf(ship), 4);
    final tank = _put(s, 0, UnitType.tank, 0);
    expect(s.canHost(ship, tank), isTrue);
    _put(s, 0, UnitType.army, 1, host: ship.id);
    expect(s.canHost(ship, tank), isFalse);
    expect(s.canHost(ship, _put(s, 0, UnitType.army, 0)), isTrue);
    expect(viewFor(s, 0).routes.canHost(ship, tank), isFalse);
    expect(viewFor(s, 0).routes.loadOf(ship), 5);
    expect(s.canHost(ship, _put(s, 0, UnitType.bomber, 0)), isFalse);
  });

  test('troops become an air base, but not everywhere', () {
    var s = _draw('0#fs#.1');
    final army = _put(s, 0, UnitType.army, 1);
    final wood = _put(s, 0, UnitType.army, 2);
    final inCity = _put(s, 0, UnitType.tank, 0);
    final fighter = _put(s, 0, UnitType.fighter, 0);
    expect(_no(s, BuildAirbase(wood.id)), Violation.wrongGround);
    expect(_no(s, BuildAirbase(inCity.id)), Violation.wrongGround);
    expect(_no(s, BuildAirbase(fighter.id)), Violation.cannotBoard);
    s = _do(s, Command.fromJson(BuildAirbase(army.id).toJson()));
    final base = s.units[army.id]!;
    expect(base.type, UnitType.airbase);
    expect(base.movesLeft, 0);
    expect(viewFor(s, 0).units[army.id]!.type, UnitType.airbase);
    final copy = GameState.fromJson(
      jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
    );
    expect(copy.units[army.id]!.type, UnitType.airbase);
    // It cannot be built by a city, nor by the original rules.
    expect(
      _no(s, const SetProduction(0, UnitType.airbase)),
      Violation.invalidTarget,
    );
    final old = newGame(const GameConfig(seed: 1, width: 20, height: 20));
    final city = old.cities.values.firstWhere((c) => c.owner == 0).pos;
    final id = 4000;
    old.units[id] = Unit(
      id: id,
      owner: 0,
      type: UnitType.army,
      pos: city,
      hp: 1,
      movesLeft: 1,
    );
    expect(_no(old, BuildAirbase(id)), Violation.cannotBoard);
  });

  test('aircraft refuel at an air base and are lost with it', () {
    var s = _draw('0#####1');
    final base = _put(s, 0, UnitType.airbase, 4);
    final fighter = _put(s, 0, UnitType.fighter, 1)..fuel = 1;
    final bomber = _put(s, 0, UnitType.bomber, 1)..fuel = 2;
    s = _do(s, SetOrder(fighter.id, const GoTo(4)));
    s = _do(s, SetOrder(bomber.id, const GoTo(4)));
    expect(s.units[fighter.id]!.host, base.id);
    expect(s.units[bomber.id]!.host, base.id);
    s = _do(s, const EndTurn());
    expect(s.units[fighter.id]!.fuel, 3);
    expect(s.units[bomber.id]!.fuel, 6);
    // An enemy army storms it.
    final army = _put(s, 1, UnitType.army, 5);
    for (var seed = 0; ; seed++) {
      final json = jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>;
      json['rng'] = Rng(seed).toJson();
      final after = _do(
        GameState.fromJson(json),
        MoveUnit(army.id, 4),
        player: 1,
      );
      if (after.units.containsKey(base.id)) continue;
      expect(after.unitsOf(0), isEmpty);
      expect(after.units[army.id]!.pos, 4);
      break;
    }
  });

  test('fighters have the better of bombers', () {
    int hit(UnitType a, UnitType d) => _rules.hitChanceFor(a, d);
    expect(hit(UnitType.fighter, UnitType.bomber), 67);
    expect(hit(UnitType.bomber, UnitType.fighter), 33);
    expect(hit(UnitType.fighter, UnitType.fighter), 50);
    expect(hit(UnitType.bomber, UnitType.bomber), 50);
    expect(hit(UnitType.bomber, UnitType.army), 50);
    expect(_rules[UnitType.fighter].range, 18);
    expect(_rules[UnitType.bomber].range, 24);
  });

  test('cities differ, but all players start alike', () {
    var special = 0, all = 0;
    for (var seed = 0; seed < 20; seed++) {
      final s = newGame(GameConfig(seed: seed, players: 3, rules: _rules));
      for (final c in s.cities.values) {
        if (c.owner != null) {
          expect((c.efficiency, c.specialty), (100, null));
          continue;
        }
        all++;
        expect(c.efficiency, inInclusiveRange(80, 110));
        if (c.specialty case final type?) {
          special++;
          expect(_rules.buildable, contains(type));
          if (_rules[type].domain == Domain.sea) {
            expect(s.isCoastal(c.pos), isTrue);
          }
        }
      }
      // The same map as by simpler rules.
      final plain = newGame(GameConfig(seed: seed, players: 3));
      expect(s.terrain, plain.terrain);
      expect(s.cities.keys, plain.cities.keys);
      expect(plain.cities.values.every((c) => c.efficiency == 100), isTrue);
    }
    expect(special / all, closeTo(1 / 3, 0.06));
  });

  test('build times depend on the city and the number of units', () {
    int time(
      UnitType t, {
      int city = 100,
      UnitType? special,
      int drain = 100,
    }) => _rules.buildTime(
      t,
      repeat: false,
      city: city,
      specialty: special,
      drain: drain,
    );
    expect(time(UnitType.tank), 12);
    expect(time(UnitType.tank, city: 80), 15);
    expect(time(UnitType.tank, city: 120), 10);
    expect(time(UnitType.tank, special: UnitType.tank), 10);
    expect(time(UnitType.tank, special: UnitType.army), 13);
    expect(time(UnitType.tank, drain: 150), 18);
    expect(time(UnitType.battleship, city: 20, drain: 300), 900);
    // One city supports 4 + 2 units, or 4 + 4 while it rests.
    var s = _draw('0####1');
    for (var i = 0; i < 7; i++) {
      _put(s, 0, UnitType.army, 0);
    }
    expect(viewFor(s, 0).unitsToSpare, 1);
    expect(viewFor(s, 0).drain, 100);
    s = _do(s, const SetProduction(0, UnitType.tank));
    expect(viewFor(s, 0).unitsToSpare, -1);
    expect(s.cities[0]!.drain, 116);
    // It becomes less when there are fewer units, but never more again.
    s = _do(s, Disband(s.unitsOf(0).first.id));
    s = _do(s, const EndTurn());
    s = _do(s, const EndTurn(), player: 1);
    expect(s.cities[0]!.drain, 100);
    for (var i = 0; i < 9; i++) {
      _put(s, 0, UnitType.army, 0);
    }
    s = _do(s, const EndTurn());
    s = _do(s, const EndTurn(), player: 1);
    expect(s.cities[0]!.drain, 100);
  });

  test('the promised time is the time it takes', () {
    for (final (efficiency, special, crowd) in [
      (100, null, 0),
      (83, UnitType.tank, 9),
      (107, UnitType.army, 14),
    ]) {
      var s = _draw('0####1');
      final old = s.cities[0]!;
      s.cities[0] = City(
        pos: 0,
        owner: 0,
        efficiency: efficiency,
        specialty: special,
        rallyPoint: old.rallyPoint,
      );
      for (var i = 0; i < crowd; i++) {
        _put(s, 0, UnitType.army, 0);
      }
      final before = viewFor(s, 0);
      final promised = before.turnsLeft(before.ownCities[0]!, UnitType.tank);
      s = _do(s, const SetProduction(0, UnitType.tank));
      final after = viewFor(s, 0);
      expect(after.turnsLeft(after.ownCities[0]!, UnitType.tank), promised);
      var turns = 0;
      while (s.unitsOf(0).every((u) => u.type != UnitType.tank)) {
        s = _do(s, const EndTurn());
        if (s.currentPlayer == 1) s = _do(s, const EndTurn(), player: 1);
        turns++;
      }
      expect(turns, promised);
    }
  });

  test('a resting city recovers and asks again at 100 percent', () {
    var s = _draw('0####1');
    s.cities[0]!.efficiency = 97;
    expect(s.cities[0]!.isIdle, isTrue);
    s = _do(s, const SetProduction(0, null));
    expect(s.cities[0]!.isIdle, isFalse);
    final reports = <GameEvent>[];
    void round() {
      s = _do(s, const EndTurn());
      final r = applyCommand(s, 1, const EndTurn()) as Applied;
      reports.addAll(r.eventsFor(0).whereType<CityRecovered>());
      s = r.state;
    }

    for (var i = 0; i < 2; i++) {
      round();
    }
    expect((s.cities[0]!.efficiency, s.cities[0]!.isIdle), (99, false));
    expect(reports, isEmpty);
    round();
    expect((s.cities[0]!.efficiency, s.cities[0]!.isIdle), (100, true));
    final copy = GameEvent.fromJson(reports.single.toJson()) as CityRecovered;
    expect((copy.city, copy.efficiency), (0, 100));
    // It can go on, but only slowly and not forever.
    s = _do(s, const SetProduction(0, null));
    for (var i = 0; i < 100; i++) {
      round();
    }
    expect(s.cities[0]!.efficiency, 120);
    expect(reports, hasLength(2));
    // While building, nothing gets better.
    s = _do(s, const SetProduction(0, UnitType.army));
    s.cities[0]!.efficiency = 50;
    round();
    expect(s.cities[0]!.efficiency, 50);
  });

  test('capturing and bombs damage cities, by simpler rules they do not', () {
    var raids = 0;
    for (var seed = 0; seed < 30; seed++) {
      var s = _draw('0###1#1', seed: seed);
      final bomber = _put(s, 0, UnitType.bomber, 3);
      s = _do(s, MoveUnit(bomber.id, 4));
      if (s.units.containsKey(bomber.id)) {
        raids++;
        expect(s.cities[4]!.efficiency, 90);
      } else {
        expect(s.cities[4]!.efficiency, 100);
      }
      s = _draw('0###1#1', seed: seed);
      final fighter = _put(s, 0, UnitType.fighter, 3);
      s = _do(s, MoveUnit(fighter.id, 4));
      expect(s.cities[4]!.efficiency, 100);
      s = _draw('0###1#1', seed: seed);
      s.cities[4]!.efficiency = 80;
      final army = _put(s, 0, UnitType.army, 3);
      s = _do(s, MoveUnit(army.id, 4));
      final city = s.cities[4]!;
      expect(city.efficiency, city.owner == 0 ? 72 : 80);
      expect(
        viewFor(s, 0).ownCities[4]?.efficiency,
        city.owner == 0 ? 72 : null,
      );
    }
    expect(raids, inInclusiveRange(8, 22));
    // Nothing of it leaks: the enemy only sees the owner.
    final s = _draw('0####1');
    s.cities[5]!.efficiency = 61;
    expect(jsonEncode(viewFor(s, 0).toJson()), isNot(contains('61')));
  });

  test('a badly damaged tank is slow, but gets everywhere it could', () {
    var s = _draw('0##f#1');
    final tank = _put(s, 0, UnitType.tank, 2)..hp = 1;
    s = _do(s, const EndTurn());
    s = _do(s, const EndTurn(), player: 1);
    expect(s.units[tank.id]!.movesLeft, 1);
    s = _do(s, MoveUnit(tank.id, 3));
    expect(s.units[tank.id]!.pos, 3);
    expect(_rules.strength(UnitType.tank, 1, 50), 37);
    expect(_rules.strength(UnitType.tank, 2, 50), 50);
    expect(RuleSet.standard.strength(UnitType.cruiser, 1, 50), 50);
  });

  test('random games by the advanced rules survive saving', () {
    for (var seed = 0; seed < 8; seed++) {
      var s = newGame(
        GameConfig(
          seed: seed,
          width: 24,
          height: 20,
          landPercent: 50,
          rules: _rules,
        ),
      );
      final dice = Rng(seed + 99);
      for (var i = 0; i < 2500 && s.winner == null; i++) {
        final p = s.currentPlayer;
        final units = s.unitsOf(p).toList(), kind = dice.nextInt(12);
        final Command c;
        if (units.isEmpty || kind == 0) {
          c = const EndTurn();
        } else if (kind == 1) {
          final own = s.cities.values.where((c) => c.owner == p).toList();
          if (own.isEmpty) continue;
          final types = _rules.buildable.toList();
          c = SetProduction(
            own[dice.nextInt(own.length)].pos,
            types[dice.nextInt(dice.nextInt(2) == 0 ? types.length : 2)],
          );
        } else {
          final u = units[dice.nextInt(units.length)];
          final near = s.grid.neighbors(u.pos).toList();
          c = switch (kind) {
            2 => BuildAirbase(u.id),
            3 => SetOrder(u.id, const Explore()),
            4 => SetOrder(u.id, const GoHome()),
            5 => SetOrder(u.id, GoTo(dice.nextInt(s.grid.size))),
            _ => MoveUnit(u.id, near[dice.nextInt(near.length)]),
          };
        }
        if (applyCommand(s, p, c) case final Applied r) s = r.state;
        for (final u in s.units.values) {
          final stats = _rules[u.type];
          if (stats.domain == Domain.land && u.host == null) {
            expect(s.terrain[u.pos], Terrain.land);
            expect(_rules.moveCost(u.type, s.groundAt(u.pos)), isNotNull);
          }
          if (u.host case final h?) {
            expect(_rules.canCarry(s.units[h]!.type, u.type), isTrue);
            expect(s.units[h]!.pos, u.pos);
          }
          if (stats.hosts.isNotEmpty) {
            expect(s.loadOf(u), lessThanOrEqualTo(s.capacityOf(u)));
          }
        }
        if (i % 100 == 0) {
          final text = jsonEncode(s.toJson());
          s = GameState.fromJson(jsonDecode(text) as Map<String, dynamic>);
          expect(jsonEncode(s.toJson()), text);
        }
      }
    }
  });
}
