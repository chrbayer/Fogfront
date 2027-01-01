import 'ground.dart';
import 'work.dart';

enum Terrain { sea, land }

enum Domain { land, sea, air, orbit }

/// Where satellites and missiles are once they were launched.
enum Flight {
  orbit,

  /// Back in the air, about to strike.
  reentry,
}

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
  lightArtillery,
  heavyArtillery,
  antiAir,
  truck,
  helicopter,
  airTransport,
  patrolBoat,

  /// Submarines change between these two and [submarine], in the middle.
  surfacedSub,
  deepSub,
  engineer,
  seaBee,
  port,
  fort,
  scoutSatellite,
  armedSatellite,
  shortMissile,
  longMissile,
  shortNuke,
  longNuke,

  /// Built on resources by engineers.
  oilfield,

  /// Not a unit at all, but what cities can build besides.
  supply,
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
    this.heavyGuns = false,
    this.seesAircraft = true,
    this.capturesCities = false,
    this.bombsCities = false,
    this.wrecksCities = false,
    this.scoutsCities = false,
    this.wheels = false,
    this.weight = 1,
    this.dogfights = false,
    this.canSettle = false,
    this.assaults = true,
    this.towed = false,
    this.fireRange = 0,
    this.fireDamage = 0,
    this.firesAt = const {},
    this.shellsCities = false,
    this.firesBack = false,
    this.maxGuests,
    this.landsOutside = false,
    this.shallow = false,
    this.deep = false,
    this.engineers = false,
    this.climbs = false,
    this.amphibious = false,
    this.repairsShips = false,
    this.shields = false,
    this.orbitSight = 0,
    this.launches = false,
    this.explodes = false,
    this.nuclear = false,
    this.goods = false,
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

  /// How many units it can carry whatever their weight, null for any number.
  final int? maxGuests;

  /// Whether an aircraft can also load and unload on open ground.
  final bool landsOutside;

  /// Whether a ship also goes up rivers, but is slow and weak on deep water.
  final bool shallow;

  /// Whether nobody ever sees it, and it needs deep water.
  final bool deep;

  /// Whether it builds roads and other things, and sees mines.
  final bool engineers;

  /// Whether no mountain is too steep for it.
  final bool climbs;

  /// Whether a ship also goes ashore where the land is flat.
  final bool amphibious;

  /// Whether a building repairs ships like a city.
  final bool repairsShips;

  /// How far it notices others in orbit, 0 for not at all.
  final int orbitSight;

  /// Whether satellites and missiles can take off from it.
  final bool launches;

  /// Whether it returns from orbit to strike, which destroys it as well.
  final bool explodes;

  /// Whether nothing is left where it strikes.
  final bool nuclear;

  /// Whether it is stored in the city instead of standing on the map.
  final bool goods;

  /// Whether nobody can take or destroy it before all its guests are beaten.
  final bool shields;

  /// Whether it is good at fighting other aircraft.
  final bool dogfights;

  /// Whether an air base can be made of it.
  final bool canSettle;

  /// Whether it can attack by moving onto a field.
  final bool assaults;

  /// Whether it cannot move alone, but be brought out of a city or a ship onto
  /// the field next to it, and back.
  final bool towed;

  /// Whether it can never do anything itself, like an air base.
  bool get isBuilding => speed == 0 && !towed && !goods;

  /// How many fields it can fire, 0 if not at all, and at what.
  final int fireRange;
  final int fireDamage;
  final Set<Domain> firesAt;
  final bool shellsCities;

  /// Whether it also fires when enemies move past in their own turn.
  final bool firesBack;

  /// Only seen by cities and units that detect stealth.
  final bool stealth;
  final bool detectsStealth;

  /// Whether a ship may attack land units.
  final bool attacksLand;

  /// Whether troops defend themselves worse against it, see [shelledDefense].
  final bool heavyGuns;

  /// Submarines under water do not notice what flies above them.
  final bool seesAircraft;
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

/// What can be added to the expert rules, each on its own.
enum RuleOption {
  airborne({UnitType.helicopter, UnitType.airTransport}),
  deepSea({UnitType.patrolBoat, UnitType.surfacedSub, UnitType.deepSub}),
  building({UnitType.engineer, UnitType.seaBee, UnitType.port, UnitType.fort}),
  missiles({
    UnitType.scoutSatellite,
    UnitType.armedSatellite,
    UnitType.shortMissile,
    UnitType.longMissile,
  }),
  nukes({UnitType.shortNuke, UnitType.longNuke}, needs: missiles),

