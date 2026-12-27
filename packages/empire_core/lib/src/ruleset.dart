import 'ground.dart';

enum Terrain { sea, land }

enum Domain { land, sea, air }

enum UnitType {
  army,
  fighter,
  destroyer,
  submarine,
  transport,
  cruiser,
  carrier,
  battleship,
  tank,
  bomber,

  /// Built from troops on the spot, not in a city.
  airbase,
}

/// How well a player builds and fights, in percent. Original handicap: 50 is
/// normal, 100 builds in half the time.
class Efficiency {
  const Efficiency({this.production = normal, this.combat = normal});

  Efficiency.fromJson(Map<String, dynamic> j)
    : production = j['production'] as int,
      combat = j['combat'] as int;

  static const min = 25, normal = 50, max = 100;

  final int production;
  final int combat;

  bool get isNormal => production == normal && combat == normal;
  bool get isValid =>
      production >= min && production <= max && combat >= min && combat <= max;

  Map<String, dynamic> toJson() => {'production': production, 'combat': combat};
}

class UnitStats {
  const UnitStats({
    required this.domain,
    required this.buildTime,
    required this.speed,
    required this.hp,
    required this.damage,
    this.sight = 1,
    this.attack = 100,
    this.defense = 100,
    this.shelledDefense,
    this.fuel,
    this.hosts = const {},
    this.capacity = 0,
    this.stealth = false,
    this.detectsStealth = false,
    this.attacksLand = false,
    this.capturesCities = false,
    this.bombsCities = false,
    this.wrecksCities = false,
    this.scoutsCities = false,
    this.wheels = false,
    this.weight = 1,
    this.dogfights = false,
    this.canSettle = false,
  });

  final Domain domain;

  /// Turns for the first unit of this type in a city.
  final int buildTime;
  final int speed;
  final int hp;
  final int damage;
  final int sight;

  /// Share of the owner's combat efficiency this unit fights with, in percent.
  final int attack;
  final int defense;

  /// Like [defense] while a ship bombards it, if that is different.
  final int? shelledDefense;

  /// Turns a unit can stay in the air, or null if it needs no fuel.
  final int? fuel;

  /// The unit types this unit can carry.
  final Set<UnitType> hosts;

  /// Room for them. Everybody takes up as much as their [weight].
  final int capacity;
  final int weight;

  /// Whether it is good at fighting other aircraft.
  final bool dogfights;

  /// Whether an air base can be made of it.
  final bool canSettle;

  /// Only seen by cities and units that detect stealth.
  final bool stealth;
  final bool detectsStealth;

  /// Whether a ship may attack land units.
  final bool attacksLand;
  final bool capturesCities;
  final bool bombsCities;

  /// Whether its bombs do lasting damage to a city.
  final bool wrecksCities;

  /// Whether it sees what a foreign city next to it builds.
  final bool scoutsCities;

  /// Whether it is slow or stuck anywhere but on clear ground.
  final bool wheels;

  /// Fields an aircraft can fly with a full tank.
  int? get range => fuel == null ? null : fuel! * speed;
}

/// All adjustable numbers of the game. See docs/regelwerk.md.
class RuleSet {
  const RuleSet({
    required this.id,
    required this.units,
    this.citySight = 1,
    this.hitChance = 50,
    this.shipVersusAirHitChance = 33,
    this.captureChance = 50,
    this.bombChance = 50,
    this.bombHitsUnitChance = 50,
    this.repairPerTurn = 1,
    this.fasterRepeats = true,
    this.explores = true,
    this.usesGround = false,
    this.coverHitChance = 33,
    this.clumsyHitChance = 33,
    this.citiesDiffer = false,
    this.damageWeakens = false,
    this.inProgress = false,
  });

  /// Stored in saved games. Change it whenever a rule changes.
  final String id;
  final Map<UnitType, UnitStats> units;
  final int citySight;

  // Chances in percent.
  final int hitChance;
  final int shipVersusAirHitChance;
  final int captureChance;
  final int bombChance;

  /// After a successful raid on a city with units: chance to destroy one of
  /// them instead of resetting production.
  final int bombHitsUnitChance;
  final int repairPerTurn;

