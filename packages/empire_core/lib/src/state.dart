import 'dart:math' show min;
import 'dart:typed_data';

import 'area.dart';
import 'grid.dart';
import 'ground.dart';
import 'history.dart';
import 'record.dart';
import 'order.dart';
import 'rng.dart';
import 'ruleset.dart';
import 'siege.dart';
import 'work.dart';

class Unit {
  Unit({
    required this.id,
    required this.owner,
    required this.type,
    required this.pos,
    required this.hp,
    required this.movesLeft,
    this.fuel,
    this.host,
    this.order,
    this.stays = false,
    this.fired = false,
    this.readiness = RuleSet.startReadiness,
    this.xp = 0,
    this.work,
    this.worked = 0,
    this.flight,
    this.pumped = 0,
    this.relieves = false,
    this.supplyRoute,
    this.guards,
  });

  Unit.fromJson(Map<String, dynamic> j)
    : id = j['id'] as int,
      owner = j['owner'] as int,
      type = UnitType.values.byName(j['type'] as String),
      pos = j['pos'] as int,
      hp = j['hp'] as int,
      movesLeft = j['moves'] as int,
      fuel = j['fuel'] as int?,
      host = j['host'] as int?,
      order = switch (j['order']) {
        null => null,
        final o => Order.fromJson(o as Map<String, dynamic>),
      },
      stays = j['stays'] as bool? ?? false,
      fired = j['fired'] as bool? ?? false,
      readiness = j['readiness'] as int? ?? RuleSet.startReadiness,
      xp = j['xp'] as int? ?? 0,
      work = switch (j['work']) {
        null => null,
        final w => Work.values.byName(w as String),
      },
      worked = j['worked'] as int? ?? 0,
      flight = switch (j['flight']) {
        null => null,
        final f => Flight.values.byName(f as String),
      },
      pumped = j['pumped'] as int? ?? 0,
      relieves = j['relieves'] as bool? ?? false,
      supplyRoute = j['supplyTo'] as int?,
      guards = j['guards'] as int?;

  final int id;
  final int owner;
  final UnitType type;
  int pos;
  int hp;
  int movesLeft;

  /// Turns left in the air including the current one.
  int? fuel;

  /// Id of the ship carrying this unit.
  int? host;
  Order? order;

  /// Put ashore this turn, so no ship takes it along without being told.
  bool stays;

  /// Whether it fired or was towed this turn. Those who fire back do so once
  /// in the turn of each opponent.
  bool fired;

  /// From 0, exhausted, to at most 5, fresh.
  int readiness;

  /// Hit points taken from others so far.
  int xp;

  /// What it has begun on this field, and the turns spent on it. Kept if it
  /// is interrupted, but not if it leaves.
  Work? work;
  int worked;

  /// Null for everybody but satellites and missiles that were launched. They
  /// are far above the map and meet nobody else there.
  Flight? flight;

  /// Turns an oil field has spent on the next supply.
  int pumped;

  /// Whether an oil field supports units instead, as there are too many.
  bool relieves;

  /// The own city an oil field sends its supplies to, null for the nearest.
  int? supplyRoute;

  /// The ship it goes on escorting at the end of the turn. Only set while the
  /// player decides what it does in between.
  int? guards;

  bool get isDugIn => order is DigIn;

  /// The same unit after it has become a [type].
  Unit changedTo(UnitType type, {required int movesLeft, int? hp}) => Unit(
    id: id,
    owner: owner,
    type: type,
    pos: pos,
    hp: hp ?? this.hp,
    movesLeft: movesLeft,
    readiness: readiness,
    xp: xp,
    guards: switch (order) {
      Escort(:final ship) => ship,
      _ => guards,
    },
  );

  Unit clone() => Unit(
    id: id,
    owner: owner,
    type: type,
    pos: pos,
    hp: hp,
    movesLeft: movesLeft,
    fuel: fuel,
    host: host,
    order: order,
    stays: stays,
    fired: fired,
    readiness: readiness,
    xp: xp,
    work: work,
    worked: worked,
    flight: flight,
    pumped: pumped,
    relieves: relieves,
    supplyRoute: supplyRoute,
    guards: guards,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'owner': owner,
    'type': type.name,
    'pos': pos,
    'hp': hp,
    'moves': movesLeft,
    'fuel': ?fuel,
    'host': ?host,
    'order': ?order?.toJson(),
    if (stays) 'stays': true,
    if (fired) 'fired': true,
    if (readiness != RuleSet.startReadiness) 'readiness': readiness,
    if (xp > 0) 'xp': xp,
    if (work case final w?) ...{'work': w.name, 'worked': worked},
    'flight': ?flight?.name,
    if (pumped > 0) 'pumped': pumped,
    if (relieves) 'relieves': true,
    'supplyTo': ?supplyRoute,
    'guards': ?guards,
  };
}