  /// Resources on the map, oil fields and supplies.
  economy({UnitType.oilfield, UnitType.supply}, needs: building),

  /// Whoever loses the city they began in is out of the game.
  capital({}, early: true),

  /// Troops see further from hills and mountains.
  highGround({}),

  /// Troops in the woods are only seen from next to them.
  woodland({}),

  /// Walls protect a capital until it has been cut off for a while.
  siege({}, needs: capital, early: true);

  const RuleOption(this.units, {this.needs, this.early = false});

  /// Whether the original and the advanced rules can have it as well.
  final bool early;

  /// The option without which this one makes no sense.
  final RuleOption? needs;

  /// The units that only exist with it.
  final Set<UnitType> units;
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
    this.digsIn = false,
    this.tires = false,
    this.depths = false,
    this.builds = false,
    this.options = const {},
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

  /// Whether infantry can dig trenches.
  final bool digsIn;

  /// Whether fights make units tired and experienced.
  final bool tires;

  /// Whether the sea is shallow near land and deep elsewhere.
  final bool depths;

  /// Whether engineers change the map with roads, mines and buildings.
  final bool builds;

  /// What was added to the expert rules.
  final Set<RuleOption> options;

  /// All types that exist in these rules: troops, aircraft, then ships.
  Iterable<UnitType> get types => units.keys;
  bool has(UnitType type) => units.containsKey(type);

  /// Whether there are supplies, and resources to get them from.
  bool get hasEconomy => options.contains(RuleOption.economy);

  bool get hasCapitals => options.contains(RuleOption.capital);
  bool get hasSieges => options.contains(RuleOption.siege);

  /// Whether [type] helps to cut off a capital.
  bool besieges(UnitType type) =>
      this[type].domain == Domain.land && !this[type].isBuilding;

  /// Whether [type] keeps a field next to its capital open, on [terrain].
  /// Submarines bring nothing, and nobody could see them do it.
  bool relieves(UnitType type, Terrain terrain) =>
      !this[type].isBuilding &&
      !this[type].stealth &&
      this[type].domain == (terrain == Terrain.land ? Domain.land : Domain.sea);

  /// Turns without supplies until a capital starves.
  static const siegeTurns = 3;

  /// Troops it takes to cut off a capital, if there is land for as many.
  static const besiegers = 3;

  /// How the chances of whoever attacks a capital change, in percent points.
  /// [encircled] are the turns it has been cut off.
  static int siegeShift(int encircled) => encircled < siegeTurns ? -25 : 17;
  bool get seesFromHills => options.contains(RuleOption.highGround);
  bool get hidesInWoods => options.contains(RuleOption.woodland);

  /// What cities can build.
  Iterable<UnitType> get buildable => types.where(
    (t) =>
        !this[t].isBuilding &&
        t != UnitType.deepSub &&
        // It leaves the port on the surface and dives later.
        (t != UnitType.submarine || !has(UnitType.surfacedSub)),
  );

  static const _levels = [
    UnitType.surfacedSub,
    UnitType.submarine,
    UnitType.deepSub,
  ];

  /// What a submarine can become by rising, and by diving.
  ({UnitType? up, UnitType? down}) depthsOf(UnitType type) {
    final i = has(UnitType.surfacedSub) ? _levels.indexOf(type) : -1;
    return (
      up: i > 0 ? _levels[i - 1] : null,
      down: i >= 0 && i < 2 ? _levels[i + 1] : null,
    );
  }

  /// Whether its crew can go on without it, as an army.
  bool canAbandon(UnitType type) => digsIn && type == UnitType.tank;

  /// Turns [type] needs for [work] on such a field, null if it cannot do it.
  /// An oil field needs a [resource].
  int? workTime(
    UnitType type,
    Work work,
    Terrain terrain,
    Ground ground, {
    required bool resource,
  }) {
    if (!this[type].engineers || ground == Ground.waste) return null;
    final afloat = this[type].amphibious, sea = terrain == Terrain.sea;
    return switch (work) {
      Work.road when sea => afloat && ground != Ground.deep ? 8 : null,
      Work.road => switch (ground) {
        Ground.clear || Ground.desert => afloat ? 3 : 2,
        Ground.forest || Ground.hills => afloat ? null : 3,
        Ground.river || Ground.swamp => afloat ? 2 : 4,
        Ground.mountain => afloat ? null : 6,
        Ground.peak => afloat ? null : 12,
        Ground.deep || Ground.waste => null,
      },
      Work.mine || Work.clearMine => afloat ? 4 : 2,
      Work.airbase => !sea && !afloat && canSettleOn(ground) ? 9 : null,
      Work.port => switch (ground) {
        Ground.deep || Ground.hills || Ground.mountain || Ground.peak => null,
        _ => 12,
      },
      Work.fort => sea ? null : 12,
      Work.oilfield =>
        !resource || sea && (!afloat || ground == Ground.deep) ? null : 12,
    };
  }

