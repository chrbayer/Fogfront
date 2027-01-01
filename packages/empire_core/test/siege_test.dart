import 'dart:convert';

import 'package:empire_core/empire_core.dart';
import 'package:empire_core/src/engine.dart' show updateKnowledge;
import 'package:test/test.dart';

import 'expert_helpers.dart' hide act;
import 'twists_test.dart' show act, withOptions;

const options = {RuleOption.capital, RuleOption.siege};

/// Player 1 has the capital in the middle at (2, 2), player 0 theirs at (6, 2).
GameState field([String? map, int seed = 3]) => withOptions(
  draw(map ?? '#######\n#######\n##1###0\n#######\n#######', seed: seed),
  options,
  capitals: {1: 16, 0: 20},
);

/// Around the capital of player 1.
List<Unit> ring(GameState s, List<(int, int)> places) => [
  for (final (x, y) in places) put(s, 0, UnitType.army, x, y: y),
];

/// Both players end their turn, so that it is again the one of player 0.
Applied round(GameState s) {
  final first = act(s, 0, const EndTurn());
  return act(first.state, 1, const EndTurn());
}

void main() {
  const three = [(2, 1), (3, 2), (2, 3)];

  test('three troops around it close the ring, two do not', () {
    final s = field();
    ring(s, three.take(2).toList());
    expect(s.ringAround(16).isClosed, isFalse);
    expect(s.ringAround(16).missing, 1);
    ring(s, [three.last]);
    expect(s.ringAround(16).isClosed, isTrue);
    // On one side they leave the other open.
    final lopsided = field();
    ring(lopsided, [(1, 1), (2, 1), (3, 1)]);
    expect(lopsided.ringAround(16).open, {22, 23, 24});
    // The same as both players know it.
    for (final p in [0, 1]) {
      expect(viewFor(s, p).ringAround(16).isClosed, isTrue);
      expect(viewFor(lopsided, p).ringAround(16).open, {22, 23, 24});
    }
  });

  test('a peninsula needs as many as there is land', () {
    final s = field('.......\n.......\n..1#..0\n.......\n.......');
    expect(s.ringAround(16).needed, 1);
    ring(s, [(3, 2)]);
    expect(s.ringAround(16).isClosed, isTrue);
    // A ship in front of it brings supplies, a submarine does not.
    put(s, 1, UnitType.submarine, 1, y: 2);
    expect(s.ringAround(16).isClosed, isTrue);
    put(s, 1, UnitType.transport, 1, y: 3);
    expect(s.ringAround(16).isClosed, isFalse);
  });

  test('nobody cuts off an island without other land, and it has no walls', () {
    final s = field('.......\n.......\n..1...0\n.......\n.......');
    expect(s.ringAround(16).isPossible, isFalse);
    expect(viewFor(s, 0).siegeShift(16), 0);
  });

  test('buildings and passengers do not count, own troops keep it open', () {
    final s = field();
    ring(s, three);
    put(s, 1, UnitType.army, 1, y: 2);
    expect(s.ringAround(16).open, {15});
    final forts = field();
    for (final (x, y) in three) {
      put(forts, 0, UnitType.fort, x, y: y);
    }
    expect(forts.ringAround(16).besiegers, isEmpty);
  });

  test('a siege stops the work, then hunger begins, and both are told', () {
    var s = field();
    final city = s.cities[16]!..production = UnitType.army;
    for (var i = 0; i < 3; i++) {
      put(s, 1, UnitType.army, 2, y: 2);
    }
    // They stand still, so nobody breaks out.
    ring(s, three);
    updateKnowledge(s);
    final stages = <SiegeStage>[], troops = <int>[];
    final shifts = <int>[];
    for (var i = 0; i < 5; i++) {
      shifts.add(viewFor(s, 0).siegeShift(16));
      final end = act(s, 0, const EndTurn());
      for (final p in [0, 1]) {
        final told = end.eventsFor(p).whereType<SiegeChanged>();
        if (p == 0) stages.addAll(told.map((e) => e.stage));
        for (final e in told) {
          expect(GameEvent.fromJson(e.toJson()).toJson(), e.toJson());
          expect((e.city, e.owner), (16, 1));
        }
      }
      if (i > 2) {
        expect(
          end.eventsFor(1).whereType<UnitLost>().single.reason,
          LossReason.starved,
        );
      }
      expect(end.state.cities[16]!.encircled, i + 1);
      expect(end.state.cities[16]!.progress, city.progress);
      troops.add(end.state.unitsAt(16).length);
      s = act(end.state, 1, const EndTurn()).state;
      // Survives saving and sending.
      final j = jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>;
      expect(GameState.fromJson(j).cities[16]!.encircled, i + 1);
      final v = PlayerView.fromJson(
        jsonDecode(jsonEncode(viewFor(s, 0).toJson())) as Map<String, dynamic>,
      );
      expect(v.sieges, {16: i + 1});
    }
    expect(stages, [SiegeStage.begun, SiegeStage.starving]);
    expect(troops, [3, 3, 3, 2, 1]);
    expect(shifts, [-25, -25, -25, 17, 17]);
  });

  test(
    'it is over if the ring is open at the end of the turn of the owner',
    () {
      var s = field();
      final besiegers = ring(s, three);
      s = round(s).state;
      s = round(s).state;
      expect(s.cities[16]!.encircled, 2);
      // Changing places in the own turn is no problem.
      s = act(s, 0, MoveUnit(besiegers.first.id, 8)).state;
      s = act(s, 0, const EndTurn()).state;
      expect(s.cities[16]!.encircled, 3, reason: 'from the corner as well');
      put(s, 1, UnitType.army, 1, y: 2);
      final end = act(s, 1, const EndTurn());
      expect(end.state.cities[16]!.encircled, 0);
      for (final p in [0, 1]) {
        expect(
          end.eventsFor(p).whereType<SiegeChanged>().single.stage,
          SiegeStage.broken,
        );
      }
      expect(viewFor(end.state, 0).sieges, isEmpty);
    },
  );

  test('walls help until the third turn, against troops and the city', () {
    double wins({required int encircled, required bool hasGuard}) {
      var won = 0;
      for (var seed = 0; seed < 500; seed++) {
        final s = field(null, seed);
        s.cities[16]!.encircled = encircled;
        final att = ring(s, three).first;
        if (hasGuard) put(s, 1, UnitType.army, 2, y: 2);
        final after = act(s, 0, MoveUnit(att.id, 16)).state;
        if (hasGuard ? after.unitsAt(16).isEmpty : after.winner == 0) {
          won++;
        }
      }
      return won / 5;
    }

    for (final hasGuard in [false, true]) {
      expect(wins(encircled: 0, hasGuard: hasGuard), closeTo(25, 6));
      expect(wins(encircled: 2, hasGuard: hasGuard), closeTo(25, 6));
      expect(wins(encircled: 3, hasGuard: hasGuard), closeTo(67, 6));
    }
    final s = field();
    final att = ring(s, three).first;
    expect(viewFor(s, 0).attackChance(att, 16), closeTo(.25, .001));
  });

  test('only what is seen is told', () {
    final s = field();
    ring(s, three);
    s.cities[16]!.encircled = 2;
    expect(viewFor(s, 0).sieges, {16: 2});
    s.units.clear();
    updateKnowledge(s);
    expect(viewFor(s, 0).sieges, isEmpty);
    expect(viewFor(s, 1).sieges, {16: 2});
  });

  test('without the option nothing changes', () {
    var s = withOptions(
      draw('#######\n#######\n##1###0\n#######\n#######'),
      const {RuleOption.capital},
      capitals: {1: 16, 0: 20},
    );
    final att = ring(s, three).first;
    expect(viewFor(s, 0).attackChance(att, 16), closeTo(.5, .001));
    s = round(s).state;
    expect(s.cities[16]!.encircled, 0);
  });
}