/// What a city built before its owner chose something else this turn.
typedef FormerProduction = ({
  UnitType type,
  int progress,
  bool repeat,
  int drain,
});

/// A city. Its position is also its identity.
class City {
  City({
    required this.pos,
    this.owner,
    this.production,
    this.progress = 0,
    this.repeat = false,
    this.rallyPoint,
    this.keeps = false,
    this.airRoute,
    this.former,
    this.efficiency = RuleSet.fullCity,
    this.specialty,
    this.drain = 100,
    this.resting = false,
    this.supply = 0,
    this.scrap = 0,
    this.saves = false,
    this.supplyRoute,
    this.encircled = 0,
  });

  City.fromJson(Map<String, dynamic> j)
    : pos = j['pos'] as int,
      owner = j['owner'] as int?,
      production = switch (j['production']) {
        null => null,
        final t => UnitType.values.byName(t as String),
      },
      progress = j['progress'] as int,
      repeat = j['repeat'] as bool,
      rallyPoint = j['rally'] as int?,
      keeps = j['keeps'] as bool? ?? false,
      airRoute = j['airRoute'] as int?,
      former = switch (j['former']) {
        {
          'type': final String type,
          'progress': final int progress,
          'repeat': final bool repeat,
        } =>
          (
            type: UnitType.values.byName(type),
            progress: progress,
            repeat: repeat,
            drain:
                (j['former'] as Map<String, dynamic>)['drain'] as int? ?? 100,
          ),
        _ => null,
      },
      efficiency = j['efficiency'] as int? ?? RuleSet.fullCity,
      specialty = switch (j['specialty']) {
        null => null,
        final t => UnitType.values.byName(t as String),
      },
      drain = j['drain'] as int? ?? 100,
      resting = j['resting'] as bool? ?? false,
      supply = j['supply'] as int? ?? 0,
      scrap = j['scrap'] as int? ?? 0,
      saves = j['saves'] as bool? ?? false,
      supplyRoute = j['supplyTo'] as int?,
      encircled = j['encircled'] as int? ?? 0;

  final int pos;

  /// Null for a neutral city.
  int? owner;
  UnitType? production;

  /// Turns already spent on the current unit.
  int progress;

  /// Whether the current production follows a unit of the same type.
  bool repeat;
  int? rallyPoint;

  /// Whether new units stay here although there are rally areas.
  bool keeps;

  /// The own city where fighters built or landing here fly on to.
  int? airRoute;

  /// Restored if the owner returns to it before the turn ends.
  FormerProduction? former;

  /// How well it builds in percent, always 100 in simple rules.
  int efficiency;

  /// The type it builds faster than all others.
  final UnitType? specialty;

  /// How much longer the current unit takes because there were too many when it
  /// was begun, in percent. Becomes less if there are fewer.
  int drain;

  /// Whether it builds nothing on purpose, so that nobody has to be asked.
  bool resting;

  /// Supplies stored here. Each saves a turn of building, or supports as many
  /// units for a turn as a city that builds nothing.
  int supply;

  /// What is left of disbanded units, not yet enough for a supply.
  int scrap;

  /// Whether the supplies are kept for when there are too many units.
  bool saves;

  /// The own city all supplies are sent on to.
  int? supplyRoute;

  /// Turns it has been cut off, in rules with sieges. Only ever for capitals.
  int encircled;

  /// Whether it waits for a decision.
  bool get isIdle => production == null && !resting;

  /// Whether [type] would follow a unit of the same type.
  bool repeats(UnitType type) =>
      type == production ? repeat : type == former?.type && former!.repeat;

  /// Turns until a unit of [type] is finished if the city builds it from now on.
  /// [owner] is the efficiency of its owner in production, [drain] what counts
  /// for units begun now.
  int turnsLeft(
    RuleSet rules,
    UnitType type, {
    int owner = Efficiency.normal,
    int drain = 100,
  }) {
    final done = type == production
        ? progress
        : type == former?.type
        ? former!.progress
        : 0;
    final time = rules.buildTime(
      type,
      repeat: repeats(type),
      production: owner,
      city: efficiency,
      specialty: specialty,
      drain: type == production
          ? this.drain
          : type == former?.type
          ? former!.drain
          : drain,
    );
    // Shorter times than when the city began may already have passed.
    return time > done ? time - done : 1;
  }

