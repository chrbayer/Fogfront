import 'area.dart';
import 'grid.dart';
import 'ground.dart';
import 'odds.dart';
import 'record.dart';
import 'route.dart';
import 'ruleset.dart';
import 'siege.dart';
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
    this.record,
    required this.surrenderOffers,
    required this.capitals,
    required this.sieges,
    required this.roads,
    required this.mines,
    this.sky = const {},
    this.resources = const {},
    this.deliveries = const [],
    this.areas = const [],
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

  /// Known fields where an oil field can be built, or already is.
  final Set<int> resources;

  /// Own supplies on their way.
  final List<Delivery> deliveries;

  /// Own rally areas.
  final List<RallyArea> areas;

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

  /// Enemy satellites and missiles in sight, by position.
  final Map<int, Sighting> sky;

  /// Whether own transports load and unload by themselves in own cities.
  final bool autoCargo;

  /// Own fights so far. Null from servers before 0.41.0.
  final FightRecord? record;

  /// Players who offer to give up and wait for an answer.
  final Set<int> surrenderOffers;

  /// The known capitals and whose they are, in rules with capitals.
  final Map<int, int> capitals;

  int? get ownCapital => [
    for (final c in capitals.entries)
      if (c.value == player) c.key,
  ].firstOrNull;

  /// Turns that capitals have been cut off, as far as it can be seen.
  final Map<int, int> sieges;

  /// What is around the capital at [pos] and who holds it, as far as known.
  /// [without] leaves out an own unit, as if it had gone.
  SiegeRing ringAround(int pos, {int? without}) {
    final owner = capitals[pos];
    final mine = owner == player;
    bool isOwn(int p, bool Function(UnitType) fits) => units.values.any(
      (u) =>
          u.pos == p &&
          u.host == null &&
          u.flight == null &&
          u.id != without &&
          fits(u.type),
    );
    bool isOther(int p, bool Function(Sighting) fits) =>
        contacts.contains(p) && fits(sightings[p]!);
    bool relieves(int p, UnitType type) =>
        rules.relieves(type, terrain[p] ?? Terrain.land);
    return SiegeRing(
      grid,
      pos,
      isPlace: (p) =>
          terrain[p] == Terrain.land &&
          rules.moveCost(UnitType.army, groundAt(p)) != null,
      hasBesieger: (p) =>
          !mine && isOwn(p, rules.besieges) ||
          isOther(p, (e) => e.owner != owner && rules.besieges(e.type)),
      hasRelief: (p) =>
          owner != null && knownCities[p] == owner ||
          (mine
              ? isOwn(p, (type) => relieves(p, type))
              : isOther(p, (e) => e.owner == owner && relieves(p, e.type))),
    );
  }

  /// Turns until the capital at [pos] starves, null if it is not cut off.
  int? siegeLeft(int pos) {
    if (!rules.hasSieges || capitals[pos] == null) return null;
    final turns = sieges[pos] ?? 0;
    if (turns == 0 && !ringAround(pos).isClosed) return null;
    return turns < RuleSet.siegeTurns ? RuleSet.siegeTurns - turns : 0;
  }

  /// What a siege does to the chances of whoever attacks the city at [pos].
  int siegeShift(int pos) =>
      rules.hasSieges && capitals[pos] != null && ringAround(pos).isPossible
      ? RuleSet.siegeShift(sieges[pos] ?? 0)
      : 0;

  /// Chance from 0 to 1 that [unit] wins if it attacks the field [pos] next to
  /// it. Null if there is nothing it could attack.
  ///
  /// Nobody knows how damaged an enemy is, so it counts as undamaged.
  double? attackChance(Unit unit, int pos) {
    if (grid.distance(unit.pos, pos) != 1) return null;
    final stats = rules[unit.type];
    if (stats.domain == Domain.orbit) {
      final other = sky[pos];
      if (unit.flight != Flight.orbit || other == null || !stats.assaults) {
        return null;
      }
      return winChance(
        rules,
        unit.type,
        unit.hp,
        other.type,
        attack: rules.strength(unit.type, unit.hp, efficiency.combat),
        defense: efficiencies[other.owner].combat,
        shift: _shift(unit),
      );
    }
    if (knownCities.containsKey(pos)) {
      final owner = knownCities[pos];
      if (owner == player) return null;
      if (stats.capturesCities) {
        return rules.winCityChance(
          unit.type,
          unit.hp,
          efficiency.combat,
          shift: siegeShift(pos),
        );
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
        !_isTaken(pos)) {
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
    if (!rules.canReach(
      unit.type,
      enemy.type,
      aboard:
          !ownCities.containsKey(unit.pos) && isAboardShip(rules, units, unit),
      to: terrain[pos] ?? Terrain.land,
    )) {
      return null;
    }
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

  /// Whether an own unit is there, others in orbit aside.
  bool _isTaken(int pos) =>
      units.values.any((u) => u.pos == pos && u.flight == null);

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
    final time = rules.workTime(
      unit.type,
      work,
      ground,
      groundAt(pos),
      resource: resources.contains(pos),
    );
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
        !units.values.any(
          (u) => u.id != unit.id && u.pos == unit.pos && u.flight == null,
        );
  }

  /// Whether [unit] stands safely, or can be reached, outside of cities.
  bool isOnGround(Unit unit) =>
      unit.host == null &&
      rules.canLandOn(unit.type, terrain[unit.pos], groundAt(unit.pos));

  /// Whether [unit] could dig a trench where it is. That takes a whole turn.
  bool canDigIn(Unit unit) =>
      rules.canDigIn(unit.type) &&
      !unit.isDugIn &&
      unit.host == null &&
      !unit.fired &&
      !knownCities.containsKey(unit.pos) &&
      unit.movesLeft >= rules.speed(unit.type, unit.hp);

  /// Whether [unit] could fire at something this turn.
  bool canFire(Unit unit) =>
      rules[unit.type].fireRange > 0 &&
      !unit.fired &&
      unit.host == null &&
      (rules[unit.type].domain == Domain.orbit
          ? unit.flight == Flight.orbit
          : !ownCities.containsKey(unit.pos)) &&
      unit.movesLeft >= rules.speed(unit.type, unit.hp);

  /// Whether [unit] can be launched into orbit now.
  bool canLaunch(Unit unit) =>
      rules[unit.type].domain == Domain.orbit &&
      unit.flight == null &&
      unit.movesLeft > 0 &&
      (unit.host == null
          ? ownCities.containsKey(unit.pos)
          : rules[units[unit.host]!.type].launches) &&
      !sky.containsKey(unit.pos) &&
      !units.values.any((u) => u.flight != null && u.pos == unit.pos);

  bool canReenter(Unit unit) =>
      rules[unit.type].explodes &&
      unit.flight == Flight.orbit &&
      unit.movesLeft > 0;

  /// All fields the missile [unit] could strike now.
  Set<int> strikeFields(Unit unit) => {
    if (unit.flight == Flight.reentry && unit.movesLeft > 0)
      for (final pos in grid.within(unit.pos, unit.movesLeft))
        if (!_isTaken(pos) &&
            (!knownCities.containsKey(pos) ||
                knownCities[pos] != player &&
                    (knownCities[pos] != null || rules[unit.type].nuclear)))
          pos,
  };

  /// Chance from 0 to 1 that [unit] scores a hit when it strikes [pos]. Null if
  /// nobody is known to be there. Those who may fire at it do not count.
  double? strikeChance(Unit unit, int pos) {
    if (rules[unit.type].nuclear) {
      return rules.nukeChanceFor(efficiency.combat) / 100;
    }
    if (knownCities.containsKey(pos)) {
      return rules.bombChanceFor(efficiency.combat) / 100;
    }
    final enemy = contacts.contains(pos) ? sightings[pos] : null;
    return enemy == null
        ? null
        : rules.hitChanceFor(
                unit.type,
                enemy.type,
                attack: efficiency.combat,
                defense: efficiencies[enemy.owner].combat,
                dugIn: enemy.dugIn,
                ground: groundAt(pos),
                shift: _shift(unit),
              ) /
              100;
  }

  /// The satellite or missile above [pos] that [unit] could hit.
  Sighting? _aimAbove(Unit unit, int pos) {
    final other = sky[pos];
    return other != null &&
            rules.canFireAtFlight(
              unit.type,
              other.reentry ? Flight.reentry : Flight.orbit,
            )
        ? other
        : null;
  }

  /// All fields [unit] may fire at, whether somebody is seen there or not. From
  /// orbit only those with a target.
  Set<int> fireFields(Unit unit) => {
    if (canFire(unit))
      for (final pos in sky.keys)
        if (grid.distance(unit.pos, pos) <= rules[unit.type].fireRange &&
            _aimAbove(unit, pos) != null)
          pos,
    if (canFire(unit) && rules[unit.type].domain != Domain.orbit)
      for (final pos in grid.within(unit.pos, rules[unit.type].fireRange))
        if (pos != unit.pos &&
            (knownCities.containsKey(pos)
                ? knownCities[pos] != null &&
                      knownCities[pos] != player &&
                      rules[unit.type].shellsCities
                : !_isTaken(pos)))
          pos,
  };

  /// Chance from 0 to 1 that the first shot of [unit] at the field [pos] hits.
  /// Null if no target is known there.
  double? fireChance(Unit unit, int pos) {
    if (grid.distance(unit.pos, pos) > rules[unit.type].fireRange) return null;
    if (_aimAbove(unit, pos) case final other?) {
      return rules.fireChanceFor(
            unit.type,
            other.type,
            attack: rules.strength(unit.type, unit.hp, efficiency.combat),
            defense: efficiencies[other.owner].combat,
            shift: _shift(unit),
          ) /
          100;
    }
    if (pos == unit.pos || rules[unit.type].domain == Domain.orbit) return null;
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
    drain: drainOf(
      rules,
      units.length,
      ownCities.values,
      building: city.pos,
      relief: _oilfields,
    ),
  );

  /// They switch by themselves if there are too many units.
  int get _oilfields =>
      units.values.where((u) => u.type == UnitType.oilfield).length;

  /// How much longer units begun now take because there are too many.
  int get drain =>
      drainOf(rules, units.length, ownCities.values, relief: _oilfields);

  /// How many more units are possible before building takes longer. Negative if
  /// there are too many already.
  int get unitsToSpare =>
      freeUnitsOf(rules, ownCities.values, relief: _oilfields) - units.length;

  /// Where the supplies of an oil field at [pos] go unless told otherwise.
  int? nearestCity(int pos) => nearestOf(grid, pos, ownCities.keys);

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
    sky: sky.keys.toSet(),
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
      record: switch (j['record']) {
        null => null,
        final r => FightRecord.fromJson(r as Map<String, dynamic>),
      },
      surrenderOffers: {...(j['surrender'] as List? ?? const []).cast<int>()},
      capitals: {
        for (final c in j['capitals'] as List? ?? const [])
          (c as List)[0] as int: c[1] as int,
      },
      sieges: {
        for (final c in j['sieges'] as List? ?? const [])
          (c as List)[0] as int: c[1] as int,
      },
      resources: {...(j['resources'] as List? ?? const []).cast<int>()},
      deliveries: [
        for (final d in (j['deliveries'] as List? ?? const []))
          Delivery.fromJson(d as Map<String, dynamic>),
      ],
      areas: [
        for (final a in (j['areas'] as List? ?? const []))
          RallyArea.fromJson(a as Map<String, dynamic>),
      ],
      roads: {...(j['roads'] as List? ?? const []).cast<int>()},
      mines: {...(j['mines'] as List? ?? const []).cast<int>()},
      sky: {
        for (final s in (j['sky'] as List? ?? const []))
          (s as Map<String, dynamic>)['pos'] as int: Sighting.fromJson(s),
      },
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
    if (record case final record?) 'record': record.toJson(),
    if (resources.isNotEmpty) 'resources': [...resources],
    if (deliveries.isNotEmpty)
      'deliveries': [for (final d in deliveries) d.toJson()],
    if (areas.isNotEmpty) 'areas': [for (final a in areas) a.toJson()],
    if (roads.isNotEmpty) 'roads': [...roads],
    if (mines.isNotEmpty) 'mines': [...mines],
    if (sky.isNotEmpty)
      'sky': [
        for (final e in sky.entries) {'pos': e.key, ...e.value.toJson()},
      ],
    if (surrenderOffers.isNotEmpty) 'surrender': [...surrenderOffers],
    if (capitals.isNotEmpty)
      'capitals': [
        for (final c in capitals.entries) [c.key, c.value],
      ],
    if (sieges.isNotEmpty)
      'sieges': [
        for (final c in sieges.entries) [c.key, c.value],
      ],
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
    record: me.record,
    resources: {
      for (final pos in state.resources)
        if (me.explored[pos] == 1 && state.hasResource(pos)) pos,
    },
    deliveries: me.deliveries,
    areas: me.areas,
    roads: {...me.roads},
    mines: {...me.mines},
    sky: {for (final e in me.sky.entries) e.key: e.value.withoutUnit},
    capitals: {
      for (final (i, p) in state.players.indexed)
        if (p.capital case final pos? when me.knownCities.containsKey(pos))
          pos: i,
    },
    sieges: {
      for (final p in state.players)
        if (p.capital case final pos?
            when state.cities[pos]!.encircled > 0 &&
                (p == me || vision[pos] != 0) &&
                me.knownCities.containsKey(pos))
          pos: state.cities[pos]!.encircled,
    },
    surrenderOffers: {
      for (final (i, p) in state.players.indexed)
        if (i != player && p.alive && p.surrender == Surrender.offered) i,
    },
  );
}
