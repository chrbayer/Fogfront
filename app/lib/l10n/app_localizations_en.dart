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
  String turnN(int n) {
    return 'Turn $n';
  }

  @override
  String get finished => 'Finished';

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
  String get orderRefuels => 'Exploring (refuelling)';

  @override
  String get orderMoves => 'Exploring (changing base)';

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
      other: '$n units will',
      one: '1 unit will',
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
  String get helpMap => 'Map';

  @override
  String get helpMapText =>
      'Drag to move the map, pinch to zoom.\n\nThe overview at the bottom shows the whole map. Tap or drag on it to move the view. When you are at the lower right end of the map, it changes to the left side.\n\nEvery city has a name. It is shown on the map, in the report and in the lists: “Army near Norhaven” tells you which one is meant. All players see the same names. In the settings you can hide them on the map.\n\nThe small sign at the lower right of a city shows what it is building.\n\nTouch and hold a city or unit to open it. Hold an empty field to add a rally area there. Within a rally area, this lets you manage it. If you hold a unit and keep dragging, you draw a frame that chooses several.\n\nBright fields are within reach of the selected unit this turn.\n\nFaint units are out of sight. If one only passed by, dots show its way to where you saw it last. The report lists it as “Passed by”, and a tap on that leads to the place. After your turn it disappears again.\n\nAt the begin of your turn you briefly see how the enemies in your sight have moved, then the fights. A tap skips it, and you can switch it off in the settings.\n\nSmoke and wrecks show where you saw a fight in the last three turns. The better one of your cities works, the larger it is drawn. You can switch off the smoke and the moving water in the settings.';

  @override
  String get helpOrders => 'Moving and orders';

  @override
  String get helpOrdersText =>
      'Tap a field next to the unit to move or attack.\n\nTap a field further away to see the route, tap it again or tap “Go” to set off. “Cancel” drops the plan, then you can tap another unit. Patrols, roads and rally points are planned the same way.\n\nThe cross next to the unit or a tap on the unit itself deselects it. It goes on waiting, and you can tap cities and other units at your leisure. If you selected a unit yourself, the app does not move on to the next one after its order.\n\nIf there are units of yours in a city or on a ship, you can select them below after the first tap.\n\nIf the map is zoomed out far, the app also asks before a step to the next field.\n\nThe grid symbol to the right of the orders shows all of them at once.\n\n“Next” leads in turn to all units without an order, then to cities that build nothing. If only the active unit is still waiting, the button deselects it and selects it again the next time.\n\n“Choose several” gives several units an order together: tap them or draw a frame around them. The frame only takes those without an order or on guard. “Send off” gives all of them a target together, and each gets its own field there. In the list of units, “Several” does the same.\n\nThe helmet at the top opens the list of all units. Tap one to select it, even while it carries out an order. Equal units at the same place share one row, a tap unfolds it.\n\nThe settings of the game decide whether transports load and unload by themselves.\n\n“Fast forward” ends the turn and keeps carrying out standing orders until something happens or a unit needs an order. If there is nothing left to do in that turn, for example because an army has arrived and has no moves left, you are asked in the next one, with all your moves.\n\n“To rally area” sends a unit to the others once you have added a rally area.\n\n“Go home” sends ships to your nearest city. “Wait for cargo” lets a ship take aboard units without orders next to it until it is full.\n\n“Explore” sends a unit searching on its own. If several units explore, they spread out and search in different directions.';

  @override
  String get helpShips => 'Ships';

  @override
  String get helpShipsText =>
      'Transports leaving a city take armies without orders along and put them ashore in own cities. Off a coast, “Unload” sends the armies ashore one by one.\n\n“Escort” lets a ship follow another one. If an enemy turns up next to either of them, the escort stops. If the enemy is right next to it, you see the chance to win and can attack at once. At the end of the turn it returns to its ship by itself, even if you moved it. If you send it to a port, it stays there. Any other order or “Stop escorting” ends the escort.\n\nShips that are half destroyed only move 1 field per turn until repaired in a city. Transports are weak in combat. Cruisers and battleships can shell armies on the coast.';

  @override
  String get helpFighters => 'Fighters';

  @override
  String get helpFightersText =>
      'Fighters must land in a city or on a carrier in time.\n\nThe yellow frame shows how far they get and can still land afterwards. The dashed red one shows how far the fuel lasts without returning. There is no way back from dark fields.\n\nA flight beyond the yellow frame stops at the last point to turn back. If you choose the target there once more, the fighter goes on without a way back.\n\nIf a patrol begins in a city, the fighter refuels there after every round.\n\nEven above water, fighters are not safe if enemy troops stand on land right next to them.\n\nA fighter next to an enemy city sees what it builds.\n\nFighters can bomb cities but not capture them.';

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
      'Your unit is waiting for you. Tap a field next to it to move.';

  @override
  String get lessonJourney =>
      'Long ways are easier: tap a field further away, then “Go”.';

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
  String get lessonSail =>
      'A transport leaving a city takes along armies that have no order. Send it to a foreign coast.';

  @override
  String get lessonLand =>
      'Land in sight! “Unload” sends the armies ashore one by one. Tap a land field for each.';

  @override
  String get lessonFighter =>
      'Fighters are fast but must land in a city or on a carrier in time. They cannot return from dark fields.';

  @override
  String get lessonEnemy =>
      'An enemy! If your unit is next to them, the map shows its chance of winning. Tap to attack.';

  @override
  String get lessonDamaged =>
      'This ship is damaged. It is repaired in your own cities. “Go home” takes it to the nearest one.';

  @override
  String get lessonUnits =>
      'Your forces are growing. The helmet at the top opens a list of all units and what each is doing.';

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
  String evCityCaptured(String city) {
    return '$city captured';
  }

  @override
  String evCityRepelled(String city) {
    return 'Attack on $city failed';
  }

  @override
  String evCityLost(String city, String name) {
    return '$city lost to $name';
  }

  @override
  String evCityHeld(String city, String name) {
    return '$city held against $name';
  }

  @override
  String evRaidUnit(String city) {
    return 'Air raid on $city: unit destroyed';
  }

  @override
  String evRaidProduction(String city) {
    return 'Air raid on $city: production set back';
  }

  @override
  String evCitySeen(String name, String city) {
    return '$name attacks $city';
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
  String evLostCity(String unit, String city) {
    return '$unit lost in $city';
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
    return '$unit: nothing left to explore within reach';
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
  String evDiscovered(String city) {
    return 'City discovered: $city';
  }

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
  String get serverInvalid => 'Please enter the address of a server.';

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
  String get statusLobby => 'Waiting for players';

  @override
  String get remove => 'Remove';

  @override
  String get alerts => 'Notify me about online games';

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
  String get repeatBuild => 'same again, takes less time';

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
      'Aircraft built or landing here fly on by themselves. Give the order “Sentry” to those that should stay.';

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
  String get settings => 'Settings';

  @override
  String get showOverview => 'Overview map';

  @override
  String get showOverviewHint =>
      'Shows the whole map at the bottom. Tap it to go there.';

  @override
  String get showReach => 'Reach';

  @override
  String get showReachHint =>
      'Bright: within reach this turn. Dark: no way back from there for the fighter. Yellow line: how far it can still fly and return.';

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
      'Quietly in the background, matching what the map shows, also in the map editor';

  @override
  String get musicHint => 'Before and between games, softer in the manual';

  @override
  String get vibration => 'Vibration';

  @override
  String get vibrationHint => 'For fights, losses and when your turn begins';

  @override
  String get restore => 'Restore backup';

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
      'The only unit that captures cities, and always used up by it. Cannot attack submarines. Defends only half as well when shelled by cruisers and battleships. From land it also attacks ships and aircraft above water, from on board only targets on land.';

  @override
  String get guideFighter =>
      'Flies over land and sea and must land in an own city or on a carrier in time. Bombs enemy cities and sees what they build when next to them.';

  @override
  String get guideDestroyer =>
      'The fastest ship. Sees submarines and makes a good escort. Cannot attack armies on land.';

  @override
  String get guideSubmarine =>
      'Only seen by cities, destroyers, cruisers and other submarines. Does not notice aircraft itself. Hits hard but defends only half as well. Cannot attack armies on land.';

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

  @override
  String get manual => 'Manual';

  @override
  String get rules => 'Rules';

  @override
  String get rulesBasic => 'Basic';

  @override
  String get rulesOriginal => 'Original';

  @override
  String get rulesBasicHint =>
      'Five units, and everything is in sight from the beginning. Good for getting to know the game.';

  @override
  String get rulesOriginalHint =>
      'The classic rules with fighters, submarines and carriers. You have to explore the map first.';

  @override
  String get manualGoal => 'Goal and course of the game';

  @override
  String get manualGoalText =>
      'The last one who has cities or can still capture some wins.\n\nEverybody begins with one city on the coast. All others are free. Whoever captures one can build there as well.\n\nThe players take turns. In yours, you move your units, attack and decide what your cities build. “End turn” passes on.\n\nWhen the last computer opponent is beaten, it offers to surrender. You can refuse and play to the end.';

  @override
  String get manualCities => 'Cities';

  @override
  String get manualCitiesText =>
      'Every city builds only one type of unit, one after another. Tap the city to change that.\n\nIf you switch halfway, the new one begins from the start. If you return to the old one right away, its progress is still there.\n\nOnly cities on the coast build ships. Damaged ships are repaired there as well: 1 hit point per turn as long as they do not move.\n\nA rally point sends the new units of a city to one field by themselves.\n\nRally areas do this for all cities at once. Touch and hold an empty field to add one there, or tap the dotted square at the top. It also shows all rally areas at once. If you keep dragging, it grows. Until you save it, drag its border to change the size and its middle to move it. There can be several on different continents. Every new unit goes to the nearest area that it can reach and that has room, and stands guard there. Armies use the land, ships the water. You can limit an area on the coast to “Land only” or “Water only”. Aircraft stay in the city. If there is no room anywhere, the unit asks for an order as usual.\n\nTouch and hold a field of the rally area to see who is there and to change it. “Send off” gives all of them a target together, “Wake” lets them ask for orders one after another, “All on guard” does the opposite. If you want to attack with six armies, for example, set “Tell me” to 6: once the sixth arrives, the report says so and fast forward stops. Troops and ships are counted separately.\n\nIf you want to decide yourself for a city, set its “New units” to “Ask every time”. They then wait in the city for your order. A rally point of the city itself comes first.\n\nA city has room for any number of units. They do not help to defend it though, and are lost if it falls.\n\nThe city sign at the top opens the list of all cities. There you can also change several at once. Under “Captured cities build at once” you choose what a city builds as soon as you have captured it. It builds ships only by the sea, otherwise it asks as usual.';

  @override
  String get manualRepeat =>
      'If a city builds the same again, it takes about a sixth less time.';

  @override
  String get manualHome =>
      '“Go home” sends fighters to your nearest city or to a carrier. With “Explore”, aircraft fly home for fuel by themselves and go on afterwards. If it is worth it, they move to another city or carrier. They report once there is nothing new to be found from any base they can get to.';

  @override
  String get manualFights => 'Combat';

  @override
  String get manualFightsText =>
      'Whoever moves onto the field of an enemy attacks. A fight goes on in rounds until one of them is destroyed. In each round either the attacker or the defender hits, usually with 50%. Ships hit aircraft with only 33% when they attack themselves. So better let them come.\n\nTroops on land attack anything right next to them, even ships and aircraft above water, but no submarines. After a victory at sea they stay ashore. On board a ship, they only fight for places where they could get off.\n\nOnly armies capture cities. Each attempt succeeds with 50%, and the army is used up either way. So better send several.\n\nIf enemies or foreign cities are next to the selected unit, the map shows the chance of winning. It assumes an undamaged enemy and can be switched off in the settings.\n\nDamage stays until it is repaired in a city.\n\nAt the end of a turn there is only one unit on a field, except in cities and aboard ships.\n\n“Units” shows who is good against whom.';

  @override
  String get manualSubmarines =>
      'Only cities, destroyers, cruisers and other submarines see submarines. They do not notice aircraft themselves. They hit hard but defend themselves badly.\n\nCarriers hold up to 8 fighters. When attacking, they fight with half their strength only.';

  @override
  String get manualSightText =>
      'When setting up a game, you choose what everybody sees:\n\nFog: the map is dark at first and uncovered by moving. You see enemies only right next to your units and cities. Whoever was there before stays as a faint last sighting.\n\nKnown map: everybody knows land and cities from the beginning. Units and captured cities are only seen close by.\n\nEverything: everybody sees everything except submarines and the inside of foreign cities.';

  @override
  String get manualReach =>
      'From dark fields a fighter cannot return. The yellow line shows how far it can fly and still get back.';

  @override
  String get manualComputers => 'Computer opponents';

  @override
  String get manualComputersText =>
      'Easy: often hesitates and builds no warships.\n\nNormal: plays without a break.\n\nHard: explores better, escorts its transports and uses more of what the game offers.\n\nVery hard: plays like “Hard” and builds a fifth faster than you.\n\nNone of them sees more than you would in its place.\n\nWith “Efficiency” you can let every player build faster or slower and fight better or worse, yourself included.';

  @override
  String get manualOthers => 'Playing with others';

  @override
  String get manualOthersText =>
      'On one device: set several players to “Human” when you create a new game. The map is hidden before every change until the next player begins their turn.\n\nOnline, use “Play online” on the start page: whoever creates a game gets a code to pass on. The others type it in or scan the picture. There are no accounts.\n\nWith “Visible to everyone”, your game is listed under “Open games”, without names, and anyone can join. For each free seat you decide whether it is for everyone or only for invited friends. That way you can also meet on the public server: whoever has your code, link or picture gets their seat. The game starts once all seats are taken. Games nobody comes to for seven days disappear by themselves. A game that waits for your turn is at the very top of the start page.\n\nThe Android app tells you when somebody joins your game, when it starts and when it is your turn.\n\nThe same map, played separately: “Roll a map for friends” under “New game” gives you a code. Whoever enters or scans it under “Map from friends” plays on exactly the same map. The map can also be shared after the end, but not during the game: otherwise one could look at it beforehand.\n\nEverybody can move as soon as it is their turn. With a time limit, a missed turn ends by itself. After three missed turns the computer takes over until the player returns.\n\nUnder “Messages” you can send each other short phrases.';

  @override
  String get manualAfter => 'Giving up and looking back';

  @override
  String get manualAfterText =>
      '“Resign” is in the menu of the game. If you play alone against computers, the computer can take over your side and play to the end.\n\nAfter the end, the review shows the whole map in time lapse, with curves for cities, units and losses.\n\nGames on this device are saved by themselves. The backup on the start page writes all of them into one file, also for a new device.\n\n“Statistics” in the menu shows how often you won and lost fights, also by unit. During the game you only see your own numbers, after its end those of everybody.\n\n“Career” on the start page adds up all finished games, by rules and by the strongest opponent. Your awards are on the start page, right above the saved games: the golden medals are yours already, and a tap shows what the others are for.';

  @override
  String get manualKeys => 'Keyboard';

  @override
  String get manualKeysText =>
      'Arrows or number pad: move and attack, without a chosen unit move the map\nSpace: skip\nN: next unit\nM: choose several\nS: guard\nE: explore\nH: go home\nL: wait for cargo\nG: escort\nP: patrol\nEnter: carry out the plan\nEsc: cancel the choice\nT: end turn\nV: fast forward\nPlus and minus: zoom the map\n\nWith the mouse: a right click sends the chosen unit there at once and cancels everything else. If the fuel does not last for the way back, you see the plan first. If the pointer rests on a field, you are told what is there.';

  @override
  String get lessonScout =>
      'Next to an enemy city, a fighter sees what it builds. It can also bomb the city and undo its work, but not capture it.';

  @override
  String get lessonSubmarine =>
      'Only cities, destroyers, cruisers and other submarines see your submarine. Attack with it, it defends itself badly.';

  @override
  String get lessonCapital =>
      'The golden star marks your capital. If it falls, you have lost. So always keep a few armies inside, they defend the city.';

  @override
  String get lessonGarrison =>
      'The enemy capital lies ahead. Unlike elsewhere, you first have to beat all troops inside, one after the other. Attack with several armies in quick succession.';

  @override
  String get lessonLookout =>
      'From hills and mountains, your land units see one field further. Put an army up there, and it finds targets for your artillery.';

  @override
  String get lessonCover =>
      'In the woods, the enemy only sees your troops from right next to them. It works both ways: somebody may be waiting for you there.';

  @override
  String get lessonCarrier =>
      'Up to 8 fighters land and refuel on a carrier. This way they can be used far away from your cities.';

  @override
  String get lessonFog =>
      'You do not know the dark fields yet. Every move uncovers a piece of the map.';

  @override
  String get lessonExplore =>
      '“Explore” lets a unit search on its own until it finds something.';

  @override
  String get lessonRepeat =>
      'If a city builds the same again, it takes a sixth less time. So do not switch without a reason.';

  @override
  String get rulesAdvanced => 'Advanced';

  @override
  String get rulesAdvancedHint =>
      'Ground, tanks, bombers and air bases. Cities build differently well, and too many units slow building down.';

  @override
  String get manualGround => 'Ground';

  @override
  String get manualGroundText =>
      'Land is not alike everywhere. During a game, tap an empty field to see what applies there. If a unit is selected, first close it with the cross.\n\nCover counts for whoever is attacked. Cities always lie on plains.';

  @override
  String get groundClear => 'Plain';

  @override
  String get groundForest => 'Forest';

  @override
  String get groundHills => 'Hills';

  @override
  String get groundRiver => 'River';

  @override
  String get groundSwamp => 'Swamp';

  @override
  String get groundDesert => 'Desert';

  @override
  String get groundMountain => 'Mountains';

  @override
  String get groundPeak => 'Peak';

  @override
  String get groundPlain => 'Nothing special.';

  @override
  String get groundBlocked => 'Impassable for armies.';

  @override
  String get groundCover =>
      'Cover against aircraft: they hit land units here with only 33% instead of 50%.';

  @override
  String get tank => 'Tank';

  @override
  String get bomber => 'Bomber';

  @override
  String get airbase => 'Air base';

  @override
  String guideSummary(int speed, int hp, int damage) {
    return 'Moves $speed · Hit points $hp · Damage $damage';
  }

  @override
  String guideAnyNumber(String unit) {
    return 'any number: $unit';
  }

  @override
  String guestsOf(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n aircraft',
      one: '1 aircraft',
      zero: 'empty',
    );
    return '$_temp0';
  }

  @override
  String get guideArmyAdvanced =>
      'Cheap and useful everywhere, only peaks are too steep. Captures cities and is always used up doing so. On plains and in deserts it can become an air base. From land it also attacks ships and aircraft above water, from on board only targets on land.';

  @override
  String get guideFighterAdvanced =>
      'Fast, but must land in a city, on a carrier or at an air base after 3 turns. Superior to bombers in the air. Bombs enemy cities and sees what they build from next to them.';

  @override
  String get guideTank =>
      'Twice as fast and tough as an army, but only on plains. Other ground takes it 2 moves, swamps and mountains are closed to it. Captures cities with 75% and is used up doing so. If it stays undamaged, an army remains in the city. Takes 2 places on a transport.';

  @override
  String get guideBomber =>
      'Slower than a fighter, but stays in the air twice as long. Hits hard, which makes it dangerous even for ships. Every hit lowers the efficiency of enemy cities. Comes off worse against fighters. Does not fit on carriers.';

  @override
  String get guideAirbase =>
      'Made from an army or a tank, on plains or in deserts. Does not move. Any number of fighters and bombers land and refuel here. If it falls, they are lost with it.';

  @override
  String get buildAirbase => 'Build air base';

  @override
  String get buildAirbaseQuestion =>
      'The unit becomes a fixed place for fighters and bombers to land. This cannot be undone.';

  @override
  String get violWrongGround => 'The ground here is not suitable for that.';

  @override
  String get groundSlow => 'Takes tanks 2 moves.';

  @override
  String get groundNoTanks => 'Closed to tanks.';

  @override
  String get groundCoverTanks =>
      'Cover against tanks: they hit land units here with only 33% instead of 50%.';

  @override
  String get groundBase => 'An air base can be built here.';

  @override
  String get manualAdvancedAir =>
      'Bombers are slower than fighters but fly further. In the air they hit fighters with only 33%.\n\nAn air base gives both a place to land far away from your cities. Select an army or a tank on plains or in a desert and tap “Build air base”. It takes the whole turn of the unit.';

  @override
  String get resting => 'Resting';

  @override
  String get rest => 'Rest';

  @override
  String get specialty => 'Specialty';

  @override
  String restHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'in $n turns',
      one: 'next turn',
    );
    return 'Builds nothing and recovers. Reports $_temp0 at 100%.';
  }

  @override
  String restMore(int max) {
    return 'Builds nothing and slowly gets even better, up to $max%.';
  }

  @override
  String cityEfficiency(int percent) {
    return 'Efficiency $percent%';
  }

  @override
  String citySpecialty(String unit) {
    return 'Specialty: $unit';
  }

  @override
  String unitsOfLimit(int units, int limit) {
    return '$units units, supported up to $limit';
  }

  @override
  String buildsSlower(int percent) {
    return 'New ones take $percent% longer';
  }

  @override
  String evRaidEfficiency(String city, int loss) {
    return 'Bomber over $city: production set back, efficiency reduced by $loss%';
  }

  @override
  String evRecovered(String city, int percent) {
    return '$city has rested and is back at $percent% efficiency';
  }

  @override
  String get manualAdvancedCities =>
      'Not every city builds equally well. At 80% efficiency everything takes a quarter longer, above 100% it is faster. A captured city loses a tenth, and every hit by a bomber costs it a tenth as well.\n\n“Rest” repairs that: the city builds nothing and recovers by 1% per turn, from 103% on only every second turn, from 115% on every third, up to 120% at most. It reports by itself when it reaches 100%. This pays off mostly for badly damaged cities, and when you have too many units anyway.\n\nSome cities have a specialty. They build that unit a fifth faster and all others a tenth slower.\n\nToo many units slow down building. You can support 4, plus 2 for every building city and 4 for every other one. Beyond that, new ones take longer accordingly. The list of cities shows where you stand.';

  @override
  String get manualAdvancedDamage =>
      'Whoever has lost half of their hit points or more fights worse and only gets 1 field far.';

  @override
  String get lessonGround =>
      'Here the ground matters. Peaks are closed, tanks only like plains, and forests, hills or mountains protect from aircraft. The manual tells everything under “Ground”.';

  @override
  String get lessonTank =>
      'A tank moves 2 fields on plains and captures cities with 75%. It cannot cross swamps and mountains.';

  @override
  String get lessonBomber =>
      'Bombers hit hard, even ships. Every hit on an enemy city makes it build more slowly for good. Keep them away from fighters.';

  @override
  String get lessonAirbase =>
      'This unit stands on good ground. “Build air base” turns it into a place for your aircraft to land. That pays off far from your cities.';

  @override
  String get lessonSpecialty =>
      'This city has a specialty. It builds that unit a fifth faster and all others more slowly. Tap it to see which.';

  @override
  String get lessonQuality =>
      'This city does not work at full strength, so everything takes longer there. With “Rest” it recovers by 1% per turn, but builds nothing meanwhile.';

  @override
  String get manualCityWork => 'Efficiency of cities';

  @override
  String get manualAirBases => 'Bombers and air bases';

  @override
  String get lightArtillery => 'Light artillery';

  @override
  String get heavyArtillery => 'Heavy artillery';

  @override
  String get antiAir => 'Anti-air battery';

  @override
  String get fire => 'Fire';

  @override
  String get digIn => 'Dig in';

  @override
  String get leaveTrench => 'Leave trench';

  @override
  String get orderDugIn => 'Dug in';

  @override
  String get chooseTarget => 'Tap a marked field to fire';

  @override
  String get readiness0 => 'exhausted';

  @override
  String get readiness1 => 'tired';

  @override
  String get readiness2 => 'used';

  @override
  String get readiness3 => 'ready';

  @override
  String get readiness4 => 'rested';

  @override
  String get readiness5 => 'fresh';

  @override
  String get experienceGreen => 'green';

  @override
  String get experienceProven => 'proven';

  @override
  String get experienceHardened => 'hardened';

  @override
  String get violNotInTheOpen =>
      'Only possible in the open, not in a city or on board.';

  @override
  String get violDugIn =>
      'This unit is dug in. It has to leave its trench first.';

  @override
  String get rulesExpert => 'Expert';

  @override
  String get rulesExpertHint =>
      'Like “Advanced”, plus artillery, anti-air batteries, trenches, experience and trucks. There is more in the options.';

  @override
  String get guideRange => 'Range';

  @override
  String get guideFireDamage => 'Damage per ranged shot';

  @override
  String get guideDigsIn => 'Can dig in and is then harder to hit.';

  @override
  String get guideShipFires =>
      'Also fires 2 fields far at ships, units on land and cities without anyone firing back. In cities that sets production back, but their efficiency stays.';

  @override
  String get guideLightArtillery =>
      'Fires at units on land, ships and cities up to 2 fields away, without return fire. For that it has to stay in the open for the whole turn. It cannot attack directly and defends itself half as well. Hits lower the efficiency of enemy cities.';

  @override
  String get guideHeavyArtillery =>
      'Fires 3 fields far at land, cities and ships, twice as hard as light artillery. It cannot drive: it can only be pulled out of a city or off a ship or truck onto the next field, and back.';

  @override
  String get guideAntiAir =>
      'Fires 2 fields far at aircraft, in your turn and also when an enemy flies past in theirs: once per enemy and round. For that it has to be in the open. It cannot attack directly and defends itself half as well.';

  @override
  String evFireWon(String gun, String target, String name) {
    return 'Fired: $gun destroys $target ($name)';
  }

  @override
  String evFireHit(String gun, String target, String name, int n) {
    return 'Fired: $gun hits $target ($name), $n damage';
  }

  @override
  String evFireMissed(String gun, String target, String name) {
    return 'Fired: $gun misses $target ($name)';
  }

  @override
  String evShellNothing(String gun) {
    return '$gun: nobody hit';
  }

  @override
  String evShellSeen(String name) {
    return '$name fires from a distance';
  }

  @override
  String evShelledLost(String target, String gun, String name) {
    return 'Unit lost: $target to $gun ($name)';
  }

  @override
  String evShelledHit(String target, String gun, String name, int a, int b) {
    return 'Under fire from $gun ($name): $target has $a of $b hit points left';
  }

  @override
  String evShelledMissed(String target, String gun, String name) {
    return 'Under fire from $gun ($name): $target not hit';
  }

  @override
  String evShellMissed(String city) {
    return 'Shelling of $city: no hit';
  }

  @override
  String evShellUnit(String city) {
    return 'Shelling of $city: unit destroyed';
  }

  @override
  String evShellCity(String city, int loss) {
    return 'Shelling of $city: production set back, efficiency reduced by $loss%';
  }

  @override
  String get manualFire => 'Ranged combat';

  @override
  String get manualFireText =>
      'Artillery, cruisers and battleships hit from a distance, and nobody fires back. “Fire” shows all fields in range. Tap one of them.\n\nYou fire at a field, not at a unit. So you can also fire where you only suspect somebody. You are told about enemies you hit.\n\nA salvo goes on as long as every shot hits. The first miss ends it.\n\nWhoever wants to fire must not have moved this turn and has to be in the open, not in a city or on board. After that their turn is over.\n\nForests and mountains protect units on land from artillery. A hit on a city destroys a unit inside or sets production back. Artillery also lowers its efficiency, ships do not.\n\nHeavy artillery cannot drive. Pull it out of the city or off the ship onto the next field, or load it onto a truck.';

  @override
  String get manualFlak =>
      'Anti-air batteries fire at aircraft, also in the turn of the enemy: as soon as one comes into range, once per enemy and round. They do so only if they neither moved nor fired in your turn. Place them next to the city for that, not inside.';

  @override
  String get manualDigIn => 'Trenches and experience';

  @override
  String get manualDigInText =>
      'Armies can dig in out in the open. Then an attacker only hits with 33 instead of 50 %. In forests and mountains the trench protects even better from artillery: 25 %.\n\nDigging in takes a whole turn, so the army must not have moved yet. Leaving the trench takes the turn as well. Meanwhile the army can neither move nor attack. Everybody can see trenches.';

  @override
  String get manualTired =>
      'Every fight tires: whoever fights or fires loses one of six levels, from fresh to exhausted. Whoever rests for a whole turn gets one back. Every level of difference between two enemies shifts the chance to hit by 3 points.\n\nWhoever does damage gains experience. New units get “ready” at best, proven ones “rested” and hardened ones “fresh”. Both are shown below for the selected unit.';

  @override
  String get truck => 'Truck';

  @override
  String get helicopter => 'Helicopter';

  @override
  String get airTransport => 'Air transport';

  @override
  String get patrolBoat => 'Patrol boat';

  @override
  String get surfacedSub => 'Submarine (surfaced)';

  @override
  String get deepSub => 'Submarine (deep)';

  @override
  String get guideTruck =>
      'Takes two armies or one heavier unit along quickly, heavy artillery included. It drives 2 fields on plains, other ground costs both moves, swamps and mountains are closed to it. Cannot attack, defends itself badly and sees nothing but its own field. If it is destroyed, its load is lost as well.';

  @override
  String get guideHelicopter =>
      'Carries one army or light artillery. On plains and desert it stands on the ground: there it loads and unloads and needs no fuel. Elsewhere it can only drop its load, which has to wait for the next turn. Mountains and peaks are too high for it. May land on a carrier, even with its load.';

  @override
  String get guideAirTransport =>
      'Flies slowly but far: 12 turns. Carries two armies or one heavier unit. Loads in cities and air bases only. From the air it drops its load onto a free field next to it, where it has to wait for the next turn. Fights at half strength only.';

  @override
  String get guidePatrolBoat =>
      'A cheap boat for shallow water that also goes up rivers and into swamps. There and in deep water it only gets 1 field far, and in deep water it defends itself half as well. Carries one army and shells units on the coast.';

  @override
  String get guideSurfacedSub =>
      'This is how every submarine leaves the city. Fast and a decent fighter, but everybody can see it. It can dive, which takes the whole turn.';

  @override
  String get guideDeepSub =>
      'The best place to hide: nobody sees it, and neither aircraft nor artillery can reach it. Only a ship that sails onto its very field runs into it. Exists in deep water only, attacks with half its strength and defends itself fully. Does not notice aircraft.';

  @override
  String get guideBaseTroops =>
      'Units on land find room here as well, but no protection.';

  @override
  String get guideCarrierHelicopters =>
      'Also takes helicopters. What they carry needs extra room.';

  @override
  String get guideEverything => 'any number of units on land and aircraft';

  @override
  String get groundDeep => 'Deep water';

  @override
  String get groundDeepHint =>
      'Submarines can only dive deep here. Patrol boats are slow and vulnerable here.';

  @override
  String get groundBoats => 'Patrol boats can get here.';

  @override
  String get groundNoHelicopters => 'Too high for helicopters.';

  @override
  String get dive => 'Dive';

  @override
  String get diveDeep => 'Dive deep';

  @override
  String get rise => 'Rise';

  @override
  String get manualCarriers => 'Trucks';

  @override
  String get manualTruck =>
      'A truck takes two armies or one heavier unit along. When it leaves the city, units without an order get on by themselves. In the open, move them onto its field. That way even heavy artillery gets around. “Unload” lets them get off one by one.';

  @override
  String get manualLift =>
      'Air transports load in cities and air bases only. In the air they drop units onto a free field next to them. Whoever was dropped has to wait for the next turn, and cannot land on enemies or foreign cities.';

  @override
  String get manualHelicopter =>
      'Helicopters stay in the air for 8 turns and carry one army or light artillery. They cannot cross peaks. On plains and desert they land by themselves: there they use no fuel, and their load gets on and off as usual. They only refuel in cities, air bases and on carriers.';

  @override
  String get manualDepthsText =>
      'More than 2 fields away from land the sea is deep. The map shows it darker.\n\nSubmarines leave the city on the surface: fast, but everybody can see them. “Dive” turns them into the hunters under water you know. In deep water they can go deeper still. Nobody sees them there and aircraft cannot reach them, but they attack with half their strength only.\n\nEvery level takes the whole turn: the submarine must not have moved before.';

  @override
  String get manualBoats =>
      'Patrol boats also go up rivers and through swamps and take one army along. In deep water they are slow and easier to hit.';

  @override
  String get manualFarSight =>
      'With these rules cities, air bases, aircraft and anti-air batteries see 2 fields far, a truck only its own field. Submarines are still only noticed right next to somebody.';

  @override
  String get engineer => 'Engineer';

  @override
  String get seaBee => 'Sea Bee';

  @override
  String get port => 'Port';

  @override
  String get fort => 'Fort';

  @override
  String get guideEngineer =>
      'Fights and captures cities like an army, but also crosses peaks. Builds roads, mines, air bases, ports, forts and, on resources, oil fields. Sees mines on the fields around it, does not set them off and can clear them.';

  @override
  String get guideSeaBee =>
      'Sails on any sea and also goes ashore: onto plains, rivers and into swamps. Builds roads there, ports in shallow water, lays and clears mines. Attacks units on the coast but cannot capture cities.';

  @override
  String get guidePort =>
      'Built by engineers and Sea Bees, on land or in shallow water. Takes in any number of ships and land units and repairs ships like a city. Ports side by side are a canal through the land. If it is destroyed, everybody inside is lost.';

  @override
  String get guideFort =>
      'Built by engineers, takes in any number of land units. An attacker meets a random unit inside each time, which defends itself as if from a trench. Only when all of them are beaten can the fort itself fall.';

  @override
  String get build => 'Build';

  @override
  String get buildWhat => 'What is to be built here?';

  @override
  String get buildHint =>
      'The engineer stays here until then. If it moves on, the work is lost.';

  @override
  String get workRoad => 'Road';

  @override
  String get workRoadTo => 'Road to …';

  @override
  String get workRoadToHint => 'Builds field by field up to the destination';

  @override
  String get workMine => 'Lay a mine';

  @override
  String get workClearMine => 'Clear the mine';

  @override
  String get chooseRoad => 'Tap the field the road is to lead to.';

  @override
  String orderWork(String work) {
    return 'Building: $work';
  }

  @override
  String get orderClears => 'Clearing the mine';

  @override
  String get orderLays => 'Laying a mine';

  @override
  String get orderRoadTo => 'Building a long road';

  @override
  String get razeRoad => 'Destroy road';

  @override
  String get razeRoadQuestion => 'This costs one move and cannot be undone.';

  @override
  String get abandonTank => 'Go on by foot';

  @override
  String get abandonTankQuestion =>
      'The crew leaves the tank behind and is an army from now on. This takes the whole turn and cannot be undone.';

  @override
  String get hasRoad => 'There is a road here.';

  @override
  String get hasMine => 'There is a mine here. It hits anybody, including you.';

  @override
  String get evRoad => 'Road finished';

  @override
  String get evMineLaid => 'Mine laid';

  @override
  String get evMineCleared => 'Mine cleared';

  @override
  String evMineLost(String unit) {
    return '$unit ran into a mine and was destroyed';
  }

  @override
  String evMineSurvived(String unit) {
    return '$unit ran into a mine and got through';
  }

  @override
  String evMineSeen(String unit, String enemy) {
    return '$unit of $enemy ran into a mine';
  }

  @override
  String get groundEngineers => 'Only engineers get through.';

  @override
  String get manualRoadsText =>
      'Engineers build roads: 2 turns on plains, 3 in forests and hills, up to 12 on peaks. “Road to …” goes on field by field. Sea Bees also build in shallow water.\n\nOn a road every field costs just one move, and tanks and trucks get through swamps and mountains on it. Into such ground, though, the road only leads if it is connected, and only along it can one get out again.\n\nRoads belong to nobody, your opponent may use them as well. Land units can destroy the road under them, and artillery fire at an empty field sometimes hits it, too.';

  @override
  String get manualMinesText =>
      'A mine is only seen by those who laid it, who ran into it before or who have engineers next to it. It hits anybody who moves onto the field, your own units as well, and fights like an army. After two fights it is used up. Aircraft, submarines deep down and engineers do not set it off. Units with a destination go around mines they know of.';

  @override
  String get manualFortsText =>
      'Engineers also build air bases (9 turns), ports and forts (12 turns each). Work goes on every turn as long as the engineer stays, who is then inside the new building.\n\nA port takes in ships and land units and repairs ships. It can be on land or in shallow water, but not on hills and mountains. Several ports side by side connect two seas.\n\nA fort protects land units: an attacker first has to beat everybody inside. Without a garrison it falls easily.';

  @override
  String get unitsWorking => 'Building';

  @override
  String get optionAirborne => 'Airborne';

  @override
  String get optionAirborneHint =>
      'Helicopters and air transports carry troops through the air';

  @override
  String get optionDeepSea => 'Deep sea';

  @override
  String get optionDeepSeaHint =>
      'Submarines that dive in three steps, and patrol boats for shallow water';

  @override
  String get optionBuilding => 'Construction';

  @override
  String get optionBuildingHint =>
      'Engineers and Sea Bees build roads, mines, ports and forts';

  @override
  String get options => 'Options';

  @override
  String get optionsHint =>
      'Each can be added on its own, the book explains it';

  @override
  String get manualOptions => 'Options';

  @override
  String get manualOptionsHint =>
      'Everything an option adds is in its own chapter.';

  @override
  String get optionOn => 'Switched on in this game';

  @override
  String get optionOff => 'Not switched on in this game';

  @override
  String aboutOption(String option) {
    return 'Manual: $option';
  }

  @override
  String rulesWith(String rules, String options) {
    return '$rules with $options';
  }

  @override
  String get lessonFire =>
      'This unit can fire as long as it has not moved and is in the open. “Fire” shows the fields in range. Nobody fires back.';

  @override
  String get lessonTruck =>
      'Drive the truck out of the city and it takes along units without an order: two armies or a heavy one such as artillery. “Unload” lets them get out.';

  @override
  String get lessonDig =>
      'Will this army stay here? Then let it dig in. Whoever attacks it only hits with 33 instead of 50 %.';

  @override
  String get lessonTired =>
      'Fighting makes tired, and the tired hit less well. A whole turn of rest brings back one step. Those who do damage gain experience in return.';

  @override
  String get lessonDrop =>
      'Load the aircraft in the city and take off. “Unload” drops the troops onto a free field next to it. They cannot fight before the next turn.';

  @override
  String get lessonDive =>
      'Everybody can see this submarine. “Dive” hides it but takes the whole turn. In dark water it can go even deeper.';

  @override
  String get lessonConstruct =>
      'Your engineer is in the open. “Build” shows what is possible here and how long it takes. It stays put while it works.';

  @override
  String get manualAirborneText =>
      'Without this option troops only cross the sea on ships. With it, cities build two kinds of aircraft that carry troops.';

  @override
  String get manualDeepSeaText =>
      'Without this option all water is alike and submarines are always under water. With it there are three depths and a small boat for coasts and rivers.';

  @override
  String get manualBuildingText =>
      'Without this option the map stays as it is. With it, cities build engineers and Sea Bees who change it.';

  @override
  String get scoutSatellite => 'Scout satellite';

  @override
  String get armedSatellite => 'Armed satellite';

  @override
  String get shortMissile => 'Short-range missile';

  @override
  String get longMissile => 'Long-range missile';

  @override
  String get shortNuke => 'Nuclear missile (short)';

  @override
  String get longNuke => 'Nuclear missile (long)';

  @override
  String get guideScoutSatellite =>
      'Circles the world above everything else, sees 4 fields far and stays up there forever. Cannot fight.';

  @override
  String get guideArmedSatellite =>
      'Fires at satellites and missiles in orbit, also when they pass by in the turn of others. It hits missiles coming down as well. Nothing on the ground is within its reach.';

  @override
  String get guideShortMissile =>
      'Flies through orbit for 3 turns, 3 fields each, comes down and strikes. After that it is gone, whether it hits or not. Sees nothing by itself.';

  @override
  String get guideLongMissile =>
      'Like the short-range missile, but flies for 4 turns, 4 fields each, which takes it across whole seas.';

  @override
  String get guideShortNuke =>
      'Flies like the short-range missile. If it goes off, it destroys everything on a field, even a whole city, and leaves wasteland behind. Every other one fails.';

  @override
  String get guideLongNuke =>
      'Like the short nuclear missile, with the range of a long-range missile. The most expensive unit in the game.';

  @override
  String get optionMissiles => 'Missiles';

  @override
  String get optionMissilesHint =>
      'Satellites for scouting, and missiles that strike from orbit';

  @override
  String get optionNukes => 'Nuclear weapons';

  @override
  String get optionNukesHint =>
      'Missiles that wipe out whole cities and leave wasteland behind. Needs “Missiles”';

  @override
  String get launch => 'Launch';

  @override
  String get reenter => 'Reentry';

  @override
  String get detonate => 'Strike';

  @override
  String get chooseStrike =>
      'Tap a target: the missile strikes there and is gone afterwards';

  @override
  String get inOrbit => 'in orbit';

  @override
  String get inReentry => 'coming down';

  @override
  String seenInOrbit(String unit, String name) {
    return '$unit of $name in orbit';
  }

  @override
  String seenInReentry(String unit, String name) {
    return '$unit of $name coming down';
  }

  @override
  String get violNotLaunched =>
      'This unit has to be launched first: in an own city or air base.';

  @override
  String get groundWaste => 'Wasteland';

  @override
  String get groundWasteHint =>
      'Contaminated forever. Only aircraft, missiles and satellites get across.';

  @override
  String evLostNuked(String unit) {
    return '$unit destroyed by a nuclear missile';
  }

  @override
  String evNukeFailed(String name) {
    return 'Nuclear missile of $name has failed';
  }

  @override
  String evNukeCity(String name, int units) {
    String _temp0 = intl.Intl.pluralLogic(
      units,
      locale: localeName,
      other: 'a city and $units units',
      one: 'a city and 1 unit',
      zero: 'a city',
    );
    return 'Nuclear missile of $name: $_temp0 wiped out';
  }

  @override
  String evNukeUnits(String name, int units) {
    String _temp0 = intl.Intl.pluralLogic(
      units,
      locale: localeName,
      other: '$units units',
      one: '1 unit',
    );
    return 'Nuclear missile of $name: $_temp0 destroyed';
  }

  @override
  String evNukeField(String name) {
    return 'Nuclear missile of $name: a field is now wasteland';
  }

  @override
  String get manualOrbitText =>
      'Satellites and missiles are built in cities and stay on the ground there at first. “Launch” takes them into orbit if the field above is free. This also works in an air base, where trucks, transports or air transports can take them.\n\nIn orbit it does not matter what is below: land, sea, cities and units do not count. On the map they are smaller and a little higher up. If somebody else is below, a second tap on the field selects the other unit.';

  @override
  String get manualSatellitesText =>
      'Satellites stay up there forever and can patrol. They see 4 fields far, but no submarines under water.\n\nOnly satellites, cities and air bases notice what flies in orbit, all of them up to 4 fields far, and forts right next to it.\n\nArmed satellites fire up to 3 fields far at others in orbit, also by themselves when somebody passes by. For that they must have stood still in your turn.';

  @override
  String get manualMissilesText =>
      'A missile strikes in three steps:\n\n1. “Launch” it and fly to the target. The fuel lasts for 3 or 4 turns, including the launch.\n2. “Reentry” costs one move and ends its turn. Now anti-aircraft guns can fire at it as well.\n3. In the next turn, choose “Strike” and tap a target, as far away as it usually moves. Whoever fails to do so loses it.\n\nJourneys stop by themselves while the last move is still left for reentry.';

  @override
  String get manualStrikeText =>
      'When it strikes, a missile hits with 50%. In a city it destroys a unit, or it throws back production and lowers the efficiency by a fifth. Against ships with several hit points it keeps on striking until it misses once.\n\nIn orbit, a missile can also ram a satellite. It is lost afterwards in any case.\n\nAnti-aircraft guns near the targets and armed satellites above them offer protection.';

  @override
  String get manualNukesText =>
      'Nuclear missiles fly like the others but take a very long time to build. Every other one fails when it strikes.\n\nIf it goes off, everything on the field is lost: all units, roads and the whole city. What remains is wasteland, closed forever on land as well as at sea. Only those who fly get across. So destroying a city also means that nobody can ever capture it.\n\nEverybody in the world hears about it.';

  @override
  String get lessonLaunch =>
      'Something for orbit is waiting here. “Launch” sends it up, where neither sea nor mountains are in its way.';

  @override
  String get lessonComeDown =>
      'Your missile is in orbit. Fly it close to the target and tap “Reentry” before the fuel runs out. It can only strike in the turn after that.';

  @override
  String get lessonStrike =>
      'The missile is coming down and has to strike in this turn, or it is lost. Tap “Strike” and then a marked field.';

  @override
  String get oilfield => 'Oil field';

  @override
  String get supply => 'Supplies';

  @override
  String get guideOilfield =>
      'Built by engineers and Sea Bees on a field with resources. Pumps supplies for the nearest city: the first after 12 turns, then every 10. If you have too many units, it supports 4 of them instead. Defends itself poorly.';

  @override
  String get guideSupply =>
      'Does not appear on the map, but goes into the store of the city. Saves a turn of building there, or supports 4 units for one turn.';

  @override
  String get optionEconomy => 'Economy';

  @override
  String get optionEconomyHint =>
      'Resources, oil fields and supplies. Needs “Construction”';

  @override
  String get lessonOil =>
      'There is oil on this field. Send an engineer there and choose “Build”, then “Oil field”. The oil field takes care of the rest by itself.';

  @override
  String get lessonSupply =>
      'There are supplies in this city. By itself it uses them to build faster. At the bottom of the city window you can also save them or send them on.';

  @override
  String get supplyBuild => 'Build faster';

  @override
  String get supplySave => 'Save';

  @override
  String get supplySend => 'Send on';

  @override
  String get supplyBuildHint =>
      'Each one saves a turn here. If you have too many units, that comes first.';

  @override
  String get supplySaveHint =>
      'Stays in store until you have too many units. Then each supports 4 of them for one turn.';

  @override
  String get supplySendHint =>
      'Everything goes to another city by itself, 4 fields per turn.';

  @override
  String get chooseSupplyRoute =>
      'Tap the city of yours that is to get the supplies.';

  @override
  String get supplyRouteSet => 'Supplies now go there by themselves.';

  @override
  String get setOilRoute => 'Send supplies';

  @override
  String get clearOilRoute => 'To the nearest city';

  @override
  String evSuppliesLost(int amount, String city) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: '$amount supplies',
      one: '1 supply',
    );
    return '$_temp0 lost: $city is no longer yours $city is no longer yours';
  }

  @override
  String evSupplyRelief(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n supplies',
      one: '1 supply',
    );
    return 'Too many units: $_temp0 spent';
  }

  @override
  String evSupplyHurried(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n turns',
      one: '1 turn',
    );
    return 'Supplies save $_temp0 of building';
  }

  @override
  String supplyStored(int n) {
    return '$n in store';
  }

  @override
  String supplyComing(int n, int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'next one in $turns turns',
      one: 'next one next turn',
    );
    return '$n on the way, $_temp0';
  }

  @override
  String scrapStored(int n, int max) {
    return 'Scrap $n of $max';
  }

  @override
  String oilfieldRelieves(int n) {
    return 'supports $n units';
  }

  @override
  String oilfieldPumps(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n turns',
      one: '1 turn',
    );
    return 'Supplies in $_temp0';
  }

  @override
  String disbandScrap(int n) {
    return 'Leaves $n scrap. 6 scrap make one supply here.';
  }

  @override
  String get manualEconomyText =>
      'Some fields have resources, also in shallow water. You see them as soon as the field is explored. There is at least one near every starting city.\n\nEngineers and Sea Bees build an oil field there in 12 turns.';

  @override
  String get manualOilText =>
      'An oil field works by itself. If you have more units than your cities can support, it supports 4 of them. Otherwise it pumps supplies, the first after 12 turns, then every 10, and sends them to the nearest city. Tap it to choose another one.\n\nIt counts as a unit itself and defends itself poorly. Enemies can destroy it, but not take it over.';

  @override
  String get manualSupplyText =>
      'Supplies are in store in a city and used at the beginning of your turn. If you have too many units, each supports 4 of them for one turn, whatever city it is in. What is left saves the city one turn of building each.\n\nYou can change that in the city window: “Save” keeps them for later, “Send on” takes everything to another city. They travel 4 fields per turn. If the destination falls, they are lost.\n\nCities can also make supplies themselves. That pays off when a quiet city is to work for one at the front.';

  @override
  String get manualScrapText =>
      'If you disband a unit in a city, scrap is left, the more the longer it takes to build. 6 scrap turn into one supply the next turn.';

  @override
  String get volume => 'Volume';

  @override
  String get licenses => 'Licenses';

  @override
  String get licensesHint =>
      'Free software and sounds that are part of this app';

  @override
  String get domainLand => 'On land';

  @override
  String get domainAir => 'In the air';

  @override
  String get domainSea => 'At sea';

  @override
  String get domainOrbit => 'In space';

  @override
  String get legal => 'Legal notice and privacy';

  @override
  String legalese(String url) {
    return '© 2026 Christoph Bayer\nFree software under the GNU GPL, version 3, without any warranty.\nSource code: $url';
  }

  @override
  String get stats => 'Statistics';

  @override
  String statsTotal(int won, int lost) {
    return '$won won, $lost lost';
  }

  @override
  String statsQuota(String share, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$share of $n fights won',
      one: '$share of 1 fight won',
    );
    return '$_temp0';
  }

  @override
  String get statsAttacks => 'Own attacks';

  @override
  String get statsDefenses => 'Defences';

  @override
  String get statsByUnit => 'By unit';

  @override
  String statsAttackOf(int won, int lost) {
    return 'Attack: $won won, $lost lost';
  }

  @override
  String statsDefenseOf(int won, int lost) {
    return 'Defence: $won won, $lost lost';
  }

  @override
  String get statsCities => 'Cities';

  @override
  String get statsCaptured => 'Captured';

  @override
  String get statsBombed => 'Hit by bombs or guns';

  @override
  String get statsFailed => 'Failed attacks';

  @override
  String get statsHeld => 'Attackers fought off';

  @override
  String get statsCityLost => 'Lost to enemies';

  @override
  String get statsFire => 'Fire from a distance';

  @override
  String get statsFireWon => 'Enemies destroyed';

  @override
  String get statsFireLost => 'Own units lost';

  @override
  String get statsNone => 'No fights between units yet.';

  @override
  String statsSince(int n) {
    return 'Counted since turn $n';
  }

  @override
  String get statsMissing =>
      'There are no numbers for this game. The server only counts them from version 0.41.0 on.';

  @override
  String get reachReturn => 'with return';

  @override
  String get reachOneWay => 'one way';

  @override
  String get allActions => 'All orders';

  @override
  String get planStep => 'Move to this field';

  @override
  String get planAttack => 'Attack';

  @override
  String planRoad(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n fields',
      one: '1 field',
    );
    return 'Road over $_temp0';
  }

  @override
  String get planRally => 'New units will go here.';

  @override
  String get planFireBlind => 'No target is known here. Fire anyway?';

  @override
  String get planStrikeBlind => 'No target is known here. Strike anyway?';

  @override
  String get planReturns => 'There is enough fuel to return.';

  @override
  String get planNoReturn =>
      'No return flight: stops at the last point to turn back.';

  @override
  String get planLastChance => 'There is no way back from here!';

  @override
  String get planTooFar => 'The fuel does not last that far.';

  @override
  String get planNoRefuel => 'The unit cannot refuel here where it starts.';

  @override
  String get deselect => 'Deselect';

  @override
  String get planBoard => 'Go aboard';

  @override
  String get pickInstead => 'Or select instead:';

  @override
  String evPassed(String unit, String name) {
    return 'Passed by: $unit ($name)';
  }

  @override
  String get areas => 'Rally areas';

  @override
  String get areasNone =>
      'None yet. As soon as there is one, all cities send their new units to the nearest with room.';

  @override
  String get areasHint =>
      'New units go to the nearest area within reach that has room, and wait there. You can change that in every city.';

  @override
  String get areaNew => 'Add rally area';

  @override
  String areaName(String name) {
    return 'Rally area $name';
  }

  @override
  String get areaChange => 'Change';

  @override
  String get areaRemove => 'Remove';

  @override
  String get areaSend => 'Send off';

  @override
  String get areaWake => 'Wake';

  @override
  String get areaEmpty => 'Nobody there yet.';

  @override
  String areaComing(int count) {
    return '$count on the way';
  }

  @override
  String areaRoomLand(int count) {
    return 'Room for $count on land';
  }

  @override
  String areaRoomSea(int count) {
    return '$count on the water';
  }

  @override
  String get areaNoRoom => 'No room is known here.';

  @override
  String areaSize(int side) {
    return '$side × $side fields. Drag the border to change the size, the middle to move it.';
  }

  @override
  String get areaCallsNever => 'Tell me when enough units are there: off';

  @override
  String areaCallsAt(int count) {
    return 'Tells you at $count';
  }

  @override
  String get areaChoose => 'Tap the middle of the rally area.';

  @override
  String get areaSet => 'New units now go to the nearest rally area.';

  @override
  String get areaFull => 'No rally area within reach has room left.';

  @override
  String get areaNearest => 'To a rally area';

  @override
  String get areaStay => 'Ask every time';

  @override
  String get areaOwnPoint => 'The rally point of this city comes first.';

  @override
  String get newUnits => 'New units';

  @override
  String get orderGather => 'To rally area';

  @override
  String groupChoose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count units',
      one: '1 unit',
    );
    return 'Tap where $_temp0 should go.';
  }

  @override
  String groupPlan(int count, int all) {
    String _temp0 = intl.Intl.pluralLogic(
      all,
      locale: localeName,
      other: '$count of $all units go there. Each gets a field of its own.',
      one: 'The unit goes there.',
    );
    return '$_temp0';
  }

  @override
  String evHaltRoom(String unit) {
    return '$unit: no rally area within reach has room left';
  }

  @override
  String evAreaTroops(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count units of troops are',
      one: '1 unit of troops is',
    );
    return 'Rally area $name: $_temp0 there';
  }

  @override
  String evAreaShips(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ships are',
      one: '1 ship is',
    );
    return 'Rally area $name: $_temp0 there';
  }

  @override
  String get less => 'Less';

  @override
  String get more => 'More';

  @override
  String get save => 'Save';

  @override
  String get areaGuard => 'All on guard';

  @override
  String get escortEnd => 'Stop escorting';

  @override
  String get escortResumes => 'Returns to its ship at the end of the turn';

  @override
  String areaCallsWhen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tell me when $count units are there',
      one: 'Tell me when 1 unit is there',
    );
    return '$_temp0';
  }

  @override
  String get areaCallsHint =>
      'The report then says so, and fast forward stops. Troops and ships are counted separately.';

  @override
  String get areaForBoth => 'Land and water';

  @override
  String get areaForLand => 'Land only';

  @override
  String get areaForSea => 'Water only';

  @override
  String get areaStayHint => 'New units wait in the city for your order.';

  @override
  String evBuiltIn(String city, String unit) {
    return '$city has built: $unit';
  }

  @override
  String placeIn(String city) {
    return 'in $city';
  }

  @override
  String placeNear(String city) {
    return 'near $city';
  }

  @override
  String get showCityNames => 'City names';

  @override
  String get playAgain => 'Play again';

  @override
  String get playAgainHint => 'Same rules, opponents and map size.';

  @override
  String get newMap => 'New map';

  @override
  String get sameMap => 'Same map';

  @override
  String get enemyMovesTitle => 'What the enemies did within your sight';

  @override
  String get marchSkip => 'Tap to skip';

  @override
  String get showEnemyMoves => 'Show enemy moves';

  @override
  String get showEnemyMovesHint =>
      'At the begin of your turn, the enemies you have seen briefly move across the map once more.';

  @override
  String get pickMore => 'Choose several';

  @override
  String get pickOnMap => 'On the map';

  @override
  String get pickHint =>
      'Tap units or draw a frame around them. Two fingers move the map.';

  @override
  String pickedN(int count) {
    return '$count chosen';
  }

  @override
  String get capturedBuild => 'Captured cities build at once';

  @override
  String get capturedAsk => 'Ask every time';

  @override
  String capturedBuilds(String city, String unit) {
    return '$city now builds: $unit';
  }

  @override
  String turningPoint(int n, String name) {
    return 'Turning point in turn $n: from then on, $name always had the most cities.';
  }

  @override
  String bestUnit(String unit, int won, int lost) {
    String _temp0 = intl.Intl.pluralLogic(
      won,
      locale: localeName,
      other: '$won fights',
      one: '1 fight',
    );
    return 'Most successful unit: $unit, $_temp0 won, $lost lost.';
  }

  @override
  String get openGames => 'Open games';

  @override
  String get openGamesHint =>
      'Games anyone can join. You see the names once you have joined.';

  @override
  String get openGamesNone =>
      'No game is waiting for players here right now. Make the first move and leave yours visible to everyone.';

  @override
  String freeSeats(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n free seats',
      one: '1 free seat',
    );
    return '$_temp0';
  }

  @override
  String openGameSeats(int humans, int free) {
    return '$humans in, $free free';
  }

  @override
  String invitedSeats(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n seats for invited friends',
      one: '1 seat for invited friends',
    );
    return '$_temp0';
  }

  @override
  String computerSeats(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n computers',
      one: '1 computer',
    );
    return '$_temp0';
  }

  @override
  String unevenEfficiency(String list) {
    return 'Not all equally strong. $list';
  }

  @override
  String get visibleToAll => 'Visible to everyone';

  @override
  String get visibleToAllHint =>
      'The game is listed under “Open games”, without names. You can still invite friends.';

  @override
  String get seatForAll => 'Everyone';

  @override
  String get seatInvited => 'Invited only';

  @override
  String get seatFreeForAll => 'Free seat for everyone';

  @override
  String get seatFreeInvited => 'Free seat for invited friends';

  @override
  String get visibleNeedsSeat =>
      'Without a seat for everyone, the game is not listed.';

  @override
  String get visibleNeedsLimit =>
      'Without a time limit, anyone who never returns holds up the game.';

  @override
  String get listedHint =>
      'This game is also listed under “Open games”. It starts once the last seat is taken.';

  @override
  String openMap(int width, int height, int land) {
    return '$width × $height fields, $land% land';
  }

  @override
  String seatN(int n) {
    return 'Seat $n';
  }

  @override
  String get shareMap => 'Share map';

  @override
  String get shareMapHint =>
      'With this code, another device starts on exactly this map, with the same rules and starting cities. It can be entered or scanned under “New game”.';

  @override
  String get shareNewMap => 'Roll a map for friends';

  @override
  String get shareNewMapHint =>
      'With the settings above. Everyone gets the same map, and you compare at the end.';

  @override
  String get copyCode => 'Copy code';

  @override
  String get enterMap => 'Map from friends';

  @override
  String get enterMapHint => 'Enter the code you were given.';

  @override
  String get mapCodeInvalid =>
      'This is not a map code of this version. Check it for typing errors.';

  @override
  String sharedMap(String code) {
    return 'Map $code';
  }

  @override
  String get sharedMapHint =>
      'Rules, number of players, efficiency and map are fixed. You choose names and opponents.';

  @override
  String get dropMap => 'Another map';

  @override
  String playersN(int n) {
    return '$n players';
  }

  @override
  String get career => 'Career';

  @override
  String careerScore(int won, int lost) {
    return '$won won, $lost lost';
  }

  @override
  String get careerRivals => 'Strongest opponent';

  @override
  String get careerDeeds => 'On the battlefield';

  @override
  String get careerFights => 'Fights won';

  @override
  String get rivalHuman => 'Human';

  @override
  String get awardFirstCity => 'First conquest';

  @override
  String get awardFirstCityHint => 'Captured a city';

  @override
  String get awardFirstWin => 'First victory';

  @override
  String get awardFirstWinHint => 'Won a game';

  @override
  String get awardHardWin => 'Tough nut';

  @override
  String get awardHardWinHint => 'Won against “Hard” or stronger';

  @override
  String get awardVeryHardWin => 'Against all odds';

  @override
  String get awardVeryHardWinHint => 'Won against “Very hard”';

  @override
  String get awardHumanWin => 'Person to person';

  @override
  String get awardHumanWinHint => 'Won online against a human';

  @override
  String get awardThreeRivals => 'One against three';

  @override
  String get awardThreeRivalsHint => 'Won against three opponents';

  @override
  String get awardLargeMap => 'World empire';

  @override
  String get awardLargeMapHint => 'Won on a large map';

  @override
  String get awardQuickWin => 'In a rush';

  @override
  String awardQuickWinHint(int turns) {
    return 'Won in $turns turns or fewer';
  }

  @override
  String get awardNoCityLost => 'Unconquered';

  @override
  String get awardNoCityLostHint => 'Won without losing a city';

  @override
  String get awardTenWins => 'Commander';

  @override
  String get awardTenWinsHint => 'Won ten games';

  @override
  String get awardAllRules => 'Knows all the rules';

  @override
  String get awardAllRulesHint => 'Won with every rule set';

  @override
  String get awardHundredCities => 'A hundred cities';

  @override
  String get awardHundredCitiesHint => 'Captured a hundred cities in total';

  @override
  String get liveMap => 'Living map';

  @override
  String get liveMapHint =>
      'Smoke and wrecks after fights, moving water. In power saving mode, both stand still.';

  @override
  String get useMap => 'Use it';

  @override
  String get careerCities => 'Cities captured';

  @override
  String get campaignTitle => 'The Fog War';

  @override
  String get campaignIntro =>
      'The island republic of Halmar lives on trade. To the east, the realm of Varn has been arming for years. On a foggy night in autumn, Varn lands on the island of Sandvik. You lead the forces of Halmar through six missions.';

  @override
  String get campaignHint =>
      'Every mission has its own forces, nothing is carried over. You can collect the stars one after the other. Whoever fails twice may move on.';

  @override
  String missionN(int n, String name) {
    return 'Mission $n: $name';
  }

  @override
  String get missionLocked => 'Still locked';

  @override
  String get missionNext => 'Next mission';

  @override
  String get missionAgain => 'Try again';

  @override
  String get missionWon => 'Mission accomplished';

  @override
  String get missionLost => 'Mission failed';

  @override
  String get missionLostTime => 'Time has run out.';

  @override
  String get missionLostForces =>
      'The goal can no longer be reached with these forces.';

  @override
  String get missionMaySkip =>
      'The next mission is open to you now nevertheless.';

  @override
  String missionLimit(int n) {
    return 'Time limit: $n turns';
  }

  @override
  String get missionEasy => 'Easy';

  @override
  String get missionNormal => 'Normal';

  @override
  String get missionHard => 'Hard';

  @override
  String missionWonOn(String level) {
    return 'Accomplished on “$level”';
  }

  @override
  String missionLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n turns left',
      one: 'last turn',
    );
    return '$_temp0';
  }

  @override
  String goalCities(int n, int all) {
    return 'Cities: $n of $all';
  }

  @override
  String goalAshore(int n, int all) {
    return 'Ashore: $n of $all armies';
  }

  @override
  String goalHold(String city) {
    return 'Hold $city';
  }

  @override
  String get goalSink => 'Sink the battleship';

  @override
  String bonusWithin(int n) {
    return 'Within $n turns';
  }

  @override
  String get sandvikName => 'Fog over Sandvik';

  @override
  String get sandvikGoal =>
      'Capture all three cities of the island: Sandvik, Torsund and Kieley.';

  @override
  String get sandvikBefore =>
      'Sandvik has not answered since last night. A fisherman saw foreign ships in the fog. Four armies are at sea already. Take the island back before Varn digs in there.';

  @override
  String get sandvikAfter =>
      'Sandvik is free. In the headquarters lies a chart on which Brennholm is circled in red. Next to it is a date: the day after tomorrow.';

  @override
  String get sandvikKeep =>
      'The transport and the destroyer from the start survive';

  @override
  String get brennholmName => 'Hold Brennholm';

  @override
  String get brennholmGoal =>
      'Hold Brennholm until the fleet arrives. If the city falls, all is lost.';

  @override
  String get brennholmBefore =>
      'Varn is coming from two sides. The fleet needs a month to get here. Until then, Brennholm is on its own.';

  @override
  String get brennholmAfter =>
      'The beach has held. But on the besieged island of Ostkap supplies are running out, and the way there leads through the waters of Varn.';

  @override
  String get brennholmOwns => 'Südhaven is yours in the end';

  @override
  String get brennholmHunt => 'Both transports of the first wave sunk';

  @override
  String get convoyName => 'The Convoy';

  @override
  String get convoyGoal => 'Get six armies ashore on the island of Ostkap.';

  @override
  String get convoyBefore =>
      'Two transports, ten armies, three escorts. The short way leads right through the middle, where submarines are waiting. The detour takes time. It is your decision.';

  @override
  String get convoyAfter =>
      'Ostkap holds. The survivors tell of a battleship that destroyed a whole vanguard on its own. The sailors call it the Iron Crow.';

  @override
  String get convoyKeep => 'None of the ten armies lost by then';

  @override
  String get convoyHunt => 'Both submarines sunk';

  @override
  String get crowName => 'The Iron Crow';

  @override
  String get crowGoal => 'Find and sink the battleship.';

  @override
  String get crowBefore =>
      'The Crow has struck a mine. She was last seen east of Mittelgrund. In five weeks she will be fully fit for action again, and never as vulnerable as now.';

  @override
  String get crowAfter =>
      'Without the Crow, the coast of Varn lies open. For the first time in this war, the ships are heading east.';

  @override
  String get crowKeep => 'The carrier survives';

  @override
  String get shipyardsName => 'Behind the Lines';

  @override
  String get shipyardsGoal => 'Own Kolm and Rasvik at the same time.';

  @override
  String get shipyardsBefore =>
      'In Kolm and Rasvik, Varn is building the ships for spring. Twelve armies go ashore tonight. You have no city there, but whoever captures one can build in it.';

  @override
  String get shipyardsAfter =>
      'The shipyards stand still. Varn offers to negotiate and gathers troops before its capital at the same time. Halmar no longer answers with letters.';

  @override
  String get shipyardsOwns => 'Eisental is yours as well by then';

  @override
  String get varnstadtName => 'The Last Port of Varn';

  @override
  String get varnstadtGoal => 'Capture the capital, Varnstadt.';

  @override
  String get varnstadtBefore =>
      'One more city. It is better protected than any before, and this time Varn knows that we are coming.';

  @override
  String get varnstadtAfter =>
      'In the morning the fog lifts over Varnstadt. For the first time since autumn you can see to the horizon, and there is nothing but water.';

  @override
  String get varnstadtOwns =>
      'Halmar, Lindhaven and Brennholm are yours in the end';

  @override
  String missionLostCity(String city) {
    return '$city has fallen.';
  }

  @override
  String get missionLostGaveUp => 'You have called off the mission.';

  @override
  String get trainingTitle => 'Basic Training';

  @override
  String get trainingIntro =>
      'One year before the war. You are new at the naval school of Lindhaven. Eight short exercises show you step by step how Fogfront is played.';

  @override
  String get trainingHint =>
      'Hints appear as soon as they help. There is no time limit, and you can play every exercise as often as you like and in any order.';

  @override
  String get trainingDone => 'Training passed. The Fog War is waiting.';

  @override
  String get trainingShort => 'Learn the game in eight short exercises';

  @override
  String get trainingStart => 'New here? Start here.';

  @override
  String get fogWarShort => 'Six missions in the war between Halmar and Varn';

  @override
  String get campaignNew => 'New here? The courses show you the game.';

  @override
  String get lessonEndMoves =>
      'All armies are done for this turn. Tap “End turn”, then they can move on.';

  @override
  String get lessonDestroyer =>
      'Destroyers are fast and see submarines too. Let it go ahead, so that your other ships are not taken by surprise.';

  @override
  String get goalFind => 'Find the hidden city';

  @override
  String get goalSinkAll => 'Sink the transports';

  @override
  String get stepsName => 'First Steps';

  @override
  String get stepsGoal => 'Lead your armies to Moorby and capture the city.';

  @override
  String get stepsBefore =>
      'Five armies, one free city, no opponent far and wide. Here you learn how to move and how to take a city.';

  @override
  String get stepsAfter =>
      'Moorby is yours. Every captured city costs an army, which stays behind to hold it. That is why you need new ones, and cities build them.';

  @override
  String get townName => 'A City of Your Own';

  @override
  String get townGoal =>
      'Build armies and capture the free cities of Moorby and Ekwall.';

  @override
  String get townBefore =>
      'Lindhaven is your city. It builds what you tell it to, and every further city joins in.';

  @override
  String get townAfter =>
      'Three cities build faster than one. More cities, more units: that is what the whole game is about.';

  @override
  String get overseasName => 'Across the Sea';

  @override
  String get overseasGoal =>
      'Cross the sea with the transport and capture Strandby.';

  @override
  String get overseasBefore =>
      'Strandby is on the neighbouring island. A transport and five armies are waiting in the port of Lindhaven.';

  @override
  String get overseasAfter =>
      'Load, cross, unload: that is how nearly every conquest begins. So far nobody has fought back. That is about to change.';

  @override
  String get contactName => 'Enemy Contact';

  @override
  String get contactGoal => 'Capture Rotby, the city of the opposing team.';

  @override
  String get contactBefore =>
      'The red team plays the enemy. Look at the chance of winning before every attack. Your destroyer is damaged and has to get to port.';

  @override
  String get contactAfter =>
      'Well fought. Whoever attacks with several armies does not have to rely on luck.';

  @override
  String get fogName => 'In the Fog';

  @override
  String get fogGoal => 'Find the hidden city of Nebelby and capture it.';

  @override
  String get fogBefore =>
      'From now on you only see what your units see. Two fighters help you to search. Keep an eye on their fuel.';

  @override
  String get fogAfter =>
      'Found and taken. Scouting costs time, but surprises cost more.';

  @override
  String get depthsName => 'Under Water';

  @override
  String get depthsGoal => 'Sink both transports of the red team.';

  @override
  String get depthsBefore =>
      'The red team wants to land on your island. Your two submarines are hard to see, but the other side has one out there, too.';

  @override
  String get depthsAfter =>
      'Not one red soldier kept dry feet. A loaded transport is always the most rewarding target.';

  @override
  String get capitalsName => 'Two Capitals';

  @override
  String get capitalsGoal => 'Capture the red capital, Rotburg.';

  @override
  String get capitalsBefore =>
      'Today there is an extra rule: whoever loses their capital has lost. So you can leave Rotby and Rotfels aside. But look after Lindhaven, the same goes for you.';

  @override
  String get capitalsAfter =>
      'With Rotburg the whole red team falls, even without the other cities. In your own games, switch on “Capital” in the rules.';

  @override
  String get carrierName => 'The Carrier';

  @override
  String get carrierGoal => 'Capture the island fortress of Rotburg.';

  @override
  String get carrierBefore =>
      'The final exam. A carrier with five fighters, a full transport, two escorts. Everything you have learned, in a single attack.';

  @override
  String get carrierAfter =>
      'You have passed, Lindhaven salutes. Enjoy the quiet days: in the east, Varn is arming.';

  @override
  String get campaignDone => 'The war is over.';

  @override
  String missionStars(int n, int all) {
    return '$n of $all stars';
  }

  @override
  String careerBest(String unit) {
    return 'Most successful unit: $unit';
  }

  @override
  String get careerHint =>
      'Counts finished games you played alone on this device, including online ones. Missions have their own awards and do not count otherwise, nor do games on your own maps or with several people on one device. Giving up counts as a defeat. Everything stays on this device and is part of the backup.';

  @override
  String get manualCampaignText =>
      '“Missions” on the start page has four areas. Everything says which rules it is played with, and at the top you can filter by them.\n\n“Campaigns” tell a story, mission by mission: “The Fog War” with the “Original” rules, “The Highlands” with “Advanced” and “Petrel” with “Expert”. Every mission opens the next one. Whoever fails twice may move on all the same.\n\n“Scenarios” are single games with a special start. All of them are open from the beginning.\n\n“Courses” teach you the game with short exercises and hints: the “Basic Training” for “Basic” and “Original”, the “Advanced Course” for “Advanced” and the “Master Course” for “Expert”. There is an exercise for each option, the one for “Capital” already in the Basic Training.\n\nEvery mission has a goal, which is shown above the map. A golden frame marks the cities it is about. A tap on the goal shows everything again.\n\nIn campaigns and scenarios there is also a time limit, and two further tasks that earn a star each. You choose the difficulty before every mission: it changes the computer and the time limit. Missions do not count in your career, but they have awards of their own.\n\n“My own” holds maps, scenarios and campaigns you made yourself. They have a chapter of their own.';

  @override
  String get passesName => 'Across the Mountains';

  @override
  String get passesGoal => 'Capture Bergrot beyond the mountains.';

  @override
  String get passesBefore =>
      'Peaks block the direct way. Armies can cross the mountains in the middle, tanks have to go around in the north.';

  @override
  String get passesAfter =>
      'The ground decides who gets through where, and who has cover. A look at the map before you set out saves many turns.';

  @override
  String get workshopsName => 'Three Workshops';

  @override
  String get workshopsGoal => 'Raise three tanks.';

  @override
  String get workshopsBefore =>
      'Not every city does everything equally well. Panzerau builds tanks especially fast, Lindhaven fighters, and Moorby only works at 70 %. Hand out the orders wisely.';

  @override
  String get workshopsAfter =>
      'Three tanks are ready. Whoever has each city build what it does best soon has the larger force.';

  @override
  String get bombingName => 'Bombers Inbound';

  @override
  String get bombingGoal => 'Sink both transports.';

  @override
  String get bombingBefore =>
      'Two transports are heading for Lindhaven, escorted by a destroyer. Six bombers are ready. Mind the fuel, they have to get back as well.';

  @override
  String get bombingAfter =>
      'Both transports are sunk, and no enemy came ashore. Little is as strong against ships as bombers.';

  @override
  String get outpostName => 'The Air Base';

  @override
  String get outpostGoal => 'Build an air base on the island in the east.';

  @override
  String get outpostBefore =>
      'From Lindhaven your fighters do not get far. Cross over with three armies and have one of them build a place to land.';

  @override
  String get outpostAfter =>
      'The air base stands. It cost an army and brings your aircraft a good deal closer to the enemy.';

  @override
  String get pincerName => 'All Together';

  @override
  String get pincerGoal => 'Capture Rotburg and Rotby.';

  @override
  String get pincerBefore =>
      'Tanks, armies, bombers and fighters: this time you have it all. Two cities on the island across are waiting for you, and they are defended.';

  @override
  String get pincerAfter =>
      'Both cities are yours. That is all it takes for a game with the Advanced rules.';

  @override
  String get barrageName => 'Fire from Afar';

  @override
  String get barrageGoal => 'Capture Rotfels.';

  @override
  String get barrageBefore =>
      'Enemies have taken cover in the forest before Rotfels. Three light guns hit them from two fields away. Fire first, then advance.';

  @override
  String get barrageAfter =>
      'Rotfels has fallen. Whoever fires before the assault loses fewer armies.';

  @override
  String get trenchesName => 'Dug In';

  @override
  String get trenchesGoal => 'Hold Lindhaven for twelve turns.';

  @override
  String get trenchesBefore =>
      'The enemy is coming from both sides. You are outnumbered, but you have time for trenches.';

  @override
  String get trenchesAfter =>
      'Lindhaven has held out. Units in trenches are hard to hit, and rested ones fight better than tired ones.';

  @override
  String get haulageName => 'Heavy Equipment';

  @override
  String get haulageGoal => 'Capture Rotwall.';

  @override
  String get haulageBefore =>
      'Heavy artillery fires three fields far, but cannot move on its own. Two trucks bring it forward. The anti-aircraft gun keeps the bomber in Rotwall away.';

  @override
  String get haulageAfter =>
      'Rotwall is yours. Trucks turn a gun that only stands there into one that goes along with the advance.';

  @override
  String get paradropName => 'Over the Cliffs';

  @override
  String get paradropGoal => 'Capture Adlerhorst.';

  @override
  String get paradropBefore =>
      'Peaks protect the western side of the island in the east. Three helicopters and an air transport simply carry your armies across.';

  @override
  String get paradropAfter =>
      'Adlerhorst has fallen, without a single ship. From the air, no coast is safe.';

  @override
  String get stalkingName => 'Silent Running';

  @override
  String get stalkingGoal => 'Sink both transports.';

  @override
  String get stalkingBefore =>
      'Four submarines are under way on the surface, where everyone can see them. Submerged they are slower, but hit three times as hard.';

  @override
  String get stalkingAfter =>
      'Both transports are sunk. On the surface you get there fast, submerged you strike.';

  @override
  String get roadworksName => 'The Mountain Road';

  @override
  String get roadworksGoal => 'Capture Hinterrot.';

  @override
  String get roadworksBefore =>
      'A wall of peaks with a mountain pass in the middle. Tanks only get through there on a road. Have your engineers build three fields: before the pass, on the pass and behind it.';

  @override
  String get roadworksAfter =>
      'The road is done and the tanks are through. Engineers open ways the enemy does not expect.';

  @override
  String get orbitingName => 'In Orbit';

  @override
  String get orbitingGoal => 'Find and destroy both heavy guns.';

  @override
  String get orbitingBefore =>
      'Two heavy guns stand on the island next door, but nobody knows exactly where. The satellite finds them, the missiles do the rest.';

  @override
  String get orbitingAfter =>
      'Both guns are silent. From above nothing stays hidden, and a missile needs no way over land.';

  @override
  String get falloutName => 'Scorched Earth';

  @override
  String get falloutGoal => 'Wipe out Rotfeste.';

  @override
  String get falloutBefore =>
      'Rotfeste is strongly defended and protected by peaks. Four nuclear missiles are ready, but on average every other one fails.';

  @override
  String get falloutAfter =>
      'Rotfeste no longer exists, and nothing will ever stand there again. A captured city would have built for you. Wasteland does not.';

  @override
  String get blackGoldName => 'Black Gold';

  @override
  String get blackGoldGoal => 'Build two oil fields.';

  @override
  String get blackGoldBefore =>
      'There is oil below this island, in two places. Your engineers build oil fields on it, and those deliver supplies to your cities.';

  @override
  String get blackGoldAfter =>
      'Both oil fields stand. Their supplies make your cities build faster, as long as nobody takes them from you.';

  @override
  String get advancedTitle => 'Advanced Course';

  @override
  String get advancedIntro =>
      'Back at the naval school of Lindhaven. Now the ground matters, there are tanks and bombers, and no two cities are alike. Five exercises show you what counts.';

  @override
  String get advancedShort =>
      'Ground, tanks, bombers and air bases in five exercises';

  @override
  String get advancedDone =>
      'Course passed. Time for a game with the Advanced rules.';

  @override
  String get lookoutName => 'The Lookout';

  @override
  String get lookoutGoal => 'Find and destroy the three heavy guns.';

  @override
  String get lookoutBefore =>
      'Three heavy guns stand behind the line of hills. Your artillery reaches further than it can see. From up there, your armies have the better view.';

  @override
  String get lookoutAfter =>
      'All three guns are silent. Whoever stands higher sees the other one first.';

  @override
  String get undergrowthName => 'In the Undergrowth';

  @override
  String get undergrowthGoal => 'Capture Waldrot.';

  @override
  String get undergrowthBefore =>
      'On the open plain, anti-aircraft guns keep watch, and heavy artillery fires at whatever they report. In the north, a broad forest leads almost up to Waldrot. There your armies are only seen from close by, but so are those of the enemy.';

  @override
  String get undergrowthAfter =>
      'Waldrot only noticed you when it was too late. The guns were pointing the wrong way.';

  @override
  String get expertTitle => 'Master Course';

  @override
  String get expertIntro =>
      'The last course. Three exercises show artillery, trenches and trucks, which are part of every game with the Expert rules. Then the options have their turn. Only the capital is missing, it is part of the basic training.';

  @override
  String get expertShort =>
      'Artillery, trenches and trucks, and an exercise for each option';

  @override
  String get expertDone => 'There is nothing more anyone here could teach you.';

  @override
  String get courseHint =>
      'Hints appear as soon as they help. You can play every exercise as often as you like and in any order.';

  @override
  String rulesOf(String rules) {
    return 'Rules: $rules';
  }

  @override
  String get allCampaigns => 'All';

  @override
  String goalHave(String unit, int n, int count) {
    return '$unit: $n of $count';
  }

  @override
  String goalRaze(String city) {
    return 'Wipe out $city';
  }

  @override
  String get goalSinkGuns => 'Find and destroy the guns';

  @override
  String optionLabel(String options) {
    return 'Option: $options';
  }

  @override
  String get firstSnowName => 'First Snow';

  @override
  String get firstSnowGoal => 'Conquer Eschental and Steinau.';

  @override
  String get firstSnowBefore =>
      'There has been peace for two years. Only Marshal Corvin never accepted the surrender of Varn. He holds the highlands of Tarn with his tanks, and now he has taken the coast as well. Three of our tanks stand in Tarnhafen to win back the valley before winter closes the roads.';

  @override
  String get firstSnowAfter =>
      'The valley is free again. In Steinau we find crates of winter gear, enough for a whole army. Corvin does not intend to give up in spring.';

  @override
  String get firstSnowKeep => 'All three tanks from the beginning survive';

  @override
  String get eschenPassName => 'The Eschen Pass';

  @override
  String get eschenPassGoal => 'Hold Passheim until the time is up.';

  @override
  String get eschenPassBefore =>
      'Only a narrow saddle leads through the mountains, and Passheim lies right in front of it. Corvin is sending everything he has. Our reinforcements are still weeks away. Until then nobody may get through the pass.';

  @override
  String get eschenPassAfter =>
      'When the reinforcements arrive, Passheim still stands. On a clear day you can see two airstrips in the highlands from the pass that are on no map.';

  @override
  String get eschenPassOwns => 'Lindenau is yours in the end as well';

  @override
  String get eschenPassHunt => 'Destroy both tanks that lead the attack';

  @override
  String get nightRaidName => 'Night Flight';

  @override
  String get nightRaidGoal => 'Find and destroy both airbases.';

  @override
  String get nightRaidBefore =>
      'Corvin’s bombers attack our ships from two hidden airbases. As long as they fly, no supplies reach Tarn. Five bombers stand ready in Tarnhafen, and a transport is waiting in case it has to be done from the ground.';

  @override
  String get nightRaidAfter =>
      'Two fires in the highlands, then the sky is silent. The next morning the first convoy arrives without a shot being fired.';

  @override
  String get nightRaidKeep =>
      'The transport and the destroyer from the beginning survive';

  @override
  String get ironworksName => 'The Works of Eisenthal';

  @override
  String get ironworksGoal => 'Conquer Eisenthal.';

  @override
  String get ironworksBefore =>
      'Corvin’s tanks roll off the line in Eisenthal, day and night. Whoever has the works wins the highlands. Three transports are on their way, one of them with tanks on board.';

  @override
  String get ironworksAfter =>
      'The lines have stopped. In a locked office there are plans that nobody can make sense of. Every page bears the same word: Petrel.';

  @override
  String get ironworksOwns => 'Grauberg is yours in the end as well';

  @override
  String get lastKeepName => 'Krähenfels';

  @override
  String get lastKeepGoal => 'Conquer Corvin’s fortress of Krähenfels.';

  @override
  String get lastKeepBefore =>
      'Corvin has withdrawn to Krähenfels, behind the highest peaks of Tarn. The direct way is blocked, the detours lead through forest and swamp. He has taken back Eisenthal. Take your time, but not too much.';

  @override
  String get lastKeepAfter =>
      'The flag of Halmar flies over Krähenfels. Corvin’s coat is still on its hook, but he is gone. A submarine is missing from the harbour.';

  @override
  String get lastKeepOwns => 'Tarnhafen and Lindenau are yours in the end';

  @override
  String get signalName => 'The Signal';

  @override
  String get signalGoal => 'Conquer the radio station at Funkfels.';

  @override
  String get signalBefore =>
      'Three years after Krähenfels, Sandvik picks up a radio message in Corvin’s old cipher. It comes from Funkfels, an island thought to be deserted. Ships would be too slow. Three helicopters are ready for take-off, each can carry an army.';

  @override
  String get signalAfter =>
      'The radio operator has burned the books, but not the last page. It says: “Cargo for Petrel under way, two ships, course for Aalborn.”';

  @override
  String get signalKeep => 'All three helicopters survive';

  @override
  String get deepWatersName => 'Silent Running';

  @override
  String get deepWatersGoal => 'Sink both transports.';

  @override
  String get deepWatersBefore =>
      'Two transports are carrying parts to Corvin, each escorted by a destroyer. Our three boats already lie off Sandvik. Nobody sees you when you are submerged, but submerged you are slow. Choose the right moment.';

  @override
  String get deepWatersAfter =>
      'Crates with gyroscopes and tail fins drift among the wreckage. Nobody fits those to aircraft.';

  @override
  String get deepWatersKeep => 'All three submarines survive';

  @override
  String get deepWatersHunt => 'Sink both destroyers as well';

  @override
  String get northRoadName => 'The Road North';

  @override
  String get northRoadGoal => 'Conquer Nordlager.';

  @override
  String get northRoadBefore =>
      'Corvin’s people have landed on our island and dug in up north. Swamps and mountains lie in between. Two teams of engineers have started a road. Keep building it, and tanks and guns will get through as well.';

  @override
  String get northRoadAfter =>
      'Nordlager was a depot, but its tanks are empty. Whatever Corvin is building, it needs more oil than he has.';

  @override
  String get northRoadKeep => 'Both engineers from the beginning survive';

  @override
  String get oilRushName => 'Oil for Petrel';

  @override
  String get oilRushGoal => 'Have four oil fields at the same time.';

  @override
  String get oilRushBefore =>
      'There is oil under the desert north-east of Moorby, and Corvin’s engineers are already there. Whoever holds more fields builds faster. Send the engineers ahead, but not on their own.';

  @override
  String get oilRushAfter =>
      'The oil now flows to Lindhaven. In a deserted derrick there is a map with a circle drawn on it. The circle reaches as far as Halmar.';

  @override
  String get oilRushOwns => 'Teerhagen is yours in the end';

  @override
  String get redSkyName => 'Red Sky';

  @override
  String get redSkyGoal => 'Conquer Startfeld.';

  @override
  String get redSkyBefore =>
      'Last night the first missiles hit Halmar. They come from Startfeld, and this is only the rehearsal. We have five missiles of our own, a satellite and two transports off the coast. Scout, fire and land.';

  @override
  String get redSkyAfter =>
      'The ramps of Startfeld are empty. The satellite finds one last, much larger one, in the middle of a city: Sturmfels.';

  @override
  String get redSkyHunt => 'Destroy both heavy guns on the coast';

  @override
  String get petrelName => 'Petrel';

  @override
  String get petrelGoal =>
      'Take the city of Sturmfels from Corvin, by conquest or by destruction.';

  @override
  String get petrelBefore =>
      'Petrel is a nuclear missile, and it stands ready in Sturmfels. We have one too, the only one Halmar ever built. It would end things quickly, for Corvin and for everyone who lives there. The other way leads through two forts. The decision is yours.';

  @override
  String get petrelAfter =>
      'Petrel will never fly. Corvin surrenders on the pier, alone, his cap in his hand. Halmar sinks the last of its missiles in the deepest water it can find.';

  @override
  String get petrelOwns => 'Sturmfels still stands and is yours in the end';

  @override
  String get archipelagoName => 'The Archipelago';

  @override
  String get archipelagoGoal => 'Own six cities at the same time.';

  @override
  String get archipelagoBefore =>
      'Eleven free cities on seven islands, and nobody has a home. Both sides begin with two full transports and a destroyer. Everything can be seen, all that counts is who is faster.';

  @override
  String get archipelagoAfter => 'Your flag now flies from island to island.';

  @override
  String get archipelagoHunt => 'Sink both transports the opponent begins with';

  @override
  String get carrierDuelName => 'Duel of the Carriers';

  @override
  String get carrierDuelGoal => 'Find and sink the enemy carrier.';

  @override
  String get carrierDuelBefore =>
      'Two carriers, six fighters each, and a lot of empty sea between them. Whoever finds the other first has almost won. Whoever flies too far does not come back.';

  @override
  String get carrierDuelAfter =>
      'Only oil still burns on the water. Your fighters return home.';

  @override
  String get carrierDuelKeep => 'Your carrier survives';

  @override
  String get blockadeName => 'The Blockade';

  @override
  String get blockadeGoal => 'Hold Ostkap until the time is up.';

  @override
  String get blockadeBefore =>
      'One island, two cities, and enemy ships all around. A battleship is shelling the coast, and the first transports are already on their way. Help is coming, but not soon.';

  @override
  String get blockadeAfter =>
      'Smoke on the horizon, and this time the ships are ours. The blockade is broken.';

  @override
  String get blockadeOwns => 'Leuchtfeld is yours in the end as well';

  @override
  String get blockadeHunt => 'Sink the battleship';

  @override
  String get cauldronName => 'The Pocket';

  @override
  String get cauldronGoal =>
      'Own Westfeld, Kesselburg, Nordheim and Hochwart at the same time.';

  @override
  String get cauldronBefore =>
      'Kesselburg is surrounded. Three ways lead out, and all of them are held by the enemy. Help is coming from the west, but it is weak. Break out before the ring closes, and then strike back.';

  @override
  String get cauldronAfter =>
      'The ring is broken. Your tanks now roll where the enemy stood yesterday.';

  @override
  String get cauldronKeep => 'The three tanks at Kesselburg survive';

  @override
  String get dividedName => 'Divided Island';

  @override
  String get dividedGoal => 'Conquer Eichfeld, Buchfeld and Osttor.';

  @override
  String get dividedBefore =>
      'A mountain range splits the island into two equal halves. The only ways across are in the north and in the south, and a free city lies on each. Both sides are equally strong.';

  @override
  String get dividedAfter => 'The island is divided no more.';

  @override
  String get dividedOwns =>
      'Nordmark, Südmark and Westtor are yours in the end';

  @override
  String get theWallName => 'The Wall';

  @override
  String get theWallGoal => 'Conquer Hinterwall.';

  @override
  String get theWallBefore =>
      'Four forts on a chain of hills, and behind them lies Hinterwall. Armies alone will not get you through. You have artillery, engineers and trucks. Pick a spot and shell it until it is ready to fall.';

  @override
  String get theWallAfter =>
      'There is a gap in the wall, and nobody will ever close it again.';

  @override
  String get theWallKeep => 'Both heavy guns from the beginning survive';

  @override
  String get gusherName => 'Oil Rush';

  @override
  String get gusherGoal => 'Have four oil fields at the same time.';

  @override
  String get gusherBefore =>
      'Ten oil springs, two sides and only one city each. Every oil field gets you ahead, and every one needs guarding. Start drilling early.';

  @override
  String get gusherAfter =>
      'Four derricks are pumping, and the rest of the desert will soon be yours as well.';

  @override
  String get gusherOwns => 'Nordbrunn and Südbrunn are yours in the end';

  @override
  String get missions => 'Missions';

  @override
  String get stories => 'Campaigns';

  @override
  String get scenarios => 'Scenarios';

  @override
  String get courses => 'Courses';

  @override
  String scenarioN(String name) {
    return 'Scenario: $name';
  }

  @override
  String get storiesHint => 'Stories in several missions, one after the other';

  @override
  String get scenariosHint => 'Single games with a special start, in any order';

  @override
  String get coursesHint => 'Short exercises with hints, in any order';

  @override
  String get goalSinkBases => 'Find and destroy the airbases';

  @override
  String get goalSinkCarrier => 'Sink the carrier';

  @override
  String get highlandsTitle => 'The Highlands';

  @override
  String get highlandsIntro =>
      'Two years after the Fog War. Marshal Corvin does not accept the peace and holds the highlands of Tarn with his tanks. You lead the forces of Halmar through valleys, passes and forests, in five missions.';

  @override
  String get highlandsShort =>
      'Five missions with tanks and bombers in the mountains';

  @override
  String get highlandsDone => 'The highlands are free, but Corvin has escaped.';

  @override
  String get stormPetrelTitle => 'Petrel';

  @override
  String get stormPetrelIntro =>
      'For three years nothing was heard of Corvin. Then a radio message turns up, and with it a name: Petrel. Six missions, and each uses different options of the “Expert” rules.';

  @override
  String get stormPetrelShort => 'Six missions with the options of “Expert”';

  @override
  String get stormPetrelDone => 'Petrel is history. Thank you for playing!';

  @override
  String get noneWithRules => 'There is nothing here with these rules yet.';

  @override
  String goalTake(String city) {
    return 'Take or destroy $city';
  }

  @override
  String get unnamed => 'Unnamed';

  @override
  String get none => 'None';

  @override
  String get apply => 'Apply';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String listAnd(String first, String last) {
    return '$first and $last';
  }

  @override
  String mapFields(int width, int height) {
    return '$width × $height fields';
  }

  @override
  String get nameLabel => 'Name';

  @override
  String get howMany => 'Number';

  @override
  String howManyCities(int all) {
    return 'Cities (on the map: $all)';
  }

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String get ownWorks => 'My own';

  @override
  String get workshopHint =>
      'Draw your own maps, turn them into scenarios and link those to a campaign. Everything stays on this device until you pass it on.';

  @override
  String get newWork => 'New';

  @override
  String get importWork => 'Import';

  @override
  String get importWorkHint =>
      'Open a file or paste the link or text you were sent. What you already have stays as it is.';

  @override
  String get openFile => 'Open file';

  @override
  String get pasteWork => 'Or paste the link or text';

  @override
  String get importNow => 'Import';

  @override
  String workAdded(String name) {
    return '“$name” is now among your own.';
  }

  @override
  String get workUnreadable =>
      'There is no map in it that this version can read.';

  @override
  String get noWorks =>
      'Nothing here yet. The quickest way is a random map or a copy of a mission.';

  @override
  String get workMap => 'Map';

  @override
  String get workScenario => 'Scenario';

  @override
  String get workCampaign => 'Campaign';

  @override
  String get workMapHint =>
      'For ordinary games with two to four players, on this device or online.';

  @override
  String get workScenarioHint =>
      'A single assignment against the computer, with a goal, bonus stars and a picture.';

  @override
  String get workCampaignHint =>
      'Several assignments in a row, each opens the next.';

  @override
  String missionCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n missions',
      one: '1 mission',
    );
    return '$_temp0';
  }

  @override
  String get notPlayable => 'Not playable yet';

  @override
  String get editWork => 'Edit';

  @override
  String get copyWork => 'Duplicate';

  @override
  String copyOf(String name) {
    return '$name (copy)';
  }

  @override
  String get shareWork => 'Pass on';

  @override
  String get shareWorkHint =>
      'Without a server it works as a file or a long text. Both can be imported under “My own”.';

  @override
  String get asFile => 'Save as file';

  @override
  String get asText => 'Copy as text';

  @override
  String get deleteWork => 'Delete?';

  @override
  String deleteWorkQuestion(String name) {
    return '“$name” and its stars will be gone for good.';
  }

  @override
  String get createWork => 'Create';

  @override
  String get originHeading => 'Start with';

  @override
  String get originRolled => 'Random map';

  @override
  String get originRolledHint =>
      'With cities and starting places, ready to play';

  @override
  String get originEmpty => 'Empty sea';

  @override
  String get originEmptyHint => 'You draw everything yourself';

  @override
  String get originMission => 'Mission from the game';

  @override
  String get originMissionHint => 'As a copy, with everything to change';

  @override
  String get originOwn => 'One of your own maps';

  @override
  String get originOwnHint => 'As a copy, the original stays as it is';

  @override
  String get sizeLater => 'You can still change this later.';

  @override
  String get mapEditor => 'Map in the editor';

  @override
  String get tryOut => 'Try it out';

  @override
  String get mapSettings => 'Map settings';

  @override
  String get missionSettings => 'Assignment and settings';

  @override
  String get changeSize => 'Change size';

  @override
  String get changeSizeHint => 'Adds sea on each side or cuts something off.';

  @override
  String get sideLeft => 'Left';

  @override
  String get sideRight => 'Right';

  @override
  String get sideTop => 'Top';

  @override
  String get sideBottom => 'Bottom';

  @override
  String sizeLimits(int minW, int minH, int maxW, int maxH) {
    return 'Allowed are $minW × $minH to $maxW × $maxH fields.';
  }

  @override
  String cutOff(int n) {
    return 'Cities and units outside removed: $n';
  }

  @override
  String unitsDropped(int n) {
    return 'Units that no longer fit removed: $n';
  }

  @override
  String get unitsWillGo =>
      'Some units on the map do not exist in these rules. They will disappear when you go back.';

  @override
  String tooManyUnits(int n) {
    return 'A map cannot hold more than $n units.';
  }

  @override
  String unitNotHere(String unit) {
    return '$unit: cannot stand here.';
  }

  @override
  String get toolLook => 'Look';

  @override
  String get toolGround => 'Ground';

  @override
  String get toolCity => 'City';

  @override
  String get toolUnit => 'Unit';

  @override
  String get toolErase => 'Eraser';

  @override
  String get lookHint =>
      'Drag to move the map. Tap a city or unit to change it.';

  @override
  String get eraseHint =>
      'Takes units away first, then cities, oil and roads. Two fingers move the map.';

  @override
  String brushSize(int n) {
    return 'Brush size $n';
  }

  @override
  String get groundSea => 'Sea';

  @override
  String get groundLand => 'Land';

  @override
  String get road => 'Road';

  @override
  String get oil => 'Oil';

  @override
  String get sideYou => 'You';

  @override
  String get sideOpponent => 'Opponent';

  @override
  String get sideNobody => 'Free';

  @override
  String get nameOfCity => 'Name of the city';

  @override
  String get cityPercent => 'Efficiency in %';

  @override
  String get cityIsGoal => 'Part of the goal';

  @override
  String get removeCity => 'Remove city';

  @override
  String get removeUnit => 'Remove unit';

  @override
  String get hitPoints => 'Hit points';

  @override
  String get tagTarget => 'Target';

  @override
  String get tagKeep => 'Protect';

  @override
  String get tagHunt => 'Bonus star';

  @override
  String get goalHeading => 'Goal';

  @override
  String get goalKindConquer => 'Conquer cities';

  @override
  String get goalKindDefend => 'Hold a city';

  @override
  String get goalKindAshore => 'Land armies';

  @override
  String get goalKindRaze => 'Take a city from the opponent';

  @override
  String get goalKindSink => 'Destroy certain units';

  @override
  String get goalKindHave => 'Build up units';

  @override
  String get goalKindOwn => 'Own a number of cities';

  @override
  String get goalSecret => 'Hidden';

  @override
  String get goalSecretHint => 'The player has to find the cities first.';

  @override
  String get goalSinkHint =>
      'Tap one of the opponent’s units in the editor and mark it as “Target”.';

  @override
  String get noCityYet => 'There is no suitable city on the map yet.';

  @override
  String ownGoalConquer(String cities) {
    return 'Conquer $cities.';
  }

  @override
  String get ownGoalFind => 'Find the hidden cities and conquer them.';

  @override
  String ownGoalDefend(String city) {
    return 'Hold $city until the time is up.';
  }

  @override
  String ownGoalAshore(int n, String city) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n armies',
      one: '1 army',
    );
    return 'Bring $_temp0 to the island of $city.';
  }

  @override
  String ownGoalSink(String units) {
    return 'Destroy: $units.';
  }

  @override
  String ownGoalHave(int n, String unit) {
    return 'Own $n × $unit at the same time.';
  }

  @override
  String ownGoalRaze(String city) {
    return 'Take $city from the opponent.';
  }

  @override
  String ownGoalOwn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cities at the same time',
      one: '1 city',
    );
    return 'Own $_temp0.';
  }

  @override
  String goalMarked(int n) {
    return 'Destroy the targets ($n)';
  }

  @override
  String get bonusHeading => 'Bonus stars';

  @override
  String get bonusHint =>
      'Optional, up to three. They count at the moment the goal is reached.';

  @override
  String get addBonus => 'Add a bonus star';

  @override
  String get bonusKindWithin => 'Be quick';

  @override
  String get bonusKindKeep => 'Protect units';

  @override
  String get bonusKindHunt => 'Destroy units';

  @override
  String get bonusKindOwns => 'Own cities';

  @override
  String tagHint(String tag) {
    return 'Tap the units in the editor and mark them as “$tag”.';
  }

  @override
  String ownBonusKeep(String units) {
    return 'None of these is lost: $units';
  }

  @override
  String ownBonusHunt(String units) {
    return 'Also destroyed: $units';
  }

  @override
  String ownBonusOwns(String cities) {
    return 'In your hands at the end: $cities';
  }

  @override
  String get timeHeading => 'Time';

  @override
  String get timeLimit => 'Time limit';

  @override
  String get timeHint => 'Applies to “Normal”. “Easy” and “Hard” adjust it.';

  @override
  String get noTimeLimit =>
      'Without a limit it goes on until the goal is reached or nothing is left.';

  @override
  String get opponentHeading => 'Opponent';

  @override
  String get opponentHint =>
      'This is how well it plays on “Normal”; “Easy” and “Hard” are one step below and above.';

  @override
  String get opponentSleeps => 'Does nothing';

  @override
  String get opponentSleepsHint =>
      'Its cities and units are there but never act.';

  @override
  String get textsHeading => 'Story';

  @override
  String get textBefore => 'Before the mission';

  @override
  String get textAfter => 'After the victory';

  @override
  String get supplyAtBegin => 'Supplies per city at the start';

  @override
  String get pictureHeading => 'Picture';

  @override
  String get pictureSuggested =>
      'Suggested from the map, the units and the goal';

  @override
  String get pictureChange => 'Design the picture';

  @override
  String get pictureRoll => 'Roll the dice';

  @override
  String get pictureSuggest => 'Back to the suggestion';

  @override
  String get pictureTime => 'Time of day';

  @override
  String get picturePlace => 'Landscape';

  @override
  String get pictureSky => 'Weather';

  @override
  String get pictureExtras => 'Also there';

  @override
  String get pictureUnits => 'Units';

  @override
  String get pictureFront => 'In front';

  @override
  String get pictureBack => 'Behind';

  @override
  String get pictureShape => 'Other hills and houses';

  @override
  String get pictureOfGame => 'Or a picture from the game';

  @override
  String get timeDawn => 'Morning';

  @override
  String get timeDay => 'Day';

  @override
  String get timeDusk => 'Evening';

  @override
  String get timeNight => 'Night';

  @override
  String get placeSea => 'Open sea';

  @override
  String get placeCoast => 'Coast';

  @override
  String get placePlains => 'Plains';

  @override
  String get placeMountains => 'Mountains';

  @override
  String get placeWinter => 'Winter';

  @override
  String get placeTown => 'Large city';

  @override
  String get skyClear => 'Clear';

  @override
  String get skyClouds => 'Clouds';

  @override
  String get skyFog => 'Fog';

  @override
  String get skyRain => 'Rain';

  @override
  String get skySnow => 'Snow';

  @override
  String get extraSmoke => 'Smoke';

  @override
  String get extraBlast => 'Explosion';

  @override
  String get extraLights => 'Searchlights';

  @override
  String get extraBirds => 'Birds';

  @override
  String get extraPlanes => 'Aircraft';

  @override
  String get extraFort => 'Fort';

  @override
  String get extraDerrick => 'Derricks';

  @override
  String get extraFlag => 'Flag';

  @override
  String get editCampaign => 'Edit campaign';

  @override
  String get campaignIntroLabel => 'What it is about';

  @override
  String get campaignDoneLabel => 'After the last mission';

  @override
  String get noMissionsYet => 'No missions yet.';

  @override
  String get addMission => 'Add a mission';

  @override
  String get removeMission => 'Remove mission';

  @override
  String problemNoCity(String player) {
    return '$player has no city.';
  }

  @override
  String get problemNobody => 'You have neither a city nor a unit.';

  @override
  String get problemNoOpponent => 'The opponent has neither a city nor a unit.';

  @override
  String get problemTooMany =>
      'A scenario is only for you and one opponent. Cities and units of players 3 and 4 have to go.';

  @override
  String get problemGoalCities =>
      'The goal names no city that you do not already own.';

  @override
  String get problemGoalCity => 'The goal lacks its city.';

  @override
  String get problemGoalOwnCity =>
      'The city you are to hold has to be yours at the start.';

  @override
  String get problemGoalEnemyCity =>
      'The city in the goal has to belong to the opponent at the start.';

  @override
  String get problemGoalNeedsTime => 'Holding a city needs a time limit.';

  @override
  String get problemGoalTargets => 'No unit is marked as “Target”.';

  @override
  String get problemGoalType =>
      'The unit in the goal does not exist in these rules.';

  @override
  String get problemGoalCount =>
      'The number in the goal is reached from the start or impossible.';

  @override
  String get problemBonusKeep =>
      'No unit is marked as “Protect” for the bonus star.';

  @override
  String get problemBonusHunt =>
      'No unit is marked as “Bonus star” for the bonus star.';

  @override
  String get problemBonusCities => 'A bonus star names no city.';

  @override
  String get problemBonusWithin =>
      'The bonus star for time has to be below the time limit.';

  @override
  String get manualWorkshop => 'Your own maps';

  @override
  String get manualWorkshopText =>
      '“Missions”, “My own” is where your own maps, scenarios and campaigns are made. A map is for ordinary games with two to four players, on this device or online. A scenario is an assignment for you alone against the computer. A campaign puts such assignments in a row.\n\nThe easiest start is a random map or a copy of a mission from the game. With “Empty sea” you draw everything yourself.\n\nIn the editor you choose the tool at the bottom. “Ground” paints with your finger, the circle on the left changes the brush size. “City” and “Unit” place something with a tap. Put a unit on a suitable ship to load it. The eraser takes units away first, then cities. Two fingers always move and zoom the map; with “Look”, “City” and “Unit” one is enough. Everything is saved at once and can be undone.\n\nWith “Look”, tap a city or unit to change its name, owner, hit points or cargo. In scenarios this is also where units get their mark: “Target” for what has to be destroyed, “Protect” and “Bonus star” for the stars.\n\nThe sliders at the top open the goal, time limit, opponent, story, picture and rules. The picture is made of painted pieces suggested to suit your map: time of day, landscape, weather and units. You can change each of them, roll the dice or take a picture from the game.\n\nThe arrow at the top starts a trial that saves nothing and earns no stars. If something is missing, it tells you what. Whether an assignment can be won only shows when you play it.\n\nIf you change the goal or the bonus stars, the stars for them are lost. Games already begun go on as they were.\n\n“Pass on” turns your work into a link with a QR code for friends. For this it lies on the server, without a public list. After a change you upload the new version under the same link, and you can delete it at any time. Without a server, a file or a text does it. “Import” accepts any of them. The backup includes everything as well. Your own maps do not count in the career.\n\nOnline: choose “Play online” in the menu of a map, or “Your own map” when you create a game. The map is sent to the server, and the others have nothing to load. Before the start they are told that you know the map, and they only see what they explore. In games visible to everyone, invented names for places take the place of yours.';

  @override
  String get awardFirstMission => 'First assignment';

  @override
  String get awardFirstMissionHint =>
      'Completed a campaign mission or a scenario';

  @override
  String get awardTraining => 'Basic training';

  @override
  String get awardTrainingHint =>
      'Completed all exercises of the basic training';

  @override
  String get awardAllCourses => 'Graduate';

  @override
  String get awardAllCoursesHint => 'Completed all exercises of all courses';

  @override
  String get awardFogWar => 'The fog lifts';

  @override
  String get awardFogWarHint => 'Completed all missions of “The Fog War”';

  @override
  String get awardHighlands => 'Peace in the highlands';

  @override
  String get awardHighlandsHint => 'Completed all missions of “The Highlands”';

  @override
  String get awardStormPetrel => 'After the storm';

  @override
  String get awardStormPetrelHint => 'Completed all missions of “Petrel”';

  @override
  String get awardAllScenarios => 'In any situation';

  @override
  String get awardAllScenariosHint => 'Completed all scenarios';

  @override
  String get awardHardMission => 'Under pressure';

  @override
  String get awardHardMissionHint => 'Completed a mission on “Hard”';

  @override
  String get awardAllStars => 'Starry sky';

  @override
  String get awardAllStarsHint => 'Collected all stars of a campaign';

  @override
  String get awardHardCampaign => 'Iron will';

  @override
  String get awardHardCampaignHint =>
      'Completed every mission of a campaign on “Hard”';

  @override
  String get awardsGames => 'Games';

  @override
  String get mapHeading => 'Map';

  @override
  String get mapRolled => 'Random';

  @override
  String get mapOwn => 'Your own map';

  @override
  String get noOwnMaps =>
      'You have no playable map of your own yet. Draw one under “Missions”, “My own”.';

  @override
  String mapTooFull(int cities, int units) {
    return 'This map is too crowded for online games: at most $cities cities and $units units, including cargo.';
  }

  @override
  String get ownMapOnline =>
      'You play the colour of player 1. Before the start, the others are told that you know the map already. They only see the names of cities they have found.';

  @override
  String get ownMapVisible =>
      'If the game is visible to everyone, the name of the map and your names for places are left out.';

  @override
  String drawnMap(String name) {
    return 'Map: $name';
  }

  @override
  String drawnBy(String name) {
    return '$name has drawn this map and knows it already.';
  }

  @override
  String get openDrawn =>
      'Hand-drawn map: whoever created the game knows it already.';

  @override
  String get playOnline => 'Play online';

  @override
  String get asLink => 'Link and QR code';

  @override
  String get shareByLink => 'Pass on by link';

  @override
  String get publish => 'Create link';

  @override
  String publishHint(String name) {
    return '“$name” is copied to the server, and you get a link and a QR code for it. Whoever has the link can look at it and take it over. There is no public list.';
  }

  @override
  String get publishPrivacy =>
      'Put nothing personal into names and texts, as a link can be passed on. You can delete it at any time. If nobody opens it for a year, it disappears by itself.';

  @override
  String inviteText(String link) {
    return 'Play Fogfront with me: $link';
  }

  @override
  String mapText(String link) {
    return 'Play this map in Fogfront: $link';
  }

  @override
  String shareLinkText(String name, String link) {
    return '“$name” for Fogfront: $link';
  }

  @override
  String get linkHint =>
      'The link opens in the browser or in the app. It can also be imported under “My own”.';

  @override
  String get publishedOlder =>
      'You have changed something since. The link still leads to the old version.';

  @override
  String get publishAgain => 'Upload the new version';

  @override
  String get publishedAgain => 'The link now leads to the new version.';

  @override
  String get unpublish => 'Delete link';

  @override
  String get unpublishQuestion =>
      'The link will no longer work. Whoever has taken over the work keeps it, and so do you.';

  @override
  String get deleteLinkToo => 'Its link is deleted as well.';

  @override
  String get deleteAnyway =>
      'The link could not be deleted. Delete the work here anyway? Then you can no longer end the link. It disappears once nobody has opened it for a year.';

  @override
  String get sharedWork => 'For you';

  @override
  String sharedWorkFrom(String server) {
    return 'Passed on through $server';
  }

  @override
  String get takeWork => 'Add to my own';

  @override
  String get workKnown => 'You have exactly this already.';

  @override
  String get showOwn => 'Show my own';

  @override
  String workOther(String name) {
    return 'You already have another version of this: “$name”. Replacing it loses your own changes to it.';
  }

  @override
  String get replaceWork => 'Replace with this one';

  @override
  String get keepBoth => 'Keep both';

  @override
  String get reportWork => 'Report content';

  @override
  String get reportWorkQuestion =>
      'Does it contain anything illegal or insulting? After your report nobody can open it until the operator of the server has checked it.';

  @override
  String get reportNow => 'Report';

  @override
  String get reported =>
      'Thank you. The content is blocked until it has been checked.';

  @override
  String get srvUnknownWork => 'This link no longer exists.';

  @override
  String get srvBlocked =>
      'This content was reported and is blocked until the operator has checked it.';

  @override
  String get createOnlineHint =>
      'You get a code, a link and a QR code to invite others.';

  @override
  String get wayOpenGames => 'Join without an invitation, on the public server';

  @override
  String get joinOnlineHint => 'With the code or link you were given';

  @override
  String get scanHint => 'Invitations and maps from friends';

  @override
  String get settingsMap => 'Map';

  @override
  String get settingsTurns => 'Turns';

  @override
  String get settingsSound => 'Sound';

  @override
  String get settingsApp => 'About the app';

  @override
  String get autoCargoHint => 'Only for this game';

  @override
  String severalUnits(int count, String unit) {
    return '$count × $unit';
  }

  @override
  String get showEach => 'Show each';

  @override
  String get showLess => 'Show as one';

  @override
  String get optionCapital => 'Capital';

  @override
  String get optionCapitalHint =>
      'Whoever loses the city they began in is out. Troops inside defend it';

  @override
  String get optionHighGround => 'High ground';

  @override
  String get optionHighGroundHint =>
      'From hills and mountains, land units see one field further';

  @override
  String get optionWoodland => 'Hidden in the woods';

  @override
  String get optionWoodlandHint =>
      'Land units in forests are only seen from right next to them';

  @override
  String get manualCapitalText =>
      'The city you begin in is your capital, marked by a golden star. If you lose it, you are out at once, no matter how much else you own. Your other cities become neutral and your units disappear. The same goes for your opponents.\n\nYou only learn where the capital of an opponent is once you have discovered the city.\n\nUnlike elsewhere, troops defend the capital they are in: armies, tanks and engineers. Attackers have to beat them one by one before they can take the city. So always leave a few armies there. Bombers and ships that fire at cities can weaken the garrison.\n\nA nuclear missile that wipes out a capital defeats its owner as well.';

  @override
  String get manualHighGroundText =>
      'Land units on hills and in mountains see one field further than usual. This includes guns and forts, but not troops on board a helicopter.\n\nThis makes high ground a good post: you notice opponents earlier, and guns behind it find their target.';

  @override
  String get manualWoodlandText =>
      'Land units in forests are only noticed from right next to them. This goes for everybody: cities, aircraft, ships and troops. Forts and other buildings cannot be hidden.\n\nSo you can wait in the woods or sneak up unnoticed. But there may be somebody in any forest. If everything is visible from the start, the option has no effect.';

  @override
  String get capitalYours =>
      'Your capital: if it falls, you are out. Troops inside defend it.';

  @override
  String get capitalTheirs =>
      'Capital: if it falls, the opponent is beaten. Beat the troops inside first.';

  @override
  String get planIfEmpty => 'without a garrison';

  @override
  String get groundWideView => 'Troops see one field further from here.';

  @override
  String get groundHides =>
      'Troops here are only seen from right next to them.';

  @override
  String get eliminatedCapital => 'Your capital has fallen.';

  @override
  String get editorCapitalHint =>
      'One per player. If none is set, the game picks the best city';

  @override
  String get skirmish => 'Skirmish (trial)';

  @override
  String get skirmishAbout =>
      'A short battle on land with rules of its own. This is a trial: only one battle is kept, and it does not count in the career.';

  @override
  String skirmishContinue(int n) {
    return 'Continue · turn $n';
  }

  @override
  String get skirmishSize => 'Map';

  @override
  String get skirmishSmall => 'Small';

  @override
  String get skirmishMedium => 'Medium';

  @override
  String get skirmishFoe => 'Opponent';

  @override
  String get skirmishFog => 'Fog';

  @override
  String get skirmishFogHint =>
      'You only see opponents within sight, and in the woods only from close by';

  @override
  String get skirmishStart => 'Start the battle';

  @override
  String get skirmishReplace => 'The saved battle will be lost.';

  @override
  String get skirmishRules => 'In short';

  @override
  String get skirmishRulesText =>
      '**Goal:** Capture the enemy headquarters with the golden star, or destroy all troops.\n\n**Supplies:** Each of your cities, barracks and the headquarters bring 10 per turn. Use them to buy new troops in barracks. They move from the next turn on.\n\n**Moving:** Only across and up or down, one troop per field. First choose where to go, then what to do there. Moves that were carried out cannot be taken back.\n\n**Fighting:** Every troop has a strength from 1 to 10. Whoever is attacked and survives strikes back, but only with what is left. So attacking first is an advantage. What to expect is shown beforehand.\n\n**Cover:** Forests, hills, mountains and cities protect. Roads do not.\n\n**Long range:** Artillery and rocket launchers move or fire, never both in one turn. They hit nothing right next to them, but nobody strikes back.\n\n**Capturing:** Only armies and anti-tank troops. At full strength it takes two turns, damaged ones need longer. Whoever leaves starts over.\n\n**Repairs:** In your own cities, up to 2 strength come back each turn, for supplies. Two damaged troops of the same kind can be merged.\n\n**Trucks:** Carry one troop on foot and let it off next to them.';

  @override
  String get troopAntiTank => 'Anti-tank troops';

  @override
  String get troopScout => 'Scout car';

  @override
  String get troopHeavyTank => 'Heavy tank';

  @override
  String get troopRockets => 'Rocket launcher';

  @override
  String get troopArtillery => 'Artillery';

  @override
  String get troopInfantryHint => 'Captures cities. Weak against all armor';

  @override
  String get troopAntiTankHint =>
      'Strong against tanks and vehicles, captures as well. Slow, but good in the mountains';

  @override
  String get troopScoutHint =>
      'Sees 5 fields far and is fast. Good against troops on foot';

  @override
  String get troopTruckHint =>
      'Takes a troop on foot to the front quickly. Does not fight';

  @override
  String get troopTankHint => 'Fast and versatile';

  @override
  String get troopHeavyTankHint => 'Beats every normal tank, but is expensive';

  @override
  String get troopArtilleryHint =>
      'Hits at 2 to 3 fields without being struck back. Needs protection';

  @override
  String get troopRocketsHint =>
      'Hits at 3 to 5 fields, very strong. Needs protection';

  @override
  String skirmishFunds(int n, int more) {
    return '$n supplies, $more more per turn';
  }

  @override
  String get skirmishBuy => 'New troop';

  @override
  String skirmishStats(int n, int speed, int sight) {
    return 'Strength $n · movement $speed · sight $sight';
  }

  @override
  String skirmishTaking(int n) {
    return 'Capturing: $n of 20';
  }

  @override
  String skirmishPassenger(String name) {
    return 'On board: $name';
  }

  @override
  String skirmishCover(int n) {
    return 'Cover $n';
  }

  @override
  String get skirmishStay => 'Stay here';

  @override
  String get skirmishTake => 'Capture';

  @override
  String get skirmishBoard => 'Get on';

  @override
  String get skirmishMerge => 'Merge';

  @override
  String get skirmishUnload => 'Let off';

  @override
  String get skirmishUnloadWhere => 'Tap the field to let them off.';

  @override
  String get skirmishAttack => 'Attack';

  @override
  String skirmishForecast(String name, int before, String after) {
    return '$name: strength from $before to $after';
  }

  @override
  String get skirmishYou => 'You';

  @override
  String get skirmishNoReturn => 'No return strike';

  @override
  String get skirmishHint => 'Tap a troop or barracks.';

  @override
  String get skirmishMoveHint =>
      'Tap a bright field or an opponent marked in red.';

  @override
  String skirmishNext(int n) {
    return 'Next ($n)';
  }

  @override
  String get skirmishTheirTurn => 'The opponent is moving …';

  @override
  String skirmishHandOver(int n) {
    return 'It is the turn of player $n';
  }

  @override
  String get skirmishAmbush => 'Ambush! Somebody was hiding there.';

  @override
  String get skirmishGiveUpQuestion => 'The battle will be lost.';

  @override
  String skirmishEndQuestion(int n) {
    return '$n troops can still move.';
  }

  @override
  String skirmishPlayerWon(int n) {
    return 'Player $n has won';
  }

  @override
  String get skirmishAgain => 'New battle';

  @override
  String get fieldPlain => 'Plain';

  @override
  String get fieldRoad => 'Road';

  @override
  String get fieldHills => 'Hills';

  @override
  String get fieldMountain => 'Mountains';

  @override
  String get fieldWoods => 'Forest';

  @override
  String get fieldCity => 'City';

  @override
  String get fieldBarracks => 'Barracks';

  @override
  String get fieldHeadquarters => 'Headquarters';

  @override
  String get fieldWater => 'Water';

  @override
  String get skirmishWon => 'Victory';

  @override
  String get skirmishGiveUp => 'Give up';
}