  City clone() => City(
    pos: pos,
    owner: owner,
    production: production,
    progress: progress,
    repeat: repeat,
    rallyPoint: rallyPoint,
    keeps: keeps,
    airRoute: airRoute,
    former: former,
    efficiency: efficiency,
    specialty: specialty,
    drain: drain,
    resting: resting,
    supply: supply,
    scrap: scrap,
    saves: saves,
    supplyRoute: supplyRoute,
    encircled: encircled,
  );

  Map<String, dynamic> toJson() => {
    'pos': pos,
    'owner': ?owner,
    'production': ?production?.name,
    'progress': progress,
    'repeat': repeat,
    'rally': ?rallyPoint,
    if (keeps) 'keeps': true,
    'airRoute': ?airRoute,
    if (former case final f?)
      'former': {
        'type': f.type.name,
        'progress': f.progress,
        'repeat': f.repeat,
        if (f.drain != 100) 'drain': f.drain,
      },
    if (efficiency != RuleSet.fullCity) 'efficiency': efficiency,
    'specialty': ?specialty?.name,
    if (drain != 100) 'drain': drain,
    if (resting) 'resting': true,
    if (supply > 0) 'supply': supply,
    if (scrap > 0) 'scrap': scrap,
    if (saves) 'saves': true,
    'supplyTo': ?supplyRoute,
    if (encircled > 0) 'encircled': encircled,
  };
}

/// How many units the [cities] of a player can support, as if the one at
/// [building] was building something. Each [relief], an oil field or a supply,
/// counts like a city that builds nothing.
int freeUnitsOf(
  RuleSet rules,
  Iterable<City> cities, {
  int? building,
  int relief = 0,
}) {
  var busy = 0, resting = 0;
  for (final c in cities) {
    c.production != null || c.pos == building ? busy++ : resting++;
  }
  return rules.freeUnits(building: busy, resting: resting + relief);
}

/// How long building takes with this many [units], in percent.
int drainOf(
  RuleSet rules,
  int units,
  Iterable<City> cities, {
  int? building,
  int relief = 0,
}) {
  if (!rules.citiesDiffer) return 100;
  final free = freeUnitsOf(rules, cities, building: building, relief: relief);
  if (units <= free) return 100;
  final drain = units * 100 ~/ free;
  return drain > 300 ? 300 : drain;
}

/// The one of [cities] closest to [pos], the first of several.
int? nearestOf(Grid grid, int pos, Iterable<int> cities) {
  int? best;
  for (final c in cities) {
    if (best == null) {
      best = c;
      continue;
    }
    final d = grid.distance(c, pos) - grid.distance(best, pos);
    if (d < 0 || d == 0 && c < best) best = c;
  }
  return best;
}

/// Supplies on their way to an own city.
class Delivery {
  const Delivery({
    required this.from,
    required this.to,
    required this.amount,
    required this.turn,
  });

  Delivery.fromJson(Map<String, dynamic> j)
    : from = j['from'] as int,
      to = j['to'] as int,
      amount = j['amount'] as int,
      turn = j['turn'] as int;

  final int from;
  final int to;
  final int amount;

  /// When they arrive.
  final int turn;

  Map<String, dynamic> toJson() => {
    'from': from,
    'to': to,
    'amount': amount,
    'turn': turn,
  };
}

/// The last thing a player knows about an enemy unit on a field.
class Sighting {
  const Sighting(
    this.owner,
    this.type,
    this.turn, {
    this.unit,
    this.dugIn = false,
    this.reentry = false,
  });

  Sighting.fromJson(Map<String, dynamic> j)
    : owner = j['owner'] as int,
      type = UnitType.values.byName(j['type'] as String),
      turn = j['turn'] as int,
      unit = j['unit'] as int?,
      dugIn = j['dugIn'] as bool? ?? false,
      reentry = j['reentry'] as bool? ?? false;

  final int owner;
  final UnitType type;
  final int turn;

  /// Which unit it was, so that it is not remembered in two places. Never part
  /// of a view: ids tell how much a player has built.
  final int? unit;

  /// Whether it was in a trench, which everybody can see.
  final bool dugIn;

