import 'dart:convert';

import 'package:empire_core/empire_core.dart';
import 'package:test/test.dart';

import 'expert_helpers.dart';

void main() {
  /// Applies [c] with ever new dice until [wanted] holds.
  GameState until(
    String map,
    void Function(GameState) prepare,
    List<Command> before,
    Command c,
    bool Function(GameState) wanted,
  ) {
    for (var seed = 1; seed < 60; seed++) {
      var s = draw(map, seed: seed);
      prepare(s);
      for (final b in before) {
        s = act(s, b);
      }
      final after = act(s, c);
      if (wanted(after)) return after;
    }
    fail('Never happened');
  }

  /// A missile of player 0 above [x], ready to strike.
  Unit armed(GameState s, UnitType type, int x, {int y = 0, int owner = 0}) =>
      put(s, owner, type, x, y: y)
        ..flight = Flight.reentry
        ..fuel = 1;

  test('the numbers of the manual', () {
    const r = RuleSet.fullExpert;
    for (final (type, time, speed, fuel) in [
      (UnitType.scoutSatellite, 60, 2, null),
      (UnitType.armedSatellite, 78, 2, null),
      (UnitType.shortMissile, 16, 3, 3),
      (UnitType.longMissile, 24, 4, 4),
      (UnitType.shortNuke, 78, 3, 3),
      (UnitType.longNuke, 120, 4, 4),
    ]) {
      expect(r[type].buildTime, time);
      expect(r[type].speed, speed);
      expect(r[type].fuel, fuel);
      expect(r[type].domain, Domain.orbit);
      expect(r.buildable, contains(type));
      for (final host in [
        UnitType.truck,
        UnitType.transport,
        UnitType.airTransport,
        UnitType.airbase,
      ]) {
        expect(r.canCarry(host, type), isTrue);
      }
      expect(r.canCarry(UnitType.fort, type), isFalse);
      expect(r.canCarry(UnitType.port, type), isFalse);
    }
  });

  test('on the ground they stay where they are until launched', () {
    var s = draw('0####1');
    final m = put(s, 0, UnitType.shortMissile, 0);
    expect(refuse(s, MoveUnit(m.id, 1)), Violation.notLaunched);
    expect(refuse(s, SetOrder(m.id, const GoTo(3))), Violation.notLaunched);
    expect(refuse(s, Reenter(m.id)), Violation.invalidTarget);
    expect(refuse(s, Detonate(m.id, 2)), Violation.invalidTarget);
    expect(viewFor(s, 0).canLaunch(m), isTrue);
    expect(viewFor(s, 0).routes.reach(m).now, isEmpty);
    s = act(s, Launch(m.id));
    final up = s.units[m.id]!;
    expect(up.flight, Flight.orbit);
    expect(up.movesLeft, 2);
    expect(refuse(s, Launch(m.id)), Violation.invalidTarget);
    // The next one has to wait until there is room above the city.
    final n = put(s, 0, UnitType.longMissile, 0);
    expect(refuse(s, Launch(n.id)), Violation.occupied);
    expect(viewFor(s, 0).canLaunch(n), isFalse);
    s = act(s, MoveUnit(m.id, 1));
    s = act(s, Launch(n.id));
    // Waiting on the ground needs no fuel.
    final w = put(s, 0, UnitType.shortMissile, 0);
    for (var i = 0; i < 5; i++) {
      s = playRound(s);
    }
    expect(s.units[w.id]!.fuel, 3);
  });

  test('they are launched from cities and air bases, not from trucks', () {
    var s = draw('0######1');
    final truck = put(s, 0, UnitType.truck, 3);
    final m = put(s, 0, UnitType.shortMissile, 3, host: truck.id);
    expect(refuse(s, Launch(m.id)), Violation.notInCity);
    final base = put(s, 0, UnitType.airbase, 5);
    final n = put(s, 0, UnitType.shortMissile, 5, host: base.id);
    expect(viewFor(s, 0).canLaunch(m), isFalse);
    expect(viewFor(s, 0).canLaunch(n), isTrue);
    s = act(s, Launch(n.id));
    expect(s.units[n.id]!.host, isNull);
  });

  test('trucks do not take them along unasked', () {
    var s = draw('0###1');
    final truck = put(s, 0, UnitType.truck, 0);
    final m = put(s, 0, UnitType.shortMissile, 0);
    final a = put(s, 0, UnitType.army, 0);
    s = act(s, MoveUnit(truck.id, 1));
    expect(s.units[a.id]!.host, truck.id);
    expect(s.units[m.id]!.host, isNull);
    s = draw('0###1');
    final other = put(s, 0, UnitType.truck, 0);
    final n = put(s, 0, UnitType.shortMissile, 0);
    s = act(s, Board(n.id, other.id));
    s = act(s, MoveUnit(other.id, 1));
    expect(s.units[n.id]!.pos, 1);
  });

  test('satellites pass above units and cities and stay up', () {
    var s = draw('0##1##');
    final sat = put(s, 0, UnitType.scoutSatellite, 0);
    final enemy = put(s, 1, UnitType.army, 2);
    s = act(s, Launch(sat.id));
    s = act(s, SetOrder(sat.id, const GoTo(5)));
    for (var i = 0; i < 3; i++) {
      s = playRound(s);
    }
    expect(s.units[sat.id]!.pos, 5);
    expect(s.units[enemy.id]!.pos, 2);
    expect(s.cities[3]!.owner, 1);
    // The army below moves on as if nobody was there.
    s = act(s, SetOrder(sat.id, const GoTo(1)));
    s = playRound(s);
    s = playRound(s);
    expect(s.units[sat.id]!.pos, 1);
    s = act(s, const EndTurn());
    s = act(s, MoveUnit(enemy.id, 1), player: 1);
    expect(s.units[enemy.id]!.pos, 1);
    expect(s.units[sat.id], isNotNull);
  });

  test('a satellite patrols without stopping for everybody it sees', () {
    var s = draw('0###########1');
    final sat = put(s, 0, UnitType.scoutSatellite, 0);
    put(s, 1, UnitType.army, 6);
    s = act(s, Launch(sat.id));
    s = act(s, SetOrder(sat.id, const Patrol(10, 0)));
    final seen = <int>{};
    for (var i = 0; i < 12; i++) {
      s = playRound(s);
      seen.add(s.units[sat.id]!.pos);
      expect(s.units[sat.id]!.order, isA<Patrol>());
    }
    expect(seen, contains(greaterThanOrEqualTo(9)));
  });

  test('satellites see far, missiles nothing', () {
    final map = '0${'#' * 30}1';
    var s = draw(map);
    final sat = put(s, 0, UnitType.scoutSatellite, 0);
    final m = put(s, 0, UnitType.longMissile, 0);
    expect(viewFor(s, 0).visible, hasLength(3));
    s = act(s, Launch(sat.id));
    expect(viewFor(s, 0).visible, contains(4));
    s = act(s, MoveUnit(sat.id, 1));
    s = act(s, Launch(m.id));
    expect(viewFor(s, 0).visible, contains(5));
    expect(viewFor(s, 0).visible, isNot(contains(6)));
  });

  test('only cities, air bases and satellites notice others in orbit', () {
    final map = '0${'#' * 14}1';
    var s = draw(map);
    put(s, 1, UnitType.army, 5);
    final sat = put(s, 0, UnitType.scoutSatellite, 5)..flight = Flight.orbit;
    expect(viewFor(s, 1).sky, isEmpty);
    s = act(s, MoveUnit(sat.id, 6));
    expect(viewFor(s, 1).sky, isEmpty);
    put(s, 1, UnitType.airbase, 9);
    expect(viewFor(s, 1).sky.keys, [6]);
    // Nobody confuses it with something on the ground.
    expect(viewFor(s, 1).contacts, isEmpty);
    expect(viewFor(s, 1).sightings, isEmpty);
    final view = PlayerView.fromJson(
      jsonDecode(jsonEncode(viewFor(s, 1).toJson())) as Map<String, dynamic>,
    );
    expect(view.sky[6]!.type, UnitType.scoutSatellite);
    expect(view.sky[6]!.unit, isNull);
  });

  test('a missile that does not come down in time is lost', () {
    var s = draw('0${'#' * 20}1');
    final m = put(s, 0, UnitType.shortMissile, 0);
    s = act(s, Launch(m.id));
    s = playRound(s);
    s = playRound(s);
    expect(s.units[m.id]!.fuel, 1);
    final events = seenBy(s, const EndTurn(), 0);
    expect(events.whereType<UnitLost>().single.reason, LossReason.outOfFuel);
  });

  test('orders keep the last move for coming down', () {
    var s = draw('0${'#' * 20}1');
    final m = put(s, 0, UnitType.shortMissile, 0);
    s = act(s, Launch(m.id));
    s = act(s, SetOrder(m.id, const GoTo(20)));
    s = playRound(s);
    s = act(s, const RunOrders());
    s = act(act(s, const EndTurn()), const EndTurn(), player: 1);
    s = act(s, const RunOrders());
    final u = s.units[m.id]!;
    expect(u.movesLeft, 1);
    expect(u.pos, 7);
    expect(viewFor(s, 0).canReenter(u), isTrue);
    s = act(s, Reenter(m.id));
    expect(refuse(s, Detonate(m.id, 8)), Violation.noMovesLeft);
    s = playRound(s);
    expect(viewFor(s, 0).strikeFields(s.units[m.id]!), contains(10));
    expect(viewFor(s, 0).strikeFields(s.units[m.id]!), isNot(contains(11)));
    expect(refuse(s, Detonate(m.id, 11)), Violation.outOfRange);
    expect(refuse(s, MoveUnit(m.id, 8)), Violation.impassable);
    // Whoever does not strike now never will.
    s = act(s, const EndTurn());
    expect(s.units[m.id], isNull);
  });

  test('a strike hits one unit, and the missile is gone either way', () {
    for (final hit in [true, false]) {
      late Unit m, foe;
      final s = until(
        '0#####1',
        (s) {
          m = armed(s, UnitType.shortMissile, 1);
          foe = put(s, 1, UnitType.army, 3);
        },
        const [],
        Detonate(1000, 3),
        (s) => (s.units[foe.id] == null) == hit,
      );
      expect(s.units[m.id], isNull);
    }
  });

  test('strikes on cities do lasting damage or hit units inside', () {
    final wrecked = until(
      '0##1#',
      (s) {
        armed(s, UnitType.shortMissile, 1);
        s.cities[3]!.progress = 5;
      },
      const [],
      const Detonate(1000, 3),
      (s) => s.cities[3]!.efficiency < 100,
    );
    expect(wrecked.cities[3]!.efficiency, 80);
    expect(wrecked.cities[3]!.progress, 0);
    until(
      '0##1#',
      (s) {
        armed(s, UnitType.shortMissile, 1);
        put(s, 1, UnitType.army, 3);
      },
      const [],
      const Detonate(1000, 3),
      (s) => s.units.isEmpty,
    );
    final s = draw('0#*#1');
    final m = armed(s, UnitType.shortMissile, 1);
    expect(refuse(s, Detonate(m.id, 2)), Violation.cannotAttack);
    expect(refuse(s, Detonate(m.id, 0)), Violation.invalidTarget);
    expect(viewFor(s, 0).strikeFields(m), isNot(contains(2)));
  });

  test('batteries fire at missiles coming down, not at those in orbit', () {
    final shot = until(
      '0#####1',
      (s) {
        put(s, 0, UnitType.shortMissile, 3).flight = Flight.orbit;
        put(s, 1, UnitType.antiAir, 5);
      },
      const [],
      const Reenter(1000),
      (s) => s.units[1000] == null,
    );
    expect(shot.units, hasLength(1));
    var s = draw('0#####1');
    final m = put(s, 0, UnitType.shortMissile, 2)..flight = Flight.orbit;
    final gun = put(s, 1, UnitType.antiAir, 5);
    s = act(s, MoveUnit(m.id, 3));
    expect(s.units[gun.id]!.fired, isFalse);
    // In their own turn as well, even above a city.
    s = draw('0###1#');
    final n = armed(s, UnitType.shortMissile, 4);
    n.fuel = 3;
    final own = put(s, 1, UnitType.antiAir, 5);
    s = act(s, const EndTurn());
    expect(viewFor(s, 1).fireFields(s.units[own.id]!), contains(4));
    expect(viewFor(s, 1).fireChance(s.units[own.id]!, 4), 0.5);
    expect(applyCommand(s, 1, Fire(own.id, 4)), isA<Applied>());
  });

  test('armed satellites fire at whoever passes, and in their turn', () {
    until(
      '0########1',
      (s) {
        put(s, 0, UnitType.scoutSatellite, 1).flight = Flight.orbit;
        put(s, 1, UnitType.armedSatellite, 5).flight = Flight.orbit;
      },
      const [],
      const MoveUnit(1000, 2),
      (s) => s.units[1000] == null,
    );
    var s = draw('0########1');
    final sat = put(s, 0, UnitType.armedSatellite, 1)..flight = Flight.orbit;
    put(s, 1, UnitType.scoutSatellite, 3).flight = Flight.orbit;
    // Now everybody knows of the satellites.
    final foe = put(s, 1, UnitType.army, 2);
    // Never at the ground.
    expect(viewFor(s, 0).fireFields(sat), {3});
    expect(refuse(s, Fire(sat.id, 2)), Violation.invalidTarget);
    s = act(s, Fire(sat.id, 3));
    expect(s.units[foe.id], isNotNull);
    // On the ground it is as harmless as any other.
    s = draw('0###1');
    final low = put(s, 0, UnitType.armedSatellite, 0);
    put(s, 1, UnitType.scoutSatellite, 2).flight = Flight.orbit;
    expect(viewFor(s, 0).canFire(low), isFalse);
    expect(refuse(s, Fire(low.id, 2)), Violation.notInTheOpen);
  });

  test('missiles ram satellites, scouts never attack', () {
    for (final hit in [true, false]) {
      final s = until(
        '0#####1',
        (s) {
          put(s, 0, UnitType.shortMissile, 2).flight = Flight.orbit;
          put(s, 1, UnitType.scoutSatellite, 3).flight = Flight.orbit;
        },
        const [],
        const MoveUnit(1000, 3),
        (s) => s.units.isEmpty == hit,
      );
      expect(s.units[1000], isNull);
    }
    final s = draw('0#####1');
    final scout = put(s, 0, UnitType.scoutSatellite, 2)..flight = Flight.orbit;
    put(s, 1, UnitType.scoutSatellite, 3).flight = Flight.orbit;
    expect(refuse(s, MoveUnit(scout.id, 3)), Violation.cannotAttack);
    expect(viewFor(s, 0).attackChance(scout, 3), isNull);
  });

  group('nuclear missiles', () {
    GameState strike({required bool works}) => until(
      '''
0##1#
#####
***#1''',
      (s) {
        armed(s, UnitType.shortNuke, 1);
        put(s, 1, UnitType.army, 3);
        put(s, 1, UnitType.tank, 3);
        s.cities[4 + 5 + 5]!.airRoute = 3;
      },
      const [],
      const Detonate(1000, 3),
      (s) => s.cities.containsKey(3) != works,
    );

    test('wipe out a city and everybody in it for good', () {
      final s = strike(works: true);
      expect(s.units, isEmpty);
      expect(s.ground[3], Ground.waste);
      expect(s.cities[14]!.airRoute, isNull);
      expect(s.players.every((p) => !p.knownCities.containsKey(3)), isTrue);
      // Aircraft get across, nobody else ever does.
      expect(
        s.rules.enterCost(UnitType.fighter, Terrain.land, Ground.waste),
        1,
      );
      for (final t in [
        UnitType.army,
        UnitType.tank,
        UnitType.engineer,
        UnitType.cruiser,
        UnitType.deepSub,
        UnitType.patrolBoat,
        UnitType.seaBee,
      ]) {
        for (final terrain in Terrain.values) {
          expect(s.rules.enterCost(t, terrain, Ground.waste), isNull);
        }
      }
      for (final w in Work.values) {
        expect(
          s.rules.workTime(
            UnitType.engineer,
            w,
            Terrain.land,
            Ground.waste,
            resource: true,
          ),
          isNull,
        );
      }
    });

    test('are remembered when saving and looking back', () {
      final s = strike(works: true);
      final back = GameState.fromJson(
        jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
      );
      expect(back.ruins, s.ruins);
      expect(back.ground[3], Ground.waste);
      final review = Review.fromJson(
        jsonDecode(jsonEncode(Review.of(back).toJson()))
            as Map<String, dynamic>,
      );
      final i = review.cities.indexOf(3);
      expect(i, greaterThanOrEqualTo(0));
      expect(review.frames.last.owners[i], Frame.gone);
      for (final (n, pos) in review.cities.indexed) {
        if (n != i) {
          expect(review.frames.last.owners[n], s.cities[pos]!.owner);
        }
      }
    });

    test('may fail, and everybody notices either way', () {
      final s = strike(works: false);
      expect(s.units, hasLength(2));
      expect(s.ground[3], Ground.clear);
      final before = draw('0##1#');
      armed(before, UnitType.shortNuke, 1);
      final event = seenBy(
        before,
        const Detonate(1000, 3),
        1,
      ).whereType<NuclearStrike>().single;
      expect(
        jsonEncode(GameEvent.fromJson(event.toJson()).toJson()),
        jsonEncode(event.toJson()),
      );
    });

    test('several ruins keep the order of the cities', () {
      final s = draw('0*1*0*1');
      final all = s.allCities;
      for (final pos in [3, 1, 5]) {
        s.ruins[pos] = s.allCities.indexOf(pos);
        s.cities.remove(pos);
        expect(s.allCities, all);
      }
    });

    test('leave wasteland at sea that stays after loading', () {
      final s = until(
        '''
0....
.....
.....
.....
....1''',
        (s) {
          armed(s, UnitType.shortNuke, 1, y: 1);
          put(s, 1, UnitType.battleship, 2, y: 2);
        },
        const [],
        const Detonate(1000, 12),
        (s) => s.units.isEmpty,
      );
      final back = GameState.fromJson(
        jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
      );
      expect(back.ground[12], Ground.waste);
    });
  });

  test('commands survive being sent', () {
    for (final c in const [Launch(3), Reenter(4), Detonate(5, 6)]) {
      expect(Command.fromJson(c.toJson()).toJson(), c.toJson());
    }
  });
}
