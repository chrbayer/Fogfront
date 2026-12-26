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
    expect(viewFor(s, 0).attackChance(tank, 3), 0.5);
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
