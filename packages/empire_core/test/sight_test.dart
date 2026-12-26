import 'dart:convert';

import 'package:empire_core/empire_core.dart';
import 'package:empire_core/src/engine.dart' show updateKnowledge;
import 'package:test/test.dart';

GameState game(Sight sight) => newGame(
  GameConfig(seed: 5, width: 40, height: 30, skipIdle: false, sight: sight),
);

GameState saved(GameState s) => GameState.fromJson(
  jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
);

void main() {
  /// A unit of player 1 far away from everything of player 0.
  (GameState, Unit) withEnemy(Sight sight, UnitType type) {
    final s = game(sight);
    final domain = s.rules[type].domain;
    final home = s.cities.values.firstWhere((c) => c.owner == 0).pos;
    final pos = [
      for (var p = 0; p < s.grid.size; p++)
        if (s.grid.distance(p, home) > 8 &&
            !s.cities.containsKey(p) &&
            (s.terrain[p] == Terrain.sea) == (domain == Domain.sea))
          p,
    ].first;
    final unit = Unit(
      id: 1001,
      owner: 1,
      type: type,
      pos: pos,
      hp: s.rules[type].hp,
      movesLeft: s.rules[type].speed,
    );
    s.units[unit.id] = unit;
    updateKnowledge(s);
    return (saved(s), unit);
  }

  test('a known map shows land and cities, but nobody on it', () {
    final (s, enemy) = withEnemy(Sight.map, UnitType.army);
    final view = viewFor(s, 0);
    expect(view.terrain, isNot(contains(null)));
    expect(view.knownCities, {for (final c in s.cities.values) c.pos: c.owner});
    expect(view.sightings, isEmpty);
    expect(view.visible, isNot(contains(enemy.pos)));
    // A city that changes hands far away is not noticed.
    final other = s.cities.values.firstWhere(
      (c) => c.owner == null && !view.visible.contains(c.pos),
    )..owner = 1;
    updateKnowledge(s);
    expect(viewFor(s, 0).knownCities[other.pos], isNull);
  });

  test('fog hides both, as ever', () {
    final (s, _) = withEnemy(Sight.fog, UnitType.army);
    final view = viewFor(s, 0);
    expect(view.terrain, contains(null));
    expect(view.sightings, isEmpty);
    expect(s.toJson().containsKey('sight'), isFalse);
  });

  test('everything is in sight, but far away it is no news', () {
    final (s, army) = withEnemy(Sight.all, UnitType.army);
    final view = viewFor(s, 0);
    expect(view.sightings[army.pos]!.type, UnitType.army);
    expect(view.contacts, contains(army.pos));
    expect(view.visible, hasLength(s.grid.size));
    final other = s.cities.values.firstWhere((c) => c.owner == null)..owner = 1;
    updateKnowledge(s);
    expect(viewFor(s, 0).knownCities[other.pos], 1);

    // It moves on and is followed, without a word about it.
    s.currentPlayer = 1;
    final to = s.grid
        .neighbors(army.pos)
        .firstWhere(
          (p) => s.terrain[p] == Terrain.land && !s.cities.containsKey(p),
        );
    final result = applyCommand(s, 1, MoveUnit(army.id, to)) as Applied;
    expect(viewFor(result.state, 0).sightings.keys, [to]);
    expect(result.eventsFor(0), isEmpty);
    expect(result.state.players[0].news, isFalse);
  });

  test('submarines and garrisons stay hidden', () {
    final (s, submarine) = withEnemy(Sight.all, UnitType.submarine);
    expect(viewFor(s, 0).sightings, isEmpty);
    // Unless somebody is close who can find it.
    s.units[2000] = Unit(
      id: 2000,
      owner: 0,
      type: UnitType.destroyer,
      pos: s.grid
          .neighbors(submarine.pos)
          .firstWhere((p) => s.terrain[p] == Terrain.sea),
      hp: 3,
      movesLeft: 3,
    );
    final city = s.cities.values.firstWhere((c) => c.owner == 1).pos;
    s.units[2001] = Unit(
      id: 2001,
      owner: 1,
      type: UnitType.army,
      pos: city,
      hp: 1,
      movesLeft: 1,
    );
    updateKnowledge(s);
    expect(viewFor(s, 0).sightings.keys, [submarine.pos]);
  });
}