  /// Whether a city builds the same type again in less time.
  final bool fasterRepeats;

  /// Whether the map is meant to be explored. Only a suggestion, see `Sight`.
  final bool explores;

  /// Whether it matters what land is like.
  final bool usesGround;

  /// Chance to hit somebody who finds cover, in percent.
  final int coverHitChance;

  /// Chance of slow aircraft to hit a fighter, in percent.
  final int clumsyHitChance;

  /// Whether cities differ in how fast they build, and too many units slow all
  /// of them down.
  final bool citiesDiffer;

  /// Whether units that are half destroyed fight worse, and tanks drive slower.
  final bool damageWeakens;

  /// Whether something is still missing. Such rules may change any time.
  final bool inProgress;

  /// All types that exist in these rules: troops, aircraft, then ships.
  Iterable<UnitType> get types => units.keys;
  bool has(UnitType type) => units.containsKey(type);

  /// What cities can build.
  Iterable<UnitType> get buildable => types.where((t) => t != UnitType.airbase);

  bool canCarry(UnitType host, UnitType guest) =>
      this[host].hosts.contains(guest);

  /// Whether it takes troops across the sea.
  bool carriesTroops(UnitType type) => canCarry(type, UnitType.army);

  /// Whether an air base can be built on this kind of land.
  bool canSettleOn(Ground ground) =>
      ground == Ground.clear || ground == Ground.desert;

  UnitStats operator [](UnitType type) => units[type]!;

  /// Build time in turns; [repeat] if the city just built the same type.
  /// Twice the [production] efficiency halves it, rounded to whole turns.
  /// [city] is the efficiency of the city and [drain] how much longer building
  /// takes because of too many units, both in percent.
  int buildTime(
    UnitType type, {
    required bool repeat,
    int production = Efficiency.normal,
    int city = 100,
    UnitType? specialty,
    int drain = 100,
  }) {
    final first = this[type].buildTime;
    // A sixth less, rounded up: 30 instead of 35 turns for a cruiser.
    final time = repeat && fasterRepeats ? (first * 5 + 5) ~/ 6 : first;
    final skill = specialty == null
        ? 100
        : (specialty == type ? specialtyTime : otherTime);
    final turns = _divide(
      time * Efficiency.normal * skill * drain,
      production * city * 100,
    );
    return turns < 1 ? 1 : turns;
  }

  /// Build time of the type a city specializes in and of all others, in percent.
  static const specialtyTime = 75, otherTime = 125;

  /// Efficiency of cities in percent. It recovers by one per turn without
  /// production until [slowRecovery], then only every fourth turn.
  static const minCity = 20, fullCity = 100, slowRecovery = 103, maxCity = 120;

  /// What a bomb takes from the efficiency of a city.
  static const bombDamage = 10;

  /// What is left of the efficiency of a city when it is captured, in percent.
  static const capturedCity = 90;

  /// Units a player can have before building takes longer.
  int freeUnits({required int building, required int resting}) =>
      4 + 2 * building + 4 * resting;

  /// Rounds to the nearest whole number.
  static int _divide(int a, int b) => (2 * a + b) ~/ (2 * b);

  /// [chance] applies between equals. Someone twice as good as the opponent
  /// hits twice as often in proportion.
  static int _weigh(int chance, int mine, int theirs) {
    final hits = chance * mine;
    return _divide(100 * hits, hits + (100 - chance) * theirs);
  }

  /// How many units a ship with [hp] hit points left can carry. Damage reduces
  /// it proportionally.
  int capacity(UnitType type, int hp) {
    final stats = this[type];
    return stats.capacity * hp ~/ stats.hp;
  }

  /// Moves per turn. Ships that are half destroyed only make one.
  int speed(UnitType type, int hp) {
    final stats = this[type];
    return (stats.domain == Domain.sea || damageWeakens) && hp * 2 <= stats.hp
        ? 1
        : stats.speed;
  }

  /// What is left of the combat efficiency [combat] of its owner for a unit
  /// with [hp] hit points.
  int strength(UnitType type, int hp, int combat) =>
      damageWeakens && hp * 2 <= this[type].hp ? combat * 3 ~/ 4 : combat;