  /// How often a mine goes off.
  static const mineCharges = 2;

  /// Whether mines go off under it.
  bool strikesMines(UnitType type) =>
      this[type].domain != Domain.air &&
      !this[type].deep &&
      !this[type].engineers &&
      !this[type].isBuilding;

  /// Whether others can get on and off where the unit is, outside of cities
  /// and air bases. From other aircraft they can only be dropped.
  bool canLandOn(UnitType type, Terrain? terrain, Ground ground) =>
      this[type].domain != Domain.air ||
      this[type].landsOutside && terrain == Terrain.land && canSettleOn(ground);

  bool canCarry(UnitType host, UnitType guest) =>
      this[host].hosts.contains(guest);

  /// Whether it takes troops across the sea.
  bool carriesTroops(UnitType type) => canCarry(type, UnitType.army);

  /// Whether an air base can be built on this kind of land.
  bool canSettleOn(Ground ground) =>
      ground == Ground.clear || ground == Ground.desert;

  /// Whether [type] has a wide view there.
  bool canStandHigh(UnitType type, Ground ground) =>
      this[type].domain == Domain.land &&
      (ground == Ground.hills || ground == Ground.mountain);

  /// Whether it can dig in: troops on foot.
  bool canDigIn(UnitType type) =>
      digsIn && this[type].capturesCities && !this[type].wheels;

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
    final time = repeat && fasterRepeats && !this[type].nuclear
        ? (first * 5 + 5) ~/ 6
        : first;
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
  static const specialtyTime = 80, otherTime = 110;

  /// Efficiency of cities in percent.
  static const minCity = 20, fullCity = 100, maxCity = 120;

  /// Turns without production until a city recovers by one percent.
  static int recoveryTime(int city) => city < 103
      ? 1
      : city < 115
      ? 2
      : 3;

  /// What a bomb takes from the efficiency of a city, in percent of it.
  static const bombDamage = 10, missileDamage = 20;

  /// Fields that supplies travel in a turn.
  static const supplySpeed = 4;

  /// Scrap that makes one supply.
  static const scrapPerSupply = 6;

  /// Scrap that is left of a unit if it is disbanded in a city.
  int scrapOf(UnitType type) {
    final scrap = this[type].buildTime ~/ 6;
    return scrap < 1 ? 1 : scrap;
  }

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
      this[attacker].assaults &&
      switch (this[attacker].domain) {
        Domain.sea =>
          this[defender].domain != Domain.land || this[attacker].attacksLand,
        Domain.land => !this[defender].stealth,
        Domain.air => !this[defender].deep,
        Domain.orbit => this[defender].domain == Domain.orbit,
      };

  /// Whether [attacker] gets at [defender] next to it on [to]. Troops with
  /// firm ground under their feet, be it the shore, a city or a road across the
  /// water, also attack ships and aircraft out there. [aboard] a ship, they
  /// only fight for places where they could get off: at sea, these are the
  /// roads and ports with other troops and buildings.
  bool canReach(
    UnitType attacker,
    UnitType defender, {
    required bool aboard,
    required Terrain to,
  }) =>
      this[attacker].domain != Domain.land ||
      to != Terrain.sea ||
      switch (this[defender].domain) {
        Domain.land => true,
        Domain.sea || Domain.air => !aboard,
        Domain.orbit => false,
      };

  /// Whether [shooter] can hit [target] from a distance.
  bool canFireAt(UnitType shooter, UnitType target) =>
      canAimAt(shooter, this[target].domain) && !this[target].stealth;

  bool canAimAt(UnitType shooter, Domain level) =>
      this[shooter].firesAt.contains(level);

