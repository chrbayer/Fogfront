import 'dart:convert';

import 'package:empire_core/empire_core.dart';
import 'package:empire_core/src/engine.dart' show updateKnowledge;
import 'package:test/test.dart';

import 'helpers.dart' show share;

const _rules = RuleSet.expert;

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

List<GameEvent> _seen(GameState s, Command c, int by) =>
    (applyCommand(s, 0, c) as Applied).eventsFor(by);

GameState _round(GameState s) =>
    _do(_do(s, const EndTurn()), const EndTurn(), player: 1);

void main() {
  test('guns fire from a distance and nobody shoots back', () {
    final hits = share((seed) {
      var s = _draw('0#####1', seed: seed);
      final gun = _put(s, 0, UnitType.lightArtillery, 2);
      final foe = _put(s, 1, UnitType.army, 4);
      s = _do(s, Fire(gun.id, 4));
      final after = s.units[gun.id]!;
      expect(after.hp, 1);
      expect(after.movesLeft, 0);
      expect(after.readiness, 2);
      expect(_no(s, Fire(gun.id, 4)), Violation.noMovesLeft);
      expect(after.xp, s.units.containsKey(foe.id) ? 0 : 1);
      return !s.units.containsKey(foe.id);
    });
    expect(hits, closeTo(50, 3));
  });

  test('a salvo goes on until a shot misses', () {
    final sunk = share((seed) {
      var s = _draw('0###...1', seed: seed);
      final gun = _put(s, 0, UnitType.heavyArtillery, 3);
      final ship = _put(s, 1, UnitType.transport, 5);
      s = _do(s, Fire(gun.id, 5));
      return !s.units.containsKey(ship.id);
    });
    // Two hits of two points for the three of a transport, which is an easy
    // target: two of three shots hit.
    final s = _draw('0###...1');
    final gun = _put(s, 0, UnitType.heavyArtillery, 3);
    _put(s, 0, UnitType.destroyer, 4);
    _put(s, 1, UnitType.transport, 5);
    final p = viewFor(s, 0).fireChance(gun, 5)!;
    expect(sunk, closeTo(p * p * 100, 3));
  });

  test('where and when firing is possible', () {
    var s = _draw('0####*#1\n........');
    final light = _put(s, 0, UnitType.lightArtillery, 2);
    final inCity = _put(s, 0, UnitType.lightArtillery, 0);
    final army = _put(s, 0, UnitType.army, 3);
    expect(_no(s, Fire(light.id, 5)), Violation.outOfRange);
    expect(_no(s, Fire(light.id, 3)), Violation.invalidTarget);
    expect(_no(s, Fire(light.id, 2)), Violation.invalidTarget);
    expect(_no(s, Fire(light.id, 0)), Violation.invalidTarget);
    expect(_no(s, Fire(inCity.id, 2)), Violation.notInTheOpen);
    expect(_no(s, Fire(army.id, 4)), Violation.cannotAttack);
    expect(viewFor(s, 0).fireFields(inCity), isEmpty);
    expect(viewFor(s, 0).fireFields(light), {1, 4, 8, 9, 10, 11, 12});
    s = _do(s, MoveUnit(light.id, 1));
    expect(_no(s, Fire(light.id, 2)), Violation.noMovesLeft);
    // It never attacks by moving.
    final t = _draw('0###1');
    final gun = _put(t, 0, UnitType.lightArtillery, 2);
    _put(t, 1, UnitType.army, 3);
    expect(_no(t, MoveUnit(gun.id, 3)), Violation.cannotAttack);
    expect(viewFor(t, 0).attackChance(gun, 3), isNull);
    expect(viewFor(t, 0).fireChance(gun, 3), 0.5);
  });

  test('unseen units are hit, but a miss tells nothing', () {
    var hit = 0, missed = 0;
    for (var seed = 0; seed < 200; seed++) {
      final s = _draw('0#####1', seed: seed);
      final gun = _put(s, 0, UnitType.lightArtillery, 2);
      _put(s, 1, UnitType.army, 4);
      expect(viewFor(s, 0).contacts, isEmpty);
      expect(viewFor(s, 0).fireChance(gun, 4), isNull);
      final mine = _seen(s, Fire(gun.id, 4), 0).whereType<Shelled>().single;
      final theirs = _seen(s, Fire(gun.id, 4), 1).whereType<Shelled>().single;
      // They do not see the gun, which is two fields away.
      expect(theirs.from, isNull);
      expect(theirs.target, UnitType.army);
      if (mine.damage > 0) {
        hit++;
        expect(mine.target, UnitType.army);
        expect(mine.destroyed, isTrue);
      } else {
        missed++;
        expect(mine.target, isNull);
        expect(mine.targetOwner, isNull);
      }
    }
    expect(hit, greaterThan(50));
    expect(missed, greaterThan(50));
    // The same as for an empty field, also by how it is told.
    final s = _draw('0#####1');
    final gun = _put(s, 0, UnitType.lightArtillery, 2);
    final e = _seen(s, Fire(gun.id, 4), 0).whereType<Shelled>().single;
    expect((e.target, e.damage, e.hpLeft), (null, 0, 0));
  });

  test('a city nobody knows does not give itself away', () {
    final s = _draw('0###*#1');
    final gun = _put(s, 0, UnitType.lightArtillery, 2);
    s.players[0].knownCities.remove(4);
    final e = _seen(s, Fire(gun.id, 4), 0).whereType<Shelled>().single;
    expect(e.target, isNull);
    s.players[0].knownCities[4] = null;
    expect(_no(s, Fire(gun.id, 4)), Violation.cannotAttack);
  });

  test('submarines are safe from guns', () {
    final s = _draw('0###..1');
    final gun = _put(s, 0, UnitType.heavyArtillery, 3);
    _put(s, 0, UnitType.destroyer, 4);
    _put(s, 1, UnitType.submarine, 5);
    final e = _seen(s, Fire(gun.id, 5), 0).whereType<Shelled>().single;
    expect((e.target, e.damage), (null, 0));
  });

  test('shells wreck cities, but ships do not fire at them', () {
    var reset = 0;
    for (var seed = 0; seed < 100; seed++) {
      var s = _draw('0##1\n....', seed: seed);
      s.cities[3]!
        ..production = UnitType.army
        ..progress = 4;
      s.players[0].knownCities[3] = 1;
      final gun = _put(s, 0, UnitType.lightArtillery, 1);
      final before = s.cities[3]!.efficiency;
      final e = _seen(s, Fire(gun.id, 3), 0).whereType<CityAttacked>().single;
      s = _do(s, Fire(gun.id, 3));
      expect(s.units.containsKey(gun.id), isTrue);
      if (e.result == CityAttackResult.productionReset) {
        reset++;
        expect(s.cities[3]!.progress, 0);
        expect(s.cities[3]!.efficiency, lessThan(before));
      } else {
        expect(e.result, CityAttackResult.missed);
        expect(s.cities[3]!.progress, 4);
      }
    }
    expect(reset, inInclusiveRange(35, 65));
    final s = _draw('0##1\n....');
    s.players[0].knownCities[3] = 1;
    final ship = _put(s, 0, UnitType.cruiser, 1, y: 1);
    expect(_no(s, Fire(ship.id, 3)), Violation.cannotAttack);
  });

  test('cover helps against guns, a trench as well, both most', () {
    int chance(Ground g, {bool dug = false}) => _rules.fireChanceFor(
      UnitType.lightArtillery,
      UnitType.army,
      ground: g,
      dugIn: dug,
    );
    expect(chance(Ground.clear), 50);
    expect(chance(Ground.forest), 33);
    expect(chance(Ground.swamp), 50);
    expect(chance(Ground.clear, dug: true), 33);
    expect(chance(Ground.forest, dug: true), 25);
    // Ships do not aim any worse at a wood.
    expect(
      _rules.fireChanceFor(
        UnitType.cruiser,
        UnitType.army,
        ground: Ground.forest,
      ),
      isNot(33),
    );
    expect(_rules.hitChanceFor(UnitType.army, UnitType.army, dugIn: true), 33);
  });

  test('trenches take time to dig and to leave', () {
    var s = _draw('0####1');
    final army = _put(s, 0, UnitType.army, 2);
    final tank = _put(s, 0, UnitType.tank, 3);
    final home = _put(s, 0, UnitType.army, 0);
    const dig = DigIn();
    expect(_no(s, SetOrder(tank.id, dig)), Violation.invalidTarget);
    expect(_no(s, SetOrder(home.id, dig)), Violation.notInTheOpen);
    s = _do(s, SetOrder(army.id, dig));
    expect(s.units[army.id]!.movesLeft, 0);
    s = _round(s);
    expect(s.units[army.id]!.isDugIn, isTrue);
    expect(_no(s, MoveUnit(army.id, 1)), Violation.dugIn);
    expect(_no(s, BuildAirbase(army.id)), Violation.dugIn);
    // Enemies in sight do not drive it out, and see the trench.
    _put(s, 1, UnitType.army, 1);
    updateKnowledge(s);
    expect(s.units[army.id]!.isDugIn, isTrue);
    expect(viewFor(s, 1).sightings[2]!.dugIn, isTrue);
    final foe = s.unitsOf(1).last;
    expect(viewFor(s, 1).attackChance(foe, 2), closeTo(0.33, 0.001));
    s = _do(s, SetOrder(army.id, null));
    expect(s.units[army.id]!.movesLeft, 0);
    s = GameState.fromJson(
      jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
    );
    s = _round(s);
    expect(s.units[army.id]!.movesLeft, 1);
  });

  test('heavy guns only get off and on again', () {
    var s = _draw('0###1\n.....');
    final gun = _put(s, 0, UnitType.heavyArtillery, 0);
    s = _do(s, MoveUnit(gun.id, 1));
    expect(s.units[gun.id]!.pos, 1);
    expect(_no(s, Fire(gun.id, 3)), Violation.noMovesLeft);
    expect(_no(s, MoveUnit(gun.id, 0)), Violation.noMovesLeft);
    s = _round(s);
    expect(_no(s, MoveUnit(gun.id, 2)), Violation.impassable);
    expect(_no(s, SetOrder(gun.id, const GoTo(3))), Violation.invalidTarget);
    expect(viewFor(s, 0).canFire(s.units[gun.id]!), isTrue);
    // Aboard a ship, and ashore again elsewhere.
    final ship = _put(s, 0, UnitType.transport, 1, y: 1);
    s = _do(s, MoveUnit(gun.id, ship.pos));
    expect(s.units[gun.id]!.host, ship.id);
    s = _round(s);
    s = _do(s, MoveUnit(ship.id, 7));
    s = _do(s, MoveUnit(gun.id, 3));
    expect(s.units[gun.id]!.pos, 3);
    expect(s.units[gun.id]!.host, isNull);
  });

  test('batteries fire at aircraft that pass, once in every turn', () {
    var shot = 0, answered = 0;
    for (var seed = 0; seed < 400; seed++) {
      var s = _draw('0##########1', seed: seed);
      final plane = _put(s, 0, UnitType.fighter, 1);
      final gun = _put(s, 1, UnitType.antiAir, 5);
      final far = applyCommand(s, 0, MoveUnit(plane.id, 2)) as Applied;
      expect(far.eventsFor(0).whereType<Shelled>(), isEmpty);
      s = far.state;
      final near = applyCommand(s, 0, MoveUnit(plane.id, 3)) as Applied;
      final e = near.eventsFor(0).whereType<Shelled>().single;
      answered++;
      expect(e.defensive, isTrue);
      expect(e.target, UnitType.fighter);
      // The aircraft does not see it yet.
      expect(e.from, isNull);
      s = near.state;
      if (e.destroyed) {
        shot++;
        expect(s.units.containsKey(plane.id), isFalse);
        expect(s.players[0].losses, 1);
        continue;
      }
      final again = applyCommand(s, 0, MoveUnit(plane.id, 4)) as Applied;
      expect(again.eventsFor(0).whereType<Shelled>(), isEmpty);
      s = _round(again.state);
      expect(s.units[gun.id]!.fired, isFalse);
    }
    expect(shot / answered * 100, closeTo(50, 7));
  });

  test('an order ends when the aircraft is shot down', () {
    for (var seed = 0; seed < 20; seed++) {
      var s = _draw('0##########1', seed: seed);
      s.cities[0]!.production = UnitType.army;
      final plane = _put(s, 0, UnitType.bomber, 1);
      _put(s, 1, UnitType.antiAir, 4);
      s = _do(s, SetOrder(plane.id, const GoTo(5)));
      s = _do(s, const EndTurn());
      expect(s.units[plane.id]?.hp ?? 1, 1);
    }
  });

  test('batteries leave tanks alone and guns leave aircraft alone', () {
    var s = _draw('0####1');
    final tank = _put(s, 0, UnitType.tank, 1);
    _put(s, 1, UnitType.antiAir, 4);
    final r = applyCommand(s, 0, MoveUnit(tank.id, 2)) as Applied;
    expect(r.eventsFor(1).whereType<Shelled>(), isEmpty);
    s = _draw('0####1');
    final gun = _put(s, 0, UnitType.lightArtillery, 2);
    _put(s, 1, UnitType.fighter, 3);
    expect(viewFor(s, 0).fireChance(gun, 3), isNull);
  });

  test('fights tire, and experience lets units rest better', () {
    var s = _draw('0####1');
    final army = _put(s, 0, UnitType.army, 1);
    army.readiness = 1;
    expect(viewFor(s, 0).attackChance(army, 2), isNull);
    _put(s, 1, UnitType.army, 2);
    updateKnowledge(s);
    // Two levels less than a rested enemy.
    expect(viewFor(s, 0).attackChance(army, 2), closeTo(0.44, 0.001));
    for (var i = 0; i < 5; i++) {
      s = _round(s);
    }
    // A green unit never gets better than ready.
    expect(s.units[army.id]!.readiness, 3);
    s.units[army.id]!.xp = RuleSet.provenAt;
    s = _round(_round(s));
    expect(s.units[army.id]!.readiness, 4);
    s.units[army.id]!.xp = RuleSet.hardenedAt;
    s = _round(_round(s));
    expect(s.units[army.id]!.readiness, 5);
    expect(viewFor(s, 0).attackChance(s.units[army.id]!, 2), 0.56);
  });

  test('the survivor of a fight is tired and has learned', () {
    for (var seed = 0; seed < 30; seed++) {
      var s = _draw('0####1', seed: seed);
      final tank = _put(s, 0, UnitType.tank, 1);
      final foe = _put(s, 1, UnitType.army, 2);
      s = _do(s, MoveUnit(tank.id, 2));
      final left = s.units[tank.id] ?? s.units[foe.id]!;
      expect(left.readiness, 2);
      expect(left.xp, left.type == UnitType.tank ? 1 : 2);
    }
  });

  test('other rules know nothing of all this', () {
    for (final rules in [RuleSet.basic, RuleSet.standard, RuleSet.advanced]) {
      expect(rules.has(UnitType.antiAir), isFalse);
      expect(rules.types.any((t) => rules[t].fireRange > 0), isFalse);
      expect(rules.canDigIn(UnitType.army), isFalse);
      expect(rules.readinessShift(5, 0), 0);
      expect(RuleSet.finished, contains(rules));
    }
    expect(RuleSet.finished, isNot(contains(RuleSet.expert)));
  });

  test('events and commands survive being sent', () {
    for (final e in [
      const Shelled(
        pos: 3,
        shooterOwner: 1,
        shooter: UnitType.cruiser,
        damage: 0,
        hpLeft: 0,
      ),
      const Shelled(
        pos: 3,
        from: 5,
        shooterOwner: 1,
        shooter: UnitType.antiAir,
        targetOwner: 0,
        target: UnitType.bomber,
        damage: 1,
        hpLeft: 0,
        defensive: true,
      ),
    ]) {
      final back = GameEvent.fromJson(
        jsonDecode(jsonEncode(e.toJson())) as Map<String, dynamic>,
      );
      expect(back.toJson(), e.toJson());
    }
    final c = Command.fromJson(const Fire(4, 9).toJson()) as Fire;
    expect((c.unit, c.at), (4, 9));
  });
}