  bool canAttack(UnitType attacker, UnitType defender) =>
      switch (this[attacker].domain) {
        Domain.sea =>
          this[defender].domain != Domain.land || this[attacker].attacksLand,
        Domain.land => !this[defender].stealth,
        Domain.air => true,
      };

  /// Chance that the attacker and not the defender scores the next hit.
  /// [attack] and [defense] are the combat efficiencies of the two players.
  /// [ground] is what the defender stands on.
  int hitChanceFor(
    UnitType attacker,
    UnitType defender, {
    int attack = Efficiency.normal,
    int defense = Efficiency.normal,
    Ground ground = Ground.clear,
  }) => _weigh(
    this[attacker].domain == Domain.sea && this[defender].domain == Domain.air
        ? shipVersusAirHitChance
        : hasCover(attacker, defender, ground)
        ? coverHitChance
        : _outflies(defender, attacker)
        ? clumsyHitChance
        : _outflies(attacker, defender)
        ? 100 - clumsyHitChance
        : hitChance,
    attack * this[attacker].attack,
    defense * _defense(attacker, defender),
  );

  /// Moves it takes [type] to enter land of this kind, null if it cannot.
  int? moveCost(UnitType type, Ground ground) {
    final stats = this[type];
    if (!usesGround || stats.domain != Domain.land) return 1;
    if (ground == Ground.peak) return null;
    if (!stats.wheels || ground == Ground.clear) return 1;
    return ground == Ground.swamp || ground == Ground.mountain ? null : 2;
  }

  /// Whether [ground] protects [defender] from [attacker].
  bool hasCover(UnitType attacker, UnitType defender, Ground ground) {
    if (!usesGround || this[defender].domain != Domain.land) return false;
    final high =
        ground == Ground.forest ||
        ground == Ground.mountain ||
        ground == Ground.peak;
    if (this[attacker].domain == Domain.air) {
      return high || ground == Ground.hills;
    }
    return this[attacker].wheels &&
        (high || ground == Ground.river || ground == Ground.swamp);
  }

  /// Fighters have the better of other aircraft.
  bool _outflies(UnitType a, UnitType b) =>
      this[a].dogfights && this[b].domain == Domain.air && !this[b].dogfights;

  int _defense(UnitType attacker, UnitType defender) {
    final stats = this[defender];
    final shelled = this[attacker].domain == Domain.sea;
    return shelled ? stats.shelledDefense ?? stats.defense : stats.defense;
  }

  // Only the efficiency of the attacker counts against a city.
  int captureChanceFor(int combat) =>
      _weigh(captureChance, combat, Efficiency.normal);

  /// Chance from 0 to 1 that [type] with [hp] takes a city. It goes on until
  /// it has hit once or is destroyed.
  double winCityChance(UnitType type, int hp, int combat) {
    final miss = 1 - captureChanceFor(strength(type, hp, combat)) / 100;
    var lost = 1.0;
    for (var i = 0; i < hp; i++) {
      lost *= miss;
    }
    return 1 - lost;
  }

  int bombChanceFor(int combat) =>
      _weigh(bombChance, combat, Efficiency.normal);

  /// Games with the rules from before 0.8.0 go on with the current ones.
  static RuleSet byId(String id) => switch (id) {
    'standard-2' || 'standard-1' => standard,
    'basic-1' => basic,
    'advanced-0' => advanced,
    _ => throw FormatException('Unknown rule set "$id"'),
  };

  /// From the simplest to the richest.
  static const all = [basic, standard, advanced];

  /// Those that will not change any more.
  static final finished = [...all.where((r) => !r.inProgress)];

