import 'dart:convert';

import 'package:empire_core/empire_core.dart';
import 'package:empire_core/src/engine.dart' show updateKnowledge;
import 'package:test/test.dart';

import 'helpers.dart' show share;

const _rules = RuleSet.expert;

/// `.` sea, `~` deep sea, `r` river, `m` mountain, `#` clear, `f` forest, `s` swamp, `*` or a digit a city.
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
    terrain: [
      for (final c in cells) c == '.' || c == '~' ? Terrain.sea : Terrain.land,
    ],
    ground: [
      for (final c in cells)
        switch (c) {
          'f' => Ground.forest,
          's' => Ground.swamp,
          'r' => Ground.river,
          'm' => Ground.mountain,
          '~' => Ground.deep,
          _ => Ground.clear,
        },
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

  test('shells wreck cities', () {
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
      // Both see as far as the battery fires.
      expect(e.from, 5);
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

  test('trucks take guns and troops along', () {
    var s = _draw('0####f#1');
    final truck = _put(s, 0, UnitType.truck, 1);
    final gun = _put(s, 0, UnitType.heavyArtillery, 2);
    // The gun gets on by itself, even from the open.
    s = _do(s, MoveUnit(gun.id, 1));
    expect(s.units[gun.id]!.host, truck.id);
    s = _do(s, MoveUnit(truck.id, 2));
    s = _do(s, MoveUnit(truck.id, 3));
    expect(s.units[gun.id]!.pos, 3);
    expect(_no(s, MoveUnit(gun.id, 4)), Violation.noMovesLeft);
    s = _round(s);
    // Woods are slow for wheels.
    s = _do(s, MoveUnit(gun.id, 2));
    expect(s.units[gun.id]!.host, isNull);
    s = _do(s, MoveUnit(truck.id, 4));
    s = _round(s);
    s = _do(s, MoveUnit(truck.id, 5));
    expect(s.units[truck.id]!.movesLeft, 0);
    // No troops of its own, and helpless.
    _put(s, 1, UnitType.army, 6);
    updateKnowledge(s);
    s = _round(s);
    // From its cabin nobody sees what is ahead.
    expect(viewFor(s, 0).contacts, isEmpty);
    expect(_no(s, MoveUnit(truck.id, 6)), Violation.impassable);
    _put(s, 0, UnitType.fighter, 4);
    updateKnowledge(s);
    expect(_no(s, MoveUnit(truck.id, 6)), Violation.cannotAttack);
    expect(_rules.hitChanceFor(UnitType.army, UnitType.truck), 67);
    expect(_rules.canCarry(UnitType.truck, UnitType.truck), isFalse);
  });

  test('a loaded truck takes up more room on a ship', () {
    final s = _draw('0..#1');
    final ship = _put(s, 0, UnitType.transport, 1);
    final truck = _put(s, 0, UnitType.truck, 1, host: ship.id);
    expect(s.loadOf(ship), 1);
    final gun = _put(s, 0, UnitType.antiAir, 1, host: truck.id);
    expect(s.loadOf(ship), 3);
    expect(viewFor(s, 0).routes.loadOf(ship), 3);
    // Everybody travels along, and nobody climbs out of a truck at sea.
    final t = _do(s, MoveUnit(ship.id, 2));
    expect(t.units[gun.id]!.pos, 2);
    expect(_no(t, MoveUnit(gun.id, 3)), Violation.notInTheOpen);
    // They also go down with it.
    final u = _put(t, 1, UnitType.battleship, 1);
    updateKnowledge(t);
    final r =
        applyCommand(_do(t, const EndTurn()), 1, MoveUnit(u.id, 2)) as Applied;
    if (!r.state.units.containsKey(ship.id)) {
      expect(r.state.unitsOf(0), isEmpty);
      expect(r.eventsFor(0).whereType<UnitLost>(), hasLength(2));
    }
  });

  test('helicopters land on open ground only and never on mountains', () {
    var s = _draw('0##fm#.1');
    final heli = _put(s, 0, UnitType.helicopter, 1);
    final army = _put(s, 0, UnitType.army, 2);
    s = _do(s, MoveUnit(army.id, 1));
    expect(s.units[army.id]!.host, heli.id);
    final second = _put(s, 0, UnitType.army, 2);
    expect(_no(s, MoveUnit(second.id, 1)), isNot(isNull));
    s.units.remove(second.id);
    s = _round(s);
    s = _do(s, MoveUnit(heli.id, 2));
    s = _round(s);
    s = _do(s, MoveUnit(heli.id, 3));
    s = _round(s);
    expect(_no(s, MoveUnit(heli.id, 4)), Violation.impassable);
    // Above the wood it can only drop them, and only where nobody is.
    s = _do(s, MoveUnit(army.id, 2));
    final down = s.units[army.id]!;
    expect((down.host, down.movesLeft, down.pos), (null, 0, 2));
    // On open ground it needs no fuel, above the wood it does.
    expect(s.units[heli.id]!.fuel, 7);
    s = _round(s);
    expect(s.units[heli.id]!.fuel, 6);
    // Nobody climbs up there either.
    expect(_no(s, MoveUnit(army.id, 3)), Violation.occupied);
  });

  test('air transports load in cities and air bases and drop elsewhere', () {
    var s = _draw('0#####*1');
    final plane = _put(s, 0, UnitType.airTransport, 0);
    final tank = _put(s, 0, UnitType.tank, 0);
    final base = _put(s, 0, UnitType.airbase, 4);
    s = _do(s, Board(tank.id, plane.id));
    s = _do(s, MoveUnit(plane.id, 1));
    s = _do(s, MoveUnit(plane.id, 2));
    s = _round(s);
    s = _do(s, MoveUnit(plane.id, 3));
    s = _do(s, MoveUnit(plane.id, 4));
    expect(s.units[plane.id]!.host, base.id);
    expect(s.units[tank.id]!.host, plane.id);
    s = _round(s);
    expect(s.units[plane.id]!.fuel, 12);
    // Out of the aircraft and into it again, all within the base.
    expect(_no(s, MoveUnit(tank.id, 5)), Violation.notInTheOpen);
    s = _do(s, Unload(tank.id));
    expect(s.units[tank.id]!.host, base.id);
    s = _do(s, Board(tank.id, plane.id));
    s = _do(s, MoveUnit(plane.id, 5));
    // Not onto a city, only next to it.
    expect(_no(s, MoveUnit(tank.id, 6)), Violation.cannotAttack);
    expect(_no(s, MoveUnit(plane.id, 6)), Violation.cannotAttack);
  });

  test('those who crash take their passengers with them', () {
    var s = _draw('0#####1');
    final plane = _put(s, 0, UnitType.airTransport, 2)..fuel = 1;
    _put(s, 0, UnitType.army, 2, host: plane.id);
    s = _do(s, const EndTurn());
    expect(s.unitsOf(0), isEmpty);
  });

  test('patrol boats go up rivers, and are slow and weak far out', () {
    var s = _draw('0.r#..~~1');
    final boat = _put(s, 0, UnitType.patrolBoat, 1);
    expect(viewFor(s, 0).routes.route(boat, 2), [2]);
    s = _do(s, MoveUnit(boat.id, 2));
    expect(s.units[boat.id]!.pos, 2);
    expect(s.units[boat.id]!.movesLeft, 0);
    s = _round(s);
    expect(_no(s, MoveUnit(boat.id, 3)), Violation.impassable);
    final out = _put(s, 0, UnitType.patrolBoat, 5);
    s = _do(s, MoveUnit(out.id, 6));
    expect(s.units[out.id]!.movesLeft, 0);
    expect(viewFor(s, 0).routes.turnsFor(s.units[out.id]!, [7]), 1);
    int chance(Ground g) =>
        _rules.hitChanceFor(UnitType.destroyer, UnitType.patrolBoat, ground: g);
    expect((chance(Ground.clear), chance(Ground.deep)), (50, 67));
    expect(_rules.canAttack(UnitType.patrolBoat, UnitType.army), isTrue);
  });

  test('submarines leave the port on the surface and dive in steps', () {
    expect(_rules.buildable, contains(UnitType.surfacedSub));
    expect(_rules.buildable, isNot(contains(UnitType.submarine)));
    expect(_rules.buildable, isNot(contains(UnitType.deepSub)));
    expect(RuleSet.advanced.buildable, contains(UnitType.submarine));
    var s = _draw('0..~~~.1');
    final sub = _put(s, 0, UnitType.surfacedSub, 1)..xp = 3;
    expect(
      _no(s, ChangeDepth(sub.id, UnitType.deepSub)),
      Violation.invalidTarget,
    );
    s = _do(s, ChangeDepth(sub.id, UnitType.submarine));
    var now = s.units[sub.id]!;
    expect((now.type, now.movesLeft, now.xp), (UnitType.submarine, 0, 3));
    expect(
      _no(s, ChangeDepth(sub.id, UnitType.deepSub)),
      Violation.noMovesLeft,
    );
    s = _round(s);
    expect(
      _no(s, ChangeDepth(sub.id, UnitType.deepSub)),
      Violation.wrongGround,
    );
    s = _do(s, MoveUnit(sub.id, 2));
    s = _do(s, MoveUnit(sub.id, 3));
    s = _round(s);
    s = _do(s, ChangeDepth(sub.id, UnitType.deepSub));
    now = s.units[sub.id]!;
    expect((now.type, now.movesLeft), (UnitType.deepSub, 0));
    s = _round(s);
    // It has to stay where the water is deep.
    expect(_no(s, MoveUnit(sub.id, 2)), Violation.impassable);
    s = _do(s, MoveUnit(sub.id, 4));
    s = _round(s);
    s = _do(s, ChangeDepth(sub.id, UnitType.submarine));
    expect(s.units[sub.id]!.type, UnitType.submarine);
    expect(
      _no(_draw('0..1'), const ChangeDepth(5, UnitType.submarine)),
      Violation.unknownUnit,
    );
  });

  test('nobody sees a deep submarine, but ships run into it', () {
    var s = _draw('0~~~~~1');
    final deep = _put(s, 1, UnitType.deepSub, 3);
    final hunter = _put(s, 0, UnitType.destroyer, 2);
    final plane = _put(s, 0, UnitType.fighter, 2, host: null);
    updateKnowledge(s);
    expect(viewFor(s, 0).contacts, isEmpty);
    expect(viewFor(s, 0).sightings, isEmpty);
    expect(jsonEncode(viewFor(s, 0).toJson()), isNot(contains('deepSub')));
    // Aircraft pass above and may even stay there.
    var t = _do(s, MoveUnit(plane.id, 3));
    expect(t.units[plane.id]!.pos, 3);
    expect(t.units.containsKey(deep.id), isTrue);
    t = _do(t, const EndTurn());
    expect(t.units[plane.id]!.pos, 3);
    expect(
      (applyCommand(
        t,
        1,
        ChangeDepth(deep.id, UnitType.submarine),
      ) as Rejected).reason,
      Violation.occupied,
    );
    s = _do(s, MoveUnit(hunter.id, 3));
    expect(
      s.units.containsKey(hunter.id) && s.units.containsKey(deep.id),
      isFalse,
    );
  });

  test('ships fire at cities without lasting damage', () {
    var resets = 0;
    for (var seed = 0; seed < 60; seed++) {
      var s = _draw('0##1\n....', seed: seed);
      s.cities[3]!
        ..production = UnitType.army
        ..progress = 4;
      final ship = _put(s, 0, UnitType.cruiser, 1, y: 1);
      final before = s.cities[3]!.efficiency;
      s = _do(s, Fire(ship.id, 3));
      expect(s.cities[3]!.efficiency, before);
      if (s.cities[3]!.progress == 0) resets++;
    }
    expect(resets, inInclusiveRange(18, 42));
  });

  test('the sea is deep three fields from land, also in older games', () {
    final s = newGame(
      const GameConfig(seed: 3, landPercent: 30, rules: RuleSet.expert),
    );
    for (var pos = 0; pos < s.grid.size; pos++) {
      final far = s.grid
          .within(pos, 2)
          .every((p) => s.terrain[p] == Terrain.sea);
      expect(s.ground[pos] == Ground.deep, far);
    }
    expect(s.ground, contains(Ground.deep));
    final old = jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>;
    old['rules'] = 'expert-0';
    old['ground'] = (old['ground'] as String).replaceAll('8', '0');
    final back = GameState.fromJson(old);
    expect(back.ground, s.ground);
    expect(back.rules.id, 'expert-1');
    // The land is the same as in other rules.
    final other = newGame(
      const GameConfig(seed: 3, landPercent: 30, rules: RuleSet.advanced),
    );
    expect(other.ground, isNot(contains(Ground.deep)));
    for (var pos = 0; pos < s.grid.size; pos++) {
      if (s.terrain[pos] == Terrain.land) {
        expect(s.ground[pos], other.ground[pos]);
      }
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
