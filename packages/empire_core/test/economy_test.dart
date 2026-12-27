import 'dart:convert';

import 'package:empire_core/empire_core.dart';
import 'package:test/test.dart';

import 'expert_helpers.dart';

/// Player 0 builds [type] in the city at 0 and has [armies] at [at].
GameState _crowd(String map, int armies, {UnitType? type, int at = 0}) {
  var s = draw(map);
  for (var i = 0; i < armies; i++) {
    put(s, 0, UnitType.army, at);
  }
  if (type != null) s = act(s, SetProduction(0, type));
  return s;
}

void main() {
  test('resources are spread fairly and never change the rest of a map', () {
    for (var seed = 0; seed < 12; seed++) {
      GameState game(Set<RuleOption> o) => newGame(
        GameConfig(seed: seed, players: 3, rules: RuleSet.expertWith(o)),
      );
      final s = game({RuleOption.building, RuleOption.economy});
      final plain = game({RuleOption.building});
      expect(plain.resources, isEmpty);
      expect(s.terrain, plain.terrain);
      expect(s.ground, plain.ground);
      expect(s.resources.length, inInclusiveRange(10, 15), reason: '$seed');
      for (final pos in s.resources) {
        expect(s.groundAt(pos), isNot(anyOf(Ground.deep, Ground.peak)));
        expect(s.cities.keys.every((c) => s.grid.distance(c, pos) > 1), isTrue);
      }
      for (final c in s.cities.values.where((c) => c.owner != null)) {
        expect(
          s.resources.any(
            (r) =>
                s.terrain[r] == Terrain.land && s.grid.distance(r, c.pos) <= 6,
          ),
          isTrue,
          reason: '$seed',
        );
      }
      expect(
        newGame(GameConfig(seed: seed, rules: RuleSet.advanced)).resources,
        isEmpty,
      );
      final back = GameState.fromJson(
        jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
      );
      expect(back.resources, s.resources);
      // Only what is explored is known.
      final v = viewFor(s, 0);
      expect(v.resources.length, lessThan(s.resources.length));
      expect(v.resources.every((p) => v.terrain[p] != null), isTrue);
      expect(PlayerView.fromJson(v.toJson()).resources, v.resources);
    }
  });

  test('oil fields are only built on resources', () {
    var s = draw('0#oO~#1');
    const build = Construct(Work.oilfield);
    Violation no(UnitType type, int x) {
      final t = draw('0#oO~#1');
      return refuse(t, SetOrder(put(t, 0, type, x).id, build));
    }

    expect(no(UnitType.engineer, 1), Violation.wrongGround);
    expect(no(UnitType.seaBee, 4), Violation.wrongGround);
    expect(no(UnitType.army, 2), Violation.invalidTarget);
    final u = put(s, 0, UnitType.engineer, 2);
    final bee = put(s, 0, UnitType.seaBee, 3);
    expect(viewFor(s, 0).turnsForWork(u, Work.oilfield), 12);
    expect(viewFor(s, 0).turnsForWork(bee, Work.oilfield), 12);
    s = act(act(s, SetOrder(u.id, build)), SetOrder(bee.id, build));
    for (var i = 0; i < 12; i++) {
      s = playRound(s);
    }
    final fields = s.unitsOf(0).where((u) => u.type == UnitType.oilfield);
    expect(fields.map((u) => u.pos), unorderedEquals([2, 3]));
    // The builders are inside and can leave.
    expect(s.units[u.id]!.host, isNotNull);
    s = act(s, MoveUnit(u.id, 1));
    expect(s.units[u.id]!.pos, 1);
    // Nobody builds two on the same field.
    expect(s.unitsAt(2), hasLength(1));
  });

  test('an oil field pumps supplies for the nearest city', () {
    var s = draw('0####o##0##1');
    final field = put(s, 0, UnitType.oilfield, 5);
    for (var i = 0; i < 11; i++) {
      s = playRound(s);
    }
    expect(viewFor(s, 0).deliveries, isEmpty);
    s = playRound(s);
    var d = viewFor(s, 0).deliveries.single;
    expect((d.from, d.to, d.amount, d.turn), (5, 8, 1, s.turn + 1));
    expect(viewFor(s, 1).deliveries, isEmpty);
    expect(PlayerView.fromJson(viewFor(s, 0).toJson()).deliveries.single.to, 8);
    s = playRound(s);
    expect(s.cities[8]!.supply, 1);
    // The next one takes ten turns, and goes where it is told.
    s = act(s, SetOilRoute(field.id, 0));
    for (var i = 0; i < 9; i++) {
      expect(viewFor(s, 0).deliveries, isEmpty);
      s = playRound(s);
    }
    d = viewFor(s, 0).deliveries.single;
    expect((d.to, d.turn), (0, s.turn + 2));
    expect(refuse(s, SetOilRoute(field.id, 11)), Violation.invalidTarget);
    final back = GameState.fromJson(
      jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
    );
    expect(jsonEncode(back.toJson()), jsonEncode(s.toJson()));
  });

  test('with too many units it supports four of them instead', () {
    // Free: 4 and 2 for the city, plus 4. The field is a unit as well.
    var s = _crowd('0#o#1', 9, type: UnitType.tank);
    final field = put(s, 0, UnitType.oilfield, 2);
    expect(viewFor(s, 0).unitsToSpare, 0);
    expect(viewFor(s, 0).drain, 100);
    s = playRound(s);
    expect(s.units[field.id]!.relieves, isTrue);
    expect(s.units[field.id]!.pumped, 0);
    expect(s.cities[0]!.drain, 100);
    // Fewer units, and it goes back to pumping.
    for (final u
        in s.unitsOf(0).where((u) => u.type == UnitType.army).toList()) {
      if (s.unitsOf(0).length > 6) s = act(s, Disband(u.id));
    }
    s = playRound(s);
    expect(s.units[field.id]!.relieves, isFalse);
    expect(s.units[field.id]!.pumped, 1);
  });

  test('supplies save turns, but never the last one', () {
    var s = _crowd('0####1', 0, type: UnitType.tank);
    s.cities[0]!.supply = 3;
    s = playRound(s);
    expect(s.cities[0]!.progress, 4);
    expect(s.cities[0]!.supply, 0);
    expect(viewFor(s, 0).turnsLeft(s.cities[0]!, UnitType.tank), 8);
    s.cities[0]!.supply = 50;
    final r = applyCommand(act(s, const EndTurn()), 1, const EndTurn());
    final used = (r as Applied).eventsFor(0).whereType<SupplyUsed>().single;
    expect((used.relief, used.hurried), (0, 6));
    s = r.state;
    expect(s.unitsOf(0), isEmpty);
    expect(s.cities[0]!.supply, 44);
    s = playRound(s);
    expect(s.unitsOf(0), hasLength(1));
  });

  test('saved supplies are kept until there are too many units', () {
    var s = _crowd('0####1', 6, type: UnitType.tank);
    s.cities[0]!.supply = 2;
    s = act(s, const SetSupply(0, saves: true));
    s = playRound(s);
    expect(s.cities[0]!.supply, 2);
    expect(s.cities[0]!.progress, 1);
    // One more than allowed does no harm until something new is begun.
    put(s, 0, UnitType.army, 0);
    s = playRound(s);
    expect(s.cities[0]!.supply, 2);
    s = act(s, const SetProduction(0, UnitType.fighter));
    expect(s.cities[0]!.drain, 116);
    s = playRound(s);
    expect(s.cities[0]!.supply, 1);
    expect(s.cities[0]!.drain, 100);
  });

  test('cities make supplies and send them on', () {
    var s = _crowd('0#######0##1', 0, type: UnitType.supply);
    expect(viewFor(s, 0).turnsLeft(s.cities[0]!, UnitType.supply), 12);
    s = act(s, const SetSupply(0, to: 8));
    expect(refuse(s, const SetSupply(8, to: 0)), Violation.invalidTarget);
    expect(refuse(s, const SetSupply(0, to: 0)), Violation.invalidTarget);
    expect(refuse(s, const SetSupply(0, to: 11)), Violation.invalidTarget);
    for (var i = 0; i < 12; i++) {
      s = playRound(s);
    }
    expect(s.unitsOf(0), isEmpty);
    expect(viewFor(s, 0).deliveries.single.to, 8);
    expect(viewFor(s, 0).turnsLeft(s.cities[0]!, UnitType.supply), 10);
    // It takes two turns, and is lost if the city is.
    final lost = s.clone();
    lost.cities[8]!.owner = 1;
    final r = applyCommand(act(lost, const EndTurn()), 1, const EndTurn());
    final event = (r as Applied).eventsFor(0).whereType<SuppliesLost>().single;
    expect((event.city, event.amount), (8, 1));
    s = playRound(playRound(s));
    expect(s.cities[8]!.supply, 1);
  });

  test('disbanded units leave scrap in a city', () {
    var s = _crowd('0####1', 1);
    final ship = put(s, 0, UnitType.battleship, 0);
    final outside = put(s, 0, UnitType.army, 2);
    s = act(act(s, Disband(ship.id)), Disband(outside.id));
    expect(s.cities[0]!.scrap, 10);
    s = playRound(s);
    expect((s.cities[0]!.supply, s.cities[0]!.scrap), (1, 4));
    // Not in simpler rules.
    expect(RuleSet.advanced.hasEconomy, isFalse);
  });

  test('a captured city keeps its supplies and forgets its routes', () {
    for (var seed = 0; seed < 40; seed++) {
      var s = draw('0###1##1', seed: seed);
      s.cities[4]!
        ..supply = 3
        ..supplyRoute = 7;
      s.cities[7]!.supplyRoute = 4;
      final u = put(s, 0, UnitType.army, 3);
      s = act(s, MoveUnit(u.id, 4));
      if (s.cities[4]!.owner != 0) continue;
      expect(s.cities[4]!.supply, 3);
      expect(s.cities[4]!.supplyRoute, isNull);
      expect(s.cities[7]!.supplyRoute, isNull);
      return;
    }
    fail('never captured');
  });

  test('events and commands survive the way to the server', () {
    for (final e in const [
      SupplyUsed(relief: 2, hurried: 5),
      SuppliesLost(3, 4),
    ]) {
      expect(GameEvent.fromJson(e.toJson()).toJson(), e.toJson());
    }
    for (final c in const [
      SetSupply(3, saves: true),
      SetSupply(3, to: 5),
      SetSupply(3),
      SetOilRoute(4, 7),
      SetOilRoute(4, null),
    ]) {
      expect(Command.fromJson(c.toJson()).toJson(), c.toJson());
    }
  });

  test('cities recover the slower the better they are', () {
    expect([102, 103, 114, 115].map(RuleSet.recoveryTime), [1, 2, 2, 3]);
  });
}
