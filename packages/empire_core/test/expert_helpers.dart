import 'package:empire_core/empire_core.dart';
import 'package:empire_core/src/engine.dart' show updateKnowledge;
import 'package:test/test.dart';

/// `o` resources on clear land, `O` in the sea, `.` sea, `~` deep sea, `^` peak, `h` hills, `d` desert, `r` river, `m` mountain, `#` clear, `f` forest, `s` swamp, `*` or a digit a city.
GameState draw(String map, {int seed = 3}) {
  final rows = map.trim().split('\n').map((r) => r.trim()).toList();
  final cells = rows.join().split('');
  final base = newGame(
    const GameConfig(seed: 1, width: 20, height: 20, landPercent: 50),
  );
  final grid = Grid(rows.first.length, rows.length);
  final s = GameState(
    rules: RuleSet.fullExpert,
    grid: grid,
    terrain: [
      for (final c in cells) '.~O'.contains(c) ? Terrain.sea : Terrain.land,
    ],
    ground: [
      for (final c in cells)
        switch (c) {
          'f' => Ground.forest,
          's' => Ground.swamp,
          'r' => Ground.river,
          'm' => Ground.mountain,
          '^' => Ground.peak,
          'h' => Ground.hills,
          'd' => Ground.desert,
          '~' => Ground.deep,
          _ => Ground.clear,
        },
    ],
    resources: {
      for (final (i, c) in cells.indexed)
        if (c == 'o' || c == 'O') i,
    },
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

Unit put(GameState s, int owner, UnitType type, int x, {int y = 0, int? host}) {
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

GameState act(GameState s, Command c, {int player = 0}) =>
    switch (applyCommand(s, player, c)) {
      Applied(:final state) => state,
      Rejected(:final reason) => fail('${c.toJson()}: $reason'),
    };

Violation refuse(GameState s, Command c) =>
    (applyCommand(s, 0, c) as Rejected).reason;

List<GameEvent> seenBy(GameState s, Command c, int by) =>
    (applyCommand(s, 0, c) as Applied).eventsFor(by);

GameState playRound(GameState s) =>
    act(act(s, const EndTurn()), const EndTurn(), player: 1);