  /// Whether it is a missile on its way down.
  final bool reentry;

  Sighting get withoutUnit =>
      Sighting(owner, type, turn, dugIn: dugIn, reentry: reentry);

  Map<String, dynamic> toJson() => {
    'owner': owner,
    'type': type.name,
    'turn': turn,
    if (unit != null) 'unit': unit,
    if (dugIn) 'dugIn': true,
    if (reentry) 'reentry': true,
  };
}

/// What a player's aircraft last saw being built in a foreign city.
class ScoutReport {
  const ScoutReport(this.production, this.turn);

  ScoutReport.fromJson(Map<String, dynamic> j)
    : production = switch (j['production']) {
        null => null,
        final t => UnitType.values.byName(t as String),
      },
      turn = j['turn'] as int;

  /// Null if the city built nothing.
  final UnitType? production;
  final int turn;

  Map<String, dynamic> toJson() => {
    'production': ?production?.name,
    'turn': turn,
  };
}

/// Whether [u] is on a ship, maybe inside of something else.
bool isAboardShip(RuleSet rules, Map<int, Unit> units, Unit u) {
  for (var h = units[u.host]; h != null; h = units[h.host]) {
    if (rules[h.type].domain == Domain.sea) return true;
  }
  return false;
}

/// Whether a computer has offered to give up. It only asks once.
enum Surrender { none, offered, refused }

class PlayerState {
  PlayerState({
    required this.explored,
    Map<int, Sighting>? sightings,
    Map<int, int?>? knownCities,
    Map<int, ScoutReport>? scouted,
    this.alive = true,
    this.nextUnit = 1,
    this.untilEvent = false,
    this.news = false,
    this.skipped = 0,
    this.losses = 0,
    this.record = const FightRecord(),
    this.autoCargo = true,
    this.surrender = Surrender.none,
    this.efficiency = const Efficiency(),
    Set<int>? roads,
    Set<int>? mines,
    Map<int, Sighting>? sky,
    this.deliveries = const [],
    this.areas = const [],
    this.capital,
  }) : roads = roads ?? {},
       mines = mines ?? {},
       sky = sky ?? {},
       sightings = sightings ?? {},
       knownCities = knownCities ?? {},
       scouted = scouted ?? {};

  /// Games from before 0.41.0 have no record yet, it begins in [turn].
  factory PlayerState.fromJson(Map<String, dynamic> j, {int turn = 1}) {
    final explored = j['explored'] as String;
    return PlayerState(
      explored: Uint8List.fromList([
        for (final c in explored.codeUnits) c == 0x31 ? 1 : 0,
      ]),
      sightings: {
        for (final e in j['sightings'] as List)
          (e as Map<String, dynamic>)['pos'] as int: Sighting.fromJson(e),
      },
      knownCities: {
        for (final e in j['cities'] as List)
          (e as Map<String, dynamic>)['pos'] as int: e['owner'] as int?,
      },
      scouted: {
        for (final e in j['scouted'] as List? ?? const [])
          (e as Map<String, dynamic>)['pos'] as int: ScoutReport.fromJson(e),
      },
      roads: {...(j['roads'] as List? ?? const []).cast<int>()},
      mines: {...(j['mines'] as List? ?? const []).cast<int>()},
      sky: {
        for (final e in j['sky'] as List? ?? const [])
          (e as Map<String, dynamic>)['pos'] as int: Sighting.fromJson(e),
      },
      deliveries: [
        for (final e in j['deliveries'] as List? ?? const [])
          Delivery.fromJson(e as Map<String, dynamic>),
      ],
      areas: [
        for (final e in j['areas'] as List? ?? const [])
          RallyArea.fromJson(e as Map<String, dynamic>),
      ],
      capital: j['capital'] as int?,
      alive: j['alive'] as bool,
      nextUnit: j['nextUnit'] as int,
      untilEvent: j['untilEvent'] as bool? ?? false,
      news: j['news'] as bool? ?? false,
      skipped: j['skipped'] as int? ?? 0,
      losses: j['losses'] as int? ?? 0,
      record: switch (j['record']) {
        null => FightRecord(since: turn),
        final r => FightRecord.fromJson(r as Map<String, dynamic>),
      },
      autoCargo: j['autoCargo'] as bool? ?? true,
      surrender: Surrender.values.byName(j['surrender'] as String? ?? 'none'),
      efficiency: switch (j['efficiency']) {
        null => const Efficiency(),
        final e => Efficiency.fromJson(e as Map<String, dynamic>),
      },
    );
  }

