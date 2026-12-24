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
    this.fuel,
    this.hosts,
    this.capacity = 0,
    this.stealth = false,
    this.detectsStealth = false,
    this.attacksLand = false,
    this.capturesCities = false,
    this.bombsCities = false,
    this.scoutsCities = false,
  });

  final Domain domain;

  /// Turns for the first unit of this type in a city.
  final int buildTime;
  final int speed;
  final int hp;
  final int damage;
  final int sight;

  /// Turns a unit can stay in the air, or null if it needs no fuel.
  final int? fuel;

  /// The unit type this unit can carry.
  final UnitType? hosts;
  final int capacity;

  /// Only seen by cities and units that detect stealth.
  final bool stealth;
  final bool detectsStealth;

  /// Whether a ship may attack land units.
  final bool attacksLand;
  final bool capturesCities;
  final bool bombsCities;

  /// Whether it sees what a foreign city next to it builds.
  final bool scoutsCities;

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

  UnitStats operator [](UnitType type) => units[type]!;

  /// Build time in turns; [repeat] if the city just built the same type.
  /// Twice the [production] efficiency halves it, rounded to whole turns.
  int buildTime(
    UnitType type, {
    required bool repeat,
    int production = Efficiency.normal,
  }) {
    final first = this[type].buildTime;
    final time = repeat ? first * 5 ~/ 6 : first;
    return _divide(time * Efficiency.normal, production);
  }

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

  bool canAttack(UnitType attacker, UnitType defender) =>
      this[attacker].domain != Domain.sea ||
      this[defender].domain != Domain.land ||
      this[attacker].attacksLand;

  /// Chance that the attacker and not the defender scores the next hit.
  /// [attack] and [defense] are the combat efficiencies of the two players.
  int hitChanceFor(
    UnitType attacker,
    UnitType defender, {
    int attack = Efficiency.normal,
    int defense = Efficiency.normal,
  }) => _weigh(
    this[attacker].domain == Domain.sea && this[defender].domain == Domain.air
        ? shipVersusAirHitChance
        : hitChance,
    attack,
    defense,
  );

  // Only the efficiency of the attacker counts against a city.
  int captureChanceFor(int combat) =>
      _weigh(captureChance, combat, Efficiency.normal);
  int bombChanceFor(int combat) =>
      _weigh(bombChance, combat, Efficiency.normal);

  static RuleSet byId(String id) => id == standard.id
      ? standard
      : throw FormatException('Unknown rule set "$id"');

  static const standard = RuleSet(
    id: 'standard-1',
    units: {
      UnitType.army: UnitStats(
        domain: Domain.land,
        buildTime: 6,
        speed: 1,
        hp: 1,
        damage: 1,
        capturesCities: true,
      ),
      UnitType.fighter: UnitStats(
        domain: Domain.air,
        buildTime: 12,
        speed: 5,
        hp: 1,
        damage: 1,
        fuel: 4,
        bombsCities: true,
        scoutsCities: true,
      ),
      UnitType.destroyer: UnitStats(
        domain: Domain.sea,
        buildTime: 24,
        speed: 3,
        hp: 3,
        damage: 1,
        detectsStealth: true,
      ),
      UnitType.submarine: UnitStats(
        domain: Domain.sea,
        buildTime: 24,
        speed: 2,
        hp: 2,
        damage: 3,
        stealth: true,
        detectsStealth: true,
      ),
      UnitType.transport: UnitStats(
        domain: Domain.sea,
        buildTime: 30,
        speed: 2,
        hp: 3,
        damage: 1,
        hosts: UnitType.army,
        capacity: 6,
      ),
      UnitType.cruiser: UnitStats(
        domain: Domain.sea,
        buildTime: 36,
        speed: 2,
        hp: 8,
        damage: 2,
        detectsStealth: true,
        attacksLand: true,
      ),
      UnitType.carrier: UnitStats(
        domain: Domain.sea,
        buildTime: 48,
        speed: 2,
        hp: 8,
        damage: 1,
        hosts: UnitType.fighter,
        capacity: 8,
      ),
      UnitType.battleship: UnitStats(
        domain: Domain.sea,
        buildTime: 60,
        speed: 2,
        hp: 12,
        damage: 3,
        attacksLand: true,
      ),
    },
  );
}
