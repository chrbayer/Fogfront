import 'package:empire_core/empire_core.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  Reach reach(TestGame g, int unit) {
    final view = viewFor(g.state, 0);
    return view.routes.reach(view.units[unit]!);
  }

  test('ships stay at sea, enter own cities and avoid others', () {
    final g = TestGame('''
      ........
      ........
      .#0.....
      ........
      ........
      *.......
    ''');
    final ship = g.add(0, UnitType.destroyer, 4, 2);
    g.add(0, UnitType.destroyer, 5, 2);
    final r = reach(g, ship);
    expect(r.now, contains(g.at(2, 2)));
    expect(r.now, isNot(contains(g.at(1, 2))));
    expect(r.now, isNot(contains(g.at(5, 2))));
    expect(r.now, isNot(contains(g.at(4, 2))));
    expect(r.stranded, isEmpty);
    expect(r.later, isEmpty);
    // Everything offered really is within reach.
    final view = viewFor(g.state, 0);
    for (final pos in r.now) {
      final path = view.routes.route(view.units[ship]!, pos);
      expect(path!.length, lessThanOrEqualTo(view.units[ship]!.movesLeft));
    }
  });

  test('armies may board, but not walk across the ship', () {
    final g = TestGame('''
      ##......
      ##......
      ##......
    ''');
    final army = g.add(0, UnitType.army, 1, 1);
    g.add(0, UnitType.transport, 2, 1);
    g.state.units[army]!.movesLeft = 2;
    final r = reach(g, army);
    expect(r.now, {
      for (final (x, y) in [(0, 0), (1, 0), (0, 1), (2, 1), (0, 2), (1, 2)])
        g.at(x, y),
    });
  });

  test('fighters see where they cannot return from', () {
    final g = TestGame('0${'.' * 79}');
    final id = g.add(0, UnitType.fighter, 0, 0);
    final speed = g.state.rules[UnitType.fighter].speed;
    final fuel = g.state.rules[UnitType.fighter].fuel!;
    final fresh = reach(g, id);
    expect(fresh.now, {for (var x = 1; x <= speed; x++) x});
    expect(fresh.stranded, isEmpty);
    // Half of the range out, the other half back.
    final half = speed * fuel ~/ 2;
    expect(fresh.later, {for (var x = speed + 1; x <= half; x++) x});

    g.state.units[id]!
      ..pos = 10
      ..fuel = 1
      ..movesLeft = 14;
    g.add(0, UnitType.destroyer, 9, 0);
    final low = reach(g, id);
    // Two steps ahead and twelve back; nothing may be left on the ship.
    expect(low.now.difference(low.stranded), {
      for (var x = 0; x <= 12; x++)
        if (x != 9 && x != 10) x,
    });
    expect(low.stranded, {for (var x = 13; x <= 24; x++) x});
    expect(low.later, isEmpty);
    expect(low.oneWay, isEmpty);
  });

  test('the fuel lasts twice as far without returning', () {
    final g = TestGame('0${'.' * 99}');
    final id = g.add(0, UnitType.fighter, 0, 0);
    final view = viewFor(g.state, 0);
    final u = view.units[id]!, r = reach(g, id);
    final range = view.routes.rangeOf(u)!;
    expect(r.oneWay, {for (var x = range ~/ 2 + 1; x <= range; x++) x});
    List<int> to(int x) => [for (var i = 1; i <= x; i++) i];
    expect(view.routes.fuelOn(u, to(range ~/ 2)), (
      arrives: true,
      returns: true,
    ));
    expect(view.routes.fuelOn(u, to(range ~/ 2 + 1)), (
      arrives: true,
      returns: false,
    ));
    expect(view.routes.fuelOn(u, to(range + 1))!.arrives, isFalse);
    final army = g.add(0, UnitType.army, 0, 0);
    final armed = viewFor(g.state, 0);
    expect(armed.routes.fuelOn(armed.units[army]!, const []), isNull);
  });

  test('a journey turns back exactly where the last chance is announced', () {
    final g = TestGame('0${'.' * 60}1');
    final id = g.add(0, UnitType.fighter, 0, 0);
    final range = viewFor(g.state, 0).routes.rangeOf(g.state.units[id]!)!;
    bool last() {
      final u = g.state.units[id]!;
      return viewFor(g.state, 0).routes.isLastChance(u, u.pos + 1);
    }

    g.run(SetOrder(id, GoTo(range)));
    while (g.state.units[id]!.pos < range ~/ 2) {
      expect(last(), isFalse);
      g.endRound();
    }
    expect(last(), isTrue);
    final there = g.state;
    g.endRound();
    expect(g.state.units[id]!.pos, lessThan(range ~/ 2));

    // One step further, nothing holds it back any more.
    g.state = there;
    g.run(MoveUnit(id, range ~/ 2 + 1));
    expect(last(), isFalse);
    g.run(SetOrder(id, GoTo(range)));
    expect(g.state.units[id]!.pos, greaterThan(range ~/ 2 + 1));
  });

  test('a patrol within the yellow frame goes on for ever', () {
    final g = TestGame('0${'.' * 60}1');
    final id = g.add(0, UnitType.fighter, 0, 0);
    final view = viewFor(g.state, 0);
    final r = view.routes.reach(view.units[id]!, patrol: true);
    final end = r.later.reduce((a, b) => a > b ? a : b);
    expect(end, view.routes.rangeOf(view.units[id]!)! ~/ 2);
    g.run(SetOrder(id, Patrol(end, 0)));
    final seen = <int>{};
    for (var i = 0; i < 60; i++) {
      g.run(const EndTurn());
      final u = g.state.units[id]!;
      expect(u.order, isA<Patrol>());
      seen.add(u.pos);
    }
    expect(seen, containsAll([0, end]));
  });

  test('a patrol to another own city may be twice as long', () {
    final g = TestGame('0${'.' * 14}0${'.' * 60}1');
    final id = g.add(0, UnitType.fighter, 0, 0);
    final view = viewFor(g.state, 0);
    final u = view.units[id]!;
    final r = view.routes.reach(u, patrol: true);
    // The far side of the other city would do for a visit, not for a patrol.
    expect(r.later, contains(15));
    expect(r.later, isNot(contains(14)));
    expect(view.routes.reach(u).later, contains(14));
    expect(
      view.routes.fuelOn(u, [
        for (var x = 1; x <= 15; x++) x,
        for (var x = 14; x >= 0; x--) x,
      ]),
      (arrives: true, returns: true),
    );
  });
}
