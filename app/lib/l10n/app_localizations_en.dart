// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Empire';

  @override
  String get newGame => 'New game';

  @override
  String get savedGames => 'Saved games';

  @override
  String get noSavedGames => 'No games yet.';

  @override
  String turnN(int n) {
    return 'Turn $n';
  }

  @override
  String get finished => 'Finished';

  @override
  String get deleteGame => 'Delete game';

  @override
  String get deleteGameQuestion => 'Delete this game for good?';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get loadFailed => 'This saved game cannot be read.';

  @override
  String get saveFailed => 'The game could not be saved.';

  @override
  String get players => 'Players';

  @override
  String playerN(int n) {
    return 'Player $n';
  }

  @override
  String get mapSize => 'Map size';

  @override
  String get sizeSmall => 'Small';

  @override
  String get sizeMedium => 'Medium';

  @override
  String get sizeLarge => 'Large';

  @override
  String get landShare => 'Land';

  @override
  String get landLow => 'Islands';

  @override
  String get landMedium => 'Mixed';

  @override
  String get landHigh => 'Continents';

  @override
  String get startGame => 'Start game';

  @override
  String get mapFailed => 'No suitable map found. Please try again.';

  @override
  String get passDevice => 'Pass the device to';

  @override
  String get startTurn => 'Start turn';

  @override
  String get backToMenu => 'Main menu';

  @override
  String gameWon(String name) {
    return '$name wins';
  }

  @override
  String gameWonDetail(int n) {
    return 'The war was decided in turn $n.';
  }

  @override
  String get showMap => 'Look at the map';

  @override
  String get army => 'Army';

  @override
  String get fighter => 'Fighter';

  @override
  String get destroyer => 'Destroyer';

  @override
  String get submarine => 'Submarine';

  @override
  String get transport => 'Transport';

  @override
  String get cruiser => 'Cruiser';

  @override
  String get carrier => 'Carrier';

  @override
  String get battleship => 'Battleship';

  @override
  String get city => 'City';

  @override
  String get cities => 'Cities';

  @override
  String get neutralCity => 'Neutral city';

  @override
  String cityOf(String name) {
    return 'City of $name';
  }

  @override
  String get nothing => 'Nothing';

  @override
  String get production => 'Production';

  @override
  String turnsLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n turns left',
      one: '1 turn left',
    );
    return '$_temp0';
  }

  @override
  String turns(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n turns',
      one: '1 turn',
    );
    return '$_temp0';
  }

  @override
  String get progressWarning =>
      'Changing the unit discards the progress so far.';

  @override
  String get rallyPoint => 'Rally point';

  @override
  String get setRallyPoint => 'Set rally point';

  @override
  String get clearRallyPoint => 'Remove rally point';

  @override
  String get unitsHere => 'Units here';

  @override
  String movesOf(int a, int b) {
    return 'Moves $a/$b';
  }

  @override
  String hpOf(int a, int b) {
    return 'Hits $a/$b';
  }

  @override
  String fuelOf(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n turns',
      one: '1 turn',
    );
    return 'Fuel for $_temp0';
  }

  @override
  String cargoOf(int a, int b) {
    return 'Cargo $a/$b';
  }

  @override
  String get orderSentry => 'On sentry';

  @override
  String get orderExplore => 'Exploring';

  @override
  String get orderGoTo => 'On the way';

  @override
  String get orderPatrol => 'On patrol';

  @override
  String get skip => 'Skip';

  @override
  String get sentry => 'Sentry';

  @override
  String get explore => 'Explore';

  @override
  String get patrol => 'Patrol';

  @override
  String get disband => 'Disband';

  @override
  String get cancelOrder => 'Cancel order';

  @override
  String get loadAll => 'Load';

  @override
  String get unloadAll => 'Unload';

  @override
  String get goAshore => 'Ashore';

  @override
  String get disbandQuestion => 'Disband this unit including its cargo?';

  @override
  String get go => 'Go';

  @override
  String get open => 'Open';

  @override
  String routeTurns(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n turns',
      one: '1 turn',
    );
    return 'Arrives in $_temp0';
  }

  @override
  String get arrivesNow => 'Arrives this turn';

  @override
  String get noRoute => 'No route there';

  @override
  String get choosePatrol => 'Tap the other end of the patrol.';

  @override
  String get chooseRally => 'Tap where new units should go.';

  @override
  String nextUnit(int n) {
    return 'Next ($n)';
  }

  @override
  String get endTurn => 'End turn';

  @override
  String get endTurnQuestion => 'End your turn?';

  @override
  String warnUnits(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n units have',
      one: '1 unit has',
    );
    return '$_temp0 no orders yet.';
  }

  @override
  String warnCities(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cities build',
      one: '1 city builds',
    );
    return '$_temp0 nothing.';
  }

  @override
  String warnFuel(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n fighters will',
      one: '1 fighter will',
    );
    return '$_temp0 crash without fuel.';
  }

  @override
  String get fastForward => 'Fast forward';

  @override
  String get fastForwardHint =>
      'End the turn and carry out standing orders until something happens';

  @override
  String yourTurnAgain(int n) {
    return 'Turn $n: it is your turn again.';
  }

  @override
  String evSkipped(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n turns',
      one: '1 turn',
    );
    return '$_temp0 skipped';
  }

  @override
  String get skipIdle => 'Skip empty turns';

  @override
  String get skipIdleHint =>
      'While a player has no units and all their cities are building';

  @override
  String get human => 'Human';

  @override
  String get computerEasy => 'Easy';

  @override
  String get computerNormal => 'Normal';

  @override
  String computerN(int n) {
    return 'Computer $n';
  }

  @override
  String get needsHuman => 'At least one human has to play.';

  @override
  String get computerThinking => 'The computer is playing …';

  @override
  String get defeat => 'Defeat';

  @override
  String defeatDetail(int n) {
    return 'No human player is left in turn $n.';
  }

  @override
  String get report => 'Report';

  @override
  String get reportEmpty => 'Nothing happened since your last turn.';

  @override
  String get close => 'Close';

  @override
  String get resign => 'Resign';

  @override
  String get resignQuestion =>
      'Give up? Your units disappear and your cities become neutral.';

  @override
  String get help => 'How to play';

  @override
  String get helpText =>
      'Tap a field next to the unit to move or attack.\n\nTap a field further away to see the route, tap it again to go.\n\nTouch and hold a city or unit to open it.\n\nDrag to move the map, pinch to zoom.\n\n“Fast forward” ends the turn and keeps carrying out standing orders until something happens or a unit needs an order.\n\nArmies capture cities and are used up doing so. Fighters must land in a city or on a carrier in time.';

  @override
  String seenInTurn(String unit, String name, int n) {
    return '$unit of $name, seen in turn $n';
  }

  @override
  String evAttackWon(String a, String b, String name) {
    return 'Attack won: $a against $b ($name)';
  }

  @override
  String evAttackLost(String a, String b, String name) {
    return 'Attack lost: $a against $b ($name)';
  }

  @override
  String evDefenseWon(String a, String b, String name) {
    return 'Defended: $a against $b ($name)';
  }

  @override
  String evDefenseLost(String a, String b, String name) {
    return 'Unit lost: $a against $b ($name)';
  }

  @override
  String evBattleSeen(String a, String b) {
    return 'Battle between $a and $b';
  }

  @override
  String get evCityCaptured => 'City captured';

  @override
  String get evCityRepelled => 'Attack on the city failed';

  @override
  String evCityLost(String name) {
    return 'City lost to $name';
  }

  @override
  String evCityHeld(String name) {
    return 'City held against $name';
  }

  @override
  String get evRaidUnit => 'Air raid: unit in the city destroyed';

  @override
  String get evRaidProduction => 'Air raid: production set back';

  @override
  String evCitySeen(String name) {
    return '$name attacks a city';
  }

  @override
  String evBuilt(String unit) {
    return 'Built: $unit';
  }

  @override
  String evLostFuel(String unit) {
    return '$unit crashed without fuel';
  }

  @override
  String evLostSpace(String unit) {
    return '$unit found no place to land';
  }

  @override
  String evLostShip(String unit) {
    return '$unit went down with its ship';
  }

  @override
  String evLostCity(String unit) {
    return '$unit lost in the city';
  }

  @override
  String evHaltEnemy(String unit) {
    return '$unit stops: enemy in sight';
  }

  @override
  String evHaltRoute(String unit) {
    return '$unit stops: no route';
  }

  @override
  String evHaltExplored(String unit) {
    return '$unit: nothing left to explore';
  }

  @override
  String evHaltFuel(String unit) {
    return '$unit stops: just enough fuel to return';
  }

  @override
  String evSighted(String unit, String name) {
    return 'Sighted: $unit ($name)';
  }

  @override
  String get evDiscovered => 'City discovered';

  @override
  String evEliminated(String name) {
    return '$name is out of the game';
  }

  @override
  String get errNoMoves => 'This unit has no moves left.';

  @override
  String get errImpassable => 'This unit cannot go there.';

  @override
  String get errOccupied => 'There is already a unit.';

  @override
  String get errCannotAttack => 'This unit cannot attack that.';

  @override
  String get errOther => 'That is not possible.';

  @override
  String get unit => 'Unit';
}