  /// Whether [shooter] can hit a satellite or missile there. Those coming down
  /// are within reach of everybody who fires at aircraft.
  bool canFireAtFlight(UnitType shooter, Flight flight) =>
      canAimAt(shooter, Domain.orbit) ||
      flight == Flight.reentry && canAimAt(shooter, Domain.air);

  /// How far cities notice satellites and missiles in orbit.
  static const cityOrbitSight = 4;

  /// Chance that a nuclear missile goes off as intended.
  int nukeChanceFor(int combat) => _weigh(hitChance, combat, Efficiency.normal);

  static const startReadiness = 3;

  /// Damage that makes a unit proven and hardened.
  static const provenAt = 2, hardenedAt = 5;

  /// How rested a unit with this experience can be.
  static int maxReadiness(int xp) =>
      xp >= hardenedAt ? 5 : (xp >= provenAt ? 4 : startReadiness);

  /// What the readiness of both sides adds to the chance of the first one.
  int readinessShift(int mine, int theirs) => tires ? 3 * (mine - theirs) : 0;

  /// Chance that a shot of [shooter] hits. It goes on until one does not.
  int fireChanceFor(
    UnitType shooter,
    UnitType target, {
    int attack = Efficiency.normal,
    int defense = Efficiency.normal,
    Ground ground = Ground.clear,
    bool dugIn = false,
    int shift = 0,
  }) {
    final covered =
        this[shooter].domain == Domain.land &&
        this[target].domain == Domain.land &&
        (ground == Ground.forest ||
            ground == Ground.mountain ||
            ground == Ground.peak);
    return _shifted(
      _weigh(
        _protected(hitChance, covered: covered, dugIn: dugIn),
        attack * 100,
        defense * _defense(shooter, target, ground),
      ),
      shift,
    );
  }

  int _protected(int chance, {required bool covered, required bool dugIn}) =>
      covered && dugIn
      ? trenchInCoverHitChance
      : covered || dugIn
      ? coverHitChance
      : chance;

  static const trenchInCoverHitChance = 25;

  static int _shifted(int chance, int shift) =>
      shift == 0 ? chance : (chance + shift).clamp(5, 95);

  /// Chance that the attacker and not the defender scores the next hit.
  /// [attack] and [defense] are the combat efficiencies of the two players.
  /// [ground] is what the defender stands on, [dugIn] whether in a trench, and
  /// [shift] comes from [readinessShift].
  int hitChanceFor(
    UnitType attacker,
    UnitType defender, {
    int attack = Efficiency.normal,
    int defense = Efficiency.normal,
    Ground ground = Ground.clear,
    bool dugIn = false,
    int shift = 0,
  }) => _shifted(
    _weigh(
      this[attacker].domain == Domain.sea && this[defender].domain == Domain.air
          ? shipVersusAirHitChance
          : dugIn || hasCover(attacker, defender, ground)
          ? _protected(
              hitChance,
              covered: hasCover(attacker, defender, ground),
              dugIn: dugIn,
            )
          : _outflies(defender, attacker)
          ? clumsyHitChance
          : _outflies(attacker, defender)
          ? 100 - clumsyHitChance
          : hitChance,
      attack * this[attacker].attack,
      defense * _defense(attacker, defender, ground),
    ),
    shift,
  );

  /// Moves it takes [type] to enter land of this kind, null if it cannot.
  int? moveCost(UnitType type, Ground ground) {
    final stats = this[type];
    if (!usesGround || stats.domain != Domain.land) return 1;
    if (ground == Ground.waste) return null;
    if (ground == Ground.peak) return stats.climbs ? 1 : null;
    if (!stats.wheels || ground == Ground.clear) return 1;
    return ground == Ground.swamp || ground == Ground.mountain ? null : 2;
  }

  /// Moves it takes [type] to enter a field outside of cities, null if it
  /// cannot.
  int? enterCost(UnitType type, Terrain terrain, Ground ground) {
    final stats = this[type];
    if (ground == Ground.waste && stats.domain == Domain.sea) return null;
    return switch (stats.domain) {
      Domain.orbit => 1,
      Domain.air =>
        stats.landsOutside &&
                (ground == Ground.mountain || ground == Ground.peak)
            ? null
            : 1,
      Domain.land => terrain == Terrain.land ? moveCost(type, ground) : null,
      Domain.sea when terrain == Terrain.sea =>
        ground == Ground.deep
            ? (stats.shallow ? 2 : 1)
            : (stats.deep ? null : 1),
      Domain.sea when stats.amphibious => switch (ground) {
        Ground.clear || Ground.river || Ground.swamp => 1,
        _ => null,
      },
      Domain.sea =>
        stats.shallow && (ground == Ground.river || ground == Ground.swamp)
            ? 2
            : null,
    };
  }

