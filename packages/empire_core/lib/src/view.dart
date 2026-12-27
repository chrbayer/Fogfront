import 'grid.dart';
import 'ground.dart';
import 'odds.dart';
import 'route.dart';
import 'ruleset.dart';
import 'state.dart';
import 'work.dart';

/// Everything one player is allowed to know.
///
/// Contains copies only, so changing it never affects the game.
class PlayerView {
  PlayerView._({
    required this.player,
    required this.rules,
    required this.grid,
    required this.turn,
    required this.currentPlayer,
    required this.winner,
    required this.alive,
    required this.efficiencies,
    required this.terrain,
    required this.ground,
    required this.visible,
    required this.units,
    required this.ownCities,
    required this.knownCities,
    required this.sightings,
    required this.contacts,
    required this.scouted,
    required this.autoCargo,
    required this.surrenderOffers,
    required this.roads,
    required this.mines,
  });

  final int player;
  final RuleSet rules;
  final Grid grid;
  final int turn;
  final int currentPlayer;
  final int? winner;

  /// For each player whether they are still in the game.
  final List<bool> alive;

  /// How well each player builds and fights. No secret.
  final List<Efficiency> efficiencies;

  Efficiency get efficiency => efficiencies[player];

  /// Null for unexplored fields.
  final List<Terrain?> terrain;

  /// What the land is like, clear for the sea and null for unexplored fields.
  /// Empty if it does not matter in these rules.
  final List<Ground?> ground;

  Ground groundAt(int pos) =>
      ground.isEmpty ? Ground.clear : ground[pos] ?? Ground.clear;

  /// Fields in sight right now.
  final Set<int> visible;

  /// Own units by id.
  final Map<int, Unit> units;

  /// Own cities by position.
  final Map<int, City> ownCities;

  /// All discovered cities with their last known owner; null means neutral.
  final Map<int, int?> knownCities;

  /// Last known enemy units by position. Outdated unless the field is visible.
  final Map<int, Sighting> sightings;

  /// Fields where an enemy is in sight right now.
  final Set<int> contacts;

  /// What aircraft last saw being built in foreign cities, by position.
  final Map<int, ScoutReport> scouted;

  /// Known roads and mines. Mines belong to nobody and hurt everybody.
  final Set<int> roads;
  final Set<int> mines;

  /// Whether own transports load and unload by themselves in own cities.
  final bool autoCargo;

  /// Players who offer to give up and wait for an answer.
  final Set<int> surrenderOffers;

  /// Chance from 0 to 1 that [unit] wins if it attacks the field [pos] next to
  /// it. Null if there is nothing it could attack.
  ///
  /// Nobody knows how damaged an enemy is, so it counts as undamaged.
  double? attackChance(Unit unit, int pos) {
    if (grid.distance(unit.pos, pos) != 1) return null;
    final stats = rules[unit.type];
    if (knownCities.containsKey(pos)) {
      final owner = knownCities[pos];
      if (owner == player) return null;
      if (stats.capturesCities) {
        return rules.winCityChance(unit.type, unit.hp, efficiency.combat);
      }
      return stats.bombsCities && owner != null
          ? rules.bombChanceFor(efficiency.combat) / 100
          : null;
    }
    final enemy = contacts.contains(pos) ? sightings[pos] : null;
    if (enemy == null &&
        mines.contains(pos) &&
        rules.strikesMines(unit.type) &&
        routes.hostAt(unit, pos) == null &&
        !units.values.any((u) => u.pos == pos)) {
      // A mine fights like an army.
      return winChance(
        rules,
        unit.type,
        unit.hp,
        UnitType.army,
        attack: rules.strength(unit.type, unit.hp, efficiency.combat),
        shift: _shift(unit),
      );
    }
    if (enemy == null || !rules.canAttack(unit.type, enemy.type)) return null;
    return winChance(
      rules,
      unit.type,
      unit.hp,
      enemy.type,
      attack: rules.strength(unit.type, unit.hp, efficiency.combat),
      defense: efficiencies[enemy.owner].combat,
      ground: groundAt(pos),
      dugIn: enemy.dugIn,
      shift: _shift(unit),
    );
  }

  /// How tired enemies are is as unknown as their damage.
  int _shift(Unit unit) =>
      rules.readinessShift(unit.readiness, RuleSet.startReadiness);

  /// Whether [unit] could still move this turn, or be towed.
  bool canAct(Unit unit) =>
      rules[unit.type].towed ? !unit.fired : unit.movesLeft > 0;

  /// Turns [unit] still needs for [work] where it is, null if it cannot do it.
  int? turnsForWork(Unit unit, Work work) {
    final pos = unit.pos, ground = terrain[pos];
    if (unit.host != null || knownCities.containsKey(pos) || ground == null) {
      return null;
    }
    final sensible = switch (work) {
      Work.road => !roads.contains(pos),
      Work.clearMine => mines.contains(pos),
      _ => !mines.contains(pos),
    };
    final time = rules.workTime(unit.type, work, ground, groundAt(pos));
    if (!sensible || time == null) return null;
    return unit.work == work ? time - unit.worked : time;
  }

