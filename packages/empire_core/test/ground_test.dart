import 'dart:convert';

import 'package:empire_core/empire_core.dart';
import 'package:empire_core/src/engine.dart' show updateKnowledge;
import 'package:test/test.dart';

/// Advanced rules in which the destroyer's place is taken by an army that
/// drives: twice as fast, but only on clear ground.
final _rules = RuleSet(
  id: RuleSet.advanced.id,
  usesGround: true,
  units: {
    ...RuleSet.advanced.units,
    UnitType.destroyer: const UnitStats(
      domain: Domain.land,
      buildTime: 12,
      speed: 2,
      hp: 2,
      damage: 1,
      wheels: true,
    ),
  },
);
const _tank = UnitType.destroyer;

/// `.` sea, `#` clear, `f` forest, `h` hills, `r` river, `s` swamp, `d`
/// desert, `m` mountain, `^` peak, a digit for a city.
GameState _draw(String map) {
  final rows = map.trim().split('\n').map((r) => r.trim()).toList();
  final cells = rows.join().split('');
  final grid = Grid(rows.first.length, rows.length);
  final state = newGame(
    const GameConfig(seed: 1, width: 20, height: 20, landPercent: 50),
  );
  final drawn = GameState(
    rules: _rules,
    grid: grid,
    terrain: [for (final c in cells) c == '.' ? Terrain.sea : Terrain.land],
    ground: [
      for (final c in cells)
        switch (c) {
          'f' => Ground.forest,
          'h' => Ground.hills,
          'r' => Ground.river,
          's' => Ground.swamp,
          'd' => Ground.desert,
          'm' => Ground.mountain,
          '^' => Ground.peak,
          _ => Ground.clear,
        },
    ],
    cities: {
      for (final (i, c) in cells.indexed)
        if (int.tryParse(c) case final owner?) i: City(pos: i, owner: owner),
    },
    units: {},
    players: [
      for (final p in state.players)
        p.clone()..explored.fillRange(0, p.explored.length, 1),
    ],
    rng: Rng(3),
  );
  for (final p in drawn.players) {
    p.knownCities
      ..clear()
      ..addAll({for (final c in drawn.cities.values) c.pos: c.owner});
    p.sightings.clear();
  }
  return drawn;
}

Unit _put(GameState s, int owner, UnitType type, int x, int y) {
  final id = 1000 + s.units.length * 4 + owner;
  final u = s.units[id] = Unit(
    id: id,
    owner: owner,
    type: type,
    pos: s.grid.at(x, y),
    hp: s.rules[type].hp,
    movesLeft: s.rules[type].speed,
    fuel: s.rules[type].fuel,
  );
  updateKnowledge(s);
  return u;
}

