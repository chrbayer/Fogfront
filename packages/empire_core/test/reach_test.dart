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
  });
}