  /// Whether [unit] can dive or rise to become a [type] now.
  bool canChangeTo(Unit unit, UnitType type) {
    final (:up, :down) = rules.depthsOf(unit.type);
    return (type == up ||
            type == down ||
            type == UnitType.army && rules.canAbandon(unit.type)) &&
        unit.host == null &&
        !unit.fired &&
        !knownCities.containsKey(unit.pos) &&
        unit.movesLeft >= rules.speed(unit.type, unit.hp) &&
        (!rules[type].deep || groundAt(unit.pos) == Ground.deep) &&
        !units.values.any((u) => u.id != unit.id && u.pos == unit.pos);
  }

  /// Whether [unit] stands safely, or can be reached, outside of cities.
  bool isOnGround(Unit unit) =>
      unit.host == null &&
      rules.canLandOn(unit.type, terrain[unit.pos], groundAt(unit.pos));

  /// Whether [unit] could fire at something this turn.
  bool canFire(Unit unit) =>
      rules[unit.type].fireRange > 0 &&
      !unit.fired &&
      unit.host == null &&
      !ownCities.containsKey(unit.pos) &&
      unit.movesLeft >= rules.speed(unit.type, unit.hp);

  /// All fields [unit] may fire at, whether somebody is seen there or not.
  Set<int> fireFields(Unit unit) => {
    if (canFire(unit))
      for (final pos in grid.within(unit.pos, rules[unit.type].fireRange))
        if (pos != unit.pos &&
            (knownCities.containsKey(pos)
                ? knownCities[pos] != null &&
                      knownCities[pos] != player &&
                      rules[unit.type].shellsCities
                : !units.values.any((u) => u.pos == pos)))
          pos,
  };

  /// Chance from 0 to 1 that the first shot of [unit] at the field [pos] hits.
  /// Null if no target is known there.
  double? fireChance(Unit unit, int pos) {
    if (pos == unit.pos ||
        grid.distance(unit.pos, pos) > rules[unit.type].fireRange) {
      return null;
    }
    if (knownCities.containsKey(pos)) {
      final owner = knownCities[pos];
      return owner == null || owner == player || !rules[unit.type].shellsCities
          ? null
          : rules.bombChanceFor(
                  rules.strength(unit.type, unit.hp, efficiency.combat),
                ) /
                100;
    }
    final enemy = contacts.contains(pos) ? sightings[pos] : null;
    if (enemy == null || !rules.canFireAt(unit.type, enemy.type)) return null;
    return rules.fireChanceFor(
          unit.type,
          enemy.type,
          attack: rules.strength(unit.type, unit.hp, efficiency.combat),
          defense: efficiencies[enemy.owner].combat,
          ground: groundAt(pos),
          dugIn: enemy.dugIn,
          shift: _shift(unit),
        ) /
        100;
  }

  /// Turns until [city] has finished a unit of [type].
  int turnsLeft(City city, UnitType type) => city.turnsLeft(
    rules,
    type,
    owner: efficiency.production,
    drain: drainOf(rules, units.length, ownCities.values, building: city.pos),
  );

  /// How much longer units begun now take because there are too many.
  int get drain => drainOf(rules, units.length, ownCities.values);

  /// How many more units are possible before building takes longer. Negative if
  /// there are too many already.
  int get unitsToSpare => freeUnitsOf(rules, ownCities.values) - units.length;

  late final RoutePlanner routes = RoutePlanner(
    rules: rules,
    grid: grid,
    player: player,
    terrainAt: (pos) => terrain[pos],
    groundAt: groundAt,
    knownCities: knownCities,
    contacts: contacts,
    roads: roads,
    mines: mines,
    units: units.values.toList(),
  );