  /// 1 for every field seen so far.
  final Uint8List explored;

  /// The city that must not be lost, in rules with capitals.
  int? capital;
  final Map<int, Sighting> sightings;

  /// Position to last known owner; null means neutral.
  final Map<int, int?> knownCities;

  /// Foreign cities whose production is known, as long as they are not known
  /// to have changed hands.
  final Map<int, ScoutReport> scouted;

  /// Roads and mines as far as they are known.
  final Set<int> roads;
  final Set<int> mines;

  /// Enemy satellites and missiles in sight right now.
  final Map<int, Sighting> sky;

  /// Replaced as a whole, so clones can share it.
  List<Delivery> deliveries;

  /// Where new units gather, by [RallyArea.id]. Replaced as a whole as well.
  List<RallyArea> areas;
  bool alive;
  int nextUnit;

  /// Whether the player wants no turn until something happens.
  bool untilEvent;

  /// Whether something worth knowing happened since the player ended a turn.
  bool news;

  /// Turns in a row that were played without the player.
  int skipped;

  /// Units lost so far, without those disbanded or used up for a city.
  int losses;

  /// Fights won and lost.
  FightRecord record;

  /// Whether transports load and unload by themselves in own cities.
  bool autoCargo;

  Surrender surrender;

  final Efficiency efficiency;

  PlayerState clone() => PlayerState(
    capital: capital,
    explored: Uint8List.fromList(explored),
    sightings: {...sightings},
    knownCities: {...knownCities},
    scouted: {...scouted},
    roads: {...roads},
    mines: {...mines},
    sky: {...sky},
    deliveries: deliveries,
    areas: areas,
    alive: alive,
    nextUnit: nextUnit,
    untilEvent: untilEvent,
    news: news,
    skipped: skipped,
    losses: losses,
    record: record,
    autoCargo: autoCargo,
    surrender: surrender,
    efficiency: efficiency,
  );

  // Lists instead of objects with positions as keys: JavaScript would sort
  // such keys and so change the order.
  Map<String, dynamic> toJson() => {
    'explored': explored.join(),
    'sightings': [
      for (final e in sightings.entries) {'pos': e.key, ...e.value.toJson()},
    ],
    'cities': [
      for (final e in knownCities.entries) {'pos': e.key, 'owner': e.value},
    ],
    if (scouted.isNotEmpty)
      'scouted': [
        for (final e in scouted.entries) {'pos': e.key, ...e.value.toJson()},
      ],
    if (roads.isNotEmpty) 'roads': [...roads],
    if (mines.isNotEmpty) 'mines': [...mines],
    if (sky.isNotEmpty)
      'sky': [
        for (final e in sky.entries) {'pos': e.key, ...e.value.toJson()},
      ],
    if (deliveries.isNotEmpty)
      'deliveries': [for (final d in deliveries) d.toJson()],
    if (areas.isNotEmpty) 'areas': [for (final a in areas) a.toJson()],
    'alive': alive,
    if (capital != null) 'capital': capital,
    'nextUnit': nextUnit,
    'untilEvent': untilEvent,
    'news': news,
    'skipped': skipped,
    'losses': losses,
    'record': record.toJson(),
    if (!autoCargo) 'autoCargo': false,
    if (surrender != Surrender.none) 'surrender': surrender.name,
    if (!efficiency.isNormal) 'efficiency': efficiency.toJson(),
  };
}

/// What everybody may see of the map.
enum Sight {
  /// Only what is near own units and cities, or was once.
  fog,

  /// Land, sea and cities are known from the beginning, units are not.
  map,

  /// Everything but submarines, and what is inside of foreign cities.
  all,
}

/// The complete truth about a game, including everything hidden.
///
/// Treat it as immutable: only `applyCommand` creates new states. Interfaces
/// and computer players must use `viewFor` instead.
class GameState {
  GameState({
    required this.rules,
    required this.grid,
    required this.terrain,
    required this.cities,
    required this.units,
    required this.players,
    required this.rng,
    this.turn = 1,
    this.currentPlayer = 0,
    this.winner,
    this.skipIdle = false,
    this.sight = Sight.fog,
    this.ground = const [],
    this.history = const [],
    this.resources = const {},
    Set<int>? roads,
    Map<int, int>? mines,
    Map<int, int>? ruins,
  }) : roads = roads ?? {},
       mines = mines ?? {},
       ruins = ruins ?? {};