void main() {
  GameState create(int seed, {RuleSet rules = RuleSet.advanced}) => newGame(
    GameConfig(
      seed: seed,
      width: 44,
      height: 32,
      landPercent: 40,
      rules: rules,
    ),
  );

  test('maps have all kinds of ground and stay open for armies', () {
    final total = <Ground, int>{};
    for (var seed = 0; seed < 30; seed++) {
      final s = create(seed);
      expect(s.ground, hasLength(s.grid.size));
      for (var pos = 0; pos < s.grid.size; pos++) {
        if (s.terrain[pos] == Terrain.sea) {
          expect(s.ground[pos], Ground.clear);
        } else {
          total.update(s.ground[pos], (n) => n + 1, ifAbsent: () => 1);
        }
      }
      for (final c in s.cities.values) {
        expect(s.ground[c.pos], Ground.clear);
      }
      // Whatever is one landmass is one for armies, too.
      Set<int> flood(int from, bool Function(int) open) {
        final seen = {from}, queue = [from];
        while (queue.isNotEmpty) {
          for (final n in s.grid.neighbors(queue.removeLast())) {
            if (s.terrain[n] == Terrain.land && open(n) && seen.add(n)) {
              queue.add(n);
            }
          }
        }
        return seen;
      }

      for (final c in s.cities.values) {
        final all = flood(c.pos, (_) => true);
        final reached = flood(c.pos, (p) => s.ground[p] != Ground.peak);
        expect(
          all.difference(reached).every((p) => s.ground[p] == Ground.peak),
          isTrue,
          reason: 'seed $seed',
        );
      }
    }
    expect(
      total.keys.toSet(),
      {...Ground.values}..removeAll([Ground.deep, Ground.waste]),
    );
    final land = total.values.reduce((a, b) => a + b);
    expect(total[Ground.clear]! * 100 ~/ land, inInclusiveRange(30, 55));
  });

  test('other rules get the same map as before, without ground', () {
    final plain = create(5, rules: RuleSet.standard);
    final advanced = create(5);
    expect(plain.ground, isEmpty);
    expect(plain.toJson().containsKey('ground'), isFalse);
    expect(advanced.terrain, plain.terrain);
    expect(advanced.cities.keys, plain.cities.keys);
    expect(viewFor(plain, 0).ground, isEmpty);
  });

  test('ground is saved, and only shown where the player was', () {
    final s = create(7);
    final copy = GameState.fromJson(
      jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
    );
    expect(copy.ground, s.ground);
    final view = viewFor(s, 0);
    final sent = PlayerView.fromJson(
      jsonDecode(jsonEncode(view.toJson())) as Map<String, dynamic>,
    );
    expect(sent.ground, view.ground);
    for (var pos = 0; pos < s.grid.size; pos++) {
      expect(
        view.ground[pos],
        view.terrain[pos] == null ? isNull : s.ground[pos],
      );
    }
  });

  test('peaks stop armies, everything else but clear slows wheels', () {
    const r = RuleSet.advanced;
    for (final g in Ground.values) {
      final closed = g == Ground.peak || g == Ground.waste;
      expect(r.moveCost(UnitType.army, g), closed ? isNull : 1);
      expect(r.moveCost(UnitType.fighter, g), 1);
      expect(RuleSet.standard.moveCost(UnitType.army, g), 1);
      expect(_rules.moveCost(_tank, g), switch (g) {
        Ground.clear => 1,
        Ground.swamp || Ground.mountain || Ground.peak || Ground.waste => null,
        _ => 2,
      });
    }
    final s = _draw('''
      0#^#1
      ##f##
      #####''');
    final army = _put(s, 0, UnitType.army, 1, 0);
    expect(
      (applyCommand(s, 0, MoveUnit(army.id, 2)) as Rejected).reason,
      Violation.impassable,
    );
    s.units.remove(army.id);
    final tank = _put(s, 0, _tank, 1, 1);
    final wood = s.grid.at(2, 1);
    final entered = applyCommand(s, 0, MoveUnit(tank.id, wood)) as Applied;
    expect(entered.state.units[tank.id]!.movesLeft, 0);
    // With one move left, the wood has to wait for the next turn.
    final first =
        applyCommand(s, 0, MoveUnit(tank.id, s.grid.at(1, 2))) as Applied;
    expect(first.state.units[tank.id]!.movesLeft, 1);
    expect(
      (applyCommand(
        first.state,
        0,
        MoveUnit(tank.id, wood),
      ) as Rejected).reason,
      Violation.noMovesLeft,
    );
  });

  test('wheels take the quicker way, not the shorter one', () {
    final s = _draw(
      '''
      0######
      #ffff.#
      #######'''
          .replaceAll('.', '#'),
    );
    final tank = _put(s, 0, _tank, 0, 1);
    final army = _put(s, 0, UnitType.army, 0, 1);
    final view = viewFor(s, 0);
    final to = s.grid.at(5, 1);
    expect(view.routes.route(army, to), hasLength(5));
    final path = view.routes.route(tank, to)!;
    expect(path.where((p) => s.ground[p] == Ground.forest), isEmpty);
    // One field a turn through the wood, two around it.
    expect(view.routes.turnsFor(tank, path), (path.length - 1) ~/ 2);
    expect(
      view.routes.turnsFor(tank, [for (var x = 1; x < 5; x++) s.grid.at(x, 1)]),
      3,
    );
    final reach = view.routes.reach(tank).now;
    expect(reach, contains(s.grid.at(1, 1)));
    expect(reach, isNot(contains(s.grid.at(2, 1))));
    expect(reach, contains(s.grid.at(2, 2)));
  });

  test('ground gives cover against aircraft and wheels', () {
    int hit(UnitType a, UnitType d, Ground g) =>
        _rules.hitChanceFor(a, d, ground: g);
    for (final g in Ground.values) {
      final high = {Ground.forest, Ground.mountain, Ground.peak}.contains(g);
      expect(
        hit(UnitType.fighter, UnitType.army, g),
        high || g == Ground.hills ? 33 : 50,
      );
      expect(
        hit(_tank, UnitType.army, g),
        high || g == Ground.river || g == Ground.swamp ? 33 : 50,
      );
      expect(hit(UnitType.army, UnitType.army, g), 50);
      expect(hit(UnitType.fighter, UnitType.fighter, g), 50);
      expect(
        RuleSet.standard.hitChanceFor(
          UnitType.fighter,
          UnitType.army,
          ground: g,
        ),
        50,
      );
    }
    // The player is told the right chance.
    final s = _draw('''
      0#f#
      ####''');
    final fighter = _put(s, 0, UnitType.fighter, 1, 0);
    _put(s, 1, UnitType.army, 2, 0);
    expect(viewFor(s, 0).attackChance(fighter, 2), 0.33);
  });
}