  /// Whether not every field takes [type] one move.
  bool hasCosts(UnitType type) =>
      usesGround && (this[type].wheels || this[type].shallow);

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

  int _defense(UnitType attacker, UnitType defender, Ground ground) {
    final stats = this[defender];
    if (stats.shallow && ground == Ground.deep) return stats.defense ~/ 2;
    return this[attacker].heavyGuns
        ? stats.shelledDefense ?? stats.defense
        : stats.defense;
  }

  // Only the efficiency of the attacker counts against a city.
  /// [shift] comes from [siegeShift].
  int captureChanceFor(int combat, {int shift = 0}) =>
      _shifted(_weigh(captureChance, combat, Efficiency.normal), shift);

  /// Chance from 0 to 1 that [type] with [hp] takes a city. It goes on until
  /// it has hit once or is destroyed.
  /// [shift] comes from [siegeShift].
  double winCityChance(UnitType type, int hp, int combat, {int shift = 0}) {
    final miss =
        1 - captureChanceFor(strength(type, hp, combat), shift: shift) / 100;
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
    _standardCapitalId => _standardCapital,
    _advancedCapitalId => _advancedCapital,
    _standardSiegeId => _standardSiege,
    _advancedSiegeId => _advancedSiege,
    'standard-2' || 'standard-1' => standard,
    'basic-1' => basic,
    'advanced-1' || 'advanced-0' => advanced,
    // From before there were options.
    'expert-2' || 'expert-1' || 'expert-0' => expertWith(const {
      RuleOption.airborne,
      RuleOption.deepSea,
      RuleOption.building,
    }),
    _ => _expertById(id),
  };

  static const _expertId = 'expert-4';

  /// The same with a few other numbers.
  static const _oldExpertId = 'expert-3';

  static RuleSet _expertById(String id) {
    final [name, ...added] = id.split('+');
    final options = {
      for (final o in RuleOption.values)
        if (added.contains(o.name)) o,
    };
    if (name != _expertId && name != _oldExpertId ||
        options.length != added.length ||
        options.any((o) => o.needs != null && !options.contains(o.needs))) {
      throw FormatException('Unknown rule set "$id"');
    }
    return expertWith(options);
  }

  static final _experts = <int, RuleSet>{};

  /// The expert rules with these options. Always the same object for the same
  /// ones, so that rule sets can be compared. Whatever needs another option is
  /// left out without it.
  static RuleSet expertWith(Set<RuleOption> wanted) {
    final options = {
      for (final o in wanted)
        if (o.needs == null || wanted.contains(o.needs)) o,
    };
    if (options.length == fullExpert.options.length &&
        options.containsAll(fullExpert.options)) {
      return fullExpert;
    }
    var key = 0;
    for (final o in options) {
      key |= 1 << o.index;
    }
    return _experts[key] ??= _strip(options);
  }

  static RuleSet _strip(Set<RuleOption> options) {
    const all = fullExpert;
    final missing = {
      for (final o in RuleOption.values)
        if (!options.contains(o)) ...o.units,
    };
    return RuleSet(
      id: [
        _expertId,
        for (final o in RuleOption.values)
          if (options.contains(o)) o.name,
      ].join('+'),
      units: {
        for (final e in all.units.entries)
          if (!missing.contains(e.key)) e.key: e.value,
      },
      options: Set.unmodifiable(options),
      citySight: all.citySight,
      usesGround: all.usesGround,
      citiesDiffer: all.citiesDiffer,
      damageWeakens: all.damageWeakens,
      digsIn: all.digsIn,
      tires: all.tires,
      depths: options.contains(RuleOption.deepSea),
      builds: options.contains(RuleOption.building),
    );
  }

  /// What all expert games have in common.
  static final expert = expertWith(const {});

  static const _standardCapitalId = 'standard-2+capital';
  static const _advancedCapitalId = 'advanced-1+capital';
  static const _standardSiegeId = '$_standardCapitalId+siege';
  static const _advancedSiegeId = '$_advancedCapitalId+siege';
  static final _standardCapital = standard._withEarly(_standardCapitalId);
  static final _advancedCapital = advanced._withEarly(_advancedCapitalId);
  static final _standardSiege = standard._withEarly(
    _standardSiegeId,
    hasSieges: true,
  );
  static final _advancedSiege = advanced._withEarly(
    _advancedSiegeId,
    hasSieges: true,
  );