  factory GameState.fromJson(Map<String, dynamic> j) {
    if (j['format'] != formatVersion) {
      throw FormatException('Unsupported save format ${j['format']}');
    }
    final grid = Grid(j['width'] as int, j['height'] as int);
    final rules = RuleSet.byId(j['rules'] as String);
    final terrain = [
      for (final c in (j['terrain'] as String).codeUnits)
        c == 0x31 ? Terrain.land : Terrain.sea,
    ];
    final ground = [
      for (final c in (j['ground'] as String? ?? '').codeUnits)
        Ground.fromCode(c),
    ];
    // Games from before 0.31.0 know no deep water yet.
    if (rules.depths && ground.isNotEmpty) addDepths(grid, terrain, ground);
    final state = GameState(
      rules: rules,
      grid: grid,
      terrain: terrain,
      cities: {
        for (final c in j['cities'] as List)
          (c as Map<String, dynamic>)['pos'] as int: City.fromJson(c),
      },
      units: {
        for (final u in j['units'] as List)
          (u as Map<String, dynamic>)['id'] as int: Unit.fromJson(u),
      },
      players: [
        for (final p in j['players'] as List)
          PlayerState.fromJson(
            p as Map<String, dynamic>,
            turn: j['turn'] as int,
          ),
      ],
      rng: Rng.fromJson(j['rng'] as List),
      turn: j['turn'] as int,
      currentPlayer: j['current'] as int,
      winner: j['winner'] as int?,
      skipIdle: j['skipIdle'] as bool? ?? true,
      sight: Sight.values.byName(j['sight'] as String? ?? Sight.fog.name),
      ground: ground,
      resources: {...(j['resources'] as List? ?? const []).cast<int>()},
      roads: {...(j['roads'] as List? ?? const []).cast<int>()},
      mines: {
        for (final m in j['mines'] as List? ?? const [])
          (m as List)[0] as int: m[1] as int,
      },
      ruins: {
        for (final m in j['ruins'] as List? ?? const [])
          (m as List)[0] as int: m[1] as int,
      },
      // Missing in games from before 0.17.0.
      history: [
        for (final f in j['history'] as List? ?? const [])
          Frame.fromJson(f as Map<String, dynamic>),
      ],
    );
    if (j['rules'] == 'standard-1') {
      // Damage did not slow ships down before.
      for (final u in state.units.values) {
        final lost = state.statsOf(u).speed - state.speedOf(u);
        u.movesLeft = u.movesLeft > lost ? u.movesLeft - lost : 0;
      }
    }
    return state;
  }

  static const formatVersion = 1;
  static const maxPlayers = 4;

  final RuleSet rules;
  final Grid grid;
  final List<Terrain> terrain;
  final Map<int, City> cities;
  final Map<int, Unit> units;
  final List<PlayerState> players;
  final Rng rng;

  /// Whether turns are skipped while a player has no units to command.
  final bool skipIdle;
  final Sight sight;

  /// What the land is like, for every field. Empty if it does not matter.
  /// Replaced as a whole when it changes, so clones can share it.
  List<Ground> ground;

  /// Fields where an oil field can be built. Never change.
  final Set<int> resources;

  bool hasResource(int pos) =>
      resources.contains(pos) && groundAt(pos) != Ground.waste;

  /// Fields with a road. Cities need none.
  final Set<int> roads;

  /// How often the mine on a field can still go off. Mines belong to nobody.
  final Map<int, int> mines;

  /// Cities that no longer exist, with their place among [allCities].
  final Map<int, int> ruins;

  /// The positions of all cities there ever were, always in the same order.
  List<int> get allCities {
    final all = [...cities.keys];
    final gone = ruins.entries.toList()..sort((a, b) => a.value - b.value);
    for (final e in gone) {
      all.insert(e.value, e.key);
    }
    return all;
  }

  Ground groundAt(int pos) => ground.isEmpty ? Ground.clear : ground[pos];
  int turn;
  int currentPlayer;
  int? winner;

  /// One frame per round so far. Replaced as a whole, so clones can share it.
  List<Frame> history;

  GameState clone() => GameState(
    rules: rules,
    grid: grid,
    terrain: terrain,
    cities: {for (final e in cities.entries) e.key: e.value.clone()},
    units: {for (final e in units.entries) e.key: e.value.clone()},
    players: [for (final p in players) p.clone()],
    rng: rng.clone(),
    turn: turn,
    currentPlayer: currentPlayer,
    winner: winner,
    skipIdle: skipIdle,
    sight: sight,
    ground: ground,
    history: history,
    resources: resources,
    roads: {...roads},
    mines: {...mines},
    ruins: {...ruins},
  );