  static const _army = UnitStats(
    domain: Domain.land,
    buildTime: 6,
    speed: 1,
    hp: 1,
    damage: 1,
    capturesCities: true,
    shelledDefense: 50,
  );
  static const _fighter = UnitStats(
    domain: Domain.air,
    buildTime: 12,
    speed: 5,
    hp: 1,
    damage: 1,
    fuel: 4,
    bombsCities: true,
    scoutsCities: true,
  );
  static const _destroyer = UnitStats(
    domain: Domain.sea,
    buildTime: 24,
    speed: 3,
    hp: 3,
    damage: 1,
    detectsStealth: true,
  );
  static const _submarine = UnitStats(
    domain: Domain.sea,
    buildTime: 24,
    speed: 2,
    hp: 2,
    damage: 3,
    defense: 50,
    stealth: true,
    detectsStealth: true,
  );
  static const _transport = UnitStats(
    domain: Domain.sea,
    buildTime: 30,
    speed: 2,
    hp: 3,
    damage: 1,
    attack: 50,
    defense: 50,
    hosts: {UnitType.army, UnitType.tank},
    capacity: 6,
  );
  static const _cruiser = UnitStats(
    domain: Domain.sea,
    buildTime: 35,
    speed: 2,
    hp: 8,
    damage: 2,
    detectsStealth: true,
    attacksLand: true,
  );
  static const _carrier = UnitStats(
    domain: Domain.sea,
    buildTime: 48,
    speed: 2,
    hp: 8,
    damage: 1,
    attack: 50,
    hosts: {UnitType.fighter},
    capacity: 8,
  );
  static const _battleship = UnitStats(
    domain: Domain.sea,
    buildTime: 60,
    speed: 2,
    hp: 12,
    damage: 3,
    attacksLand: true,
  );

  /// Few units, nothing to explore: for getting to know the game.
  static const basic = RuleSet(
    id: 'basic-1',
    fasterRepeats: false,
    explores: false,
    units: {
      UnitType.army: _army,
      UnitType.destroyer: _destroyer,
      UnitType.transport: _transport,
      UnitType.cruiser: _cruiser,
      UnitType.battleship: _battleship,
    },
  );

  /// Called "Original" in the app.
  static const standard = RuleSet(
    id: 'standard-2',
    units: {
      UnitType.army: _army,
      UnitType.fighter: _fighter,
      UnitType.destroyer: _destroyer,
      UnitType.submarine: _submarine,
      UnitType.transport: _transport,
      UnitType.cruiser: _cruiser,
      UnitType.carrier: _carrier,
      UnitType.battleship: _battleship,
    },
  );

  /// Land is no longer all alike, nor are cities, and there are tanks, bombers
  /// and air bases.
  static const advanced = RuleSet(
    id: 'advanced-0',
    usesGround: true,
    citiesDiffer: true,
    damageWeakens: true,
    inProgress: true,
    units: {
      UnitType.army: UnitStats(
        domain: Domain.land,
        buildTime: 6,
        speed: 1,
        hp: 1,
        damage: 1,
        capturesCities: true,
        shelledDefense: 50,
        canSettle: true,
      ),
      UnitType.tank: UnitStats(
        domain: Domain.land,
        buildTime: 12,
        speed: 2,
        hp: 2,
        damage: 1,
        capturesCities: true,
        shelledDefense: 50,
        wheels: true,
        weight: 2,
        canSettle: true,
      ),
      UnitType.fighter: UnitStats(
        domain: Domain.air,
        buildTime: 12,
        speed: 6,
        hp: 1,
        damage: 1,
        fuel: 3,
        bombsCities: true,
        scoutsCities: true,
        dogfights: true,
      ),
      UnitType.bomber: UnitStats(
        domain: Domain.air,
        buildTime: 12,
        speed: 4,
        hp: 1,
        damage: 2,
        fuel: 6,
        bombsCities: true,
        wrecksCities: true,
        scoutsCities: true,
      ),
      UnitType.airbase: UnitStats(
        domain: Domain.land,
        buildTime: 6,
        speed: 0,
        hp: 1,
        damage: 1,
        hosts: {UnitType.fighter, UnitType.bomber},
        capacity: 99,
      ),
      UnitType.destroyer: _destroyer,
      UnitType.submarine: _submarine,
      UnitType.transport: _transport,
      UnitType.cruiser: _cruiser,
      UnitType.carrier: _carrier,
      UnitType.battleship: _battleship,
    },
  );
}
