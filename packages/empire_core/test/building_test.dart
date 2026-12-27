import 'dart:convert';

import 'package:empire_core/empire_core.dart';
import 'package:test/test.dart';

import 'expert_helpers.dart';
import 'helpers.dart' show share;

GameState _build(GameState s, Unit u, Work work, int turns) {
  s = act(s, SetOrder(u.id, Construct(work)));
  for (var i = 0; i < turns; i++) {
    expect(s.units[u.id]!.order, isA<Construct>(), reason: 'turn $i');
    s = playRound(s);
  }
  return s;
}

void main() {
  test('building takes a fixed number of turns', () {
    for (final (map, work, turns) in [
      ('0##1', Work.road, 2),
      ('0#f1', Work.road, 3),
      ('0#^1', Work.road, 12),
      ('0#s1', Work.road, 4),
      ('0##1', Work.mine, 2),
      ('0##1', Work.airbase, 9),
      ('0##1', Work.port, 12),
      ('0#^1', Work.fort, 12),
    ]) {
      var s = draw(map);
      final u = put(s, 0, UnitType.engineer, 2);
      expect(viewFor(s, 0).turnsForWork(u, work), turns);
      s = _build(s, u, work, turns);
      final after = s.units[u.id]!;
      expect(after.order, isNull);
      expect(s.roads.contains(2), work == Work.road);
      expect(s.mines[2], work == Work.mine ? 2 : null);
      if (work.building case final type?) {
        expect(s.units[after.host]!.type, type);
        expect(s.units[after.host]!.pos, 2);
      }
    }
  });

  test('where engineers can build', () {
    var s = draw('0#h^.~s1');
    Violation no(int x, UnitType type, Work work) {
      final t = draw('0#h^.~s1');
      final u = put(t, 0, type, x);
      return refuse(t, SetOrder(u.id, Construct(work)));
    }

    expect(no(2, UnitType.engineer, Work.airbase), Violation.wrongGround);
    expect(no(2, UnitType.engineer, Work.port), Violation.wrongGround);
    expect(no(3, UnitType.engineer, Work.port), Violation.wrongGround);
    expect(no(4, UnitType.seaBee, Work.fort), Violation.wrongGround);
    expect(no(5, UnitType.seaBee, Work.port), Violation.wrongGround);
    expect(no(5, UnitType.seaBee, Work.road), Violation.wrongGround);
    expect(no(0, UnitType.engineer, Work.road), Violation.notInTheOpen);
    expect(no(1, UnitType.army, Work.road), Violation.invalidTarget);
    expect(no(1, UnitType.engineer, Work.clearMine), Violation.invalidTarget);
    final bee = put(s, 0, UnitType.seaBee, 4);
    s = _build(s, bee, Work.port, 12);
    expect(s.units[s.units[bee.id]!.host]!.type, UnitType.port);
  });

  test('sea bees go ashore only where the land is flat', () {
    for (final (map, ok) in [
      ('0.#1', true),
      ('0.s1', true),
      ('0.r1', true),
      ('0.f1', false),
      ('0.h1', false),
      ('0.d1', false),
      ('0.~1', true),
    ]) {
      final s = draw(map);
      final u = put(s, 0, UnitType.seaBee, 1);
      expect(viewFor(s, 0).routes.route(u, 2) != null, ok, reason: map);
      expect(applyCommand(s, 0, MoveUnit(u.id, 2)) is Applied, ok);
    }
    // They cannot take cities.
    final s = draw('0.#1');
    final u = put(s, 0, UnitType.seaBee, 2);
    expect(refuse(s, MoveUnit(u.id, 3)), Violation.cannotAttack);
  });

  test('moving on ends the work, an interruption does not', () {
    var s = draw('0####1');
    final u = put(s, 0, UnitType.engineer, 2);
    s = act(s, SetOrder(u.id, const Construct(Work.fort)));
    s = playRound(playRound(s));
    s = act(s, SetOrder(u.id, null));
    s = playRound(s);
    expect(viewFor(s, 0).turnsForWork(s.units[u.id]!, Work.fort), 10);
    s = act(s, MoveUnit(u.id, 3));
    // Whoever has moved does not work in the same turn.
    s = act(s, SetOrder(u.id, const Construct(Work.fort)));
    s = playRound(s);
    expect(viewFor(s, 0).turnsForWork(s.units[u.id]!, Work.fort), 12);
  });

  test('a longer road is built on its own', () {
    var s = draw('0###s##1');
    final u = put(s, 0, UnitType.engineer, 1);
    s = act(s, SetOrder(u.id, const RoadTo(5)));
    for (var i = 0; i < 40 && s.units[u.id]!.order != null; i++) {
      s = playRound(s);
    }
    expect(s.roads, {1, 2, 3, 4, 5});
    expect(s.units[u.id]!.pos, 5);
    // It is seen by its builder and not by the others.
    expect(viewFor(s, 0).roads, {1, 2, 3, 4, 5});
    expect(viewFor(s, 1).roads, isNot(contains(1)));
  });

  test('roads lead tanks through difficult land', () {
    var s = draw('0#s##1');
    final tank = put(s, 0, UnitType.tank, 1);
    expect(viewFor(s, 0).routes.route(tank, 3), isNull);
    // Only a connected road helps.
    s.roads.add(2);
    s = playRound(s);
    expect(refuse(s, MoveUnit(tank.id, 2)), Violation.impassable);
    expect(viewFor(s, 0).routes.route(s.units[tank.id]!, 3), isNull);
    s.roads.add(1);
    s = playRound(s);
    // And it ends where the road does.
    expect(viewFor(s, 0).routes.route(s.units[tank.id]!, 2), [2]);
    expect(viewFor(s, 0).routes.route(s.units[tank.id]!, 3), isNull);
    final there = act(s, MoveUnit(tank.id, 2));
    expect(there.units[tank.id]!.pos, 2);
    expect(
      refuse(playRound(there), MoveUnit(tank.id, 3)),
      Violation.impassable,
    );
    // Too far away to be seen: they must have been there before.
    s.roads.add(3);
    s.players[0].roads.add(3);
    s = playRound(s);
    s = act(s, SetOrder(tank.id, const GoTo(4)));
    s = playRound(playRound(s));
    expect(s.units[tank.id]!.pos, 4);
  });

  test('nobody is stuck when the road under them is gone', () {
    final s = draw('0#s##1');
    final tank = put(s, 0, UnitType.tank, 2);
    expect(viewFor(s, 0).routes.route(tank, 3), [3]);
    expect(act(s, MoveUnit(tank.id, 3)).units[tank.id]!.pos, 3);
  });

  test('a road makes woods as easy as open land', () {
    final s = draw('0fff1');
    s.roads.addAll([1, 2]);
    final tank = put(s, 0, UnitType.tank, 1);
    expect(act(s, MoveUnit(tank.id, 2)).units[tank.id]!.movesLeft, 1);
    s.roads.clear();
    expect(act(s, MoveUnit(tank.id, 2)).units[tank.id]!.movesLeft, 0);
  });

  test('roads can be destroyed by hand and by shells', () {
    var s = draw('0###*1');
    final army = put(s, 0, UnitType.army, 2);
    s.roads.addAll([2, 3]);
    s = act(s, RazeRoad(army.id));
    expect(s.roads, {3});
    expect(s.units[army.id]!.movesLeft, 0);
    s = playRound(s);
    expect(refuse(s, RazeRoad(army.id)), Violation.invalidTarget);
    final hits = share((seed) {
      final t = draw('0####1', seed: seed);
      final gun = put(t, 0, UnitType.lightArtillery, 1);
      t.roads.add(3);
      return act(t, Fire(gun.id, 3)).roads.isEmpty;
    });
    expect(hits, closeTo(50, 3));
  });

  test('a mine goes off twice, under anybody who does not see it', () {
    final lost = share((seed) {
      var s = draw('0###1', seed: seed);
      final army = put(s, 0, UnitType.army, 1);
      s.mines[2] = 2;
      expect(viewFor(s, 0).mines, isEmpty);
      final events = seenBy(s, MoveUnit(army.id, 2), 0);
      final struck = events.whereType<MineStruck>().single;
      s = act(s, MoveUnit(army.id, 2));
      expect(s.mines, {2: 1});
      expect(viewFor(s, 0).mines, {2});
      expect(s.units.containsKey(army.id), !struck.destroyed);
      return struck.destroyed;
    });
    expect(lost, closeTo(50, 3));
    var s = draw('0###1');
    final tank = put(s, 0, UnitType.tank, 1);
    s.mines[2] = 1;
    s = act(s, MoveUnit(tank.id, 2));
    expect(s.mines, isEmpty);
    expect(viewFor(s, 0).mines, isEmpty);
  });

  test('engineers see mines, walk over them and clear them', () {
    var s = draw('0####1\n######');
    final u = put(s, 0, UnitType.engineer, 1);
    s.mines[2] = 2;
    s = playRound(s);
    expect(viewFor(s, 0).mines, {2});
    expect(viewFor(s, 1).mines, isEmpty);
    // Others go around now.
    final army = put(s, 0, UnitType.army, 1, y: 1);
    expect(viewFor(s, 0).routes.route(army, 3), isNot(contains(2)));
    expect(viewFor(s, 0).attackChance(army, 2), 0.5);
    s = act(s, MoveUnit(u.id, 2));
    expect(s.mines, {2: 2});
    s = _build(playRound(s), u, Work.clearMine, 2);
    expect(s.mines, isEmpty);
    expect(viewFor(s, 0).mines, isEmpty);
  });

  test('mines are no trouble in the air', () {
    final s = draw('0###1');
    final plane = put(s, 0, UnitType.fighter, 1);
    s.mines[2] = 2;
    expect(act(s, MoveUnit(plane.id, 2)).mines, {2: 2});
  });

  test('ports take in and repair ships, also side by side on land', () {
    var s = draw('0##..1\n#####.');
    put(s, 0, UnitType.port, 2);
    put(s, 0, UnitType.port, 1);
    final ship = put(s, 0, UnitType.cruiser, 3)..hp = 5;
    expect(viewFor(s, 0).routes.route(ship, 2), [2]);
    s = act(s, MoveUnit(ship.id, 2));
    s = playRound(s);
    expect(s.units[ship.id]!.hp, 5);
    s = playRound(s);
    expect(s.units[ship.id]!.hp, 6);
    s = act(s, MoveUnit(ship.id, 1));
    expect(s.units[ship.id]!.pos, 1);
    expect(viewFor(s, 0).routes.route(s.units[ship.id]!, 6), isNull);
    // Its fall is the end of everyone inside.
    var fell = 0;
    for (var seed = 0; seed < 40; seed++) {
      final t = draw('0#..1', seed: seed);
      final port = put(t, 0, UnitType.port, 1);
      final guest = put(t, 0, UnitType.transport, 1, host: port.id);
      final foe = put(t, 1, UnitType.cruiser, 2);
      final after = act(
        act(t, const EndTurn()),
        MoveUnit(foe.id, 1),
        player: 1,
      );
      expect(
        after.units.containsKey(guest.id),
        after.units.containsKey(port.id),
      );
      if (!after.units.containsKey(port.id)) fell++;
    }
    expect(fell, greaterThan(25));
  });

  test('a fort only falls after everyone inside', () {
    var beaten = 0;
    final won = share((seed) {
      var s = draw('0###1', seed: seed);
      final fort = put(s, 0, UnitType.fort, 2);
      final guests = [
        for (var i = 0; i < 2; i++) put(s, 0, UnitType.army, 2, host: fort.id),
      ];
      final foe = put(s, 1, UnitType.army, 3);
      s = act(act(s, const EndTurn()), MoveUnit(foe.id, 2), player: 1);
      expect(s.units, contains(fort.id));
      final left = guests.where((g) => s.units.containsKey(g.id)).length;
      if (left < 2) {
        beaten++;
        expect(s.units[foe.id]!.pos, 3);
      }
      return left < 2;
    });
    expect(beaten, isPositive);
    // As from a trench.
    expect(won, closeTo(RuleSet.fullExpert.coverHitChance, 3));
  });

  test('the crew of a tank can go on as an army', () {
    var s = draw('0##1');
    final tank = put(s, 0, UnitType.tank, 1);
    expect(viewFor(s, 0).canChangeTo(tank, UnitType.army), isTrue);
    s = act(s, ChangeDepth(tank.id, UnitType.army));
    expect(s.units[tank.id]!.type, UnitType.army);
    expect(s.units[tank.id]!.hp, 1);
    expect(s.units[tank.id]!.movesLeft, 0);
    expect(
      refuse(s, ChangeDepth(tank.id, UnitType.tank)),
      Violation.invalidTarget,
    );
  });

  test('engineers travel with others', () {
    for (final host in [
      UnitType.transport,
      UnitType.truck,
      UnitType.airbase,
      UnitType.airTransport,
      UnitType.helicopter,
      UnitType.port,
      UnitType.fort,
    ]) {
      expect(RuleSet.fullExpert.canCarry(host, UnitType.engineer), isTrue);
    }
    expect(RuleSet.fullExpert.buildable, contains(UnitType.engineer));
    expect(RuleSet.fullExpert.buildable, contains(UnitType.seaBee));
    expect(RuleSet.fullExpert.buildable, isNot(contains(UnitType.port)));
    expect(RuleSet.fullExpert.buildable, isNot(contains(UnitType.fort)));
  });

  test('all of it survives being saved and sent', () {
    var s = draw('0####1');
    final u = put(s, 0, UnitType.engineer, 2);
    s.roads.add(3);
    s.mines[1] = 1;
    s = act(s, SetOrder(u.id, const Construct(Work.fort)));
    s = playRound(s);
    final text = jsonEncode(s.toJson());
    final back = GameState.fromJson(jsonDecode(text) as Map<String, dynamic>);
    expect(jsonEncode(back.toJson()), text);
    expect(back.units[u.id]!.worked, 1);
    final view = jsonEncode(viewFor(s, 0).toJson());
    final again = PlayerView.fromJson(jsonDecode(view) as Map<String, dynamic>);
    expect(jsonEncode(again.toJson()), view);
    expect((again.roads, again.mines), isNotNull);
    expect(again.roads, {3});
    expect(again.mines, {1});
    for (final e in <GameEvent>[
      const WorkDone(3, Work.road, 5),
      const MineStruck(pos: 4, owner: 1, type: UnitType.tank, hpLeft: 0),
    ]) {
      expect(GameEvent.fromJson(e.toJson()).toJson(), e.toJson());
    }
    expect(Command.fromJson(const RazeRoad(3).toJson()), isA<RazeRoad>());
    expect(Order.fromJson(const RoadTo(3).toJson()), isA<RoadTo>());
  });
}