  /// Servers keep the history apart from the rest.
  Map<String, dynamic> toJson({bool withHistory = true}) => {
    'format': formatVersion,
    'rules': rules.id,
    'width': grid.width,
    'height': grid.height,
    'terrain': [for (final t in terrain) t == Terrain.land ? '1' : '0'].join(),
    'cities': [for (final c in cities.values) c.toJson()],
    'units': [for (final u in units.values) u.toJson()],
    'players': [for (final p in players) p.toJson()],
    'rng': rng.toJson(),
    'turn': turn,
    'current': currentPlayer,
    'winner': winner,
    'skipIdle': skipIdle,
    if (sight != Sight.fog) 'sight': sight.name,
    if (ground.isNotEmpty) 'ground': groundToText(ground),
    if (resources.isNotEmpty) 'resources': [...resources],
    if (roads.isNotEmpty) 'roads': [...roads],
    if (mines.isNotEmpty)
      'mines': [
        for (final m in mines.entries) [m.key, m.value],
      ],
    if (ruins.isNotEmpty)
      'ruins': [
        for (final m in ruins.entries) [m.key, m.value],
      ],
    if (withHistory && history.isNotEmpty)
      'history': [for (final f in history) f.toJson()],
  };

  UnitStats statsOf(Unit unit) => rules[unit.type];

  Iterable<Unit> unitsOf(int player) =>
      units.values.where((u) => u.owner == player);

  /// Whether [player] notices a unit of [type] at [pos].
  bool notices(int player, UnitType type, int pos, {bool near = false}) =>
      !rules[type].deep &&
      sees(
        player,
        pos,
        hidden: isHidden(type, pos),
        stealth: rules[type].stealth,
        air: rules[type].domain == Domain.air,
        near: near,
      );

  /// Whether a unit of [type] can only be seen from next to it at [pos].
  bool isHidden(UnitType type, int pos) =>
      rules.hidesInWoods &&
      rules[type].domain == Domain.land &&
      !rules[type].isBuilding &&
      groundAt(pos) == Ground.forest;

  /// Whether an aircraft stands on open ground, where it needs no fuel.
  bool isLanded(Unit u) =>
      u.host == null &&
      statsOf(u).landsOutside &&
      !cities.containsKey(u.pos) &&
      rules.canLandOn(u.type, terrain[u.pos], groundAt(u.pos));

  /// Units on a field, without those carried by a ship or in orbit.
  Iterable<Unit> unitsAt(int pos) => units.values.where(
    (u) => u.pos == pos && u.host == null && u.flight == null,
  );

  /// Whoever is above a field in orbit or on the way down.
  Unit? skyAt(int pos) =>
      units.values.where((u) => u.pos == pos && u.flight != null).firstOrNull;

  /// What is around the capital at [pos], and who holds it.
  SiegeRing ringAround(int pos) {
    final owner = cities[pos]!.owner;
    return SiegeRing(
      grid,
      pos,
      isPlace: (p) =>
          terrain[p] == Terrain.land &&
          rules.moveCost(UnitType.army, groundAt(p)) != null,
      hasBesieger: (p) =>
          unitsAt(p).any((u) => u.owner != owner && rules.besieges(u.type)),
      hasRelief: (p) =>
          cities[p]?.owner == owner && cities.containsKey(p) ||
          unitsAt(
            p,
          ).any((u) => u.owner == owner && rules.relieves(u.type, terrain[p])),
    );
  }

  Iterable<Unit> cargoOf(Unit host) =>
      units.values.where((u) => u.host == host.id);

  int speedOf(Unit unit) => rules.speed(unit.type, unit.hp);

  int capacityOf(Unit host) => rules.capacity(host.type, host.hp);

  /// Room taken up on [host], also by what its guests carry.
  int loadOf(Unit host) =>
      cargoOf(host).fold(0, (sum, u) => sum + statsOf(u).weight + loadOf(u));

  /// Fields where [player] has an enemy in sight right now.
  Set<int> contactsOf(int player) => {
    for (final e in players[player].sightings.entries)
      if (notices(player, e.value.type, e.key)) e.key,
  };