  factory PlayerView.fromJson(Map<String, dynamic> j) {
    List<Map<String, dynamic>> list(String key) =>
        (j[key] as List).cast<Map<String, dynamic>>();
    final fields = (j['fields'] as String).codeUnits;
    final grid = Grid(j['width'] as int, j['height'] as int);
    if (fields.length != grid.size) {
      throw const FormatException('Map and size do not match');
    }
    return PlayerView._(
      player: j['player'] as int,
      rules: RuleSet.byId(j['rules'] as String),
      grid: grid,
      turn: j['turn'] as int,
      currentPlayer: j['current'] as int,
      winner: j['winner'] as int?,
      alive: (j['alive'] as List).cast<bool>(),
      efficiencies: switch (j['efficiencies']) {
        // Servers from before 0.7.0 do not send it.
        null => List.filled((j['alive'] as List).length, const Efficiency()),
        final list => [
          for (final e in list as List)
            Efficiency.fromJson(e as Map<String, dynamic>),
        ],
      },
      terrain: [
        for (final c in fields)
          switch (c - 0x30) {
            0 => null,
            1 || 3 => Terrain.sea,
            2 || 4 => Terrain.land,
            _ => throw const FormatException('Unknown field'),
          },
      ],
      ground: [
        for (final c in (j['ground'] as String? ?? '').codeUnits)
          c == 0x2E ? null : Ground.fromCode(c),
      ],
      visible: {
        for (var i = 0; i < fields.length; i++)
          if (fields[i] - 0x30 > 2) i,
      },
      units: {for (final u in list('units')) u['id'] as int: Unit.fromJson(u)},
      ownCities: {
        for (final c in list('ownCities')) c['pos'] as int: City.fromJson(c),
      },
      knownCities: {
        for (final c in list('cities')) c['pos'] as int: c['owner'] as int?,
      },
      sightings: {
        for (final s in list('sightings'))
          s['pos'] as int: Sighting.fromJson(s),
      },
      contacts: {...(j['contacts'] as List).cast<int>()},
      // Servers from before 0.6.0 do not send it.
      scouted: {
        for (final s in (j['scouted'] as List? ?? const []))
          (s as Map<String, dynamic>)['pos'] as int: ScoutReport.fromJson(s),
      },
      autoCargo: j['autoCargo'] as bool,
      surrenderOffers: {...(j['surrender'] as List? ?? const []).cast<int>()},
      roads: {...(j['roads'] as List? ?? const []).cast<int>()},
      mines: {...(j['mines'] as List? ?? const []).cast<int>()},
    );
  }

  /// For sending the view to its player. Fields are digits: 0 unexplored,
  /// 1 sea, 2 land, and 2 more if the field is in sight.
  Map<String, dynamic> toJson() => {
    'player': player,
    'rules': rules.id,
    'width': grid.width,
    'height': grid.height,
    'turn': turn,
    'current': currentPlayer,
    'winner': winner,
    'alive': alive,
    'efficiencies': [for (final e in efficiencies) e.toJson()],
    'fields': [
      for (var i = 0; i < terrain.length; i++)
        switch (terrain[i]) {
          null => 0,
          Terrain.sea => visible.contains(i) ? 3 : 1,
          Terrain.land => visible.contains(i) ? 4 : 2,
        },
    ].join(),
    if (ground.isNotEmpty) 'ground': groundToText(ground),
    'units': [for (final u in units.values) u.toJson()],
    'ownCities': [for (final c in ownCities.values) c.toJson()],
    'cities': [
      for (final e in knownCities.entries) {'pos': e.key, 'owner': e.value},
    ],
    'sightings': [
      for (final e in sightings.entries) {'pos': e.key, ...e.value.toJson()},
    ],
    'contacts': [...contacts],
    'scouted': [
      for (final e in scouted.entries) {'pos': e.key, ...e.value.toJson()},
    ],
    'autoCargo': autoCargo,
    if (roads.isNotEmpty) 'roads': [...roads],
    if (mines.isNotEmpty) 'mines': [...mines],
    if (surrenderOffers.isNotEmpty) 'surrender': [...surrenderOffers],
  };

  bool isCoastal(int pos) =>
      grid.neighbors(pos).any((n) => terrain[n] == Terrain.sea);

  bool get isMyTurn => winner == null && currentPlayer == player;
}

PlayerView viewFor(GameState state, int player) {
  final me = state.players[player];
  final vision = state.visionOf(player);
  return PlayerView._(
    player: player,
    rules: state.rules,
    grid: state.grid,
    turn: state.turn,
    currentPlayer: state.currentPlayer,
    winner: state.winner,
    alive: [for (final p in state.players) p.alive],
    efficiencies: [for (final p in state.players) p.efficiency],
    terrain: [
      for (var i = 0; i < state.grid.size; i++)
        me.explored[i] == 1 ? state.terrain[i] : null,
    ],
    ground: [
      for (var i = 0; i < state.ground.length; i++)
        me.explored[i] == 1 ? state.ground[i] : null,
    ],
    visible: {
      for (var i = 0; i < vision.length; i++)
        if (vision[i] != 0) i,
    },
    units: {for (final u in state.unitsOf(player)) u.id: u.clone()},
    ownCities: {
      for (final c in state.cities.values)
        if (c.owner == player) c.pos: c.clone(),
    },
    knownCities: {...me.knownCities},
    sightings: {
      for (final e in me.sightings.entries) e.key: e.value.withoutUnit,
    },
    contacts: state.contactsOf(player),
    scouted: {...me.scouted},
    autoCargo: me.autoCargo,
    roads: {...me.roads},
    mines: {...me.mines},
    surrenderOffers: {
      for (final (i, p) in state.players.indexed)
        if (i != player && p.alive && p.surrender == Surrender.offered) i,
    },
  );
}