  /// Only for rules that have nothing else to choose from.
  RuleSet _withEarly(String id, {bool hasSieges = false}) => RuleSet(
    id: id,
    units: units,
    citySight: citySight,
    hitChance: hitChance,
    shipVersusAirHitChance: shipVersusAirHitChance,
    captureChance: captureChance,
    bombChance: bombChance,
    bombHitsUnitChance: bombHitsUnitChance,
    repairPerTurn: repairPerTurn,
    fasterRepeats: fasterRepeats,
    explores: explores,
    usesGround: usesGround,
    coverHitChance: coverHitChance,
    clumsyHitChance: clumsyHitChance,
    citiesDiffer: citiesDiffer,
    damageWeakens: damageWeakens,
    options: Set.unmodifiable({
      RuleOption.capital,
      if (hasSieges) RuleOption.siege,
    }),
  );

  /// The options that can be added to these rules.
  List<RuleOption> get possible => [
    for (final o in RuleOption.values)
      if (isExpert || o.early && plain != basic) o,
  ];

  /// The same rules with these options, as far as they are [possible].
  RuleSet withOptions(Set<RuleOption> wanted) {
    if (isExpert) return expertWith(wanted);
    final base = plain;
    if (!wanted.contains(RuleOption.capital) || base == basic) return base;
    final hasSieges = wanted.contains(RuleOption.siege);
    return base == standard
        ? (hasSieges ? _standardSiege : _standardCapital)
        : (hasSieges ? _advancedSiege : _advancedCapital);
  }

  /// Whether all options can be added.
  bool get isExpert => id.startsWith(_expertId);

  /// The rule set without its options.
  RuleSet get plain => isExpert
      ? expert
      : identical(this, _standardCapital) || identical(this, _standardSiege)
      ? standard
      : identical(this, _advancedCapital) || identical(this, _advancedSiege)
      ? advanced
      : this;

  /// From the simplest to the richest, without options.
  static final all = [basic, standard, advanced, expert];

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
    seesAircraft: false,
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
    buildTime: 36,
    speed: 2,
    hp: 8,
    damage: 2,
    detectsStealth: true,
    attacksLand: true,
    heavyGuns: true,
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
    heavyGuns: true,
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

  static const _troops = {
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
  };
  static const _aircraft = {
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
  };
  static const _advancedBase = {
    UnitType.airbase: UnitStats(
      domain: Domain.land,
      buildTime: 6,
      speed: 0,
      hp: 1,
      damage: 1,
      hosts: {UnitType.fighter, UnitType.bomber},
      capacity: 99,
    ),
  };

  /// Land is no longer all alike, nor are cities, and there are tanks, bombers
  /// and air bases.
  static const advanced = RuleSet(
    id: 'advanced-1',
    usesGround: true,
    citiesDiffer: true,
    damageWeakens: true,
    units: {
      ..._troops,
      ..._aircraft,
      ..._advancedBase,
      UnitType.destroyer: _destroyer,
      UnitType.submarine: _submarine,
      UnitType.transport: _transport,
      UnitType.cruiser: _cruiser,
      UnitType.carrier: _carrier,
      UnitType.battleship: _battleship,
    },
  );

  /// The same aircraft, but they see further.
  static const _scouts = {
    UnitType.fighter: UnitStats(
      domain: Domain.air,
      buildTime: 12,
      speed: 6,
      hp: 1,
      sight: 2,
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
      sight: 2,
      damage: 2,
      fuel: 6,
      bombsCities: true,
      wrecksCities: true,
      scoutsCities: true,
    ),
  };

  static const _guns = {Domain.land, Domain.sea};
  static const _cargo = {
    UnitType.army,
    UnitType.tank,
    UnitType.lightArtillery,
    UnitType.heavyArtillery,
    UnitType.antiAir,
    UnitType.engineer,
    UnitType.seaBee,
    ..._orbital,
  };
  static const _orbital = {
    UnitType.scoutSatellite,
    UnitType.armedSatellite,
    UnitType.shortMissile,
    UnitType.longMissile,
    UnitType.shortNuke,
    UnitType.longNuke,
  };
  static const _troopsAndGuns = {
    UnitType.army,
    UnitType.tank,
    UnitType.lightArtillery,
    UnitType.heavyArtillery,
    UnitType.antiAir,
    UnitType.engineer,
    UnitType.seaBee,
  };

