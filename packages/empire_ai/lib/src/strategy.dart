import 'package:empire_core/empire_core.dart';

/// What distinguishes one computer level from another.
///
/// The numbers of [hard] were found by letting thousands of games run against
/// [normal]. Many other ideas made no difference there, see
/// `docs/architektur.md`.
class Strategy {
  const Strategy({
    this.hesitates = false,
    this.warships = true,
    this.fleet = const [
      UnitType.destroyer,
      UnitType.cruiser,
      UnitType.submarine,
      UnitType.battleship,
    ],
    this.explorers = 2,
    this.landGain = 0,
    this.seaGain = 0,
    this.attackRange = 12,
    this.fullLoad = 4,
    this.escorts = 0,
    this.dangerCost = 0,
    this.smartRaids = false,
    this.coastGuard = false,
    this.emergencies = false,
    this.citiesPerCarrier = 0,
    this.airWing = 4,
    this.airRoutes = false,
    this.tankShare = 0,
    this.citiesPerBomber = 0,
    this.crowd = 0,
    this.usesSpecialties = false,
    this.brakedTanks = false,
    this.wreckValue = 0,
    this.airBases = 0,
    this.fires = true,
    this.digsIn = true,
    this.gunShare = 0,
    this.citiesPerBattery = 0,
    this.siegeGuns = 0,
    this.trucks = false,
    this.boats = false,
    this.citiesPerLift = 0,
    this.divers = 0,
    this.citiesPerEngineer = 0,
    this.mines = true,
    this.roads = false,
    this.forts = 0,
    this.citiesPerPort = 0,
    this.citiesForOil = 0,
    this.citiesPerSatellite = 0,
    this.citiesPerMissile = 0,
    this.citiesPerNuke = 0,
    this.capitalGuard = 0,
    this.capitalPull = 0,
    this.sieges = false,
  });

  /// Cuts a capital off instead of storming it at once, and breaks the siege of
  /// the own one. Only matters in rules with sieges.
  final bool sieges;

  /// Troops that stay in the own capital, if there is one.
  final int capitalGuard;

  /// Steps that armies go further to take a capital.
  final int capitalPull;

  /// Lets units idle now and then.
  final bool hesitates;
  final bool warships;

  /// Warships in the order in which they are built.
  final List<UnitType> fleet;

  /// Armies for a landmass that is not yet explored.
  final int explorers;

  /// How much armies and ships prefer places with much to discover, in tenths
  /// of a step for each unknown field.
  final int landGain;
  final int seaGain;

  /// Steps to a city within which an army counts as attacking it.
  final int attackRange;

  /// Armies on board with which a transport no longer waits.
  final int fullLoad;

  /// Steps a warship goes to escort a loaded transport, 0 for no escorts.
  final int escorts;

  /// Steps a transport sails further to keep away from an enemy warship.
  final int dangerCost;

  /// Scouts enemy cities and bombs those that build something expensive,
  /// instead of just the nearest.
  final bool smartRaids;

  /// Aircraft without other work look for enemies off the own coast.
  final bool coastGuard;

  /// Cities build armies when enemies are close.
  final bool emergencies;

  /// How many cities it takes to afford one carrier each, 0 for no carriers.
  /// They never pay off, so only whoever has plenty should build them.
  final int citiesPerCarrier;

  /// Fighters for one carrier.
  final int airWing;

  /// Cities behind the front send their fighters on by air route.
  final bool airRoutes;

  /// Tanks for every 12 armies where there are cities to be taken by land.
  final int tankShare;

  /// How many cities it takes for one bomber each, 0 for no bombers.
  final int citiesPerBomber;

  /// How many units, in percent of those that do not slow down building, it
  /// takes until cities rest instead of building spare armies. 0 for never.
  final int crowd;

  /// Whether cities prefer what they build fastest.
  final bool usesSpecialties;

  /// Whether it builds more tanks when there are too many units: one of them
  /// does the work of two armies.
  final bool brakedTanks;

  /// What lasting damage to a city is worth to a bomber, in turns of work.
  final int wreckValue;

  /// Up to how many air bases armies build near enemy cities.
  final int airBases;

  /// Whether ships fire from a distance if that is better than to attack.
  final bool fires;

  /// Whether armies without work dig trenches.
  final bool digsIn;

  /// Light guns for every 12 armies where there are enemies on land.
  final int gunShare;

  /// How many cities it takes for one battery against aircraft each, once some
  /// were seen. 0 for none.
  final int citiesPerBattery;

  /// Up to how many heavy guns are built next to enemy cities.
  final int siegeGuns;

  /// Whether trucks take heavy guns to enemy cities further away.
  final bool trucks;

  /// Whether a patrol boat is built before the first transport.
  final bool boats;

  /// How many cities it takes for one aircraft each that carries armies, 0 for
  /// none.
  final int citiesPerLift;

  /// Every how many warships one is a submarine that dives, 0 for never.
  final int divers;

  /// How many cities it takes for one engineer each, 0 for none.
  final int citiesPerEngineer;

  /// Whether engineers lay mines around cities close to the enemy.
  final bool mines;

  /// Whether they build roads through difficult land to such cities.
  final bool roads;

  /// Up to how many forts engineers build in front of cities.
  final int forts;

  /// How many cities it takes for one port each that Sea Bees build close to
  /// the enemy, 0 for none.
  final int citiesPerPort;

  /// From how many cities on engineers are sent to build oil fields, 0 for
  /// never.
  final int citiesForOil;

  /// How many cities it takes for one scout satellite each, 0 for none.
  final int citiesPerSatellite;

  /// How many cities it takes to have one missile each, 0 for none.
  final int citiesPerMissile;

  /// The same for nuclear ones.
  final int citiesPerNuke;

  static const easy = Strategy(
    hesitates: true,
    warships: false,
    capitalGuard: 1,
  );
  static const normal = Strategy(
    tankShare: 3,
    gunShare: 1,
    capitalGuard: 2,
    sieges: true,
    capitalPull: 6,
  );
  static const hard = Strategy(
    capitalGuard: 3,
    sieges: true,
    capitalPull: 12,
    fleet: [UnitType.cruiser],
    explorers: 4,
    landGain: 4,
    seaGain: 2,
    attackRange: 9,
    fullLoad: 3,
    escorts: 6,
    dangerCost: 6,
    smartRaids: true,
    coastGuard: true,
    emergencies: true,
    citiesPerCarrier: 12,
    airRoutes: true,
    tankShare: 4,
    citiesPerBomber: 4,
    usesSpecialties: true,
    wreckValue: 20,
    airBases: 2,
    gunShare: 2,
    citiesPerBattery: 6,
    siegeGuns: 1,
    trucks: true,
    boats: true,
    citiesPerLift: 12,
    divers: 2,
    citiesPerEngineer: 6,
    roads: true,
    forts: 2,
    citiesPerPort: 12,
    citiesForOil: 9,
    citiesPerSatellite: 12,
    citiesPerMissile: 8,
    citiesPerNuke: 12,
  );
}
