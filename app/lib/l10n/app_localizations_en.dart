// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Fogfront';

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
      'Changing discards the progress so far. You can change back until the turn ends.';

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
  String get sight => 'Sight';

  @override
  String get sightFog => 'Fog';

  @override
  String get sightMap => 'Known map';

  @override
  String get sightAll => 'Everything';

  @override
  String get sightFogHint =>
      'You have to explore the map first. This is how the game is meant.';

  @override
  String get sightMapHint =>
      'Everybody knows land and cities from the beginning. Units and captured cities are only seen close by.';

  @override
  String get sightAllHint =>
      'Everybody sees everything except submarines and the inside of foreign cities.';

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
  String get computerHard => 'Hard';

  @override
  String get computerVeryHard => 'Very hard';

  @override
  String get computerVeryHardHint =>
      '“Very hard” plays like “Hard” but builds a fifth faster than you.';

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
  String get playOut => 'Let the computer go on';

  @override
  String get playOutHint =>
      'The computer can also take over your side and play to the end. Then you see in time lapse how it would have gone.';

  @override
  String get playOutOnline =>
      'For this, your device fetches the game from the server. Afterwards you find the result among the saved games.';

  @override
  String get playingOut => 'The computer plays to the end …';

  @override
  String get playedOutWon => 'The computer would still have won for you';

  @override
  String get playedOutOpen => 'No decision';

  @override
  String playedOutDetail(int from, int to) {
    return 'You gave up in turn $from, the computer went on until turn $to.';
  }

  @override
  String playedOutSince(int n, String name) {
    return 'From turn $n on, the computer plays for $name.';
  }

  @override
  String get resignQuestion =>
      'Give up? Your units disappear and your cities become neutral.';

  @override
  String get help => 'How to play';

  @override
  String get helpMap => 'Map';

  @override
  String get helpMapText =>
      'Drag to move the map, pinch to zoom.\n\nThe overview in the lower right corner shows the whole map. Tap or drag on it to move the view.\n\nTouch and hold a city or unit to open it.\n\nBright fields are within reach of the selected unit this turn. From red ones a fighter cannot return; the yellow line shows how far it can fly and still get back.';

  @override
  String get helpOrders => 'Moving and orders';

  @override
  String get helpOrdersText =>
      'Tap a field next to the unit to move or attack.\n\nTap a field further away to see the route, tap it again to go.\n\n“Next” leads in turn to all units without an order, then to cities that build nothing.\n\nThe medal at the top opens the list of all units. Tap one to select it, even while it carries out an order.\n\n“Fast forward” ends the turn and keeps carrying out standing orders until something happens or a unit needs an order.\n\n“Go home” sends ships and fighters to your nearest city, fighters also to a carrier. “Wait for cargo” lets a ship take aboard units without orders next to it until it is full.';

  @override
  String get helpFights => 'Combat and cities';

  @override
  String get helpFightsText =>
      'Armies capture cities and are used up doing so.\n\nIf enemies or foreign cities are next to the selected unit, the map shows the chance of winning. It assumes an undamaged enemy and can be switched off in the settings.\n\nThe “Unit guide” in the menu tells what every unit can do.';

  @override
  String get helpShips => 'Ships';

  @override
  String get helpShipsText =>
      'Transports leaving a city take armies without orders along and put them ashore in own cities. Off a coast, “Unload” sends the armies ashore one by one.\n\n“Escort” lets a ship follow another one.\n\nShips that are half destroyed only move 1 field per turn until repaired in a city. Transports are weak in combat, carriers when attacking and submarines when defending.';

  @override
  String get helpFighters => 'Fighters';

  @override
  String get helpFightersText =>
      'Fighters must land in a city or on a carrier in time.\n\nA fighter next to an enemy city sees what it builds.\n\nFighters can bomb cities but not capture them.';

  @override
  String get guidedGame => 'Guided first game';

  @override
  String get guidedGameHint =>
      'Small map, easy opponent, short hints while you play';

  @override
  String get hints => 'Hints';

  @override
  String get hintsOff => 'No hints';

  @override
  String get gotIt => 'Got it';

  @override
  String get lessonProduction =>
      'This is your first city. Tap it and choose what to build. An army is the best start.';

  @override
  String get lessonEndTurn =>
      'The city is building now. Tap “End turn”. Turns in which you cannot do anything are skipped.';

  @override
  String get lessonMove =>
      'Your unit is waiting for you. Tap a field next to it to move. This is how you uncover the map.';

  @override
  String get lessonJourney =>
      'Long ways are easier: tap a field further away, then “Go”. “Explore” lets the unit search on its own.';

  @override
  String get lessonCapture =>
      'A free city! Put an army next to it and tap the city. The number shows the chance. The army is used up either way.';

  @override
  String get lessonFailed =>
      'This time the city held out. That happens: just send the next army, or better several at once.';

  @override
  String get lessonCaptured =>
      'The city is yours! Tap it and let it build something too. More cities mean more units.';

  @override
  String get lessonNext =>
      'Several units are waiting. “Next” leads you from one to the other. “Sentry” lets a unit stay without asking every turn.';

  @override
  String get lessonFastForward =>
      'Everybody is busy. “Fast forward” lets the turns pass until something happens or a unit needs an order.';

  @override
  String get lessonShip =>
      'More cities lie across the sea. Let a coastal city build a transport and another one more armies.';

  @override
  String get lessonSail =>
      'A transport leaving a city takes along armies that have no order. Send it to a foreign coast.';

  @override
  String get lessonLand =>
      'Land in sight! “Unload” sends the armies ashore one by one. Tap a land field for each.';

  @override
  String get lessonFighter =>
      'Fighters are fast but must land in a city or on a carrier in time. They cannot return from red fields.';

  @override
  String get lessonEnemy =>
      'You have found the enemy! If your unit is next to them, the map shows its chance of winning. Tap to attack.';

  @override
  String get lessonDamaged =>
      'This ship is damaged. It is repaired in your own cities. “Go home” takes it to the nearest one.';

  @override
  String get lessonUnits =>
      'Your forces are growing. The medal at the top opens a list of all units and what each is doing.';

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
  String evUnharmed(String unit) {
    return '$unit undamaged';
  }

  @override
  String evNotHit(String unit, int a, int b) {
    return '$unit not hit: still $a of $b hit points';
  }

  @override
  String evDamaged(String unit, int a, int b) {
    return '$unit damaged: $a of $b hit points left';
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

  @override
  String get online => 'Online';

  @override
  String get createOnline => 'Create online game';

  @override
  String get joinOnline => 'Join online game';

  @override
  String get server => 'Server';

  @override
  String get serverHint => 'e.g. play.example.org';

  @override
  String get serverInvalid => 'Please enter the address of a server.';

  @override
  String get yourName => 'Your name';

  @override
  String get nameMissing => 'Please enter a name.';

  @override
  String get serverPassword => 'Server password';

  @override
  String get codeOrLink => 'Code or link';

  @override
  String get codeInvalid => 'This is not a valid code or link.';

  @override
  String get join => 'Join';

  @override
  String get scan => 'Scan QR code';

  @override
  String get scanPrompt => 'Scan the QR code of the game';

  @override
  String get scanDenied =>
      'Without the camera, use the code or link. You can allow it in the Android settings.';

  @override
  String get scanInvalid => 'This QR code does not belong to a game.';

  @override
  String get openInApp => 'Open in the app';

  @override
  String get seatOpen => 'Open seat';

  @override
  String get timeForTurn => 'Time per turn';

  @override
  String get limitHint =>
      'The computer stands in for players who run out of time three times in a row, until they return.';

  @override
  String get limitNone => 'No limit';

  @override
  String limitDays(int n) {
    return '$n days';
  }

  @override
  String limitHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String limitMinutes(int n) {
    return '$n minutes';
  }

  @override
  String leftDays(int n) {
    return '$n days left';
  }

  @override
  String leftHours(int n) {
    return '$n h left';
  }

  @override
  String leftMinutes(int n) {
    return '$n min left';
  }

  @override
  String get createGame => 'Create game';

  @override
  String get waitingForPlayers => 'Waiting for players';

  @override
  String get gameCode => 'Code';

  @override
  String get inviteHint =>
      'Send the code or the link to the others. The game starts by itself once everyone is there.';

  @override
  String get copyLink => 'Copy link';

  @override
  String get copied => 'Copied.';

  @override
  String get startNow => 'Start now';

  @override
  String get startNowHint => 'Computers take the open seats.';

  @override
  String get leaveGame => 'Leave game';

  @override
  String get leaveCreatorQuestion => 'The game will be deleted for everyone.';

  @override
  String get leaveQuestion => 'Your seat becomes available again.';

  @override
  String get connecting => 'Connecting …';

  @override
  String get connectionLost => 'Connection lost, trying again …';

  @override
  String get reconnect => 'Continue here';

  @override
  String get retry => 'Try again';

  @override
  String get unreachable => 'The server cannot be reached.';

  @override
  String get statusYourTurn => 'Your turn';

  @override
  String statusTurnOf(String name) {
    return '$name is up';
  }

  @override
  String get statusGone => 'No longer on the server';

  @override
  String get statusLobby => 'Waiting for players';

  @override
  String get removeGame => 'Remove from list';

  @override
  String get removeGameQuestion =>
      'Without the saved ticket you cannot return to this game.';

  @override
  String get remove => 'Remove';

  @override
  String get alerts => 'Notify me when it is my turn';

  @override
  String get alertsOff => 'Off';

  @override
  String get alertsBlocked => 'Blocked for this app in the Android settings';

  @override
  String get alertsPolling =>
      'Checks about every 15 minutes, less often while the phone is idle. An app like ntfy makes it immediate.';

  @override
  String alertsPush(String app) {
    return 'Immediately through $app';
  }

  @override
  String get refresh => 'Refresh';

  @override
  String get computerForYou => 'The computer is playing for you.';

  @override
  String get takeOver => 'Play yourself';

  @override
  String get eliminatedDetail => 'You have no cities or units left.';

  @override
  String get seatYou => 'You';

  @override
  String get seatConnected => 'Connected';

  @override
  String get seatOffline => 'Not connected';

  @override
  String get seatAway => 'Played by the computer';

  @override
  String seatMissed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n turns',
      one: '1 turn',
    );
    return 'missed $_temp0';
  }

  @override
  String get otherDevice => 'Continue on another device';

  @override
  String get ticketWarning =>
      'Whoever has this link plays this seat. Keep it to yourself if it is your own.';

  @override
  String get newTicket => 'New ticket';

  @override
  String newTicketQuestion(String name) {
    return 'The old ticket of $name will no longer work. All players will see that you handed out a new one.';
  }

  @override
  String noticeNewTicket(String name) {
    return 'New ticket handed out for $name';
  }

  @override
  String noticeMissed(String name) {
    return 'Out of time: $name';
  }

  @override
  String noticeAway(String name) {
    return 'The computer now stands in for $name';
  }

  @override
  String noticeReturned(String name) {
    return 'Back again: $name';
  }

  @override
  String get srvVersion =>
      'App and server have different versions. Please update.';

  @override
  String get srvPassword =>
      'This server requires a password for creating games. Please check your input.';

  @override
  String get srvUnknownCode => 'No game is waiting under this code.';

  @override
  String get srvUnknownTicket => 'This ticket is no longer valid.';

  @override
  String get srvTooLate => 'Too late, the game has already started.';

  @override
  String get srvFull => 'There are already too many games on this server.';

  @override
  String get srvTooMany => 'Too many attempts. Please wait a few minutes.';

  @override
  String get srvReplaced => 'You are now playing on another device.';

  @override
  String get srvOther => 'The server could not do this.';

  @override
  String get seatOut => 'Eliminated';

  @override
  String get sound => 'Sound';

  @override
  String get autoCargo => 'Load and unload transports automatically';

  @override
  String get repeatBuild => 'repeat build';

  @override
  String evLostOverboard(String unit) {
    return '$unit lost overboard: ship damaged';
  }

  @override
  String willBoard(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n armies will board on departure',
      one: '1 army will board on departure',
    );
    return '$_temp0';
  }

  @override
  String evRepaired(String unit) {
    return '$unit fully repaired';
  }

  @override
  String get goAboard => 'Aboard';

  @override
  String get onBoard => 'On board';

  @override
  String get show => 'Show';

  @override
  String get rallySet => 'New units will go there now.';

  @override
  String get orderHome => 'Heading home';

  @override
  String get orderLoading => 'Waiting for cargo';

  @override
  String get goHome => 'Go home';

  @override
  String get waitForCargo => 'Wait for cargo';

  @override
  String evLoaded(String unit) {
    return '$unit is fully loaded';
  }

  @override
  String get airRoute => 'Air route';

  @override
  String get airRouteHint =>
      'Fighters built or landing here fly on by themselves. Give the order “Sentry” to those that should stay.';

  @override
  String get setAirRoute => 'Set air route';

  @override
  String get clearAirRoute => 'Remove air route';

  @override
  String chooseAirRoute(int n) {
    return 'Tap one of your cities, at most $n fields away.';
  }

  @override
  String get airRouteSet => 'Fighters now fly there by themselves.';

  @override
  String get errOutOfRange => 'That is too far for a fighter.';

  @override
  String scouted(String what, int n) {
    return 'Builds: $what (seen in turn $n)';
  }

  @override
  String get efficiency => 'Efficiency';

  @override
  String get efficiencyEven => 'Everyone equally strong';

  @override
  String get efficiencyHint =>
      '50% is normal. At 100% production a player builds twice as fast, at 25% half as fast. In combat the ratio counts: whoever has twice as much as the opponent hits twice as often.';

  @override
  String get combat => 'Combat';

  @override
  String efficiencyOf(int production, int combat) {
    return 'Production $production%, combat $combat%';
  }

  @override
  String evHaltCity(String unit) {
    return '$unit stops: city discovered';
  }

  @override
  String get units => 'Units';

  @override
  String get unitsIdle => 'Without orders';

  @override
  String get unitsResting => 'Holding position';

  @override
  String get unitsNone => 'You have no units yet.';

  @override
  String get inCity => 'In a city';

  @override
  String get unitGuide => 'Unit guide';

  @override
  String get settings => 'Settings';

  @override
  String get showOverview => 'Overview map';

  @override
  String get showOverviewHint =>
      'Shows the whole map in the lower right corner. Tap it to go there.';

  @override
  String get showReach => 'Reach';

  @override
  String get showReachHint =>
      'Bright: within reach this turn. Red: no way back from there for the fighter. Yellow line: how far it can still fly and return.';

  @override
  String get showSigns => 'Tell players apart more easily';

  @override
  String get showSignsHint =>
      'Signs and strong colours, also clear with colour blindness';

  @override
  String get sortByTime => 'Ready soon';

  @override
  String get sortByType => 'By type';

  @override
  String get chooseSeveral => 'Several';

  @override
  String get chooseAll => 'All';

  @override
  String changeProduction(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Change $n cities',
      one: 'Change 1 city',
      zero: 'Change production',
    );
    return '$_temp0';
  }

  @override
  String get coastal => 'by the sea';

  @override
  String get shipsNeedCoast =>
      'Ships are only offered if all chosen cities are by the sea.';

  @override
  String get reportImportant => 'Important';

  @override
  String get reportHalted => 'Halted';

  @override
  String get reportSeen => 'Seen';

  @override
  String get reportBuilt => 'Built';

  @override
  String evBuiltMany(int n, String unit) {
    return 'Built: $n × $unit';
  }

  @override
  String get music => 'Music';

  @override
  String get ambience => 'Waves and wind';

  @override
  String get ambienceHint =>
      'Quietly in the background, matching what the map shows';

  @override
  String get musicHint => 'On the start page, not during a game';

  @override
  String get vibration => 'Vibration';

  @override
  String get vibrationHint => 'For fights, losses and when your turn begins';

  @override
  String get backUp => 'Back up games';

  @override
  String get backUpWarning =>
      'The file contains your saved games and the tickets of your online games. Whoever has it can play in your seats. Do not share it.';

  @override
  String get backUpDone => 'Backed up.';

  @override
  String get backUpFailed => 'The backup could not be saved.';

  @override
  String get restore => 'Restore backup';

  @override
  String restored(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n games taken over.',
      one: '1 game taken over.',
      zero: 'Everything was here already.',
    );
    return '$_temp0';
  }

  @override
  String get restoreFailed => 'This is not a readable backup.';

  @override
  String get review => 'Review';

  @override
  String get losses => 'Losses';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String reviewSince(int n) {
    return 'Recorded since turn $n';
  }

  @override
  String get messages => 'Messages';

  @override
  String get messagesHint => 'Short greetings to the others';

  @override
  String saidBy(String name, String text) {
    return '$name: “$text”';
  }

  @override
  String get phraseHello => 'Hello everyone!';

  @override
  String get phraseGoodMove => 'Good move!';

  @override
  String get phraseOuch => 'Ouch!';

  @override
  String get phraseThanks => 'Thank you!';

  @override
  String get phraseSorry => 'Sorry.';

  @override
  String get phraseComeOn => 'Let’s go on!';

  @override
  String get phraseSoon => 'Back in a moment.';

  @override
  String get phraseTomorrow => 'Not back before tomorrow.';

  @override
  String get phraseGoodGame => 'Good game!';

  @override
  String get showOdds => 'Show chances of winning';

  @override
  String get replayFights => 'Watch fights';

  @override
  String get replaySkip => 'Tap to end';

  @override
  String get escort => 'Escort';

  @override
  String get orderEscort => 'Escorting';

  @override
  String get chooseEscorted => 'Tap the ship to escort.';

  @override
  String evHaltEscort(String unit) {
    return '$unit: the escorted ship is gone';
  }

  @override
  String evSurrender(String name) {
    return '$name offers to surrender';
  }

  @override
  String get surrenderTitle => 'Surrender';

  @override
  String surrenderText(String name) {
    return '$name sees no chance any more and wants to give up. If you accept, you have won.';
  }

  @override
  String get surrenderAccept => 'Accept';

  @override
  String get surrenderRefuse => 'Fight on';

  @override
  String percentOf(int n) {
    return '$n%';
  }

  @override
  String get guideBuildTime => 'Build time';

  @override
  String get guideMoves => 'Moves per turn';

  @override
  String guideFields(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n fields',
      one: '1 field',
    );
    return '$_temp0';
  }

  @override
  String get guideHits => 'Hit points';

  @override
  String get guideDamage => 'Damage per hit';

  @override
  String get guideFuel => 'Fuel';

  @override
  String get guideCargo => 'Carries';

  @override
  String get guideChances => 'Chances of winning';

  @override
  String get guideChancesHint =>
      'Both undamaged and with the same combat efficiency. A dash means that no attack is possible.';

  @override
  String get guideAttacking => 'attacking';

  @override
  String get guideDefending => 'defending';

  @override
  String get guideArmy =>
      'The only unit that captures cities, and always used up by it. Cannot attack submarines. Defends only half as well when shelled by ships.';

  @override
  String get guideFighter =>
      'Flies over land and sea and must land in an own city or on a carrier in time. Bombs enemy cities and sees what they build when next to them.';

  @override
  String get guideDestroyer =>
      'The fastest ship. Sees submarines and makes a good escort. Cannot attack armies on land.';

  @override
  String get guideSubmarine =>
      'Only seen by cities, destroyers, cruisers and other submarines. Hits hard but defends only half as well. Cannot attack armies on land.';

  @override
  String get guideTransport =>
      'Takes armies across the sea. Fights with half strength only and loses room with every damage. If it sinks, its cargo is lost.';

  @override
  String get guideCruiser =>
      'Shells armies on the coast next to it and sees submarines.';

  @override
  String get guideCarrier =>
      'A floating base for fighters. Attacks with half strength only and loses room with every damage. Cannot attack armies on land.';

  @override
  String get guideBattleship =>
      'The strongest ship. Shells armies on the coast next to it. Does not see submarines.';
}
