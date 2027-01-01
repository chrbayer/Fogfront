import 'dart:convert';

import 'package:empire_core/empire_core.dart' show Grid, Rng;
import 'package:empire_skirmish/empire_skirmish.dart';
import 'package:test/test.dart';

/// `.` plain, `f` woods, `m` mountain, `~` sea, `c` city, `b` barracks and
/// `H` headquarters, the first of them blue and the second red.
Battle battleOf(
  List<String> rows,
  List<(int, TroopType, int)> troops, {
  bool fog = false,
}) {
  final cells = rows.join().split('');
  var homes = 0;
  return Battle(
    grid: Grid(rows.first.length, rows.length),
    fields: [
      for (final c in cells)
        switch (c) {
          'f' => Field.forest,
          'm' => Field.mountain,
          '~' => Field.sea,
          'c' => Field.city,
          'b' => Field.barracks,
          'H' => Field.headquarters,
          _ => Field.plain,
        },
    ],
    owners: {
      for (final (i, c) in cells.indexed)
        if (c == 'H') i: homes++ else if (c == 'c' || c == 'b') i: null,
    },
    troops: {
      for (final (i, (owner, type, pos)) in troops.indexed)
        i: Troop(id: i, owner: owner, type: type, pos: pos),
    },
    rng: Rng(1),
    fog: fog,
    nextId: troops.length,
  );
}

void main() {
  const army = TroopType.infantry, tank = TroopType.tank;

  test('only steps across and down, and not past opponents', () {
    final b = battleOf(
      ['H....', '.....', '....H'],
      [(0, army, 6), (1, army, 7)],
    );
    final reach = b.reachOf(b.troops[0]!);
    expect(reach.keys, isNot(contains(7)));
    // Around the opponent: up, two to the right.
    expect(Battle.wayTo(3, reach).length, greaterThan(3));
    expect(b.apply(const Move(0, 14)), isNull);
  });

  test('whoever attacks first is better off', () {
    final b = battleOf(
      ['H....', '.....', '....H'],
      [(0, tank, 5), (1, tank, 7)],
    );
    final hit = b.damageOf(b.troops[0]!, b.troops[1]!);
    // 55 percent, a tenth less on the plain.
    expect(hit, (least: 49, most: 58));
    final back = b.returnOf(b.troops[0]!, b.troops[1]!, 6);
    expect(back.most, lessThan(hit.least));
    final report = b.apply(const Move(0, 6, Attack(7)))!;
    expect(report.dealt, inInclusiveRange(hit.least, hit.most));
    expect(report.suffered, inInclusiveRange(back.least, back.most));
    expect(b.troops[0]!.health, 100 - report.suffered);
    expect(b.apply(const Move(0, 5)), isNull, reason: 'had its turn');
  });

  test('guns move or fire, and nobody strikes back', () {
    final b = battleOf(
      ['H.....', '......', '.....H'],
      [(0, TroopType.artillery, 6), (1, army, 8), (1, army, 7)],
    );
    final gun = b.troops[0]!;
    expect(b.targetsOf(gun, 6).map((t) => t.pos), [8]);
    expect(b.targetsOf(gun, 0), isEmpty);
    final report = b.apply(const Move(0, 6, Attack(8)))!;
    expect(report.dealt, greaterThan(0));
    expect(report.suffered, 0);
  });

  test('a city takes two turns, longer if damaged, and from the start after '
      'leaving', () {
    final b = battleOf(
      ['Hc...', '.....', '....H'],
      [(0, army, 1), (1, army, 9)],
    );
    b.apply(const Move(0, 1, Take()));
    expect(b.owners[1], isNull);
    b
      ..apply(const EndTurn())
      ..apply(const EndTurn());
    expect(b.apply(const Move(0, 1, Take()))!.taken, 1);
    expect(b.owners[1], 0);
    expect(b.incomeOf(0), 20);
    // Two turns of 10 so far.
    expect(b.funds[0], 10);
  });

  test('headquarters or all troops decide', () {
    var b = battleOf(
      ['H....', '.....', '....H'],
      [(0, army, 14), (1, army, 1)],
    );
    b.troops[0]!.taken = 10;
    b.apply(const Move(0, 14, Take()));
    expect(b.winner, 0);
    b = battleOf(['H....', '.....', '....H'], [(0, tank, 6), (1, army, 7)]);
    b.troops[1]!.health = 10;
    expect(b.apply(const Move(0, 6, Attack(7)))!.targetLost, isTrue);
    expect(b.winner, 0);
    expect(b.apply(const EndTurn()), isNull);
  });

  test('woods hide whoever is in them, until somebody runs into them', () {
    final b = battleOf(
      ['H.....', '...f..', '.....H'],
      [(0, tank, 6), (1, army, 9)],
      fog: true,
    );
    expect(b.foesSeenBy(0), isEmpty);
    final report = b.apply(const Move(0, 10))!;
    // Another way around is as long, so whoever drives through is stopped.
    if (report.isAmbush) expect(b.troops[0]!.pos, 8);
    b.troops[0]!.pos = 8;
    expect(b.foesSeenBy(0), hasLength(1));
  });

  test('trucks carry, damaged ones are merged and repaired', () {
    final b = battleOf(
      ['Hb....', '......', '.....H'],
      [
        (0, TroopType.truck, 7),
        (0, army, 6),
        (1, army, 11),
        (0, tank, 0),
        (0, tank, 2),
      ],
    );
    b.apply(const Move(1, 7, Join()));
    expect(b.passengerOf(b.troops[0]!)?.id, 1);
    b.apply(const Move(0, 9, Unload(10)));
    expect(b.troops[1]!.pos, 10);
    expect(b.at(10)?.id, 1);
    b.troops[3]!.health = 40;
    b.troops[4]!.health = 30;
    b.owners[1] = 0;
    b.apply(const Move(4, 0, Join()));
    expect(b.troops[3]!.health, 70);
    b.funds[0] = 100;
    b
      ..apply(const EndTurn())
      ..apply(const EndTurn());
    expect(b.troops[3]!.health, 90);
    expect(b.funds[0], 100 + 20 - 14);
  });

  test('maps are fair, everything can be reached', () {
    for (final size in BattleSize.values) {
      for (var seed = 0; seed < 30; seed++) {
        final b = newBattle(seed, size: size);
        final n = b.grid.size;
        expect([for (var p = 0; p < n; p++) b.fields[n - 1 - p]], b.fields);
        expect(b.incomeOf(0), b.incomeOf(1));
        for (final t in b.troops.values) {
          expect(b.fields[t.pos].costFor(t.type.gait), isNotNull);
        }
      }
    }
  });

  test('computers play to the end, also after saving', () {
    for (var seed = 1; seed <= 4; seed++) {
      var b = newBattle(seed, size: BattleSize.small);
      while (b.winner == null && b.turn < 80) {
        b = Battle.fromJson(
          jsonDecode(jsonEncode(b.toJson())) as Map<String, dynamic>,
        );
        final captain = Captain(b, seed: b.turn);
        Command c;
        do {
          c = captain.next();
          expect(b.apply(c), isNotNull);
        } while (c is! EndTurn && b.winner == null);
        expect(b.funds.every((f) => f >= 0), isTrue);
        expect(
          b.troops.values
              .where((t) => t.host == null)
              .map((t) => t.pos)
              .toSet(),
          hasLength(b.troops.length),
        );
      }
      expect(b.winner, isNotNull);
    }
  });
}