  /// Fights from a distance and in trenches, and units learn from them.
  /// With everything that can be built.
  static const fullExpert = RuleSet(
    id: '$_expertId+airborne+deepSea+building+missiles+nukes+economy',
    citySight: 2,
    usesGround: true,
    citiesDiffer: true,
    damageWeakens: true,
    digsIn: true,
    tires: true,
    depths: true,
    builds: true,
    options: {
      RuleOption.airborne,
      RuleOption.deepSea,
      RuleOption.building,
      RuleOption.missiles,
      RuleOption.nukes,
      RuleOption.economy,
    },
    units: {
      ..._troops,
      UnitType.engineer: UnitStats(
        domain: Domain.land,
        buildTime: 18,
        speed: 1,
        hp: 1,
        damage: 1,
        capturesCities: true,
        shelledDefense: 50,
        engineers: true,
        climbs: true,
      ),
      UnitType.lightArtillery: UnitStats(
        domain: Domain.land,
        buildTime: 12,
        speed: 1,
        hp: 1,
        damage: 1,
        defense: 50,
        weight: 2,
        shelledDefense: 50,
        assaults: false,
        fireRange: 2,
        fireDamage: 1,
        firesAt: _guns,
        shellsCities: true,
        wrecksCities: true,
      ),
      UnitType.heavyArtillery: UnitStats(
        domain: Domain.land,
        buildTime: 24,
        speed: 0,
        hp: 1,
        damage: 1,
        weight: 2,
        shelledDefense: 50,
        assaults: false,
        towed: true,
        fireRange: 3,
        fireDamage: 2,
        firesAt: _guns,
        shellsCities: true,
        wrecksCities: true,
      ),
      UnitType.antiAir: UnitStats(
        domain: Domain.land,
        buildTime: 18,
        speed: 1,
        hp: 1,
        damage: 1,
        defense: 50,
        sight: 2,
        weight: 2,
        shelledDefense: 50,
        assaults: false,
        fireRange: 2,
        fireDamage: 1,
        firesAt: {Domain.air},
        firesBack: true,
      ),
      UnitType.truck: UnitStats(
        domain: Domain.land,
        buildTime: 6,
        speed: 2,
        hp: 1,
        damage: 1,
        defense: 50,
        sight: 0,
        assaults: false,
        wheels: true,
        hosts: _cargo,
        capacity: 2,
      ),
      ..._scouts,
      UnitType.helicopter: UnitStats(
        domain: Domain.air,
        buildTime: 24,
        speed: 2,
        hp: 1,
        damage: 1,
        sight: 2,
        fuel: 8,
        hosts: {UnitType.army, UnitType.engineer, UnitType.lightArtillery},
        capacity: 2,
        maxGuests: 1,
        landsOutside: true,
      ),
      UnitType.airTransport: UnitStats(
        domain: Domain.air,
        buildTime: 36,
        speed: 2,
        hp: 1,
        damage: 1,
        sight: 2,
        defense: 50,
        fuel: 12,
        attack: 50,
        hosts: _cargo,
        capacity: 2,
      ),
      UnitType.airbase: UnitStats(
        domain: Domain.land,
        buildTime: 6,
        speed: 0,
        hp: 1,
        damage: 1,
        sight: 2,
        orbitSight: 4,
        launches: true,
        hosts: {
          ..._cargo,
          UnitType.truck,
          UnitType.fighter,
          UnitType.bomber,
          UnitType.helicopter,
          UnitType.airTransport,
        },
        capacity: 999,
      ),
      UnitType.port: UnitStats(
        domain: Domain.land,
        buildTime: 12,
        speed: 0,
        hp: 1,
        damage: 1,
        sight: 2,
        repairsShips: true,
        hosts: {
          ..._troopsAndGuns,
          UnitType.truck,
          UnitType.patrolBoat,
          UnitType.destroyer,
          UnitType.surfacedSub,
          UnitType.submarine,
          UnitType.transport,
          UnitType.cruiser,
          UnitType.carrier,
          UnitType.battleship,
        },
        capacity: 999,
      ),
      UnitType.fort: UnitStats(
        domain: Domain.land,
        buildTime: 12,
        speed: 0,
        hp: 1,
        damage: 1,
        sight: 2,
        shields: true,
        orbitSight: 1,
        hosts: {..._troopsAndGuns, UnitType.truck},
        capacity: 999,
      ),
      UnitType.oilfield: UnitStats(
        domain: Domain.land,
        buildTime: 12,
        speed: 0,
        hp: 1,
        damage: 1,
        // Only for its builders, so that nobody gets lost.
        hosts: {UnitType.engineer, UnitType.seaBee},
        capacity: 999,
      ),
      UnitType.seaBee: UnitStats(
        domain: Domain.sea,
        buildTime: 24,
        speed: 1,
        hp: 1,
        damage: 1,
        attacksLand: true,
        engineers: true,
        amphibious: true,
      ),
      UnitType.patrolBoat: UnitStats(
        domain: Domain.sea,
        buildTime: 18,
        speed: 2,
        hp: 1,
        damage: 1,
        attacksLand: true,
        shallow: true,
        hosts: {UnitType.army},
        capacity: 1,
      ),
      UnitType.destroyer: _destroyer,
      UnitType.surfacedSub: UnitStats(
        domain: Domain.sea,
        buildTime: 24,
        speed: 3,
        hp: 2,
        damage: 1,
        detectsStealth: true,
      ),
      UnitType.submarine: _submarine,
      UnitType.deepSub: UnitStats(
        domain: Domain.sea,
        buildTime: 24,
        speed: 2,
        hp: 2,
        damage: 3,
        attack: 50,
        stealth: true,
        seesAircraft: false,
        detectsStealth: true,
        deep: true,
      ),
      UnitType.transport: UnitStats(
        domain: Domain.sea,
        buildTime: 30,
        speed: 2,
        hp: 3,
        damage: 1,
        attack: 50,
        defense: 50,
        hosts: {..._cargo, UnitType.truck},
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
        heavyGuns: true,
        fireRange: 2,
        fireDamage: 1,
        firesAt: _guns,
        shellsCities: true,
      ),
      UnitType.carrier: UnitStats(
        domain: Domain.sea,
        buildTime: 48,
        speed: 2,
        hp: 8,
        damage: 1,
        attack: 50,
        hosts: {UnitType.fighter, UnitType.helicopter},
        capacity: 8,
      ),
      UnitType.battleship: UnitStats(
        domain: Domain.sea,
        buildTime: 60,
        speed: 2,
        hp: 12,
        damage: 3,
        attacksLand: true,
        heavyGuns: true,
        fireRange: 2,
        fireDamage: 1,
        firesAt: _guns,
        shellsCities: true,
      ),
      UnitType.scoutSatellite: UnitStats(
        domain: Domain.orbit,
        buildTime: 60,
        speed: 2,
        hp: 1,
        damage: 1,
        sight: 4,
        orbitSight: 4,
        assaults: false,
      ),
      UnitType.armedSatellite: UnitStats(
        domain: Domain.orbit,
        buildTime: 78,
        speed: 2,
        hp: 1,
        damage: 1,
        sight: 4,
        orbitSight: 4,
        fireRange: 3,
        fireDamage: 1,
        firesAt: {Domain.orbit},
        firesBack: true,
      ),
      UnitType.shortMissile: UnitStats(
        domain: Domain.orbit,
        buildTime: 16,
        speed: 3,
        hp: 1,
        damage: 1,
        sight: 0,
        fuel: 3,
        explodes: true,
      ),
      UnitType.longMissile: UnitStats(
        domain: Domain.orbit,
        buildTime: 24,
        speed: 4,
        hp: 1,
        damage: 1,
        sight: 0,
        fuel: 4,
        explodes: true,
      ),
      UnitType.shortNuke: UnitStats(
        domain: Domain.orbit,
        buildTime: 78,
        speed: 3,
        hp: 1,
        damage: 1,
        sight: 0,
        fuel: 3,
        explodes: true,
        nuclear: true,
      ),
      UnitType.longNuke: UnitStats(
        domain: Domain.orbit,
        buildTime: 120,
        speed: 4,
        hp: 1,
        damage: 1,
        sight: 0,
        fuel: 4,
        explodes: true,
        nuclear: true,
      ),
      UnitType.supply: UnitStats(
        domain: Domain.land,
        buildTime: 12,
        speed: 0,
        hp: 1,
        damage: 0,
        sight: 0,
        assaults: false,
        goods: true,
      ),
    },
  );
}