  bool canHost(Unit host, Unit guest) =>
      host.owner == guest.owner &&
      guest.flight == null &&
      rules.canCarry(host.type, guest.type) &&
      cargoOf(host).length < (statsOf(host).maxGuests ?? 1 << 30) &&
      loadOf(host) + statsOf(guest).weight + loadOf(guest) <= capacityOf(host);

  bool isCoastal(int pos) =>
      grid.neighbors(pos).any((n) => terrain[n] == Terrain.sea);

  /// How far [u] sees. Satellites only see from above, missiles never.
  int sightOf(Unit u) => statsOf(u).domain != Domain.orbit
      ? statsOf(u).sight + (_standsHigh(u) ? 1 : 0)
      : u.flight == Flight.orbit && !statsOf(u).explodes
      ? statsOf(u).sight
      : -1;

  bool _standsHigh(Unit u) =>
      rules.seesFromHills &&
      u.host == null &&
      rules.canStandHigh(u.type, groundAt(u.pos));

  /// Whether [player] notices something in orbit above [pos].
  bool seesOrbit(int player, int pos, {bool near = false}) {
    if (sight == Sight.all && !near) return true;
    return cities.values.any(
          (c) =>
              c.owner == player &&
              grid.distance(c.pos, pos) <= RuleSet.cityOrbitSight,
        ) ||
        units.values.any(
          (u) =>
              u.owner == player &&
              statsOf(u).orbitSight > 0 &&
              (statsOf(u).domain != Domain.orbit || u.flight == Flight.orbit) &&
              grid.distance(u.pos, pos) <= statsOf(u).orbitSight,
        );
  }

  /// Whether [player] notices [u] when it is at [pos].
  bool spots(int player, Unit u, int pos, {bool near = false}) =>
      u.flight == Flight.orbit
      ? seesOrbit(player, pos, near: near)
      : notices(player, u.type, pos, near: near);

  /// Whether [player] currently sees [pos], or a stealthy unit or an aircraft
  /// there. With
  /// [near], own units or cities have to be there, whatever [sight] says.
  bool sees(
    int player,
    int pos, {
    bool stealth = false,
    bool air = false,
    bool near = false,
    bool hidden = false,
  }) {
    if (sight == Sight.all && !stealth && !near) return true;
    for (final c in cities.values) {
      if (c.owner == player &&
          grid.distance(c.pos, pos) <=
              (stealth || hidden ? 1 : rules.citySight)) {
        return true;
      }
    }
    for (final u in units.values) {
      if (u.owner != player) continue;
      final stats = statsOf(u);
      if (stealth && !stats.detectsStealth) continue;
      if (air && !stats.seesAircraft) continue;
      final sight = sightOf(u);
      if (grid.distance(u.pos, pos) <= (hidden ? min(1, sight) : sight)) {
        return true;
      }
    }
    return false;
  }

  /// Bits of [visionOf].
  static const seesField = 1, seesStealth = 2, seesAir = 4, seesHidden = 8;

  /// What [player] currently sees: for every field 0 for nothing, or
  /// [seesField], with [seesStealth] and [seesAir] if stealthy units and
  /// aircraft would be noticed as well, and [seesHidden] right next to somebody.
  Uint8List visionOf(int player, {bool near = false}) {
    final vision = Uint8List(grid.size);
    if (sight == Sight.all && !near) {
      vision.fillRange(0, grid.size, seesField | seesAir | seesHidden);
    }
    void look(int pos, int radius, int level) {
      final px = grid.x(pos), py = grid.y(pos);
      for (var y = py - radius; y <= py + radius; y++) {
        if (y < 0 || y >= grid.height) continue;
        for (var x = px - radius; x <= px + radius; x++) {
          if (x >= 0 && x < grid.width) vision[grid.at(x, y)] |= level;
        }
      }
    }

    for (final c in cities.values) {
      if (c.owner != player) continue;
      look(c.pos, rules.citySight, seesField | seesAir);
      // Submarines are only noticed right next to it.
      look(c.pos, 1, seesField | seesStealth | seesHidden);
    }
    for (final u in units.values) {
      if (u.owner != player) continue;
      final stats = statsOf(u);
      look(
        u.pos,
        sightOf(u),
        seesField |
            (stats.detectsStealth ? seesStealth : 0) |
            (stats.seesAircraft ? seesAir : 0),
      );
      if (rules.hidesInWoods) {
        look(u.pos, min(1, sightOf(u)), seesField | seesHidden);
      }
    }
    return vision;
  }
}
