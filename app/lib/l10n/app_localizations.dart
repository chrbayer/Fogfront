import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Fogfront'**
  String get appTitle;

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get newGame;

  /// No description provided for @turnN.
  ///
  /// In en, this message translates to:
  /// **'Turn {n}'**
  String turnN(int n);

  /// No description provided for @finished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finished;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'This saved game cannot be read.'**
  String get loadFailed;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'The game could not be saved.'**
  String get saveFailed;

  /// No description provided for @players.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get players;

  /// No description provided for @playerN.
  ///
  /// In en, this message translates to:
  /// **'Player {n}'**
  String playerN(int n);

  /// No description provided for @mapSize.
  ///
  /// In en, this message translates to:
  /// **'Map size'**
  String get mapSize;

  /// No description provided for @sizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get sizeSmall;

  /// No description provided for @sizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get sizeMedium;

  /// No description provided for @sizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get sizeLarge;

  /// No description provided for @landShare.
  ///
  /// In en, this message translates to:
  /// **'Land'**
  String get landShare;

  /// No description provided for @landLow.
  ///
  /// In en, this message translates to:
  /// **'Islands'**
  String get landLow;

  /// No description provided for @landMedium.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get landMedium;

  /// No description provided for @landHigh.
  ///
  /// In en, this message translates to:
  /// **'Continents'**
  String get landHigh;

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'Start game'**
  String get startGame;

  /// No description provided for @mapFailed.
  ///
  /// In en, this message translates to:
  /// **'No suitable map found. Please try again.'**
  String get mapFailed;

  /// No description provided for @passDevice.
  ///
  /// In en, this message translates to:
  /// **'Pass the device to'**
  String get passDevice;

  /// No description provided for @startTurn.
  ///
  /// In en, this message translates to:
  /// **'Start turn'**
  String get startTurn;

  /// No description provided for @backToMenu.
  ///
  /// In en, this message translates to:
  /// **'Main menu'**
  String get backToMenu;

  /// No description provided for @gameWon.
  ///
  /// In en, this message translates to:
  /// **'{name} wins'**
  String gameWon(String name);

  /// No description provided for @gameWonDetail.
  ///
  /// In en, this message translates to:
  /// **'The war was decided in turn {n}.'**
  String gameWonDetail(int n);

  /// No description provided for @showMap.
  ///
  /// In en, this message translates to:
  /// **'Look at the map'**
  String get showMap;

  /// No description provided for @army.
  ///
  /// In en, this message translates to:
  /// **'Army'**
  String get army;

  /// No description provided for @fighter.
  ///
  /// In en, this message translates to:
  /// **'Fighter'**
  String get fighter;

  /// No description provided for @destroyer.
  ///
  /// In en, this message translates to:
  /// **'Destroyer'**
  String get destroyer;

  /// No description provided for @submarine.
  ///
  /// In en, this message translates to:
  /// **'Submarine'**
  String get submarine;

  /// No description provided for @transport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get transport;

  /// No description provided for @cruiser.
  ///
  /// In en, this message translates to:
  /// **'Cruiser'**
  String get cruiser;

  /// No description provided for @carrier.
  ///
  /// In en, this message translates to:
  /// **'Carrier'**
  String get carrier;

  /// No description provided for @battleship.
  ///
  /// In en, this message translates to:
  /// **'Battleship'**
  String get battleship;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @cities.
  ///
  /// In en, this message translates to:
  /// **'Cities'**
  String get cities;

  /// No description provided for @neutralCity.
  ///
  /// In en, this message translates to:
  /// **'Neutral city'**
  String get neutralCity;

  /// No description provided for @cityOf.
  ///
  /// In en, this message translates to:
  /// **'City of {name}'**
  String cityOf(String name);

  /// No description provided for @nothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing'**
  String get nothing;

  /// No description provided for @production.
  ///
  /// In en, this message translates to:
  /// **'Production'**
  String get production;

  /// No description provided for @turnsLeft.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 turn left} other{{n} turns left}}'**
  String turnsLeft(int n);

  /// No description provided for @turns.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 turn} other{{n} turns}}'**
  String turns(int n);

  /// No description provided for @progressWarning.
  ///
  /// In en, this message translates to:
  /// **'Changing discards the progress so far. You can change back until the turn ends.'**
  String get progressWarning;

  /// No description provided for @rallyPoint.
  ///
  /// In en, this message translates to:
  /// **'Rally point'**
  String get rallyPoint;

  /// No description provided for @setRallyPoint.
  ///
  /// In en, this message translates to:
  /// **'Set rally point'**
  String get setRallyPoint;

  /// No description provided for @clearRallyPoint.
  ///
  /// In en, this message translates to:
  /// **'Remove rally point'**
  String get clearRallyPoint;

  /// No description provided for @unitsHere.
  ///
  /// In en, this message translates to:
  /// **'Units here'**
  String get unitsHere;

  /// No description provided for @movesOf.
  ///
  /// In en, this message translates to:
  /// **'Moves {a}/{b}'**
  String movesOf(int a, int b);

  /// No description provided for @hpOf.
  ///
  /// In en, this message translates to:
  /// **'Hits {a}/{b}'**
  String hpOf(int a, int b);

  /// No description provided for @fuelOf.
  ///
  /// In en, this message translates to:
  /// **'Fuel for {n, plural, =1{1 turn} other{{n} turns}}'**
  String fuelOf(int n);

  /// No description provided for @cargoOf.
  ///
  /// In en, this message translates to:
  /// **'Cargo {a}/{b}'**
  String cargoOf(int a, int b);

  /// No description provided for @orderSentry.
  ///
  /// In en, this message translates to:
  /// **'On sentry'**
  String get orderSentry;

  /// No description provided for @orderExplore.
  ///
  /// In en, this message translates to:
  /// **'Exploring'**
  String get orderExplore;

  /// No description provided for @orderRefuels.
  ///
  /// In en, this message translates to:
  /// **'Exploring (refuelling)'**
  String get orderRefuels;

  /// No description provided for @orderMoves.
  ///
  /// In en, this message translates to:
  /// **'Exploring (changing base)'**
  String get orderMoves;

  /// No description provided for @orderGoTo.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get orderGoTo;

  /// No description provided for @orderPatrol.
  ///
  /// In en, this message translates to:
  /// **'On patrol'**
  String get orderPatrol;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @sentry.
  ///
  /// In en, this message translates to:
  /// **'Sentry'**
  String get sentry;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @patrol.
  ///
  /// In en, this message translates to:
  /// **'Patrol'**
  String get patrol;

  /// No description provided for @disband.
  ///
  /// In en, this message translates to:
  /// **'Disband'**
  String get disband;

  /// No description provided for @cancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get cancelOrder;

  /// No description provided for @loadAll.
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get loadAll;

  /// No description provided for @unloadAll.
  ///
  /// In en, this message translates to:
  /// **'Unload'**
  String get unloadAll;

  /// No description provided for @goAshore.
  ///
  /// In en, this message translates to:
  /// **'Ashore'**
  String get goAshore;

  /// No description provided for @disbandQuestion.
  ///
  /// In en, this message translates to:
  /// **'Disband this unit including its cargo?'**
  String get disbandQuestion;

  /// No description provided for @go.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get go;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @routeTurns.
  ///
  /// In en, this message translates to:
  /// **'Arrives in {n, plural, =1{1 turn} other{{n} turns}}'**
  String routeTurns(int n);

  /// No description provided for @arrivesNow.
  ///
  /// In en, this message translates to:
  /// **'Arrives this turn'**
  String get arrivesNow;

  /// No description provided for @noRoute.
  ///
  /// In en, this message translates to:
  /// **'No route there'**
  String get noRoute;

  /// No description provided for @choosePatrol.
  ///
  /// In en, this message translates to:
  /// **'Tap the other end of the patrol.'**
  String get choosePatrol;

  /// No description provided for @chooseRally.
  ///
  /// In en, this message translates to:
  /// **'Tap where new units should go.'**
  String get chooseRally;

  /// No description provided for @nextUnit.
  ///
  /// In en, this message translates to:
  /// **'Next ({n})'**
  String nextUnit(int n);

  /// No description provided for @endTurn.
  ///
  /// In en, this message translates to:
  /// **'End turn'**
  String get endTurn;

  /// No description provided for @endTurnQuestion.
  ///
  /// In en, this message translates to:
  /// **'End your turn?'**
  String get endTurnQuestion;

  /// No description provided for @warnUnits.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 unit has} other{{n} units have}} no orders yet.'**
  String warnUnits(int n);

  /// No description provided for @warnCities.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 city builds} other{{n} cities build}} nothing.'**
  String warnCities(int n);

  /// No description provided for @warnFuel.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 unit will} other{{n} units will}} crash without fuel.'**
  String warnFuel(int n);

  /// No description provided for @fastForward.
  ///
  /// In en, this message translates to:
  /// **'Fast forward'**
  String get fastForward;

  /// No description provided for @fastForwardHint.
  ///
  /// In en, this message translates to:
  /// **'End the turn and carry out standing orders until something happens'**
  String get fastForwardHint;

  /// No description provided for @yourTurnAgain.
  ///
  /// In en, this message translates to:
  /// **'Turn {n}: it is your turn again.'**
  String yourTurnAgain(int n);

  /// No description provided for @evSkipped.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 turn} other{{n} turns}} skipped'**
  String evSkipped(int n);

  /// No description provided for @sight.
  ///
  /// In en, this message translates to:
  /// **'Sight'**
  String get sight;

  /// No description provided for @sightFog.
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get sightFog;

  /// No description provided for @sightMap.
  ///
  /// In en, this message translates to:
  /// **'Known map'**
  String get sightMap;

  /// No description provided for @sightAll.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get sightAll;

  /// No description provided for @sightFogHint.
  ///
  /// In en, this message translates to:
  /// **'You have to explore the map first. This is how the game is meant.'**
  String get sightFogHint;

  /// No description provided for @sightMapHint.
  ///
  /// In en, this message translates to:
  /// **'Everybody knows land and cities from the beginning. Units and captured cities are only seen close by.'**
  String get sightMapHint;

  /// No description provided for @sightAllHint.
  ///
  /// In en, this message translates to:
  /// **'Everybody sees everything except submarines and the inside of foreign cities.'**
  String get sightAllHint;

  /// No description provided for @skipIdle.
  ///
  /// In en, this message translates to:
  /// **'Skip empty turns'**
  String get skipIdle;

  /// No description provided for @skipIdleHint.
  ///
  /// In en, this message translates to:
  /// **'While a player has no units and all their cities are building'**
  String get skipIdleHint;

  /// No description provided for @human.
  ///
  /// In en, this message translates to:
  /// **'Human'**
  String get human;

  /// No description provided for @computerEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get computerEasy;

  /// No description provided for @computerNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get computerNormal;

  /// No description provided for @computerHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get computerHard;

  /// No description provided for @computerVeryHard.
  ///
  /// In en, this message translates to:
  /// **'Very hard'**
  String get computerVeryHard;

  /// No description provided for @computerVeryHardHint.
  ///
  /// In en, this message translates to:
  /// **'“Very hard” plays like “Hard” but builds a fifth faster than you.'**
  String get computerVeryHardHint;

  /// No description provided for @computerN.
  ///
  /// In en, this message translates to:
  /// **'Computer {n}'**
  String computerN(int n);

  /// No description provided for @needsHuman.
  ///
  /// In en, this message translates to:
  /// **'At least one human has to play.'**
  String get needsHuman;

  /// No description provided for @computerThinking.
  ///
  /// In en, this message translates to:
  /// **'The computer is playing …'**
  String get computerThinking;

  /// No description provided for @defeat.
  ///
  /// In en, this message translates to:
  /// **'Defeat'**
  String get defeat;

  /// No description provided for @defeatDetail.
  ///
  /// In en, this message translates to:
  /// **'No human player is left in turn {n}.'**
  String defeatDetail(int n);

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @reportEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing happened since your last turn.'**
  String get reportEmpty;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @resign.
  ///
  /// In en, this message translates to:
  /// **'Resign'**
  String get resign;

  /// No description provided for @playOut.
  ///
  /// In en, this message translates to:
  /// **'Let the computer go on'**
  String get playOut;

  /// No description provided for @playOutHint.
  ///
  /// In en, this message translates to:
  /// **'The computer can also take over your side and play to the end. Then you see in time lapse how it would have gone.'**
  String get playOutHint;

  /// No description provided for @playOutOnline.
  ///
  /// In en, this message translates to:
  /// **'For this, your device fetches the game from the server. Afterwards you find the result among the saved games.'**
  String get playOutOnline;

  /// No description provided for @playingOut.
  ///
  /// In en, this message translates to:
  /// **'The computer plays to the end …'**
  String get playingOut;

  /// No description provided for @playedOutWon.
  ///
  /// In en, this message translates to:
  /// **'The computer would still have won for you'**
  String get playedOutWon;

  /// No description provided for @playedOutOpen.
  ///
  /// In en, this message translates to:
  /// **'No decision'**
  String get playedOutOpen;

  /// No description provided for @playedOutDetail.
  ///
  /// In en, this message translates to:
  /// **'You gave up in turn {from}, the computer went on until turn {to}.'**
  String playedOutDetail(int from, int to);

  /// No description provided for @playedOutSince.
  ///
  /// In en, this message translates to:
  /// **'From turn {n} on, the computer plays for {name}.'**
  String playedOutSince(int n, String name);

  /// No description provided for @resignQuestion.
  ///
  /// In en, this message translates to:
  /// **'Give up? Your units disappear and your cities become neutral.'**
  String get resignQuestion;

  /// No description provided for @helpMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get helpMap;

  /// No description provided for @helpMapText.
  ///
  /// In en, this message translates to:
  /// **'Drag to move the map, pinch to zoom.\n\nThe overview at the bottom shows the whole map. Tap or drag on it to move the view. When you are at the lower right end of the map, it changes to the left side.\n\nEvery city has a name. It is shown on the map, in the report and in the lists: “Army near Norhaven” tells you which one is meant. All players see the same names. In the settings you can hide them on the map.\n\nThe small sign at the lower right of a city shows what it is building.\n\nTouch and hold a city or unit to open it. Hold an empty field to add a rally area there. Within a rally area, this lets you manage it. If you hold a unit and keep dragging, you draw a frame that chooses several.\n\nBright fields are within reach of the selected unit this turn.\n\nFaint units are out of sight. If one only passed by, dots show its way to where you saw it last. The report lists it as “Passed by”, and a tap on that leads to the place. After your turn it disappears again.\n\nAt the begin of your turn you briefly see how the enemies in your sight have moved, then the fights. A tap skips it, and you can switch it off in the settings.\n\nSmoke and wrecks show where you saw a fight in the last three turns. The better one of your cities works, the larger it is drawn. You can switch off the smoke and the moving water in the settings.'**
  String get helpMapText;

  /// No description provided for @helpOrders.
  ///
  /// In en, this message translates to:
  /// **'Moving and orders'**
  String get helpOrders;

  /// No description provided for @helpOrdersText.
  ///
  /// In en, this message translates to:
  /// **'Tap a field next to the unit to move or attack.\n\nTap a field further away to see the route, tap it again or tap “Go” to set off. “Cancel” drops the plan, then you can tap another unit. Patrols, roads and rally points are planned the same way.\n\nThe cross next to the unit or a tap on the unit itself deselects it. It goes on waiting, and you can tap cities and other units at your leisure. If you selected a unit yourself, the app does not move on to the next one after its order.\n\nIf there are units of yours in a city or on a ship, you can select them below after the first tap.\n\nIf the map is zoomed out far, the app also asks before a step to the next field.\n\nThe grid symbol to the right of the orders shows all of them at once.\n\n“Next” leads in turn to all units without an order, then to cities that build nothing. If only the active unit is still waiting, the button deselects it and selects it again the next time.\n\n“Choose several” gives several units an order together: tap them or draw a frame around them. The frame only takes those without an order or on guard. “Send off” gives all of them a target together, and each gets its own field there. In the list of units, “Several” does the same.\n\nThe helmet at the top opens the list of all units. Tap one to select it, even while it carries out an order. Equal units at the same place share one row, a tap unfolds it.\n\nThe settings of the game decide whether transports load and unload by themselves.\n\n“Fast forward” ends the turn and keeps carrying out standing orders until something happens or a unit needs an order. If there is nothing left to do in that turn, for example because an army has arrived and has no moves left, you are asked in the next one, with all your moves.\n\n“To rally area” sends a unit to the others once you have added a rally area.\n\n“Go home” sends ships to your nearest city. “Wait for cargo” lets a ship take aboard units without orders next to it until it is full.\n\n“Explore” sends a unit searching on its own. If several units explore, they spread out and search in different directions.'**
  String get helpOrdersText;

  /// No description provided for @helpShips.
  ///
  /// In en, this message translates to:
  /// **'Ships'**
  String get helpShips;

  /// No description provided for @helpShipsText.
  ///
  /// In en, this message translates to:
  /// **'Transports leaving a city take armies without orders along and put them ashore in own cities. Off a coast, “Unload” sends the armies ashore one by one.\n\n“Escort” lets a ship follow another one. If an enemy turns up next to either of them, the escort stops. If the enemy is right next to it, you see the chance to win and can attack at once. At the end of the turn it returns to its ship by itself, even if you moved it. If you send it to a port, it stays there. Any other order or “Stop escorting” ends the escort.\n\nShips that are half destroyed only move 1 field per turn until repaired in a city. Transports are weak in combat. Cruisers and battleships can shell armies on the coast.'**
  String get helpShipsText;

  /// No description provided for @helpFighters.
  ///
  /// In en, this message translates to:
  /// **'Fighters'**
  String get helpFighters;

  /// No description provided for @helpFightersText.
  ///
  /// In en, this message translates to:
  /// **'Fighters must land in a city or on a carrier in time.\n\nThe yellow frame shows how far they get and can still land afterwards. The dashed red one shows how far the fuel lasts without returning. There is no way back from dark fields.\n\nA flight beyond the yellow frame stops at the last point to turn back. If you choose the target there once more, the fighter goes on without a way back.\n\nIf a patrol begins in a city, the fighter refuels there after every round.\n\nEven above water, fighters are not safe if enemy troops stand on land right next to them.\n\nA fighter next to an enemy city sees what it builds.\n\nFighters can bomb cities but not capture them.'**
  String get helpFightersText;

  /// No description provided for @hints.
  ///
  /// In en, this message translates to:
  /// **'Hints'**
  String get hints;

  /// No description provided for @hintsOff.
  ///
  /// In en, this message translates to:
  /// **'No hints'**
  String get hintsOff;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @lessonProduction.
  ///
  /// In en, this message translates to:
  /// **'This is your first city. Tap it and choose what to build. An army is the best start.'**
  String get lessonProduction;

  /// No description provided for @lessonEndTurn.
  ///
  /// In en, this message translates to:
  /// **'The city is building now. Tap “End turn”. Turns in which you cannot do anything are skipped.'**
  String get lessonEndTurn;

  /// No description provided for @lessonMove.
  ///
  /// In en, this message translates to:
  /// **'Your unit is waiting for you. Tap a field next to it to move.'**
  String get lessonMove;

  /// No description provided for @lessonJourney.
  ///
  /// In en, this message translates to:
  /// **'Long ways are easier: tap a field further away, then “Go”.'**
  String get lessonJourney;

  /// No description provided for @lessonCapture.
  ///
  /// In en, this message translates to:
  /// **'A free city! Put an army next to it and tap the city. The number shows the chance. The army is used up either way.'**
  String get lessonCapture;

  /// No description provided for @lessonFailed.
  ///
  /// In en, this message translates to:
  /// **'This time the city held out. That happens: just send the next army, or better several at once.'**
  String get lessonFailed;

  /// No description provided for @lessonCaptured.
  ///
  /// In en, this message translates to:
  /// **'The city is yours! Tap it and let it build something too. More cities mean more units.'**
  String get lessonCaptured;

  /// No description provided for @lessonNext.
  ///
  /// In en, this message translates to:
  /// **'Several units are waiting. “Next” leads you from one to the other. “Sentry” lets a unit stay without asking every turn.'**
  String get lessonNext;

  /// No description provided for @lessonFastForward.
  ///
  /// In en, this message translates to:
  /// **'Everybody is busy. “Fast forward” lets the turns pass until something happens or a unit needs an order.'**
  String get lessonFastForward;

  /// No description provided for @lessonSail.
  ///
  /// In en, this message translates to:
  /// **'A transport leaving a city takes along armies that have no order. Send it to a foreign coast.'**
  String get lessonSail;

  /// No description provided for @lessonLand.
  ///
  /// In en, this message translates to:
  /// **'Land in sight! “Unload” sends the armies ashore one by one. Tap a land field for each.'**
  String get lessonLand;

  /// No description provided for @lessonFighter.
  ///
  /// In en, this message translates to:
  /// **'Fighters are fast but must land in a city or on a carrier in time. They cannot return from dark fields.'**
  String get lessonFighter;

  /// No description provided for @lessonEnemy.
  ///
  /// In en, this message translates to:
  /// **'An enemy! If your unit is next to them, the map shows its chance of winning. Tap to attack.'**
  String get lessonEnemy;

  /// No description provided for @lessonDamaged.
  ///
  /// In en, this message translates to:
  /// **'This ship is damaged. It is repaired in your own cities. “Go home” takes it to the nearest one.'**
  String get lessonDamaged;

  /// No description provided for @lessonUnits.
  ///
  /// In en, this message translates to:
  /// **'Your forces are growing. The helmet at the top opens a list of all units and what each is doing.'**
  String get lessonUnits;

  /// No description provided for @seenInTurn.
  ///
  /// In en, this message translates to:
  /// **'{unit} of {name}, seen in turn {n}'**
  String seenInTurn(String unit, String name, int n);

  /// No description provided for @evAttackWon.
  ///
  /// In en, this message translates to:
  /// **'Attack won: {a} against {b} ({name})'**
  String evAttackWon(String a, String b, String name);

  /// No description provided for @evAttackLost.
  ///
  /// In en, this message translates to:
  /// **'Attack lost: {a} against {b} ({name})'**
  String evAttackLost(String a, String b, String name);

  /// No description provided for @evDefenseWon.
  ///
  /// In en, this message translates to:
  /// **'Defended: {a} against {b} ({name})'**
  String evDefenseWon(String a, String b, String name);

  /// No description provided for @evDefenseLost.
  ///
  /// In en, this message translates to:
  /// **'Unit lost: {a} against {b} ({name})'**
  String evDefenseLost(String a, String b, String name);

  /// No description provided for @evUnharmed.
  ///
  /// In en, this message translates to:
  /// **'{unit} undamaged'**
  String evUnharmed(String unit);

  /// No description provided for @evNotHit.
  ///
  /// In en, this message translates to:
  /// **'{unit} not hit: still {a} of {b} hit points'**
  String evNotHit(String unit, int a, int b);

  /// No description provided for @evDamaged.
  ///
  /// In en, this message translates to:
  /// **'{unit} damaged: {a} of {b} hit points left'**
  String evDamaged(String unit, int a, int b);

  /// No description provided for @evBattleSeen.
  ///
  /// In en, this message translates to:
  /// **'Battle between {a} and {b}'**
  String evBattleSeen(String a, String b);

  /// No description provided for @evCityCaptured.
  ///
  /// In en, this message translates to:
  /// **'{city} captured'**
  String evCityCaptured(String city);

  /// No description provided for @evCityRepelled.
  ///
  /// In en, this message translates to:
  /// **'Attack on {city} failed'**
  String evCityRepelled(String city);

  /// No description provided for @evCityLost.
  ///
  /// In en, this message translates to:
  /// **'{city} lost to {name}'**
  String evCityLost(String city, String name);

  /// No description provided for @evCityHeld.
  ///
  /// In en, this message translates to:
  /// **'{city} held against {name}'**
  String evCityHeld(String city, String name);

  /// No description provided for @evRaidUnit.
  ///
  /// In en, this message translates to:
  /// **'Air raid on {city}: unit destroyed'**
  String evRaidUnit(String city);

  /// No description provided for @evRaidProduction.
  ///
  /// In en, this message translates to:
  /// **'Air raid on {city}: production set back'**
  String evRaidProduction(String city);

  /// No description provided for @evCitySeen.
  ///
  /// In en, this message translates to:
  /// **'{name} attacks {city}'**
  String evCitySeen(String name, String city);

  /// No description provided for @evBuilt.
  ///
  /// In en, this message translates to:
  /// **'Built: {unit}'**
  String evBuilt(String unit);

  /// No description provided for @evLostFuel.
  ///
  /// In en, this message translates to:
  /// **'{unit} crashed without fuel'**
  String evLostFuel(String unit);

  /// No description provided for @evLostSpace.
  ///
  /// In en, this message translates to:
  /// **'{unit} found no place to land'**
  String evLostSpace(String unit);

  /// No description provided for @evLostShip.
  ///
  /// In en, this message translates to:
  /// **'{unit} went down with its ship'**
  String evLostShip(String unit);

  /// No description provided for @evLostCity.
  ///
  /// In en, this message translates to:
  /// **'{unit} lost in {city}'**
  String evLostCity(String unit, String city);

  /// No description provided for @evHaltEnemy.
  ///
  /// In en, this message translates to:
  /// **'{unit} stops: enemy in sight'**
  String evHaltEnemy(String unit);

  /// No description provided for @evHaltRoute.
  ///
  /// In en, this message translates to:
  /// **'{unit} stops: no route'**
  String evHaltRoute(String unit);

  /// No description provided for @evHaltExplored.
  ///
  /// In en, this message translates to:
  /// **'{unit}: nothing left to explore within reach'**
  String evHaltExplored(String unit);

  /// No description provided for @evHaltFuel.
  ///
  /// In en, this message translates to:
  /// **'{unit} stops: just enough fuel to return'**
  String evHaltFuel(String unit);

  /// No description provided for @evSighted.
  ///
  /// In en, this message translates to:
  /// **'Sighted: {unit} ({name})'**
  String evSighted(String unit, String name);

  /// No description provided for @evDiscovered.
  ///
  /// In en, this message translates to:
  /// **'City discovered: {city}'**
  String evDiscovered(String city);

  /// No description provided for @evEliminated.
  ///
  /// In en, this message translates to:
  /// **'{name} is out of the game'**
  String evEliminated(String name);

  /// No description provided for @errNoMoves.
  ///
  /// In en, this message translates to:
  /// **'This unit has no moves left.'**
  String get errNoMoves;

  /// No description provided for @errImpassable.
  ///
  /// In en, this message translates to:
  /// **'This unit cannot go there.'**
  String get errImpassable;

  /// No description provided for @errOccupied.
  ///
  /// In en, this message translates to:
  /// **'There is already a unit.'**
  String get errOccupied;

  /// No description provided for @errCannotAttack.
  ///
  /// In en, this message translates to:
  /// **'This unit cannot attack that.'**
  String get errCannotAttack;

  /// No description provided for @errOther.
  ///
  /// In en, this message translates to:
  /// **'That is not possible.'**
  String get errOther;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @createOnline.
  ///
  /// In en, this message translates to:
  /// **'Create online game'**
  String get createOnline;

  /// No description provided for @joinOnline.
  ///
  /// In en, this message translates to:
  /// **'Join online game'**
  String get joinOnline;

  /// No description provided for @server.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get server;

  /// No description provided for @serverInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter the address of a server.'**
  String get serverInvalid;

  /// No description provided for @serverPassword.
  ///
  /// In en, this message translates to:
  /// **'Server password'**
  String get serverPassword;

  /// No description provided for @codeOrLink.
  ///
  /// In en, this message translates to:
  /// **'Code or link'**
  String get codeOrLink;

  /// No description provided for @codeInvalid.
  ///
  /// In en, this message translates to:
  /// **'This is not a valid code or link.'**
  String get codeInvalid;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @scan.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get scan;

  /// No description provided for @scanPrompt.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code of the game'**
  String get scanPrompt;

  /// No description provided for @scanInvalid.
  ///
  /// In en, this message translates to:
  /// **'This QR code does not belong to a game.'**
  String get scanInvalid;

  /// No description provided for @openInApp.
  ///
  /// In en, this message translates to:
  /// **'Open in the app'**
  String get openInApp;

  /// No description provided for @seatOpen.
  ///
  /// In en, this message translates to:
  /// **'Open seat'**
  String get seatOpen;

  /// No description provided for @timeForTurn.
  ///
  /// In en, this message translates to:
  /// **'Time per turn'**
  String get timeForTurn;

  /// No description provided for @limitHint.
  ///
  /// In en, this message translates to:
  /// **'The computer stands in for players who run out of time three times in a row, until they return.'**
  String get limitHint;

  /// No description provided for @limitNone.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get limitNone;

  /// No description provided for @limitDays.
  ///
  /// In en, this message translates to:
  /// **'{n} days'**
  String limitDays(int n);

  /// No description provided for @limitHours.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 hour} other{{n} hours}}'**
  String limitHours(int n);

  /// No description provided for @limitMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} minutes'**
  String limitMinutes(int n);

  /// No description provided for @leftDays.
  ///
  /// In en, this message translates to:
  /// **'{n} days left'**
  String leftDays(int n);

  /// No description provided for @leftHours.
  ///
  /// In en, this message translates to:
  /// **'{n} h left'**
  String leftHours(int n);

  /// No description provided for @leftMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min left'**
  String leftMinutes(int n);

  /// No description provided for @createGame.
  ///
  /// In en, this message translates to:
  /// **'Create game'**
  String get createGame;

  /// No description provided for @waitingForPlayers.
  ///
  /// In en, this message translates to:
  /// **'Waiting for players'**
  String get waitingForPlayers;

  /// No description provided for @gameCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get gameCode;

  /// No description provided for @inviteHint.
  ///
  /// In en, this message translates to:
  /// **'Send the code or the link to the others. The game starts by itself once everyone is there.'**
  String get inviteHint;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied.'**
  String get copied;

  /// No description provided for @startNow.
  ///
  /// In en, this message translates to:
  /// **'Start now'**
  String get startNow;

  /// No description provided for @startNowHint.
  ///
  /// In en, this message translates to:
  /// **'Computers take the open seats.'**
  String get startNowHint;

  /// No description provided for @leaveGame.
  ///
  /// In en, this message translates to:
  /// **'Leave game'**
  String get leaveGame;

  /// No description provided for @leaveCreatorQuestion.
  ///
  /// In en, this message translates to:
  /// **'The game will be deleted for everyone.'**
  String get leaveCreatorQuestion;

  /// No description provided for @leaveQuestion.
  ///
  /// In en, this message translates to:
  /// **'Your seat becomes available again.'**
  String get leaveQuestion;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting …'**
  String get connecting;

  /// No description provided for @connectionLost.
  ///
  /// In en, this message translates to:
  /// **'Connection lost, trying again …'**
  String get connectionLost;

  /// No description provided for @reconnect.
  ///
  /// In en, this message translates to:
  /// **'Continue here'**
  String get reconnect;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @unreachable.
  ///
  /// In en, this message translates to:
  /// **'The server cannot be reached.'**
  String get unreachable;

  /// No description provided for @statusYourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get statusYourTurn;

  /// No description provided for @statusTurnOf.
  ///
  /// In en, this message translates to:
  /// **'{name} is up'**
  String statusTurnOf(String name);

  /// No description provided for @statusLobby.
  ///
  /// In en, this message translates to:
  /// **'Waiting for players'**
  String get statusLobby;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Notify me about online games'**
  String get alerts;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @computerForYou.
  ///
  /// In en, this message translates to:
  /// **'The computer is playing for you.'**
  String get computerForYou;

  /// No description provided for @takeOver.
  ///
  /// In en, this message translates to:
  /// **'Play yourself'**
  String get takeOver;

  /// No description provided for @eliminatedDetail.
  ///
  /// In en, this message translates to:
  /// **'You have no cities or units left.'**
  String get eliminatedDetail;

  /// No description provided for @seatYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get seatYou;

  /// No description provided for @seatConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get seatConnected;

  /// No description provided for @seatOffline.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get seatOffline;

  /// No description provided for @seatAway.
  ///
  /// In en, this message translates to:
  /// **'Played by the computer'**
  String get seatAway;

  /// No description provided for @seatMissed.
  ///
  /// In en, this message translates to:
  /// **'missed {n, plural, =1{1 turn} other{{n} turns}}'**
  String seatMissed(int n);

  /// No description provided for @otherDevice.
  ///
  /// In en, this message translates to:
  /// **'Continue on another device'**
  String get otherDevice;

  /// No description provided for @newTicket.
  ///
  /// In en, this message translates to:
  /// **'New ticket'**
  String get newTicket;

  /// No description provided for @newTicketQuestion.
  ///
  /// In en, this message translates to:
  /// **'The old ticket of {name} will no longer work. All players will see that you handed out a new one.'**
  String newTicketQuestion(String name);

  /// No description provided for @noticeNewTicket.
  ///
  /// In en, this message translates to:
  /// **'New ticket handed out for {name}'**
  String noticeNewTicket(String name);

  /// No description provided for @noticeMissed.
  ///
  /// In en, this message translates to:
  /// **'Out of time: {name}'**
  String noticeMissed(String name);

  /// No description provided for @noticeAway.
  ///
  /// In en, this message translates to:
  /// **'The computer now stands in for {name}'**
  String noticeAway(String name);

  /// No description provided for @noticeReturned.
  ///
  /// In en, this message translates to:
  /// **'Back again: {name}'**
  String noticeReturned(String name);

  /// No description provided for @srvVersion.
  ///
  /// In en, this message translates to:
  /// **'App and server have different versions. Please update.'**
  String get srvVersion;

  /// No description provided for @srvPassword.
  ///
  /// In en, this message translates to:
  /// **'This server requires a password for creating games. Please check your input.'**
  String get srvPassword;

  /// No description provided for @srvUnknownCode.
  ///
  /// In en, this message translates to:
  /// **'No game is waiting under this code.'**
  String get srvUnknownCode;

  /// No description provided for @srvUnknownTicket.
  ///
  /// In en, this message translates to:
  /// **'This ticket is no longer valid.'**
  String get srvUnknownTicket;

  /// No description provided for @srvTooLate.
  ///
  /// In en, this message translates to:
  /// **'Too late, the game has already started.'**
  String get srvTooLate;

  /// No description provided for @srvFull.
  ///
  /// In en, this message translates to:
  /// **'There are already too many games on this server.'**
  String get srvFull;

  /// No description provided for @srvTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a few minutes.'**
  String get srvTooMany;

  /// No description provided for @srvReplaced.
  ///
  /// In en, this message translates to:
  /// **'You are now playing on another device.'**
  String get srvReplaced;

  /// No description provided for @srvOther.
  ///
  /// In en, this message translates to:
  /// **'The server could not do this.'**
  String get srvOther;

  /// No description provided for @seatOut.
  ///
  /// In en, this message translates to:
  /// **'Eliminated'**
  String get seatOut;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// No description provided for @autoCargo.
  ///
  /// In en, this message translates to:
  /// **'Load and unload transports automatically'**
  String get autoCargo;

  /// No description provided for @repeatBuild.
  ///
  /// In en, this message translates to:
  /// **'same again, takes less time'**
  String get repeatBuild;

  /// No description provided for @evLostOverboard.
  ///
  /// In en, this message translates to:
  /// **'{unit} lost overboard: ship damaged'**
  String evLostOverboard(String unit);

  /// No description provided for @willBoard.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 army will board on departure} other{{n} armies will board on departure}}'**
  String willBoard(int n);

  /// No description provided for @evRepaired.
  ///
  /// In en, this message translates to:
  /// **'{unit} fully repaired'**
  String evRepaired(String unit);

  /// No description provided for @goAboard.
  ///
  /// In en, this message translates to:
  /// **'Aboard'**
  String get goAboard;

  /// No description provided for @onBoard.
  ///
  /// In en, this message translates to:
  /// **'On board'**
  String get onBoard;

  /// No description provided for @show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get show;

  /// No description provided for @rallySet.
  ///
  /// In en, this message translates to:
  /// **'New units will go there now.'**
  String get rallySet;

  /// No description provided for @orderHome.
  ///
  /// In en, this message translates to:
  /// **'Heading home'**
  String get orderHome;

  /// No description provided for @orderLoading.
  ///
  /// In en, this message translates to:
  /// **'Waiting for cargo'**
  String get orderLoading;

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'Go home'**
  String get goHome;

  /// No description provided for @waitForCargo.
  ///
  /// In en, this message translates to:
  /// **'Wait for cargo'**
  String get waitForCargo;

  /// No description provided for @evLoaded.
  ///
  /// In en, this message translates to:
  /// **'{unit} is fully loaded'**
  String evLoaded(String unit);

  /// No description provided for @airRoute.
  ///
  /// In en, this message translates to:
  /// **'Air route'**
  String get airRoute;

  /// No description provided for @airRouteHint.
  ///
  /// In en, this message translates to:
  /// **'Aircraft built or landing here fly on by themselves. Give the order “Sentry” to those that should stay.'**
  String get airRouteHint;

  /// No description provided for @setAirRoute.
  ///
  /// In en, this message translates to:
  /// **'Set air route'**
  String get setAirRoute;

  /// No description provided for @clearAirRoute.
  ///
  /// In en, this message translates to:
  /// **'Remove air route'**
  String get clearAirRoute;

  /// No description provided for @chooseAirRoute.
  ///
  /// In en, this message translates to:
  /// **'Tap one of your cities, at most {n} fields away.'**
  String chooseAirRoute(int n);

  /// No description provided for @airRouteSet.
  ///
  /// In en, this message translates to:
  /// **'Fighters now fly there by themselves.'**
  String get airRouteSet;

  /// No description provided for @errOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'That is too far for a fighter.'**
  String get errOutOfRange;

  /// No description provided for @scouted.
  ///
  /// In en, this message translates to:
  /// **'Builds: {what} (seen in turn {n})'**
  String scouted(String what, int n);

  /// No description provided for @efficiency.
  ///
  /// In en, this message translates to:
  /// **'Efficiency'**
  String get efficiency;

  /// No description provided for @efficiencyEven.
  ///
  /// In en, this message translates to:
  /// **'Everyone equally strong'**
  String get efficiencyEven;

  /// No description provided for @efficiencyHint.
  ///
  /// In en, this message translates to:
  /// **'50% is normal. At 100% production a player builds twice as fast, at 25% half as fast. In combat the ratio counts: whoever has twice as much as the opponent hits twice as often.'**
  String get efficiencyHint;

  /// No description provided for @combat.
  ///
  /// In en, this message translates to:
  /// **'Combat'**
  String get combat;

  /// No description provided for @efficiencyOf.
  ///
  /// In en, this message translates to:
  /// **'Production {production}%, combat {combat}%'**
  String efficiencyOf(int production, int combat);

  /// No description provided for @evHaltCity.
  ///
  /// In en, this message translates to:
  /// **'{unit} stops: city discovered'**
  String evHaltCity(String unit);

  /// No description provided for @units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// No description provided for @unitsIdle.
  ///
  /// In en, this message translates to:
  /// **'Without orders'**
  String get unitsIdle;

  /// No description provided for @unitsResting.
  ///
  /// In en, this message translates to:
  /// **'Holding position'**
  String get unitsResting;

  /// No description provided for @unitsNone.
  ///
  /// In en, this message translates to:
  /// **'You have no units yet.'**
  String get unitsNone;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @showOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview map'**
  String get showOverview;

  /// No description provided for @showOverviewHint.
  ///
  /// In en, this message translates to:
  /// **'Shows the whole map at the bottom. Tap it to go there.'**
  String get showOverviewHint;

  /// No description provided for @showReach.
  ///
  /// In en, this message translates to:
  /// **'Reach'**
  String get showReach;

  /// No description provided for @showReachHint.
  ///
  /// In en, this message translates to:
  /// **'Bright: within reach this turn. Dark: no way back from there for the fighter. Yellow line: how far it can still fly and return.'**
  String get showReachHint;

  /// No description provided for @showSigns.
  ///
  /// In en, this message translates to:
  /// **'Tell players apart more easily'**
  String get showSigns;

  /// No description provided for @showSignsHint.
  ///
  /// In en, this message translates to:
  /// **'Signs and strong colours, also clear with colour blindness'**
  String get showSignsHint;

  /// No description provided for @sortByTime.
  ///
  /// In en, this message translates to:
  /// **'Ready soon'**
  String get sortByTime;

  /// No description provided for @sortByType.
  ///
  /// In en, this message translates to:
  /// **'By type'**
  String get sortByType;

  /// No description provided for @chooseSeveral.
  ///
  /// In en, this message translates to:
  /// **'Several'**
  String get chooseSeveral;

  /// No description provided for @chooseAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get chooseAll;

  /// No description provided for @changeProduction.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Change production} =1{Change 1 city} other{Change {n} cities}}'**
  String changeProduction(int n);

  /// No description provided for @coastal.
  ///
  /// In en, this message translates to:
  /// **'by the sea'**
  String get coastal;

  /// No description provided for @shipsNeedCoast.
  ///
  /// In en, this message translates to:
  /// **'Ships are only offered if all chosen cities are by the sea.'**
  String get shipsNeedCoast;

  /// No description provided for @reportImportant.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get reportImportant;

  /// No description provided for @reportHalted.
  ///
  /// In en, this message translates to:
  /// **'Halted'**
  String get reportHalted;

  /// No description provided for @reportSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get reportSeen;

  /// No description provided for @reportBuilt.
  ///
  /// In en, this message translates to:
  /// **'Built'**
  String get reportBuilt;

  /// No description provided for @evBuiltMany.
  ///
  /// In en, this message translates to:
  /// **'Built: {n} × {unit}'**
  String evBuiltMany(int n, String unit);

  /// No description provided for @music.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get music;

  /// No description provided for @ambience.
  ///
  /// In en, this message translates to:
  /// **'Waves and wind'**
  String get ambience;

  /// No description provided for @ambienceHint.
  ///
  /// In en, this message translates to:
  /// **'Quietly in the background, matching what the map shows, also in the map editor'**
  String get ambienceHint;

  /// No description provided for @musicHint.
  ///
  /// In en, this message translates to:
  /// **'Before and between games, softer in the manual'**
  String get musicHint;

  /// No description provided for @vibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get vibration;

  /// No description provided for @vibrationHint.
  ///
  /// In en, this message translates to:
  /// **'For fights, losses and when your turn begins'**
  String get vibrationHint;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get restore;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @losses.
  ///
  /// In en, this message translates to:
  /// **'Losses'**
  String get losses;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @reviewSince.
  ///
  /// In en, this message translates to:
  /// **'Recorded since turn {n}'**
  String reviewSince(int n);

  /// No description provided for @messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @messagesHint.
  ///
  /// In en, this message translates to:
  /// **'Short greetings to the others'**
  String get messagesHint;

  /// No description provided for @saidBy.
  ///
  /// In en, this message translates to:
  /// **'{name}: “{text}”'**
  String saidBy(String name, String text);

  /// No description provided for @phraseHello.
  ///
  /// In en, this message translates to:
  /// **'Hello everyone!'**
  String get phraseHello;

  /// No description provided for @phraseGoodMove.
  ///
  /// In en, this message translates to:
  /// **'Good move!'**
  String get phraseGoodMove;

  /// No description provided for @phraseOuch.
  ///
  /// In en, this message translates to:
  /// **'Ouch!'**
  String get phraseOuch;

  /// No description provided for @phraseThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you!'**
  String get phraseThanks;

  /// No description provided for @phraseSorry.
  ///
  /// In en, this message translates to:
  /// **'Sorry.'**
  String get phraseSorry;

  /// No description provided for @phraseComeOn.
  ///
  /// In en, this message translates to:
  /// **'Let’s go on!'**
  String get phraseComeOn;

  /// No description provided for @phraseSoon.
  ///
  /// In en, this message translates to:
  /// **'Back in a moment.'**
  String get phraseSoon;

  /// No description provided for @phraseTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Not back before tomorrow.'**
  String get phraseTomorrow;

  /// No description provided for @phraseGoodGame.
  ///
  /// In en, this message translates to:
  /// **'Good game!'**
  String get phraseGoodGame;

  /// No description provided for @showOdds.
  ///
  /// In en, this message translates to:
  /// **'Show chances of winning'**
  String get showOdds;

  /// No description provided for @replayFights.
  ///
  /// In en, this message translates to:
  /// **'Watch fights'**
  String get replayFights;

  /// No description provided for @replaySkip.
  ///
  /// In en, this message translates to:
  /// **'Tap to end'**
  String get replaySkip;

  /// No description provided for @escort.
  ///
  /// In en, this message translates to:
  /// **'Escort'**
  String get escort;

  /// No description provided for @orderEscort.
  ///
  /// In en, this message translates to:
  /// **'Escorting'**
  String get orderEscort;

  /// No description provided for @chooseEscorted.
  ///
  /// In en, this message translates to:
  /// **'Tap the ship to escort.'**
  String get chooseEscorted;

  /// No description provided for @evHaltEscort.
  ///
  /// In en, this message translates to:
  /// **'{unit}: the escorted ship is gone'**
  String evHaltEscort(String unit);

  /// No description provided for @evSurrender.
  ///
  /// In en, this message translates to:
  /// **'{name} offers to surrender'**
  String evSurrender(String name);

  /// No description provided for @surrenderTitle.
  ///
  /// In en, this message translates to:
  /// **'Surrender'**
  String get surrenderTitle;

  /// No description provided for @surrenderText.
  ///
  /// In en, this message translates to:
  /// **'{name} sees no chance any more and wants to give up. If you accept, you have won.'**
  String surrenderText(String name);

  /// No description provided for @surrenderAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get surrenderAccept;

  /// No description provided for @surrenderRefuse.
  ///
  /// In en, this message translates to:
  /// **'Fight on'**
  String get surrenderRefuse;

  /// No description provided for @percentOf.
  ///
  /// In en, this message translates to:
  /// **'{n}%'**
  String percentOf(int n);

  /// No description provided for @guideBuildTime.
  ///
  /// In en, this message translates to:
  /// **'Build time'**
  String get guideBuildTime;

  /// No description provided for @guideMoves.
  ///
  /// In en, this message translates to:
  /// **'Moves per turn'**
  String get guideMoves;

  /// No description provided for @guideFields.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 field} other{{n} fields}}'**
  String guideFields(int n);

  /// No description provided for @guideHits.
  ///
  /// In en, this message translates to:
  /// **'Hit points'**
  String get guideHits;

  /// No description provided for @guideDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage per hit'**
  String get guideDamage;

  /// No description provided for @guideFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get guideFuel;

  /// No description provided for @guideCargo.
  ///
  /// In en, this message translates to:
  /// **'Carries'**
  String get guideCargo;

  /// No description provided for @guideChances.
  ///
  /// In en, this message translates to:
  /// **'Chances of winning'**
  String get guideChances;

  /// No description provided for @guideChancesHint.
  ///
  /// In en, this message translates to:
  /// **'Both undamaged and with the same combat efficiency. A dash means that no attack is possible.'**
  String get guideChancesHint;

  /// No description provided for @guideAttacking.
  ///
  /// In en, this message translates to:
  /// **'attacking'**
  String get guideAttacking;

  /// No description provided for @guideDefending.
  ///
  /// In en, this message translates to:
  /// **'defending'**
  String get guideDefending;

  /// No description provided for @guideArmy.
  ///
  /// In en, this message translates to:
  /// **'The only unit that captures cities, and always used up by it. Cannot attack submarines. Defends only half as well when shelled by cruisers and battleships. From land it also attacks ships and aircraft above water, from on board only targets on land.'**
  String get guideArmy;

  /// No description provided for @guideFighter.
  ///
  /// In en, this message translates to:
  /// **'Flies over land and sea and must land in an own city or on a carrier in time. Bombs enemy cities and sees what they build when next to them.'**
  String get guideFighter;

  /// No description provided for @guideDestroyer.
  ///
  /// In en, this message translates to:
  /// **'The fastest ship. Sees submarines and makes a good escort. Cannot attack armies on land.'**
  String get guideDestroyer;

  /// No description provided for @guideSubmarine.
  ///
  /// In en, this message translates to:
  /// **'Only seen by cities, destroyers, cruisers and other submarines. Does not notice aircraft itself. Hits hard but defends only half as well. Cannot attack armies on land.'**
  String get guideSubmarine;

  /// No description provided for @guideTransport.
  ///
  /// In en, this message translates to:
  /// **'Takes armies across the sea. Fights with half strength only and loses room with every damage. If it sinks, its cargo is lost.'**
  String get guideTransport;

  /// No description provided for @guideCruiser.
  ///
  /// In en, this message translates to:
  /// **'Shells armies on the coast next to it and sees submarines.'**
  String get guideCruiser;

  /// No description provided for @guideCarrier.
  ///
  /// In en, this message translates to:
  /// **'A floating base for fighters. Attacks with half strength only and loses room with every damage. Cannot attack armies on land.'**
  String get guideCarrier;

  /// No description provided for @guideBattleship.
  ///
  /// In en, this message translates to:
  /// **'The strongest ship. Shells armies on the coast next to it. Does not see submarines.'**
  String get guideBattleship;

  /// No description provided for @manual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get manual;

  /// No description provided for @rules.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get rules;

  /// No description provided for @rulesBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get rulesBasic;

  /// No description provided for @rulesOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get rulesOriginal;

  /// No description provided for @rulesBasicHint.
  ///
  /// In en, this message translates to:
  /// **'Five units, and everything is in sight from the beginning. Good for getting to know the game.'**
  String get rulesBasicHint;

  /// No description provided for @rulesOriginalHint.
  ///
  /// In en, this message translates to:
  /// **'The classic rules with fighters, submarines and carriers. You have to explore the map first.'**
  String get rulesOriginalHint;

  /// No description provided for @manualGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal and course of the game'**
  String get manualGoal;

  /// No description provided for @manualGoalText.
  ///
  /// In en, this message translates to:
  /// **'The last one who has cities or can still capture some wins.\n\nEverybody begins with one city on the coast. All others are free. Whoever captures one can build there as well.\n\nThe players take turns. In yours, you move your units, attack and decide what your cities build. “End turn” passes on.\n\nWhen the last computer opponent is beaten, it offers to surrender. You can refuse and play to the end.'**
  String get manualGoalText;

  /// No description provided for @manualCities.
  ///
  /// In en, this message translates to:
  /// **'Cities'**
  String get manualCities;

  /// No description provided for @manualCitiesText.
  ///
  /// In en, this message translates to:
  /// **'Every city builds only one type of unit, one after another. Tap the city to change that.\n\nIf you switch halfway, the new one begins from the start. If you return to the old one right away, its progress is still there.\n\nOnly cities on the coast build ships. Damaged ships are repaired there as well: 1 hit point per turn as long as they do not move.\n\nA rally point sends the new units of a city to one field by themselves.\n\nRally areas do this for all cities at once. Touch and hold an empty field to add one there, or tap the dotted square at the top. It also shows all rally areas at once. If you keep dragging, it grows. Until you save it, drag its border to change the size and its middle to move it. There can be several on different continents. Every new unit goes to the nearest area that it can reach and that has room, and stands guard there. Armies use the land, ships the water. You can limit an area on the coast to “Land only” or “Water only”. Aircraft stay in the city. If there is no room anywhere, the unit asks for an order as usual.\n\nTouch and hold a field of the rally area to see who is there and to change it. “Send off” gives all of them a target together, “Wake” lets them ask for orders one after another, “All on guard” does the opposite. If you want to attack with six armies, for example, set “Tell me” to 6: once the sixth arrives, the report says so and fast forward stops. Troops and ships are counted separately.\n\nIf you want to decide yourself for a city, set its “New units” to “Ask every time”. They then wait in the city for your order. A rally point of the city itself comes first.\n\nA city has room for any number of units. They do not help to defend it though, and are lost if it falls.\n\nThe city sign at the top opens the list of all cities. There you can also change several at once. Under “Captured cities build at once” you choose what a city builds as soon as you have captured it. It builds ships only by the sea, otherwise it asks as usual.'**
  String get manualCitiesText;

  /// No description provided for @manualRepeat.
  ///
  /// In en, this message translates to:
  /// **'If a city builds the same again, it takes about a sixth less time.'**
  String get manualRepeat;

  /// No description provided for @manualHome.
  ///
  /// In en, this message translates to:
  /// **'“Go home” sends fighters to your nearest city or to a carrier. With “Explore”, aircraft fly home for fuel by themselves and go on afterwards. If it is worth it, they move to another city or carrier. They report once there is nothing new to be found from any base they can get to.'**
  String get manualHome;

  /// No description provided for @manualFights.
  ///
  /// In en, this message translates to:
  /// **'Combat'**
  String get manualFights;

  /// No description provided for @manualFightsText.
  ///
  /// In en, this message translates to:
  /// **'Whoever moves onto the field of an enemy attacks. A fight goes on in rounds until one of them is destroyed. In each round either the attacker or the defender hits, usually with 50%. Ships hit aircraft with only 33% when they attack themselves. So better let them come.\n\nTroops on land attack anything right next to them, even ships and aircraft above water, but no submarines. After a victory at sea they stay ashore. On board a ship, they only fight for places where they could get off.\n\nOnly armies capture cities. Each attempt succeeds with 50%, and the army is used up either way. So better send several.\n\nIf enemies or foreign cities are next to the selected unit, the map shows the chance of winning. It assumes an undamaged enemy and can be switched off in the settings.\n\nDamage stays until it is repaired in a city.\n\nAt the end of a turn there is only one unit on a field, except in cities and aboard ships.\n\n“Units” shows who is good against whom.'**
  String get manualFightsText;

  /// No description provided for @manualSubmarines.
  ///
  /// In en, this message translates to:
  /// **'Only cities, destroyers, cruisers and other submarines see submarines. They do not notice aircraft themselves. They hit hard but defend themselves badly.\n\nCarriers hold up to 8 fighters. When attacking, they fight with half their strength only.'**
  String get manualSubmarines;

  /// No description provided for @manualSightText.
  ///
  /// In en, this message translates to:
  /// **'When setting up a game, you choose what everybody sees:\n\nFog: the map is dark at first and uncovered by moving. You see enemies only right next to your units and cities. Whoever was there before stays as a faint last sighting.\n\nKnown map: everybody knows land and cities from the beginning. Units and captured cities are only seen close by.\n\nEverything: everybody sees everything except submarines and the inside of foreign cities.'**
  String get manualSightText;

  /// No description provided for @manualReach.
  ///
  /// In en, this message translates to:
  /// **'From dark fields a fighter cannot return. The yellow line shows how far it can fly and still get back.'**
  String get manualReach;

  /// No description provided for @manualComputers.
  ///
  /// In en, this message translates to:
  /// **'Computer opponents'**
  String get manualComputers;

  /// No description provided for @manualComputersText.
  ///
  /// In en, this message translates to:
  /// **'Easy: often hesitates and builds no warships.\n\nNormal: plays without a break.\n\nHard: explores better, escorts its transports and uses more of what the game offers.\n\nVery hard: plays like “Hard” and builds a fifth faster than you.\n\nNone of them sees more than you would in its place.\n\nWith “Efficiency” you can let every player build faster or slower and fight better or worse, yourself included.'**
  String get manualComputersText;

  /// No description provided for @manualOthers.
  ///
  /// In en, this message translates to:
  /// **'Playing with others'**
  String get manualOthers;

  /// No description provided for @manualOthersText.
  ///
  /// In en, this message translates to:
  /// **'On one device: set several players to “Human” when you create a new game. The map is hidden before every change until the next player begins their turn.\n\nOnline, use “Play online” on the start page: whoever creates a game gets a code to pass on. The others type it in or scan the picture. There are no accounts.\n\nWith “Visible to everyone”, your game is listed under “Open games”, without names, and anyone can join. For each free seat you decide whether it is for everyone or only for invited friends. That way you can also meet on the public server: whoever has your code, link or picture gets their seat. The game starts once all seats are taken. Games nobody comes to for seven days disappear by themselves. A game that waits for your turn is at the very top of the start page.\n\nThe Android app tells you when somebody joins your game, when it starts and when it is your turn.\n\nThe same map, played separately: “Roll a map for friends” under “New game” gives you a code. Whoever enters or scans it under “Map from friends” plays on exactly the same map. The map can also be shared after the end, but not during the game: otherwise one could look at it beforehand.\n\nEverybody can move as soon as it is their turn. With a time limit, a missed turn ends by itself. After three missed turns the computer takes over until the player returns.\n\nUnder “Messages” you can send each other short phrases.'**
  String get manualOthersText;

  /// No description provided for @manualAfter.
  ///
  /// In en, this message translates to:
  /// **'Giving up and looking back'**
  String get manualAfter;

  /// No description provided for @manualAfterText.
  ///
  /// In en, this message translates to:
  /// **'“Resign” is in the menu of the game. If you play alone against computers, the computer can take over your side and play to the end.\n\nAfter the end, the review shows the whole map in time lapse, with curves for cities, units and losses.\n\nGames on this device are saved by themselves. The backup on the start page writes all of them into one file, also for a new device.\n\n“Statistics” in the menu shows how often you won and lost fights, also by unit. During the game you only see your own numbers, after its end those of everybody.\n\n“Career” on the start page adds up all finished games, by rules and by the strongest opponent. Your awards are on the start page, right above the saved games: the golden medals are yours already, and a tap shows what the others are for.'**
  String get manualAfterText;

  /// No description provided for @manualKeys.
  ///
  /// In en, this message translates to:
  /// **'Keyboard'**
  String get manualKeys;

  /// No description provided for @manualKeysText.
  ///
  /// In en, this message translates to:
  /// **'Arrows or number pad: move and attack, without a chosen unit move the map\nSpace: skip\nN: next unit\nM: choose several\nS: guard\nE: explore\nH: go home\nL: wait for cargo\nG: escort\nP: patrol\nEnter: carry out the plan\nEsc: cancel the choice\nT: end turn\nV: fast forward\nPlus and minus: zoom the map\n\nWith the mouse: a right click sends the chosen unit there at once and cancels everything else. If the fuel does not last for the way back, you see the plan first. If the pointer rests on a field, you are told what is there.'**
  String get manualKeysText;

  /// No description provided for @lessonScout.
  ///
  /// In en, this message translates to:
  /// **'Next to an enemy city, a fighter sees what it builds. It can also bomb the city and undo its work, but not capture it.'**
  String get lessonScout;

  /// No description provided for @lessonSubmarine.
  ///
  /// In en, this message translates to:
  /// **'Only cities, destroyers, cruisers and other submarines see your submarine. Attack with it, it defends itself badly.'**
  String get lessonSubmarine;

  /// No description provided for @lessonCapital.
  ///
  /// In en, this message translates to:
  /// **'The golden star marks your capital. If it falls, you have lost. So always keep a few armies inside, they defend the city.'**
  String get lessonCapital;

  /// No description provided for @lessonGarrison.
  ///
  /// In en, this message translates to:
  /// **'The enemy capital lies ahead. Unlike elsewhere, you first have to beat all troops inside, one after the other. Attack with several armies in quick succession.'**
  String get lessonGarrison;

  /// No description provided for @lessonLookout.
  ///
  /// In en, this message translates to:
  /// **'From hills and mountains, your land units see one field further. Put an army up there, and it finds targets for your artillery.'**
  String get lessonLookout;

  /// No description provided for @lessonCover.
  ///
  /// In en, this message translates to:
  /// **'In the woods, the enemy only sees your troops from right next to them. It works both ways: somebody may be waiting for you there.'**
  String get lessonCover;

  /// No description provided for @lessonCarrier.
  ///
  /// In en, this message translates to:
  /// **'Up to 8 fighters land and refuel on a carrier. This way they can be used far away from your cities.'**
  String get lessonCarrier;

  /// No description provided for @lessonFog.
  ///
  /// In en, this message translates to:
  /// **'You do not know the dark fields yet. Every move uncovers a piece of the map.'**
  String get lessonFog;

  /// No description provided for @lessonExplore.
  ///
  /// In en, this message translates to:
  /// **'“Explore” lets a unit search on its own until it finds something.'**
  String get lessonExplore;

  /// No description provided for @lessonRepeat.
  ///
  /// In en, this message translates to:
  /// **'If a city builds the same again, it takes a sixth less time. So do not switch without a reason.'**
  String get lessonRepeat;

  /// No description provided for @rulesAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get rulesAdvanced;

  /// No description provided for @rulesAdvancedHint.
  ///
  /// In en, this message translates to:
  /// **'Ground, tanks, bombers and air bases. Cities build differently well, and too many units slow building down.'**
  String get rulesAdvancedHint;

  /// No description provided for @manualGround.
  ///
  /// In en, this message translates to:
  /// **'Ground'**
  String get manualGround;

  /// No description provided for @manualGroundText.
  ///
  /// In en, this message translates to:
  /// **'Land is not alike everywhere. During a game, tap an empty field to see what applies there. If a unit is selected, first close it with the cross.\n\nCover counts for whoever is attacked. Cities always lie on plains.'**
  String get manualGroundText;

  /// No description provided for @groundClear.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get groundClear;

  /// No description provided for @groundForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get groundForest;

  /// No description provided for @groundHills.
  ///
  /// In en, this message translates to:
  /// **'Hills'**
  String get groundHills;

  /// No description provided for @groundRiver.
  ///
  /// In en, this message translates to:
  /// **'River'**
  String get groundRiver;

  /// No description provided for @groundSwamp.
  ///
  /// In en, this message translates to:
  /// **'Swamp'**
  String get groundSwamp;

  /// No description provided for @groundDesert.
  ///
  /// In en, this message translates to:
  /// **'Desert'**
  String get groundDesert;

  /// No description provided for @groundMountain.
  ///
  /// In en, this message translates to:
  /// **'Mountains'**
  String get groundMountain;

  /// No description provided for @groundPeak.
  ///
  /// In en, this message translates to:
  /// **'Peak'**
  String get groundPeak;

  /// No description provided for @groundPlain.
  ///
  /// In en, this message translates to:
  /// **'Nothing special.'**
  String get groundPlain;

  /// No description provided for @groundBlocked.
  ///
  /// In en, this message translates to:
  /// **'Impassable for armies.'**
  String get groundBlocked;

  /// No description provided for @groundCover.
  ///
  /// In en, this message translates to:
  /// **'Cover against aircraft: they hit land units here with only 33% instead of 50%.'**
  String get groundCover;

  /// No description provided for @tank.
  ///
  /// In en, this message translates to:
  /// **'Tank'**
  String get tank;

  /// No description provided for @bomber.
  ///
  /// In en, this message translates to:
  /// **'Bomber'**
  String get bomber;

  /// No description provided for @airbase.
  ///
  /// In en, this message translates to:
  /// **'Air base'**
  String get airbase;

  /// No description provided for @guideSummary.
  ///
  /// In en, this message translates to:
  /// **'Moves {speed} · Hit points {hp} · Damage {damage}'**
  String guideSummary(int speed, int hp, int damage);

  /// No description provided for @guideAnyNumber.
  ///
  /// In en, this message translates to:
  /// **'any number: {unit}'**
  String guideAnyNumber(String unit);

  /// No description provided for @guestsOf.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{empty} =1{1 aircraft} other{{n} aircraft}}'**
  String guestsOf(int n);

  /// No description provided for @guideArmyAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Cheap and useful everywhere, only peaks are too steep. Captures cities and is always used up doing so. On plains and in deserts it can become an air base. From land it also attacks ships and aircraft above water, from on board only targets on land.'**
  String get guideArmyAdvanced;

  /// No description provided for @guideFighterAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Fast, but must land in a city, on a carrier or at an air base after 3 turns. Superior to bombers in the air. Bombs enemy cities and sees what they build from next to them.'**
  String get guideFighterAdvanced;

  /// No description provided for @guideTank.
  ///
  /// In en, this message translates to:
  /// **'Twice as fast and tough as an army, but only on plains. Other ground takes it 2 moves, swamps and mountains are closed to it. Captures cities with 75% and is used up doing so. If it stays undamaged, an army remains in the city. Takes 2 places on a transport.'**
  String get guideTank;

  /// No description provided for @guideBomber.
  ///
  /// In en, this message translates to:
  /// **'Slower than a fighter, but stays in the air twice as long. Hits hard, which makes it dangerous even for ships. Every hit lowers the efficiency of enemy cities. Comes off worse against fighters. Does not fit on carriers.'**
  String get guideBomber;

  /// No description provided for @guideAirbase.
  ///
  /// In en, this message translates to:
  /// **'Made from an army or a tank, on plains or in deserts. Does not move. Any number of fighters and bombers land and refuel here. If it falls, they are lost with it.'**
  String get guideAirbase;

  /// No description provided for @buildAirbase.
  ///
  /// In en, this message translates to:
  /// **'Build air base'**
  String get buildAirbase;

  /// No description provided for @buildAirbaseQuestion.
  ///
  /// In en, this message translates to:
  /// **'The unit becomes a fixed place for fighters and bombers to land. This cannot be undone.'**
  String get buildAirbaseQuestion;

  /// No description provided for @violWrongGround.
  ///
  /// In en, this message translates to:
  /// **'The ground here is not suitable for that.'**
  String get violWrongGround;

  /// No description provided for @groundSlow.
  ///
  /// In en, this message translates to:
  /// **'Takes tanks 2 moves.'**
  String get groundSlow;

  /// No description provided for @groundNoTanks.
  ///
  /// In en, this message translates to:
  /// **'Closed to tanks.'**
  String get groundNoTanks;

  /// No description provided for @groundCoverTanks.
  ///
  /// In en, this message translates to:
  /// **'Cover against tanks: they hit land units here with only 33% instead of 50%.'**
  String get groundCoverTanks;

  /// No description provided for @groundBase.
  ///
  /// In en, this message translates to:
  /// **'An air base can be built here.'**
  String get groundBase;

  /// No description provided for @manualAdvancedAir.
  ///
  /// In en, this message translates to:
  /// **'Bombers are slower than fighters but fly further. In the air they hit fighters with only 33%.\n\nAn air base gives both a place to land far away from your cities. Select an army or a tank on plains or in a desert and tap “Build air base”. It takes the whole turn of the unit.'**
  String get manualAdvancedAir;

  /// No description provided for @resting.
  ///
  /// In en, this message translates to:
  /// **'Resting'**
  String get resting;

  /// No description provided for @rest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get rest;

  /// No description provided for @specialty.
  ///
  /// In en, this message translates to:
  /// **'Specialty'**
  String get specialty;

  /// No description provided for @restHint.
  ///
  /// In en, this message translates to:
  /// **'Builds nothing and recovers. Reports {n, plural, =1{next turn} other{in {n} turns}} at 100%.'**
  String restHint(int n);

  /// No description provided for @restMore.
  ///
  /// In en, this message translates to:
  /// **'Builds nothing and slowly gets even better, up to {max}%.'**
  String restMore(int max);

  /// No description provided for @cityEfficiency.
  ///
  /// In en, this message translates to:
  /// **'Efficiency {percent}%'**
  String cityEfficiency(int percent);

  /// No description provided for @citySpecialty.
  ///
  /// In en, this message translates to:
  /// **'Specialty: {unit}'**
  String citySpecialty(String unit);

  /// No description provided for @unitsOfLimit.
  ///
  /// In en, this message translates to:
  /// **'{units} units, supported up to {limit}'**
  String unitsOfLimit(int units, int limit);

  /// No description provided for @buildsSlower.
  ///
  /// In en, this message translates to:
  /// **'New ones take {percent}% longer'**
  String buildsSlower(int percent);

  /// No description provided for @evRaidEfficiency.
  ///
  /// In en, this message translates to:
  /// **'Bomber over {city}: production set back, efficiency reduced by {loss}%'**
  String evRaidEfficiency(String city, int loss);

  /// No description provided for @evRecovered.
  ///
  /// In en, this message translates to:
  /// **'{city} has rested and is back at {percent}% efficiency'**
  String evRecovered(String city, int percent);

  /// No description provided for @manualAdvancedCities.
  ///
  /// In en, this message translates to:
  /// **'Not every city builds equally well. At 80% efficiency everything takes a quarter longer, above 100% it is faster. A captured city loses a tenth, and every hit by a bomber costs it a tenth as well.\n\n“Rest” repairs that: the city builds nothing and recovers by 1% per turn, from 103% on only every second turn, from 115% on every third, up to 120% at most. It reports by itself when it reaches 100%. This pays off mostly for badly damaged cities, and when you have too many units anyway.\n\nSome cities have a specialty. They build that unit a fifth faster and all others a tenth slower.\n\nToo many units slow down building. You can support 4, plus 2 for every building city and 4 for every other one. Beyond that, new ones take longer accordingly. The list of cities shows where you stand.'**
  String get manualAdvancedCities;

  /// No description provided for @manualAdvancedDamage.
  ///
  /// In en, this message translates to:
  /// **'Whoever has lost half of their hit points or more fights worse and only gets 1 field far.'**
  String get manualAdvancedDamage;

  /// No description provided for @lessonGround.
  ///
  /// In en, this message translates to:
  /// **'Here the ground matters. Peaks are closed, tanks only like plains, and forests, hills or mountains protect from aircraft. The manual tells everything under “Ground”.'**
  String get lessonGround;

  /// No description provided for @lessonTank.
  ///
  /// In en, this message translates to:
  /// **'A tank moves 2 fields on plains and captures cities with 75%. It cannot cross swamps and mountains.'**
  String get lessonTank;

  /// No description provided for @lessonBomber.
  ///
  /// In en, this message translates to:
  /// **'Bombers hit hard, even ships. Every hit on an enemy city makes it build more slowly for good. Keep them away from fighters.'**
  String get lessonBomber;

  /// No description provided for @lessonAirbase.
  ///
  /// In en, this message translates to:
  /// **'This unit stands on good ground. “Build air base” turns it into a place for your aircraft to land. That pays off far from your cities.'**
  String get lessonAirbase;

  /// No description provided for @lessonSpecialty.
  ///
  /// In en, this message translates to:
  /// **'This city has a specialty. It builds that unit a fifth faster and all others more slowly. Tap it to see which.'**
  String get lessonSpecialty;

  /// No description provided for @lessonQuality.
  ///
  /// In en, this message translates to:
  /// **'This city does not work at full strength, so everything takes longer there. With “Rest” it recovers by 1% per turn, but builds nothing meanwhile.'**
  String get lessonQuality;

  /// No description provided for @manualCityWork.
  ///
  /// In en, this message translates to:
  /// **'Efficiency of cities'**
  String get manualCityWork;

  /// No description provided for @manualAirBases.
  ///
  /// In en, this message translates to:
  /// **'Bombers and air bases'**
  String get manualAirBases;

  /// No description provided for @lightArtillery.
  ///
  /// In en, this message translates to:
  /// **'Light artillery'**
  String get lightArtillery;

  /// No description provided for @heavyArtillery.
  ///
  /// In en, this message translates to:
  /// **'Heavy artillery'**
  String get heavyArtillery;

  /// No description provided for @antiAir.
  ///
  /// In en, this message translates to:
  /// **'Anti-air battery'**
  String get antiAir;

  /// No description provided for @fire.
  ///
  /// In en, this message translates to:
  /// **'Fire'**
  String get fire;

  /// No description provided for @digIn.
  ///
  /// In en, this message translates to:
  /// **'Dig in'**
  String get digIn;

  /// No description provided for @leaveTrench.
  ///
  /// In en, this message translates to:
  /// **'Leave trench'**
  String get leaveTrench;

  /// No description provided for @orderDugIn.
  ///
  /// In en, this message translates to:
  /// **'Dug in'**
  String get orderDugIn;

  /// No description provided for @chooseTarget.
  ///
  /// In en, this message translates to:
  /// **'Tap a marked field to fire'**
  String get chooseTarget;

  /// No description provided for @readiness0.
  ///
  /// In en, this message translates to:
  /// **'exhausted'**
  String get readiness0;

  /// No description provided for @readiness1.
  ///
  /// In en, this message translates to:
  /// **'tired'**
  String get readiness1;

  /// No description provided for @readiness2.
  ///
  /// In en, this message translates to:
  /// **'used'**
  String get readiness2;

  /// No description provided for @readiness3.
  ///
  /// In en, this message translates to:
  /// **'ready'**
  String get readiness3;

  /// No description provided for @readiness4.
  ///
  /// In en, this message translates to:
  /// **'rested'**
  String get readiness4;

  /// No description provided for @readiness5.
  ///
  /// In en, this message translates to:
  /// **'fresh'**
  String get readiness5;

  /// No description provided for @experienceGreen.
  ///
  /// In en, this message translates to:
  /// **'green'**
  String get experienceGreen;

  /// No description provided for @experienceProven.
  ///
  /// In en, this message translates to:
  /// **'proven'**
  String get experienceProven;

  /// No description provided for @experienceHardened.
  ///
  /// In en, this message translates to:
  /// **'hardened'**
  String get experienceHardened;

  /// No description provided for @violNotInTheOpen.
  ///
  /// In en, this message translates to:
  /// **'Only possible in the open, not in a city or on board.'**
  String get violNotInTheOpen;

  /// No description provided for @violDugIn.
  ///
  /// In en, this message translates to:
  /// **'This unit is dug in. It has to leave its trench first.'**
  String get violDugIn;

  /// No description provided for @rulesExpert.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get rulesExpert;

  /// No description provided for @rulesExpertHint.
  ///
  /// In en, this message translates to:
  /// **'Like “Advanced”, plus artillery, anti-air batteries, trenches, experience and trucks. There is more in the options.'**
  String get rulesExpertHint;

  /// No description provided for @guideRange.
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get guideRange;

  /// No description provided for @guideFireDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage per ranged shot'**
  String get guideFireDamage;

  /// No description provided for @guideDigsIn.
  ///
  /// In en, this message translates to:
  /// **'Can dig in and is then harder to hit.'**
  String get guideDigsIn;

  /// No description provided for @guideShipFires.
  ///
  /// In en, this message translates to:
  /// **'Also fires 2 fields far at ships, units on land and cities without anyone firing back. In cities that sets production back, but their efficiency stays.'**
  String get guideShipFires;

  /// No description provided for @guideLightArtillery.
  ///
  /// In en, this message translates to:
  /// **'Fires at units on land, ships and cities up to 2 fields away, without return fire. For that it has to stay in the open for the whole turn. It cannot attack directly and defends itself half as well. Hits lower the efficiency of enemy cities.'**
  String get guideLightArtillery;

  /// No description provided for @guideHeavyArtillery.
  ///
  /// In en, this message translates to:
  /// **'Fires 3 fields far at land, cities and ships, twice as hard as light artillery. It cannot drive: it can only be pulled out of a city or off a ship or truck onto the next field, and back.'**
  String get guideHeavyArtillery;

  /// No description provided for @guideAntiAir.
  ///
  /// In en, this message translates to:
  /// **'Fires 2 fields far at aircraft, in your turn and also when an enemy flies past in theirs: once per enemy and round. For that it has to be in the open. It cannot attack directly and defends itself half as well.'**
  String get guideAntiAir;

  /// No description provided for @evFireWon.
  ///
  /// In en, this message translates to:
  /// **'Fired: {gun} destroys {target} ({name})'**
  String evFireWon(String gun, String target, String name);

  /// No description provided for @evFireHit.
  ///
  /// In en, this message translates to:
  /// **'Fired: {gun} hits {target} ({name}), {n} damage'**
  String evFireHit(String gun, String target, String name, int n);

  /// No description provided for @evFireMissed.
  ///
  /// In en, this message translates to:
  /// **'Fired: {gun} misses {target} ({name})'**
  String evFireMissed(String gun, String target, String name);

  /// No description provided for @evShellNothing.
  ///
  /// In en, this message translates to:
  /// **'{gun}: nobody hit'**
  String evShellNothing(String gun);

  /// No description provided for @evShellSeen.
  ///
  /// In en, this message translates to:
  /// **'{name} fires from a distance'**
  String evShellSeen(String name);

  /// No description provided for @evShelledLost.
  ///
  /// In en, this message translates to:
  /// **'Unit lost: {target} to {gun} ({name})'**
  String evShelledLost(String target, String gun, String name);

  /// No description provided for @evShelledHit.
  ///
  /// In en, this message translates to:
  /// **'Under fire from {gun} ({name}): {target} has {a} of {b} hit points left'**
  String evShelledHit(String target, String gun, String name, int a, int b);

  /// No description provided for @evShelledMissed.
  ///
  /// In en, this message translates to:
  /// **'Under fire from {gun} ({name}): {target} not hit'**
  String evShelledMissed(String target, String gun, String name);

  /// No description provided for @evShellMissed.
  ///
  /// In en, this message translates to:
  /// **'Shelling of {city}: no hit'**
  String evShellMissed(String city);

  /// No description provided for @evShellUnit.
  ///
  /// In en, this message translates to:
  /// **'Shelling of {city}: unit destroyed'**
  String evShellUnit(String city);

  /// No description provided for @evShellCity.
  ///
  /// In en, this message translates to:
  /// **'Shelling of {city}: production set back, efficiency reduced by {loss}%'**
  String evShellCity(String city, int loss);

  /// No description provided for @manualFire.
  ///
  /// In en, this message translates to:
  /// **'Ranged combat'**
  String get manualFire;

  /// No description provided for @manualFireText.
  ///
  /// In en, this message translates to:
  /// **'Artillery, cruisers and battleships hit from a distance, and nobody fires back. “Fire” shows all fields in range. Tap one of them.\n\nYou fire at a field, not at a unit. So you can also fire where you only suspect somebody. You are told about enemies you hit.\n\nA salvo goes on as long as every shot hits. The first miss ends it.\n\nWhoever wants to fire must not have moved this turn and has to be in the open, not in a city or on board. After that their turn is over.\n\nForests and mountains protect units on land from artillery. A hit on a city destroys a unit inside or sets production back. Artillery also lowers its efficiency, ships do not.\n\nHeavy artillery cannot drive. Pull it out of the city or off the ship onto the next field, or load it onto a truck.'**
  String get manualFireText;

  /// No description provided for @manualFlak.
  ///
  /// In en, this message translates to:
  /// **'Anti-air batteries fire at aircraft, also in the turn of the enemy: as soon as one comes into range, once per enemy and round. They do so only if they neither moved nor fired in your turn. Place them next to the city for that, not inside.'**
  String get manualFlak;

  /// No description provided for @manualDigIn.
  ///
  /// In en, this message translates to:
  /// **'Trenches and experience'**
  String get manualDigIn;

  /// No description provided for @manualDigInText.
  ///
  /// In en, this message translates to:
  /// **'Armies can dig in out in the open. Then an attacker only hits with 33 instead of 50 %. In forests and mountains the trench protects even better from artillery: 25 %.\n\nDigging in takes a whole turn, so the army must not have moved yet. Leaving the trench takes the turn as well. Meanwhile the army can neither move nor attack. Everybody can see trenches.'**
  String get manualDigInText;

  /// No description provided for @manualTired.
  ///
  /// In en, this message translates to:
  /// **'Every fight tires: whoever fights or fires loses one of six levels, from fresh to exhausted. Whoever rests for a whole turn gets one back. Every level of difference between two enemies shifts the chance to hit by 3 points.\n\nWhoever does damage gains experience. New units get “ready” at best, proven ones “rested” and hardened ones “fresh”. Both are shown below for the selected unit.'**
  String get manualTired;

  /// No description provided for @truck.
  ///
  /// In en, this message translates to:
  /// **'Truck'**
  String get truck;

  /// No description provided for @helicopter.
  ///
  /// In en, this message translates to:
  /// **'Helicopter'**
  String get helicopter;

  /// No description provided for @airTransport.
  ///
  /// In en, this message translates to:
  /// **'Air transport'**
  String get airTransport;

  /// No description provided for @patrolBoat.
  ///
  /// In en, this message translates to:
  /// **'Patrol boat'**
  String get patrolBoat;

  /// No description provided for @surfacedSub.
  ///
  /// In en, this message translates to:
  /// **'Submarine (surfaced)'**
  String get surfacedSub;

  /// No description provided for @deepSub.
  ///
  /// In en, this message translates to:
  /// **'Submarine (deep)'**
  String get deepSub;

  /// No description provided for @guideTruck.
  ///
  /// In en, this message translates to:
  /// **'Takes two armies or one heavier unit along quickly, heavy artillery included. It drives 2 fields on plains, other ground costs both moves, swamps and mountains are closed to it. Cannot attack, defends itself badly and sees nothing but its own field. If it is destroyed, its load is lost as well.'**
  String get guideTruck;

  /// No description provided for @guideHelicopter.
  ///
  /// In en, this message translates to:
  /// **'Carries one army or light artillery. On plains and desert it stands on the ground: there it loads and unloads and needs no fuel. Elsewhere it can only drop its load, which has to wait for the next turn. Mountains and peaks are too high for it. May land on a carrier, even with its load.'**
  String get guideHelicopter;

  /// No description provided for @guideAirTransport.
  ///
  /// In en, this message translates to:
  /// **'Flies slowly but far: 12 turns. Carries two armies or one heavier unit. Loads in cities and air bases only. From the air it drops its load onto a free field next to it, where it has to wait for the next turn. Fights at half strength only.'**
  String get guideAirTransport;

  /// No description provided for @guidePatrolBoat.
  ///
  /// In en, this message translates to:
  /// **'A cheap boat for shallow water that also goes up rivers and into swamps. There and in deep water it only gets 1 field far, and in deep water it defends itself half as well. Carries one army and shells units on the coast.'**
  String get guidePatrolBoat;

  /// No description provided for @guideSurfacedSub.
  ///
  /// In en, this message translates to:
  /// **'This is how every submarine leaves the city. Fast and a decent fighter, but everybody can see it. It can dive, which takes the whole turn.'**
  String get guideSurfacedSub;

  /// No description provided for @guideDeepSub.
  ///
  /// In en, this message translates to:
  /// **'The best place to hide: nobody sees it, and neither aircraft nor artillery can reach it. Only a ship that sails onto its very field runs into it. Exists in deep water only, attacks with half its strength and defends itself fully. Does not notice aircraft.'**
  String get guideDeepSub;

  /// No description provided for @guideBaseTroops.
  ///
  /// In en, this message translates to:
  /// **'Units on land find room here as well, but no protection.'**
  String get guideBaseTroops;

  /// No description provided for @guideCarrierHelicopters.
  ///
  /// In en, this message translates to:
  /// **'Also takes helicopters. What they carry needs extra room.'**
  String get guideCarrierHelicopters;

  /// No description provided for @guideEverything.
  ///
  /// In en, this message translates to:
  /// **'any number of units on land and aircraft'**
  String get guideEverything;

  /// No description provided for @groundDeep.
  ///
  /// In en, this message translates to:
  /// **'Deep water'**
  String get groundDeep;

  /// No description provided for @groundDeepHint.
  ///
  /// In en, this message translates to:
  /// **'Submarines can only dive deep here. Patrol boats are slow and vulnerable here.'**
  String get groundDeepHint;

  /// No description provided for @groundBoats.
  ///
  /// In en, this message translates to:
  /// **'Patrol boats can get here.'**
  String get groundBoats;

  /// No description provided for @groundNoHelicopters.
  ///
  /// In en, this message translates to:
  /// **'Too high for helicopters.'**
  String get groundNoHelicopters;

  /// No description provided for @dive.
  ///
  /// In en, this message translates to:
  /// **'Dive'**
  String get dive;

  /// No description provided for @diveDeep.
  ///
  /// In en, this message translates to:
  /// **'Dive deep'**
  String get diveDeep;

  /// No description provided for @rise.
  ///
  /// In en, this message translates to:
  /// **'Rise'**
  String get rise;

  /// No description provided for @manualCarriers.
  ///
  /// In en, this message translates to:
  /// **'Trucks'**
  String get manualCarriers;

  /// No description provided for @manualTruck.
  ///
  /// In en, this message translates to:
  /// **'A truck takes two armies or one heavier unit along. When it leaves the city, units without an order get on by themselves. In the open, move them onto its field. That way even heavy artillery gets around. “Unload” lets them get off one by one.'**
  String get manualTruck;

  /// No description provided for @manualLift.
  ///
  /// In en, this message translates to:
  /// **'Air transports load in cities and air bases only. In the air they drop units onto a free field next to them. Whoever was dropped has to wait for the next turn, and cannot land on enemies or foreign cities.'**
  String get manualLift;

  /// No description provided for @manualHelicopter.
  ///
  /// In en, this message translates to:
  /// **'Helicopters stay in the air for 8 turns and carry one army or light artillery. They cannot cross peaks. On plains and desert they land by themselves: there they use no fuel, and their load gets on and off as usual. They only refuel in cities, air bases and on carriers.'**
  String get manualHelicopter;

  /// No description provided for @manualDepthsText.
  ///
  /// In en, this message translates to:
  /// **'More than 2 fields away from land the sea is deep. The map shows it darker.\n\nSubmarines leave the city on the surface: fast, but everybody can see them. “Dive” turns them into the hunters under water you know. In deep water they can go deeper still. Nobody sees them there and aircraft cannot reach them, but they attack with half their strength only.\n\nEvery level takes the whole turn: the submarine must not have moved before.'**
  String get manualDepthsText;

  /// No description provided for @manualBoats.
  ///
  /// In en, this message translates to:
  /// **'Patrol boats also go up rivers and through swamps and take one army along. In deep water they are slow and easier to hit.'**
  String get manualBoats;

  /// No description provided for @manualFarSight.
  ///
  /// In en, this message translates to:
  /// **'With these rules cities, air bases, aircraft and anti-air batteries see 2 fields far, a truck only its own field. Submarines are still only noticed right next to somebody.'**
  String get manualFarSight;

  /// No description provided for @engineer.
  ///
  /// In en, this message translates to:
  /// **'Engineer'**
  String get engineer;

  /// No description provided for @seaBee.
  ///
  /// In en, this message translates to:
  /// **'Sea Bee'**
  String get seaBee;

  /// No description provided for @port.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get port;

  /// No description provided for @fort.
  ///
  /// In en, this message translates to:
  /// **'Fort'**
  String get fort;

  /// No description provided for @guideEngineer.
  ///
  /// In en, this message translates to:
  /// **'Fights and captures cities like an army, but also crosses peaks. Builds roads, mines, air bases, ports, forts and, on resources, oil fields. Sees mines on the fields around it, does not set them off and can clear them.'**
  String get guideEngineer;

  /// No description provided for @guideSeaBee.
  ///
  /// In en, this message translates to:
  /// **'Sails on any sea and also goes ashore: onto plains, rivers and into swamps. Builds roads there, ports in shallow water, lays and clears mines. Attacks units on the coast but cannot capture cities.'**
  String get guideSeaBee;

  /// No description provided for @guidePort.
  ///
  /// In en, this message translates to:
  /// **'Built by engineers and Sea Bees, on land or in shallow water. Takes in any number of ships and land units and repairs ships like a city. Ports side by side are a canal through the land. If it is destroyed, everybody inside is lost.'**
  String get guidePort;

  /// No description provided for @guideFort.
  ///
  /// In en, this message translates to:
  /// **'Built by engineers, takes in any number of land units. An attacker meets a random unit inside each time, which defends itself as if from a trench. Only when all of them are beaten can the fort itself fall.'**
  String get guideFort;

  /// No description provided for @build.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get build;

  /// No description provided for @buildWhat.
  ///
  /// In en, this message translates to:
  /// **'What is to be built here?'**
  String get buildWhat;

  /// No description provided for @buildHint.
  ///
  /// In en, this message translates to:
  /// **'The engineer stays here until then. If it moves on, the work is lost.'**
  String get buildHint;

  /// No description provided for @workRoad.
  ///
  /// In en, this message translates to:
  /// **'Road'**
  String get workRoad;

  /// No description provided for @workRoadTo.
  ///
  /// In en, this message translates to:
  /// **'Road to …'**
  String get workRoadTo;

  /// No description provided for @workRoadToHint.
  ///
  /// In en, this message translates to:
  /// **'Builds field by field up to the destination'**
  String get workRoadToHint;

  /// No description provided for @workMine.
  ///
  /// In en, this message translates to:
  /// **'Lay a mine'**
  String get workMine;

  /// No description provided for @workClearMine.
  ///
  /// In en, this message translates to:
  /// **'Clear the mine'**
  String get workClearMine;

  /// No description provided for @chooseRoad.
  ///
  /// In en, this message translates to:
  /// **'Tap the field the road is to lead to.'**
  String get chooseRoad;

  /// No description provided for @orderWork.
  ///
  /// In en, this message translates to:
  /// **'Building: {work}'**
  String orderWork(String work);

  /// No description provided for @orderClears.
  ///
  /// In en, this message translates to:
  /// **'Clearing the mine'**
  String get orderClears;

  /// No description provided for @orderLays.
  ///
  /// In en, this message translates to:
  /// **'Laying a mine'**
  String get orderLays;

  /// No description provided for @orderRoadTo.
  ///
  /// In en, this message translates to:
  /// **'Building a long road'**
  String get orderRoadTo;

  /// No description provided for @razeRoad.
  ///
  /// In en, this message translates to:
  /// **'Destroy road'**
  String get razeRoad;

  /// No description provided for @razeRoadQuestion.
  ///
  /// In en, this message translates to:
  /// **'This costs one move and cannot be undone.'**
  String get razeRoadQuestion;

  /// No description provided for @abandonTank.
  ///
  /// In en, this message translates to:
  /// **'Go on by foot'**
  String get abandonTank;

  /// No description provided for @abandonTankQuestion.
  ///
  /// In en, this message translates to:
  /// **'The crew leaves the tank behind and is an army from now on. This takes the whole turn and cannot be undone.'**
  String get abandonTankQuestion;

  /// No description provided for @hasRoad.
  ///
  /// In en, this message translates to:
  /// **'There is a road here.'**
  String get hasRoad;

  /// No description provided for @hasMine.
  ///
  /// In en, this message translates to:
  /// **'There is a mine here. It hits anybody, including you.'**
  String get hasMine;

  /// No description provided for @evRoad.
  ///
  /// In en, this message translates to:
  /// **'Road finished'**
  String get evRoad;

  /// No description provided for @evMineLaid.
  ///
  /// In en, this message translates to:
  /// **'Mine laid'**
  String get evMineLaid;

  /// No description provided for @evMineCleared.
  ///
  /// In en, this message translates to:
  /// **'Mine cleared'**
  String get evMineCleared;

  /// No description provided for @evMineLost.
  ///
  /// In en, this message translates to:
  /// **'{unit} ran into a mine and was destroyed'**
  String evMineLost(String unit);

  /// No description provided for @evMineSurvived.
  ///
  /// In en, this message translates to:
  /// **'{unit} ran into a mine and got through'**
  String evMineSurvived(String unit);

  /// No description provided for @evMineSeen.
  ///
  /// In en, this message translates to:
  /// **'{unit} of {enemy} ran into a mine'**
  String evMineSeen(String unit, String enemy);

  /// No description provided for @groundEngineers.
  ///
  /// In en, this message translates to:
  /// **'Only engineers get through.'**
  String get groundEngineers;

  /// No description provided for @manualRoadsText.
  ///
  /// In en, this message translates to:
  /// **'Engineers build roads: 2 turns on plains, 3 in forests and hills, up to 12 on peaks. “Road to …” goes on field by field. Sea Bees also build in shallow water.\n\nOn a road every field costs just one move, and tanks and trucks get through swamps and mountains on it. Into such ground, though, the road only leads if it is connected, and only along it can one get out again.\n\nRoads belong to nobody, your opponent may use them as well. Land units can destroy the road under them, and artillery fire at an empty field sometimes hits it, too.'**
  String get manualRoadsText;

  /// No description provided for @manualMinesText.
  ///
  /// In en, this message translates to:
  /// **'A mine is only seen by those who laid it, who ran into it before or who have engineers next to it. It hits anybody who moves onto the field, your own units as well, and fights like an army. After two fights it is used up. Aircraft, submarines deep down and engineers do not set it off. Units with a destination go around mines they know of.'**
  String get manualMinesText;

  /// No description provided for @manualFortsText.
  ///
  /// In en, this message translates to:
  /// **'Engineers also build air bases (9 turns), ports and forts (12 turns each). Work goes on every turn as long as the engineer stays, who is then inside the new building.\n\nA port takes in ships and land units and repairs ships. It can be on land or in shallow water, but not on hills and mountains. Several ports side by side connect two seas.\n\nA fort protects land units: an attacker first has to beat everybody inside. Without a garrison it falls easily.'**
  String get manualFortsText;

  /// No description provided for @unitsWorking.
  ///
  /// In en, this message translates to:
  /// **'Building'**
  String get unitsWorking;

  /// No description provided for @optionAirborne.
  ///
  /// In en, this message translates to:
  /// **'Airborne'**
  String get optionAirborne;

  /// No description provided for @optionAirborneHint.
  ///
  /// In en, this message translates to:
  /// **'Helicopters and air transports carry troops through the air'**
  String get optionAirborneHint;

  /// No description provided for @optionDeepSea.
  ///
  /// In en, this message translates to:
  /// **'Deep sea'**
  String get optionDeepSea;

  /// No description provided for @optionDeepSeaHint.
  ///
  /// In en, this message translates to:
  /// **'Submarines that dive in three steps, and patrol boats for shallow water'**
  String get optionDeepSeaHint;

  /// No description provided for @optionBuilding.
  ///
  /// In en, this message translates to:
  /// **'Construction'**
  String get optionBuilding;

  /// No description provided for @optionBuildingHint.
  ///
  /// In en, this message translates to:
  /// **'Engineers and Sea Bees build roads, mines, ports and forts'**
  String get optionBuildingHint;

  /// No description provided for @options.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get options;

  /// No description provided for @optionsHint.
  ///
  /// In en, this message translates to:
  /// **'Each can be added on its own, the book explains it'**
  String get optionsHint;

  /// No description provided for @manualOptions.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get manualOptions;

  /// No description provided for @manualOptionsHint.
  ///
  /// In en, this message translates to:
  /// **'Everything an option adds is in its own chapter.'**
  String get manualOptionsHint;

  /// No description provided for @optionOn.
  ///
  /// In en, this message translates to:
  /// **'Switched on in this game'**
  String get optionOn;

  /// No description provided for @optionOff.
  ///
  /// In en, this message translates to:
  /// **'Not switched on in this game'**
  String get optionOff;

  /// No description provided for @aboutOption.
  ///
  /// In en, this message translates to:
  /// **'Manual: {option}'**
  String aboutOption(String option);

  /// No description provided for @rulesWith.
  ///
  /// In en, this message translates to:
  /// **'{rules} with {options}'**
  String rulesWith(String rules, String options);

  /// No description provided for @lessonFire.
  ///
  /// In en, this message translates to:
  /// **'This unit can fire as long as it has not moved and is in the open. “Fire” shows the fields in range. Nobody fires back.'**
  String get lessonFire;

  /// No description provided for @lessonTruck.
  ///
  /// In en, this message translates to:
  /// **'Drive the truck out of the city and it takes along units without an order: two armies or a heavy one such as artillery. “Unload” lets them get out.'**
  String get lessonTruck;

  /// No description provided for @lessonDig.
  ///
  /// In en, this message translates to:
  /// **'Will this army stay here? Then let it dig in. Whoever attacks it only hits with 33 instead of 50 %.'**
  String get lessonDig;

  /// No description provided for @lessonTired.
  ///
  /// In en, this message translates to:
  /// **'Fighting makes tired, and the tired hit less well. A whole turn of rest brings back one step. Those who do damage gain experience in return.'**
  String get lessonTired;

  /// No description provided for @lessonDrop.
  ///
  /// In en, this message translates to:
  /// **'Load the aircraft in the city and take off. “Unload” drops the troops onto a free field next to it. They cannot fight before the next turn.'**
  String get lessonDrop;

  /// No description provided for @lessonDive.
  ///
  /// In en, this message translates to:
  /// **'Everybody can see this submarine. “Dive” hides it but takes the whole turn. In dark water it can go even deeper.'**
  String get lessonDive;

  /// No description provided for @lessonConstruct.
  ///
  /// In en, this message translates to:
  /// **'Your engineer is in the open. “Build” shows what is possible here and how long it takes. It stays put while it works.'**
  String get lessonConstruct;

  /// No description provided for @manualAirborneText.
  ///
  /// In en, this message translates to:
  /// **'Without this option troops only cross the sea on ships. With it, cities build two kinds of aircraft that carry troops.'**
  String get manualAirborneText;

  /// No description provided for @manualDeepSeaText.
  ///
  /// In en, this message translates to:
  /// **'Without this option all water is alike and submarines are always under water. With it there are three depths and a small boat for coasts and rivers.'**
  String get manualDeepSeaText;

  /// No description provided for @manualBuildingText.
  ///
  /// In en, this message translates to:
  /// **'Without this option the map stays as it is. With it, cities build engineers and Sea Bees who change it.'**
  String get manualBuildingText;

  /// No description provided for @scoutSatellite.
  ///
  /// In en, this message translates to:
  /// **'Scout satellite'**
  String get scoutSatellite;

  /// No description provided for @armedSatellite.
  ///
  /// In en, this message translates to:
  /// **'Armed satellite'**
  String get armedSatellite;

  /// No description provided for @shortMissile.
  ///
  /// In en, this message translates to:
  /// **'Short-range missile'**
  String get shortMissile;

  /// No description provided for @longMissile.
  ///
  /// In en, this message translates to:
  /// **'Long-range missile'**
  String get longMissile;

  /// No description provided for @shortNuke.
  ///
  /// In en, this message translates to:
  /// **'Nuclear missile (short)'**
  String get shortNuke;

  /// No description provided for @longNuke.
  ///
  /// In en, this message translates to:
  /// **'Nuclear missile (long)'**
  String get longNuke;

  /// No description provided for @guideScoutSatellite.
  ///
  /// In en, this message translates to:
  /// **'Circles the world above everything else, sees 4 fields far and stays up there forever. Cannot fight.'**
  String get guideScoutSatellite;

  /// No description provided for @guideArmedSatellite.
  ///
  /// In en, this message translates to:
  /// **'Fires at satellites and missiles in orbit, also when they pass by in the turn of others. It hits missiles coming down as well. Nothing on the ground is within its reach.'**
  String get guideArmedSatellite;

  /// No description provided for @guideShortMissile.
  ///
  /// In en, this message translates to:
  /// **'Flies through orbit for 3 turns, 3 fields each, comes down and strikes. After that it is gone, whether it hits or not. Sees nothing by itself.'**
  String get guideShortMissile;

  /// No description provided for @guideLongMissile.
  ///
  /// In en, this message translates to:
  /// **'Like the short-range missile, but flies for 4 turns, 4 fields each, which takes it across whole seas.'**
  String get guideLongMissile;

  /// No description provided for @guideShortNuke.
  ///
  /// In en, this message translates to:
  /// **'Flies like the short-range missile. If it goes off, it destroys everything on a field, even a whole city, and leaves wasteland behind. Every other one fails.'**
  String get guideShortNuke;

  /// No description provided for @guideLongNuke.
  ///
  /// In en, this message translates to:
  /// **'Like the short nuclear missile, with the range of a long-range missile. The most expensive unit in the game.'**
  String get guideLongNuke;

  /// No description provided for @optionMissiles.
  ///
  /// In en, this message translates to:
  /// **'Missiles'**
  String get optionMissiles;

  /// No description provided for @optionMissilesHint.
  ///
  /// In en, this message translates to:
  /// **'Satellites for scouting, and missiles that strike from orbit'**
  String get optionMissilesHint;

  /// No description provided for @optionNukes.
  ///
  /// In en, this message translates to:
  /// **'Nuclear weapons'**
  String get optionNukes;

  /// No description provided for @optionNukesHint.
  ///
  /// In en, this message translates to:
  /// **'Missiles that wipe out whole cities and leave wasteland behind. Needs “Missiles”'**
  String get optionNukesHint;

  /// No description provided for @launch.
  ///
  /// In en, this message translates to:
  /// **'Launch'**
  String get launch;

  /// No description provided for @reenter.
  ///
  /// In en, this message translates to:
  /// **'Reentry'**
  String get reenter;

  /// No description provided for @detonate.
  ///
  /// In en, this message translates to:
  /// **'Strike'**
  String get detonate;

  /// No description provided for @chooseStrike.
  ///
  /// In en, this message translates to:
  /// **'Tap a target: the missile strikes there and is gone afterwards'**
  String get chooseStrike;

  /// No description provided for @inOrbit.
  ///
  /// In en, this message translates to:
  /// **'in orbit'**
  String get inOrbit;

  /// No description provided for @inReentry.
  ///
  /// In en, this message translates to:
  /// **'coming down'**
  String get inReentry;

  /// No description provided for @seenInOrbit.
  ///
  /// In en, this message translates to:
  /// **'{unit} of {name} in orbit'**
  String seenInOrbit(String unit, String name);

  /// No description provided for @seenInReentry.
  ///
  /// In en, this message translates to:
  /// **'{unit} of {name} coming down'**
  String seenInReentry(String unit, String name);

  /// No description provided for @violNotLaunched.
  ///
  /// In en, this message translates to:
  /// **'This unit has to be launched first: in an own city or air base.'**
  String get violNotLaunched;

  /// No description provided for @groundWaste.
  ///
  /// In en, this message translates to:
  /// **'Wasteland'**
  String get groundWaste;

  /// No description provided for @groundWasteHint.
  ///
  /// In en, this message translates to:
  /// **'Contaminated forever. Only aircraft, missiles and satellites get across.'**
  String get groundWasteHint;

  /// No description provided for @evLostNuked.
  ///
  /// In en, this message translates to:
  /// **'{unit} destroyed by a nuclear missile'**
  String evLostNuked(String unit);

  /// No description provided for @evNukeFailed.
  ///
  /// In en, this message translates to:
  /// **'Nuclear missile of {name} has failed'**
  String evNukeFailed(String name);

  /// No description provided for @evNukeCity.
  ///
  /// In en, this message translates to:
  /// **'Nuclear missile of {name}: {units, plural, =0{a city} =1{a city and 1 unit} other{a city and {units} units}} wiped out'**
  String evNukeCity(String name, int units);

  /// No description provided for @evNukeUnits.
  ///
  /// In en, this message translates to:
  /// **'Nuclear missile of {name}: {units, plural, =1{1 unit} other{{units} units}} destroyed'**
  String evNukeUnits(String name, int units);

  /// No description provided for @evNukeField.
  ///
  /// In en, this message translates to:
  /// **'Nuclear missile of {name}: a field is now wasteland'**
  String evNukeField(String name);

  /// No description provided for @manualOrbitText.
  ///
  /// In en, this message translates to:
  /// **'Satellites and missiles are built in cities and stay on the ground there at first. “Launch” takes them into orbit if the field above is free. This also works in an air base, where trucks, transports or air transports can take them.\n\nIn orbit it does not matter what is below: land, sea, cities and units do not count. On the map they are smaller and a little higher up. If somebody else is below, a second tap on the field selects the other unit.'**
  String get manualOrbitText;

  /// No description provided for @manualSatellitesText.
  ///
  /// In en, this message translates to:
  /// **'Satellites stay up there forever and can patrol. They see 4 fields far, but no submarines under water.\n\nOnly satellites, cities and air bases notice what flies in orbit, all of them up to 4 fields far, and forts right next to it.\n\nArmed satellites fire up to 3 fields far at others in orbit, also by themselves when somebody passes by. For that they must have stood still in your turn.'**
  String get manualSatellitesText;

  /// No description provided for @manualMissilesText.
  ///
  /// In en, this message translates to:
  /// **'A missile strikes in three steps:\n\n1. “Launch” it and fly to the target. The fuel lasts for 3 or 4 turns, including the launch.\n2. “Reentry” costs one move and ends its turn. Now anti-aircraft guns can fire at it as well.\n3. In the next turn, choose “Strike” and tap a target, as far away as it usually moves. Whoever fails to do so loses it.\n\nJourneys stop by themselves while the last move is still left for reentry.'**
  String get manualMissilesText;

  /// No description provided for @manualStrikeText.
  ///
  /// In en, this message translates to:
  /// **'When it strikes, a missile hits with 50%. In a city it destroys a unit, or it throws back production and lowers the efficiency by a fifth. Against ships with several hit points it keeps on striking until it misses once.\n\nIn orbit, a missile can also ram a satellite. It is lost afterwards in any case.\n\nAnti-aircraft guns near the targets and armed satellites above them offer protection.'**
  String get manualStrikeText;

  /// No description provided for @manualNukesText.
  ///
  /// In en, this message translates to:
  /// **'Nuclear missiles fly like the others but take a very long time to build. Every other one fails when it strikes.\n\nIf it goes off, everything on the field is lost: all units, roads and the whole city. What remains is wasteland, closed forever on land as well as at sea. Only those who fly get across. So destroying a city also means that nobody can ever capture it.\n\nEverybody in the world hears about it.'**
  String get manualNukesText;

  /// No description provided for @lessonLaunch.
  ///
  /// In en, this message translates to:
  /// **'Something for orbit is waiting here. “Launch” sends it up, where neither sea nor mountains are in its way.'**
  String get lessonLaunch;

  /// No description provided for @lessonComeDown.
  ///
  /// In en, this message translates to:
  /// **'Your missile is in orbit. Fly it close to the target and tap “Reentry” before the fuel runs out. It can only strike in the turn after that.'**
  String get lessonComeDown;

  /// No description provided for @lessonStrike.
  ///
  /// In en, this message translates to:
  /// **'The missile is coming down and has to strike in this turn, or it is lost. Tap “Strike” and then a marked field.'**
  String get lessonStrike;

  /// No description provided for @oilfield.
  ///
  /// In en, this message translates to:
  /// **'Oil field'**
  String get oilfield;

  /// No description provided for @supply.
  ///
  /// In en, this message translates to:
  /// **'Supplies'**
  String get supply;

  /// No description provided for @guideOilfield.
  ///
  /// In en, this message translates to:
  /// **'Built by engineers and Sea Bees on a field with resources. Pumps supplies for the nearest city: the first after 12 turns, then every 10. If you have too many units, it supports 4 of them instead. Defends itself poorly.'**
  String get guideOilfield;

  /// No description provided for @guideSupply.
  ///
  /// In en, this message translates to:
  /// **'Does not appear on the map, but goes into the store of the city. Saves a turn of building there, or supports 4 units for one turn.'**
  String get guideSupply;

  /// No description provided for @optionEconomy.
  ///
  /// In en, this message translates to:
  /// **'Economy'**
  String get optionEconomy;

  /// No description provided for @optionEconomyHint.
  ///
  /// In en, this message translates to:
  /// **'Resources, oil fields and supplies. Needs “Construction”'**
  String get optionEconomyHint;

  /// No description provided for @lessonOil.
  ///
  /// In en, this message translates to:
  /// **'There is oil on this field. Send an engineer there and choose “Build”, then “Oil field”. The oil field takes care of the rest by itself.'**
  String get lessonOil;

  /// No description provided for @lessonSupply.
  ///
  /// In en, this message translates to:
  /// **'There are supplies in this city. By itself it uses them to build faster. At the bottom of the city window you can also save them or send them on.'**
  String get lessonSupply;

  /// No description provided for @supplyBuild.
  ///
  /// In en, this message translates to:
  /// **'Build faster'**
  String get supplyBuild;

  /// No description provided for @supplySave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get supplySave;

  /// No description provided for @supplySend.
  ///
  /// In en, this message translates to:
  /// **'Send on'**
  String get supplySend;

  /// No description provided for @supplyBuildHint.
  ///
  /// In en, this message translates to:
  /// **'Each one saves a turn here. If you have too many units, that comes first.'**
  String get supplyBuildHint;

  /// No description provided for @supplySaveHint.
  ///
  /// In en, this message translates to:
  /// **'Stays in store until you have too many units. Then each supports 4 of them for one turn.'**
  String get supplySaveHint;

  /// No description provided for @supplySendHint.
  ///
  /// In en, this message translates to:
  /// **'Everything goes to another city by itself, 4 fields per turn.'**
  String get supplySendHint;

  /// No description provided for @chooseSupplyRoute.
  ///
  /// In en, this message translates to:
  /// **'Tap the city of yours that is to get the supplies.'**
  String get chooseSupplyRoute;

  /// No description provided for @supplyRouteSet.
  ///
  /// In en, this message translates to:
  /// **'Supplies now go there by themselves.'**
  String get supplyRouteSet;

  /// No description provided for @setOilRoute.
  ///
  /// In en, this message translates to:
  /// **'Send supplies'**
  String get setOilRoute;

  /// No description provided for @clearOilRoute.
  ///
  /// In en, this message translates to:
  /// **'To the nearest city'**
  String get clearOilRoute;

  /// No description provided for @evSuppliesLost.
  ///
  /// In en, this message translates to:
  /// **'{amount, plural, =1{1 supply} other{{amount} supplies}} lost: {city} is no longer yours {city} is no longer yours'**
  String evSuppliesLost(int amount, String city);

  /// No description provided for @evSupplyRelief.
  ///
  /// In en, this message translates to:
  /// **'Too many units: {n, plural, =1{1 supply} other{{n} supplies}} spent'**
  String evSupplyRelief(int n);

  /// No description provided for @evSupplyHurried.
  ///
  /// In en, this message translates to:
  /// **'Supplies save {n, plural, =1{1 turn} other{{n} turns}} of building'**
  String evSupplyHurried(int n);

  /// No description provided for @supplyStored.
  ///
  /// In en, this message translates to:
  /// **'{n} in store'**
  String supplyStored(int n);

  /// No description provided for @supplyComing.
  ///
  /// In en, this message translates to:
  /// **'{n} on the way, {turns, plural, =1{next one next turn} other{next one in {turns} turns}}'**
  String supplyComing(int n, int turns);

  /// No description provided for @scrapStored.
  ///
  /// In en, this message translates to:
  /// **'Scrap {n} of {max}'**
  String scrapStored(int n, int max);

  /// No description provided for @oilfieldRelieves.
  ///
  /// In en, this message translates to:
  /// **'supports {n} units'**
  String oilfieldRelieves(int n);

  /// No description provided for @oilfieldPumps.
  ///
  /// In en, this message translates to:
  /// **'Supplies in {n, plural, =1{1 turn} other{{n} turns}}'**
  String oilfieldPumps(int n);

  /// No description provided for @disbandScrap.
  ///
  /// In en, this message translates to:
  /// **'Leaves {n} scrap. 6 scrap make one supply here.'**
  String disbandScrap(int n);

  /// No description provided for @manualEconomyText.
  ///
  /// In en, this message translates to:
  /// **'Some fields have resources, also in shallow water. You see them as soon as the field is explored. There is at least one near every starting city.\n\nEngineers and Sea Bees build an oil field there in 12 turns.'**
  String get manualEconomyText;

  /// No description provided for @manualOilText.
  ///
  /// In en, this message translates to:
  /// **'An oil field works by itself. If you have more units than your cities can support, it supports 4 of them. Otherwise it pumps supplies, the first after 12 turns, then every 10, and sends them to the nearest city. Tap it to choose another one.\n\nIt counts as a unit itself and defends itself poorly. Enemies can destroy it, but not take it over.'**
  String get manualOilText;

  /// No description provided for @manualSupplyText.
  ///
  /// In en, this message translates to:
  /// **'Supplies are in store in a city and used at the beginning of your turn. If you have too many units, each supports 4 of them for one turn, whatever city it is in. What is left saves the city one turn of building each.\n\nYou can change that in the city window: “Save” keeps them for later, “Send on” takes everything to another city. They travel 4 fields per turn. If the destination falls, they are lost.\n\nCities can also make supplies themselves. That pays off when a quiet city is to work for one at the front.'**
  String get manualSupplyText;

  /// No description provided for @manualScrapText.
  ///
  /// In en, this message translates to:
  /// **'If you disband a unit in a city, scrap is left, the more the longer it takes to build. 6 scrap turn into one supply the next turn.'**
  String get manualScrapText;

  /// No description provided for @volume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get volume;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get licenses;

  /// No description provided for @licensesHint.
  ///
  /// In en, this message translates to:
  /// **'Free software and sounds that are part of this app'**
  String get licensesHint;

  /// No description provided for @domainLand.
  ///
  /// In en, this message translates to:
  /// **'On land'**
  String get domainLand;

  /// No description provided for @domainAir.
  ///
  /// In en, this message translates to:
  /// **'In the air'**
  String get domainAir;

  /// No description provided for @domainSea.
  ///
  /// In en, this message translates to:
  /// **'At sea'**
  String get domainSea;

  /// No description provided for @domainOrbit.
  ///
  /// In en, this message translates to:
  /// **'In space'**
  String get domainOrbit;

  /// No description provided for @legal.
  ///
  /// In en, this message translates to:
  /// **'Legal notice and privacy'**
  String get legal;

  /// No description provided for @legalese.
  ///
  /// In en, this message translates to:
  /// **'© 2026 Christoph Bayer\nFree software under the GNU GPL, version 3, without any warranty.\nSource code: {url}'**
  String legalese(String url);

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get stats;

  /// No description provided for @statsTotal.
  ///
  /// In en, this message translates to:
  /// **'{won} won, {lost} lost'**
  String statsTotal(int won, int lost);

  /// No description provided for @statsQuota.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{{share} of 1 fight won} other{{share} of {n} fights won}}'**
  String statsQuota(String share, int n);

  /// No description provided for @statsAttacks.
  ///
  /// In en, this message translates to:
  /// **'Own attacks'**
  String get statsAttacks;

  /// No description provided for @statsDefenses.
  ///
  /// In en, this message translates to:
  /// **'Defences'**
  String get statsDefenses;

  /// No description provided for @statsByUnit.
  ///
  /// In en, this message translates to:
  /// **'By unit'**
  String get statsByUnit;

  /// No description provided for @statsAttackOf.
  ///
  /// In en, this message translates to:
  /// **'Attack: {won} won, {lost} lost'**
  String statsAttackOf(int won, int lost);

  /// No description provided for @statsDefenseOf.
  ///
  /// In en, this message translates to:
  /// **'Defence: {won} won, {lost} lost'**
  String statsDefenseOf(int won, int lost);

  /// No description provided for @statsCities.
  ///
  /// In en, this message translates to:
  /// **'Cities'**
  String get statsCities;

  /// No description provided for @statsCaptured.
  ///
  /// In en, this message translates to:
  /// **'Captured'**
  String get statsCaptured;

  /// No description provided for @statsBombed.
  ///
  /// In en, this message translates to:
  /// **'Hit by bombs or guns'**
  String get statsBombed;

  /// No description provided for @statsFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed attacks'**
  String get statsFailed;

  /// No description provided for @statsHeld.
  ///
  /// In en, this message translates to:
  /// **'Attackers fought off'**
  String get statsHeld;

  /// No description provided for @statsCityLost.
  ///
  /// In en, this message translates to:
  /// **'Lost to enemies'**
  String get statsCityLost;

  /// No description provided for @statsFire.
  ///
  /// In en, this message translates to:
  /// **'Fire from a distance'**
  String get statsFire;

  /// No description provided for @statsFireWon.
  ///
  /// In en, this message translates to:
  /// **'Enemies destroyed'**
  String get statsFireWon;

  /// No description provided for @statsFireLost.
  ///
  /// In en, this message translates to:
  /// **'Own units lost'**
  String get statsFireLost;

  /// No description provided for @statsNone.
  ///
  /// In en, this message translates to:
  /// **'No fights between units yet.'**
  String get statsNone;

  /// No description provided for @statsSince.
  ///
  /// In en, this message translates to:
  /// **'Counted since turn {n}'**
  String statsSince(int n);

  /// No description provided for @statsMissing.
  ///
  /// In en, this message translates to:
  /// **'There are no numbers for this game. The server only counts them from version 0.41.0 on.'**
  String get statsMissing;

  /// No description provided for @reachReturn.
  ///
  /// In en, this message translates to:
  /// **'with return'**
  String get reachReturn;

  /// No description provided for @reachOneWay.
  ///
  /// In en, this message translates to:
  /// **'one way'**
  String get reachOneWay;

  /// No description provided for @allActions.
  ///
  /// In en, this message translates to:
  /// **'All orders'**
  String get allActions;

  /// No description provided for @planStep.
  ///
  /// In en, this message translates to:
  /// **'Move to this field'**
  String get planStep;

  /// No description provided for @planAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get planAttack;

  /// No description provided for @planRoad.
  ///
  /// In en, this message translates to:
  /// **'Road over {n, plural, =1{1 field} other{{n} fields}}'**
  String planRoad(int n);

  /// No description provided for @planRally.
  ///
  /// In en, this message translates to:
  /// **'New units will go here.'**
  String get planRally;

  /// No description provided for @planFireBlind.
  ///
  /// In en, this message translates to:
  /// **'No target is known here. Fire anyway?'**
  String get planFireBlind;

  /// No description provided for @planStrikeBlind.
  ///
  /// In en, this message translates to:
  /// **'No target is known here. Strike anyway?'**
  String get planStrikeBlind;

  /// No description provided for @planReturns.
  ///
  /// In en, this message translates to:
  /// **'There is enough fuel to return.'**
  String get planReturns;

  /// No description provided for @planNoReturn.
  ///
  /// In en, this message translates to:
  /// **'No return flight: stops at the last point to turn back.'**
  String get planNoReturn;

  /// No description provided for @planLastChance.
  ///
  /// In en, this message translates to:
  /// **'There is no way back from here!'**
  String get planLastChance;

  /// No description provided for @planTooFar.
  ///
  /// In en, this message translates to:
  /// **'The fuel does not last that far.'**
  String get planTooFar;

  /// No description provided for @planNoRefuel.
  ///
  /// In en, this message translates to:
  /// **'The unit cannot refuel here where it starts.'**
  String get planNoRefuel;

  /// No description provided for @deselect.
  ///
  /// In en, this message translates to:
  /// **'Deselect'**
  String get deselect;

  /// No description provided for @planBoard.
  ///
  /// In en, this message translates to:
  /// **'Go aboard'**
  String get planBoard;

  /// No description provided for @pickInstead.
  ///
  /// In en, this message translates to:
  /// **'Or select instead:'**
  String get pickInstead;

  /// No description provided for @evPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed by: {unit} ({name})'**
  String evPassed(String unit, String name);

  /// No description provided for @areas.
  ///
  /// In en, this message translates to:
  /// **'Rally areas'**
  String get areas;

  /// No description provided for @areasNone.
  ///
  /// In en, this message translates to:
  /// **'None yet. As soon as there is one, all cities send their new units to the nearest with room.'**
  String get areasNone;

  /// No description provided for @areasHint.
  ///
  /// In en, this message translates to:
  /// **'New units go to the nearest area within reach that has room, and wait there. You can change that in every city.'**
  String get areasHint;

  /// No description provided for @areaNew.
  ///
  /// In en, this message translates to:
  /// **'Add rally area'**
  String get areaNew;

  /// No description provided for @areaName.
  ///
  /// In en, this message translates to:
  /// **'Rally area {name}'**
  String areaName(String name);

  /// No description provided for @areaChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get areaChange;

  /// No description provided for @areaRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get areaRemove;

  /// No description provided for @areaSend.
  ///
  /// In en, this message translates to:
  /// **'Send off'**
  String get areaSend;

  /// No description provided for @areaWake.
  ///
  /// In en, this message translates to:
  /// **'Wake'**
  String get areaWake;

  /// No description provided for @areaEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody there yet.'**
  String get areaEmpty;

  /// No description provided for @areaComing.
  ///
  /// In en, this message translates to:
  /// **'{count} on the way'**
  String areaComing(int count);

  /// No description provided for @areaRoomLand.
  ///
  /// In en, this message translates to:
  /// **'Room for {count} on land'**
  String areaRoomLand(int count);

  /// No description provided for @areaRoomSea.
  ///
  /// In en, this message translates to:
  /// **'{count} on the water'**
  String areaRoomSea(int count);

  /// No description provided for @areaNoRoom.
  ///
  /// In en, this message translates to:
  /// **'No room is known here.'**
  String get areaNoRoom;

  /// No description provided for @areaSize.
  ///
  /// In en, this message translates to:
  /// **'{side} × {side} fields. Drag the border to change the size, the middle to move it.'**
  String areaSize(int side);

  /// No description provided for @areaCallsNever.
  ///
  /// In en, this message translates to:
  /// **'Tell me when enough units are there: off'**
  String get areaCallsNever;

  /// No description provided for @areaCallsAt.
  ///
  /// In en, this message translates to:
  /// **'Tells you at {count}'**
  String areaCallsAt(int count);

  /// No description provided for @areaChoose.
  ///
  /// In en, this message translates to:
  /// **'Tap the middle of the rally area.'**
  String get areaChoose;

  /// No description provided for @areaSet.
  ///
  /// In en, this message translates to:
  /// **'New units now go to the nearest rally area.'**
  String get areaSet;

  /// No description provided for @areaFull.
  ///
  /// In en, this message translates to:
  /// **'No rally area within reach has room left.'**
  String get areaFull;

  /// No description provided for @areaNearest.
  ///
  /// In en, this message translates to:
  /// **'To a rally area'**
  String get areaNearest;

  /// No description provided for @areaStay.
  ///
  /// In en, this message translates to:
  /// **'Ask every time'**
  String get areaStay;

  /// No description provided for @areaOwnPoint.
  ///
  /// In en, this message translates to:
  /// **'The rally point of this city comes first.'**
  String get areaOwnPoint;

  /// No description provided for @newUnits.
  ///
  /// In en, this message translates to:
  /// **'New units'**
  String get newUnits;

  /// No description provided for @orderGather.
  ///
  /// In en, this message translates to:
  /// **'To rally area'**
  String get orderGather;

  /// No description provided for @groupChoose.
  ///
  /// In en, this message translates to:
  /// **'Tap where {count, plural, =1{1 unit} other{{count} units}} should go.'**
  String groupChoose(int count);

  /// No description provided for @groupPlan.
  ///
  /// In en, this message translates to:
  /// **'{all, plural, =1{The unit goes there.} other{{count} of {all} units go there. Each gets a field of its own.}}'**
  String groupPlan(int count, int all);

  /// No description provided for @evHaltRoom.
  ///
  /// In en, this message translates to:
  /// **'{unit}: no rally area within reach has room left'**
  String evHaltRoom(String unit);

  /// No description provided for @evAreaTroops.
  ///
  /// In en, this message translates to:
  /// **'Rally area {name}: {count, plural, =1{1 unit of troops is} other{{count} units of troops are}} there'**
  String evAreaTroops(String name, int count);

  /// No description provided for @evAreaShips.
  ///
  /// In en, this message translates to:
  /// **'Rally area {name}: {count, plural, =1{1 ship is} other{{count} ships are}} there'**
  String evAreaShips(String name, int count);

  /// No description provided for @less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get less;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @areaGuard.
  ///
  /// In en, this message translates to:
  /// **'All on guard'**
  String get areaGuard;

  /// No description provided for @escortEnd.
  ///
  /// In en, this message translates to:
  /// **'Stop escorting'**
  String get escortEnd;

  /// No description provided for @escortResumes.
  ///
  /// In en, this message translates to:
  /// **'Returns to its ship at the end of the turn'**
  String get escortResumes;

  /// No description provided for @areaCallsWhen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Tell me when 1 unit is there} other{Tell me when {count} units are there}}'**
  String areaCallsWhen(int count);

  /// No description provided for @areaCallsHint.
  ///
  /// In en, this message translates to:
  /// **'The report then says so, and fast forward stops. Troops and ships are counted separately.'**
  String get areaCallsHint;

  /// No description provided for @areaForBoth.
  ///
  /// In en, this message translates to:
  /// **'Land and water'**
  String get areaForBoth;

  /// No description provided for @areaForLand.
  ///
  /// In en, this message translates to:
  /// **'Land only'**
  String get areaForLand;

  /// No description provided for @areaForSea.
  ///
  /// In en, this message translates to:
  /// **'Water only'**
  String get areaForSea;

  /// No description provided for @areaStayHint.
  ///
  /// In en, this message translates to:
  /// **'New units wait in the city for your order.'**
  String get areaStayHint;

  /// No description provided for @evBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'{city} has built: {unit}'**
  String evBuiltIn(String city, String unit);

  /// No description provided for @placeIn.
  ///
  /// In en, this message translates to:
  /// **'in {city}'**
  String placeIn(String city);

  /// No description provided for @placeNear.
  ///
  /// In en, this message translates to:
  /// **'near {city}'**
  String placeNear(String city);

  /// No description provided for @showCityNames.
  ///
  /// In en, this message translates to:
  /// **'City names'**
  String get showCityNames;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playAgain;

  /// No description provided for @playAgainHint.
  ///
  /// In en, this message translates to:
  /// **'Same rules, opponents and map size.'**
  String get playAgainHint;

  /// No description provided for @newMap.
  ///
  /// In en, this message translates to:
  /// **'New map'**
  String get newMap;

  /// No description provided for @sameMap.
  ///
  /// In en, this message translates to:
  /// **'Same map'**
  String get sameMap;

  /// No description provided for @enemyMovesTitle.
  ///
  /// In en, this message translates to:
  /// **'What the enemies did within your sight'**
  String get enemyMovesTitle;

  /// No description provided for @marchSkip.
  ///
  /// In en, this message translates to:
  /// **'Tap to skip'**
  String get marchSkip;

  /// No description provided for @showEnemyMoves.
  ///
  /// In en, this message translates to:
  /// **'Show enemy moves'**
  String get showEnemyMoves;

  /// No description provided for @showEnemyMovesHint.
  ///
  /// In en, this message translates to:
  /// **'At the begin of your turn, the enemies you have seen briefly move across the map once more.'**
  String get showEnemyMovesHint;

  /// No description provided for @pickMore.
  ///
  /// In en, this message translates to:
  /// **'Choose several'**
  String get pickMore;

  /// No description provided for @pickOnMap.
  ///
  /// In en, this message translates to:
  /// **'On the map'**
  String get pickOnMap;

  /// No description provided for @pickHint.
  ///
  /// In en, this message translates to:
  /// **'Tap units or draw a frame around them. Two fingers move the map.'**
  String get pickHint;

  /// No description provided for @pickedN.
  ///
  /// In en, this message translates to:
  /// **'{count} chosen'**
  String pickedN(int count);

  /// No description provided for @capturedBuild.
  ///
  /// In en, this message translates to:
  /// **'Captured cities build at once'**
  String get capturedBuild;

  /// No description provided for @capturedAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask every time'**
  String get capturedAsk;

  /// No description provided for @capturedBuilds.
  ///
  /// In en, this message translates to:
  /// **'{city} now builds: {unit}'**
  String capturedBuilds(String city, String unit);

  /// No description provided for @turningPoint.
  ///
  /// In en, this message translates to:
  /// **'Turning point in turn {n}: from then on, {name} always had the most cities.'**
  String turningPoint(int n, String name);

  /// No description provided for @bestUnit.
  ///
  /// In en, this message translates to:
  /// **'Most successful unit: {unit}, {won, plural, =1{1 fight} other{{won} fights}} won, {lost} lost.'**
  String bestUnit(String unit, int won, int lost);

  /// No description provided for @openGames.
  ///
  /// In en, this message translates to:
  /// **'Open games'**
  String get openGames;

  /// No description provided for @openGamesHint.
  ///
  /// In en, this message translates to:
  /// **'Games anyone can join. You see the names once you have joined.'**
  String get openGamesHint;

  /// No description provided for @openGamesNone.
  ///
  /// In en, this message translates to:
  /// **'No game is waiting for players here right now. Make the first move and leave yours visible to everyone.'**
  String get openGamesNone;

  /// No description provided for @freeSeats.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 free seat} other{{n} free seats}}'**
  String freeSeats(int n);

  /// No description provided for @openGameSeats.
  ///
  /// In en, this message translates to:
  /// **'{humans} in, {free} free'**
  String openGameSeats(int humans, int free);

  /// No description provided for @invitedSeats.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 seat for invited friends} other{{n} seats for invited friends}}'**
  String invitedSeats(int n);

  /// No description provided for @computerSeats.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 computer} other{{n} computers}}'**
  String computerSeats(int n);

  /// No description provided for @unevenEfficiency.
  ///
  /// In en, this message translates to:
  /// **'Not all equally strong. {list}'**
  String unevenEfficiency(String list);

  /// No description provided for @visibleToAll.
  ///
  /// In en, this message translates to:
  /// **'Visible to everyone'**
  String get visibleToAll;

  /// No description provided for @visibleToAllHint.
  ///
  /// In en, this message translates to:
  /// **'The game is listed under “Open games”, without names. You can still invite friends.'**
  String get visibleToAllHint;

  /// No description provided for @seatForAll.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get seatForAll;

  /// No description provided for @seatInvited.
  ///
  /// In en, this message translates to:
  /// **'Invited only'**
  String get seatInvited;

  /// No description provided for @seatFreeForAll.
  ///
  /// In en, this message translates to:
  /// **'Free seat for everyone'**
  String get seatFreeForAll;

  /// No description provided for @seatFreeInvited.
  ///
  /// In en, this message translates to:
  /// **'Free seat for invited friends'**
  String get seatFreeInvited;

  /// No description provided for @visibleNeedsSeat.
  ///
  /// In en, this message translates to:
  /// **'Without a seat for everyone, the game is not listed.'**
  String get visibleNeedsSeat;

  /// No description provided for @visibleNeedsLimit.
  ///
  /// In en, this message translates to:
  /// **'Without a time limit, anyone who never returns holds up the game.'**
  String get visibleNeedsLimit;

  /// No description provided for @listedHint.
  ///
  /// In en, this message translates to:
  /// **'This game is also listed under “Open games”. It starts once the last seat is taken.'**
  String get listedHint;

  /// No description provided for @openMap.
  ///
  /// In en, this message translates to:
  /// **'{width} × {height} fields, {land}% land'**
  String openMap(int width, int height, int land);

  /// No description provided for @seatN.
  ///
  /// In en, this message translates to:
  /// **'Seat {n}'**
  String seatN(int n);

  /// No description provided for @shareMap.
  ///
  /// In en, this message translates to:
  /// **'Share map'**
  String get shareMap;

  /// No description provided for @shareMapHint.
  ///
  /// In en, this message translates to:
  /// **'With this code, another device starts on exactly this map, with the same rules and starting cities. It can be entered or scanned under “New game”.'**
  String get shareMapHint;

  /// No description provided for @shareNewMap.
  ///
  /// In en, this message translates to:
  /// **'Roll a map for friends'**
  String get shareNewMap;

  /// No description provided for @shareNewMapHint.
  ///
  /// In en, this message translates to:
  /// **'With the settings above. Everyone gets the same map, and you compare at the end.'**
  String get shareNewMapHint;

  /// No description provided for @copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get copyCode;

  /// No description provided for @enterMap.
  ///
  /// In en, this message translates to:
  /// **'Map from friends'**
  String get enterMap;

  /// No description provided for @enterMapHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the code you were given.'**
  String get enterMapHint;

  /// No description provided for @mapCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'This is not a map code of this version. Check it for typing errors.'**
  String get mapCodeInvalid;

  /// No description provided for @sharedMap.
  ///
  /// In en, this message translates to:
  /// **'Map {code}'**
  String sharedMap(String code);

  /// No description provided for @sharedMapHint.
  ///
  /// In en, this message translates to:
  /// **'Rules, number of players, efficiency and map are fixed. You choose names and opponents.'**
  String get sharedMapHint;

  /// No description provided for @dropMap.
  ///
  /// In en, this message translates to:
  /// **'Another map'**
  String get dropMap;

  /// No description provided for @playersN.
  ///
  /// In en, this message translates to:
  /// **'{n} players'**
  String playersN(int n);

  /// No description provided for @career.
  ///
  /// In en, this message translates to:
  /// **'Career'**
  String get career;

  /// No description provided for @careerScore.
  ///
  /// In en, this message translates to:
  /// **'{won} won, {lost} lost'**
  String careerScore(int won, int lost);

  /// No description provided for @careerRivals.
  ///
  /// In en, this message translates to:
  /// **'Strongest opponent'**
  String get careerRivals;

  /// No description provided for @careerDeeds.
  ///
  /// In en, this message translates to:
  /// **'On the battlefield'**
  String get careerDeeds;

  /// No description provided for @careerFights.
  ///
  /// In en, this message translates to:
  /// **'Fights won'**
  String get careerFights;

  /// No description provided for @rivalHuman.
  ///
  /// In en, this message translates to:
  /// **'Human'**
  String get rivalHuman;

  /// No description provided for @awardFirstCity.
  ///
  /// In en, this message translates to:
  /// **'First conquest'**
  String get awardFirstCity;

  /// No description provided for @awardFirstCityHint.
  ///
  /// In en, this message translates to:
  /// **'Captured a city'**
  String get awardFirstCityHint;

  /// No description provided for @awardFirstWin.
  ///
  /// In en, this message translates to:
  /// **'First victory'**
  String get awardFirstWin;

  /// No description provided for @awardFirstWinHint.
  ///
  /// In en, this message translates to:
  /// **'Won a game'**
  String get awardFirstWinHint;

  /// No description provided for @awardHardWin.
  ///
  /// In en, this message translates to:
  /// **'Tough nut'**
  String get awardHardWin;

  /// No description provided for @awardHardWinHint.
  ///
  /// In en, this message translates to:
  /// **'Won against “Hard” or stronger'**
  String get awardHardWinHint;

  /// No description provided for @awardVeryHardWin.
  ///
  /// In en, this message translates to:
  /// **'Against all odds'**
  String get awardVeryHardWin;

  /// No description provided for @awardVeryHardWinHint.
  ///
  /// In en, this message translates to:
  /// **'Won against “Very hard”'**
  String get awardVeryHardWinHint;

  /// No description provided for @awardHumanWin.
  ///
  /// In en, this message translates to:
  /// **'Person to person'**
  String get awardHumanWin;

  /// No description provided for @awardHumanWinHint.
  ///
  /// In en, this message translates to:
  /// **'Won online against a human'**
  String get awardHumanWinHint;

  /// No description provided for @awardThreeRivals.
  ///
  /// In en, this message translates to:
  /// **'One against three'**
  String get awardThreeRivals;

  /// No description provided for @awardThreeRivalsHint.
  ///
  /// In en, this message translates to:
  /// **'Won against three opponents'**
  String get awardThreeRivalsHint;

  /// No description provided for @awardLargeMap.
  ///
  /// In en, this message translates to:
  /// **'World empire'**
  String get awardLargeMap;

  /// No description provided for @awardLargeMapHint.
  ///
  /// In en, this message translates to:
  /// **'Won on a large map'**
  String get awardLargeMapHint;

  /// No description provided for @awardQuickWin.
  ///
  /// In en, this message translates to:
  /// **'In a rush'**
  String get awardQuickWin;

  /// No description provided for @awardQuickWinHint.
  ///
  /// In en, this message translates to:
  /// **'Won in {turns} turns or fewer'**
  String awardQuickWinHint(int turns);

  /// No description provided for @awardNoCityLost.
  ///
  /// In en, this message translates to:
  /// **'Unconquered'**
  String get awardNoCityLost;

  /// No description provided for @awardNoCityLostHint.
  ///
  /// In en, this message translates to:
  /// **'Won without losing a city'**
  String get awardNoCityLostHint;

  /// No description provided for @awardTenWins.
  ///
  /// In en, this message translates to:
  /// **'Commander'**
  String get awardTenWins;

  /// No description provided for @awardTenWinsHint.
  ///
  /// In en, this message translates to:
  /// **'Won ten games'**
  String get awardTenWinsHint;

  /// No description provided for @awardAllRules.
  ///
  /// In en, this message translates to:
  /// **'Knows all the rules'**
  String get awardAllRules;

  /// No description provided for @awardAllRulesHint.
  ///
  /// In en, this message translates to:
  /// **'Won with every rule set'**
  String get awardAllRulesHint;

  /// No description provided for @awardHundredCities.
  ///
  /// In en, this message translates to:
  /// **'A hundred cities'**
  String get awardHundredCities;

  /// No description provided for @awardHundredCitiesHint.
  ///
  /// In en, this message translates to:
  /// **'Captured a hundred cities in total'**
  String get awardHundredCitiesHint;

  /// No description provided for @liveMap.
  ///
  /// In en, this message translates to:
  /// **'Living map'**
  String get liveMap;

  /// No description provided for @liveMapHint.
  ///
  /// In en, this message translates to:
  /// **'Smoke and wrecks after fights, moving water. In power saving mode, both stand still.'**
  String get liveMapHint;

  /// No description provided for @useMap.
  ///
  /// In en, this message translates to:
  /// **'Use it'**
  String get useMap;

  /// No description provided for @careerCities.
  ///
  /// In en, this message translates to:
  /// **'Cities captured'**
  String get careerCities;

  /// No description provided for @campaignTitle.
  ///
  /// In en, this message translates to:
  /// **'The Fog War'**
  String get campaignTitle;

  /// No description provided for @campaignIntro.
  ///
  /// In en, this message translates to:
  /// **'The island republic of Halmar lives on trade. To the east, the realm of Varn has been arming for years. On a foggy night in autumn, Varn lands on the island of Sandvik. You lead the forces of Halmar through six missions.'**
  String get campaignIntro;

  /// No description provided for @campaignHint.
  ///
  /// In en, this message translates to:
  /// **'Every mission has its own forces, nothing is carried over. You can collect the stars one after the other. Whoever fails twice may move on.'**
  String get campaignHint;

  /// No description provided for @missionN.
  ///
  /// In en, this message translates to:
  /// **'Mission {n}: {name}'**
  String missionN(int n, String name);

  /// No description provided for @missionLocked.
  ///
  /// In en, this message translates to:
  /// **'Still locked'**
  String get missionLocked;

  /// No description provided for @missionNext.
  ///
  /// In en, this message translates to:
  /// **'Next mission'**
  String get missionNext;

  /// No description provided for @missionAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get missionAgain;

  /// No description provided for @missionWon.
  ///
  /// In en, this message translates to:
  /// **'Mission accomplished'**
  String get missionWon;

  /// No description provided for @missionLost.
  ///
  /// In en, this message translates to:
  /// **'Mission failed'**
  String get missionLost;

  /// No description provided for @missionLostTime.
  ///
  /// In en, this message translates to:
  /// **'Time has run out.'**
  String get missionLostTime;

  /// No description provided for @missionLostForces.
  ///
  /// In en, this message translates to:
  /// **'The goal can no longer be reached with these forces.'**
  String get missionLostForces;

  /// No description provided for @missionMaySkip.
  ///
  /// In en, this message translates to:
  /// **'The next mission is open to you now nevertheless.'**
  String get missionMaySkip;

  /// No description provided for @missionLimit.
  ///
  /// In en, this message translates to:
  /// **'Time limit: {n} turns'**
  String missionLimit(int n);

  /// No description provided for @missionEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get missionEasy;

  /// No description provided for @missionNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get missionNormal;

  /// No description provided for @missionHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get missionHard;

  /// No description provided for @missionWonOn.
  ///
  /// In en, this message translates to:
  /// **'Accomplished on “{level}”'**
  String missionWonOn(String level);

  /// No description provided for @missionLeft.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{last turn} other{{n} turns left}}'**
  String missionLeft(int n);

  /// No description provided for @goalCities.
  ///
  /// In en, this message translates to:
  /// **'Cities: {n} of {all}'**
  String goalCities(int n, int all);

  /// No description provided for @goalAshore.
  ///
  /// In en, this message translates to:
  /// **'Ashore: {n} of {all} armies'**
  String goalAshore(int n, int all);

  /// No description provided for @goalHold.
  ///
  /// In en, this message translates to:
  /// **'Hold {city}'**
  String goalHold(String city);

  /// No description provided for @goalSink.
  ///
  /// In en, this message translates to:
  /// **'Sink the battleship'**
  String get goalSink;

  /// No description provided for @bonusWithin.
  ///
  /// In en, this message translates to:
  /// **'Within {n} turns'**
  String bonusWithin(int n);

  /// No description provided for @sandvikName.
  ///
  /// In en, this message translates to:
  /// **'Fog over Sandvik'**
  String get sandvikName;

  /// No description provided for @sandvikGoal.
  ///
  /// In en, this message translates to:
  /// **'Capture all three cities of the island: Sandvik, Torsund and Kieley.'**
  String get sandvikGoal;

  /// No description provided for @sandvikBefore.
  ///
  /// In en, this message translates to:
  /// **'Sandvik has not answered since last night. A fisherman saw foreign ships in the fog. Four armies are at sea already. Take the island back before Varn digs in there.'**
  String get sandvikBefore;

  /// No description provided for @sandvikAfter.
  ///
  /// In en, this message translates to:
  /// **'Sandvik is free. In the headquarters lies a chart on which Brennholm is circled in red. Next to it is a date: the day after tomorrow.'**
  String get sandvikAfter;

  /// No description provided for @sandvikKeep.
  ///
  /// In en, this message translates to:
  /// **'The transport and the destroyer from the start survive'**
  String get sandvikKeep;

  /// No description provided for @brennholmName.
  ///
  /// In en, this message translates to:
  /// **'Hold Brennholm'**
  String get brennholmName;

  /// No description provided for @brennholmGoal.
  ///
  /// In en, this message translates to:
  /// **'Hold Brennholm until the fleet arrives. If the city falls, all is lost.'**
  String get brennholmGoal;

  /// No description provided for @brennholmBefore.
  ///
  /// In en, this message translates to:
  /// **'Varn is coming from two sides. The fleet needs a month to get here. Until then, Brennholm is on its own.'**
  String get brennholmBefore;

  /// No description provided for @brennholmAfter.
  ///
  /// In en, this message translates to:
  /// **'The beach has held. But on the besieged island of Ostkap supplies are running out, and the way there leads through the waters of Varn.'**
  String get brennholmAfter;

  /// No description provided for @brennholmOwns.
  ///
  /// In en, this message translates to:
  /// **'Südhaven is yours in the end'**
  String get brennholmOwns;

  /// No description provided for @brennholmHunt.
  ///
  /// In en, this message translates to:
  /// **'Both transports of the first wave sunk'**
  String get brennholmHunt;

  /// No description provided for @convoyName.
  ///
  /// In en, this message translates to:
  /// **'The Convoy'**
  String get convoyName;

  /// No description provided for @convoyGoal.
  ///
  /// In en, this message translates to:
  /// **'Get six armies ashore on the island of Ostkap.'**
  String get convoyGoal;

  /// No description provided for @convoyBefore.
  ///
  /// In en, this message translates to:
  /// **'Two transports, ten armies, three escorts. The short way leads right through the middle, where submarines are waiting. The detour takes time. It is your decision.'**
  String get convoyBefore;

  /// No description provided for @convoyAfter.
  ///
  /// In en, this message translates to:
  /// **'Ostkap holds. The survivors tell of a battleship that destroyed a whole vanguard on its own. The sailors call it the Iron Crow.'**
  String get convoyAfter;

  /// No description provided for @convoyKeep.
  ///
  /// In en, this message translates to:
  /// **'None of the ten armies lost by then'**
  String get convoyKeep;

  /// No description provided for @convoyHunt.
  ///
  /// In en, this message translates to:
  /// **'Both submarines sunk'**
  String get convoyHunt;

  /// No description provided for @crowName.
  ///
  /// In en, this message translates to:
  /// **'The Iron Crow'**
  String get crowName;

  /// No description provided for @crowGoal.
  ///
  /// In en, this message translates to:
  /// **'Find and sink the battleship.'**
  String get crowGoal;

  /// No description provided for @crowBefore.
  ///
  /// In en, this message translates to:
  /// **'The Crow has struck a mine. She was last seen east of Mittelgrund. In five weeks she will be fully fit for action again, and never as vulnerable as now.'**
  String get crowBefore;

  /// No description provided for @crowAfter.
  ///
  /// In en, this message translates to:
  /// **'Without the Crow, the coast of Varn lies open. For the first time in this war, the ships are heading east.'**
  String get crowAfter;

  /// No description provided for @crowKeep.
  ///
  /// In en, this message translates to:
  /// **'The carrier survives'**
  String get crowKeep;

  /// No description provided for @shipyardsName.
  ///
  /// In en, this message translates to:
  /// **'Behind the Lines'**
  String get shipyardsName;

  /// No description provided for @shipyardsGoal.
  ///
  /// In en, this message translates to:
  /// **'Own Kolm and Rasvik at the same time.'**
  String get shipyardsGoal;

  /// No description provided for @shipyardsBefore.
  ///
  /// In en, this message translates to:
  /// **'In Kolm and Rasvik, Varn is building the ships for spring. Twelve armies go ashore tonight. You have no city there, but whoever captures one can build in it.'**
  String get shipyardsBefore;

  /// No description provided for @shipyardsAfter.
  ///
  /// In en, this message translates to:
  /// **'The shipyards stand still. Varn offers to negotiate and gathers troops before its capital at the same time. Halmar no longer answers with letters.'**
  String get shipyardsAfter;

  /// No description provided for @shipyardsOwns.
  ///
  /// In en, this message translates to:
  /// **'Eisental is yours as well by then'**
  String get shipyardsOwns;

  /// No description provided for @varnstadtName.
  ///
  /// In en, this message translates to:
  /// **'The Last Port of Varn'**
  String get varnstadtName;

  /// No description provided for @varnstadtGoal.
  ///
  /// In en, this message translates to:
  /// **'Capture the capital, Varnstadt.'**
  String get varnstadtGoal;

  /// No description provided for @varnstadtBefore.
  ///
  /// In en, this message translates to:
  /// **'One more city. It is better protected than any before, and this time Varn knows that we are coming.'**
  String get varnstadtBefore;

  /// No description provided for @varnstadtAfter.
  ///
  /// In en, this message translates to:
  /// **'In the morning the fog lifts over Varnstadt. For the first time since autumn you can see to the horizon, and there is nothing but water.'**
  String get varnstadtAfter;

  /// No description provided for @varnstadtOwns.
  ///
  /// In en, this message translates to:
  /// **'Halmar, Lindhaven and Brennholm are yours in the end'**
  String get varnstadtOwns;

  /// No description provided for @missionLostCity.
  ///
  /// In en, this message translates to:
  /// **'{city} has fallen.'**
  String missionLostCity(String city);

  /// No description provided for @missionLostGaveUp.
  ///
  /// In en, this message translates to:
  /// **'You have called off the mission.'**
  String get missionLostGaveUp;

  /// No description provided for @trainingTitle.
  ///
  /// In en, this message translates to:
  /// **'Basic Training'**
  String get trainingTitle;

  /// No description provided for @trainingIntro.
  ///
  /// In en, this message translates to:
  /// **'One year before the war. You are new at the naval school of Lindhaven. Eight short exercises show you step by step how Fogfront is played.'**
  String get trainingIntro;

  /// No description provided for @trainingHint.
  ///
  /// In en, this message translates to:
  /// **'Hints appear as soon as they help. There is no time limit, and you can play every exercise as often as you like and in any order.'**
  String get trainingHint;

  /// No description provided for @trainingDone.
  ///
  /// In en, this message translates to:
  /// **'Training passed. The Fog War is waiting.'**
  String get trainingDone;

  /// No description provided for @trainingShort.
  ///
  /// In en, this message translates to:
  /// **'Learn the game in eight short exercises'**
  String get trainingShort;

  /// No description provided for @trainingStart.
  ///
  /// In en, this message translates to:
  /// **'New here? Start here.'**
  String get trainingStart;

  /// No description provided for @fogWarShort.
  ///
  /// In en, this message translates to:
  /// **'Six missions in the war between Halmar and Varn'**
  String get fogWarShort;

  /// No description provided for @campaignNew.
  ///
  /// In en, this message translates to:
  /// **'New here? The courses show you the game.'**
  String get campaignNew;

  /// No description provided for @lessonEndMoves.
  ///
  /// In en, this message translates to:
  /// **'All armies are done for this turn. Tap “End turn”, then they can move on.'**
  String get lessonEndMoves;

  /// No description provided for @lessonDestroyer.
  ///
  /// In en, this message translates to:
  /// **'Destroyers are fast and see submarines too. Let it go ahead, so that your other ships are not taken by surprise.'**
  String get lessonDestroyer;

  /// No description provided for @goalFind.
  ///
  /// In en, this message translates to:
  /// **'Find the hidden city'**
  String get goalFind;

  /// No description provided for @goalSinkAll.
  ///
  /// In en, this message translates to:
  /// **'Sink the transports'**
  String get goalSinkAll;

  /// No description provided for @stepsName.
  ///
  /// In en, this message translates to:
  /// **'First Steps'**
  String get stepsName;

  /// No description provided for @stepsGoal.
  ///
  /// In en, this message translates to:
  /// **'Lead your armies to Moorby and capture the city.'**
  String get stepsGoal;

  /// No description provided for @stepsBefore.
  ///
  /// In en, this message translates to:
  /// **'Five armies, one free city, no opponent far and wide. Here you learn how to move and how to take a city.'**
  String get stepsBefore;

  /// No description provided for @stepsAfter.
  ///
  /// In en, this message translates to:
  /// **'Moorby is yours. Every captured city costs an army, which stays behind to hold it. That is why you need new ones, and cities build them.'**
  String get stepsAfter;

  /// No description provided for @townName.
  ///
  /// In en, this message translates to:
  /// **'A City of Your Own'**
  String get townName;

  /// No description provided for @townGoal.
  ///
  /// In en, this message translates to:
  /// **'Build armies and capture the free cities of Moorby and Ekwall.'**
  String get townGoal;

  /// No description provided for @townBefore.
  ///
  /// In en, this message translates to:
  /// **'Lindhaven is your city. It builds what you tell it to, and every further city joins in.'**
  String get townBefore;

  /// No description provided for @townAfter.
  ///
  /// In en, this message translates to:
  /// **'Three cities build faster than one. More cities, more units: that is what the whole game is about.'**
  String get townAfter;

  /// No description provided for @overseasName.
  ///
  /// In en, this message translates to:
  /// **'Across the Sea'**
  String get overseasName;

  /// No description provided for @overseasGoal.
  ///
  /// In en, this message translates to:
  /// **'Cross the sea with the transport and capture Strandby.'**
  String get overseasGoal;

  /// No description provided for @overseasBefore.
  ///
  /// In en, this message translates to:
  /// **'Strandby is on the neighbouring island. A transport and five armies are waiting in the port of Lindhaven.'**
  String get overseasBefore;

  /// No description provided for @overseasAfter.
  ///
  /// In en, this message translates to:
  /// **'Load, cross, unload: that is how nearly every conquest begins. So far nobody has fought back. That is about to change.'**
  String get overseasAfter;

  /// No description provided for @contactName.
  ///
  /// In en, this message translates to:
  /// **'Enemy Contact'**
  String get contactName;

  /// No description provided for @contactGoal.
  ///
  /// In en, this message translates to:
  /// **'Capture Rotby, the city of the opposing team.'**
  String get contactGoal;

  /// No description provided for @contactBefore.
  ///
  /// In en, this message translates to:
  /// **'The red team plays the enemy. Look at the chance of winning before every attack. Your destroyer is damaged and has to get to port.'**
  String get contactBefore;

  /// No description provided for @contactAfter.
  ///
  /// In en, this message translates to:
  /// **'Well fought. Whoever attacks with several armies does not have to rely on luck.'**
  String get contactAfter;

  /// No description provided for @fogName.
  ///
  /// In en, this message translates to:
  /// **'In the Fog'**
  String get fogName;

  /// No description provided for @fogGoal.
  ///
  /// In en, this message translates to:
  /// **'Find the hidden city of Nebelby and capture it.'**
  String get fogGoal;

  /// No description provided for @fogBefore.
  ///
  /// In en, this message translates to:
  /// **'From now on you only see what your units see. Two fighters help you to search. Keep an eye on their fuel.'**
  String get fogBefore;

  /// No description provided for @fogAfter.
  ///
  /// In en, this message translates to:
  /// **'Found and taken. Scouting costs time, but surprises cost more.'**
  String get fogAfter;

  /// No description provided for @depthsName.
  ///
  /// In en, this message translates to:
  /// **'Under Water'**
  String get depthsName;

  /// No description provided for @depthsGoal.
  ///
  /// In en, this message translates to:
  /// **'Sink both transports of the red team.'**
  String get depthsGoal;

  /// No description provided for @depthsBefore.
  ///
  /// In en, this message translates to:
  /// **'The red team wants to land on your island. Your two submarines are hard to see, but the other side has one out there, too.'**
  String get depthsBefore;

  /// No description provided for @depthsAfter.
  ///
  /// In en, this message translates to:
  /// **'Not one red soldier kept dry feet. A loaded transport is always the most rewarding target.'**
  String get depthsAfter;

  /// No description provided for @capitalsName.
  ///
  /// In en, this message translates to:
  /// **'Two Capitals'**
  String get capitalsName;

  /// No description provided for @capitalsGoal.
  ///
  /// In en, this message translates to:
  /// **'Capture the red capital, Rotburg.'**
  String get capitalsGoal;

  /// No description provided for @capitalsBefore.
  ///
  /// In en, this message translates to:
  /// **'Today there is an extra rule: whoever loses their capital has lost. So you can leave Rotby and Rotfels aside. But look after Lindhaven, the same goes for you.'**
  String get capitalsBefore;

  /// No description provided for @capitalsAfter.
  ///
  /// In en, this message translates to:
  /// **'With Rotburg the whole red team falls, even without the other cities. In your own games, switch on “Capital” in the rules.'**
  String get capitalsAfter;

  /// No description provided for @carrierName.
  ///
  /// In en, this message translates to:
  /// **'The Carrier'**
  String get carrierName;

  /// No description provided for @carrierGoal.
  ///
  /// In en, this message translates to:
  /// **'Capture the island fortress of Rotburg.'**
  String get carrierGoal;

  /// No description provided for @carrierBefore.
  ///
  /// In en, this message translates to:
  /// **'The final exam. A carrier with five fighters, a full transport, two escorts. Everything you have learned, in a single attack.'**
  String get carrierBefore;

  /// No description provided for @carrierAfter.
  ///
  /// In en, this message translates to:
  /// **'You have passed, Lindhaven salutes. Enjoy the quiet days: in the east, Varn is arming.'**
  String get carrierAfter;

  /// No description provided for @campaignDone.
  ///
  /// In en, this message translates to:
  /// **'The war is over.'**
  String get campaignDone;

  /// No description provided for @missionStars.
  ///
  /// In en, this message translates to:
  /// **'{n} of {all} stars'**
  String missionStars(int n, int all);

  /// No description provided for @careerBest.
  ///
  /// In en, this message translates to:
  /// **'Most successful unit: {unit}'**
  String careerBest(String unit);

  /// No description provided for @careerHint.
  ///
  /// In en, this message translates to:
  /// **'Counts finished games you played alone on this device, including online ones. Missions have their own awards and do not count otherwise, nor do games on your own maps or with several people on one device. Giving up counts as a defeat. Everything stays on this device and is part of the backup.'**
  String get careerHint;

  /// No description provided for @manualCampaignText.
  ///
  /// In en, this message translates to:
  /// **'“Missions” on the start page has four areas. Everything says which rules it is played with, and at the top you can filter by them.\n\n“Campaigns” tell a story, mission by mission: “The Fog War” with the “Original” rules, “The Highlands” with “Advanced” and “Petrel” with “Expert”. Every mission opens the next one. Whoever fails twice may move on all the same.\n\n“Scenarios” are single games with a special start. All of them are open from the beginning.\n\n“Courses” teach you the game with short exercises and hints: the “Basic Training” for “Basic” and “Original”, the “Advanced Course” for “Advanced” and the “Master Course” for “Expert”. There is an exercise for each option, the one for “Capital” already in the Basic Training.\n\nEvery mission has a goal, which is shown above the map. A golden frame marks the cities it is about. A tap on the goal shows everything again.\n\nIn campaigns and scenarios there is also a time limit, and two further tasks that earn a star each. You choose the difficulty before every mission: it changes the computer and the time limit. Missions do not count in your career, but they have awards of their own.\n\n“My own” holds maps, scenarios and campaigns you made yourself. They have a chapter of their own.'**
  String get manualCampaignText;

  /// No description provided for @passesName.
  ///
  /// In en, this message translates to:
  /// **'Across the Mountains'**
  String get passesName;

  /// No description provided for @passesGoal.
  ///
  /// In en, this message translates to:
  /// **'Capture Bergrot beyond the mountains.'**
  String get passesGoal;

  /// No description provided for @passesBefore.
  ///
  /// In en, this message translates to:
  /// **'Peaks block the direct way. Armies can cross the mountains in the middle, tanks have to go around in the north.'**
  String get passesBefore;

  /// No description provided for @passesAfter.
  ///
  /// In en, this message translates to:
  /// **'The ground decides who gets through where, and who has cover. A look at the map before you set out saves many turns.'**
  String get passesAfter;

  /// No description provided for @workshopsName.
  ///
  /// In en, this message translates to:
  /// **'Three Workshops'**
  String get workshopsName;

  /// No description provided for @workshopsGoal.
  ///
  /// In en, this message translates to:
  /// **'Raise three tanks.'**
  String get workshopsGoal;

  /// No description provided for @workshopsBefore.
  ///
  /// In en, this message translates to:
  /// **'Not every city does everything equally well. Panzerau builds tanks especially fast, Lindhaven fighters, and Moorby only works at 70 %. Hand out the orders wisely.'**
  String get workshopsBefore;

  /// No description provided for @workshopsAfter.
  ///
  /// In en, this message translates to:
  /// **'Three tanks are ready. Whoever has each city build what it does best soon has the larger force.'**
  String get workshopsAfter;

  /// No description provided for @bombingName.
  ///
  /// In en, this message translates to:
  /// **'Bombers Inbound'**
  String get bombingName;

  /// No description provided for @bombingGoal.
  ///
  /// In en, this message translates to:
  /// **'Sink both transports.'**
  String get bombingGoal;

  /// No description provided for @bombingBefore.
  ///
  /// In en, this message translates to:
  /// **'Two transports are heading for Lindhaven, escorted by a destroyer. Six bombers are ready. Mind the fuel, they have to get back as well.'**
  String get bombingBefore;

  /// No description provided for @bombingAfter.
  ///
  /// In en, this message translates to:
  /// **'Both transports are sunk, and no enemy came ashore. Little is as strong against ships as bombers.'**
  String get bombingAfter;

  /// No description provided for @outpostName.
  ///
  /// In en, this message translates to:
  /// **'The Air Base'**
  String get outpostName;

  /// No description provided for @outpostGoal.
  ///
  /// In en, this message translates to:
  /// **'Build an air base on the island in the east.'**
  String get outpostGoal;

  /// No description provided for @outpostBefore.
  ///
  /// In en, this message translates to:
  /// **'From Lindhaven your fighters do not get far. Cross over with three armies and have one of them build a place to land.'**
  String get outpostBefore;

  /// No description provided for @outpostAfter.
  ///
  /// In en, this message translates to:
  /// **'The air base stands. It cost an army and brings your aircraft a good deal closer to the enemy.'**
  String get outpostAfter;

  /// No description provided for @pincerName.
  ///
  /// In en, this message translates to:
  /// **'All Together'**
  String get pincerName;

  /// No description provided for @pincerGoal.
  ///
  /// In en, this message translates to:
  /// **'Capture Rotburg and Rotby.'**
  String get pincerGoal;

  /// No description provided for @pincerBefore.
  ///
  /// In en, this message translates to:
  /// **'Tanks, armies, bombers and fighters: this time you have it all. Two cities on the island across are waiting for you, and they are defended.'**
  String get pincerBefore;

  /// No description provided for @pincerAfter.
  ///
  /// In en, this message translates to:
  /// **'Both cities are yours. That is all it takes for a game with the Advanced rules.'**
  String get pincerAfter;

  /// No description provided for @barrageName.
  ///
  /// In en, this message translates to:
  /// **'Fire from Afar'**
  String get barrageName;

  /// No description provided for @barrageGoal.
  ///
  /// In en, this message translates to:
  /// **'Capture Rotfels.'**
  String get barrageGoal;

  /// No description provided for @barrageBefore.
  ///
  /// In en, this message translates to:
  /// **'Enemies have taken cover in the forest before Rotfels. Three light guns hit them from two fields away. Fire first, then advance.'**
  String get barrageBefore;

  /// No description provided for @barrageAfter.
  ///
  /// In en, this message translates to:
  /// **'Rotfels has fallen. Whoever fires before the assault loses fewer armies.'**
  String get barrageAfter;

  /// No description provided for @trenchesName.
  ///
  /// In en, this message translates to:
  /// **'Dug In'**
  String get trenchesName;

  /// No description provided for @trenchesGoal.
  ///
  /// In en, this message translates to:
  /// **'Hold Lindhaven for twelve turns.'**
  String get trenchesGoal;

  /// No description provided for @trenchesBefore.
  ///
  /// In en, this message translates to:
  /// **'The enemy is coming from both sides. You are outnumbered, but you have time for trenches.'**
  String get trenchesBefore;

  /// No description provided for @trenchesAfter.
  ///
  /// In en, this message translates to:
  /// **'Lindhaven has held out. Units in trenches are hard to hit, and rested ones fight better than tired ones.'**
  String get trenchesAfter;

  /// No description provided for @haulageName.
  ///
  /// In en, this message translates to:
  /// **'Heavy Equipment'**
  String get haulageName;

  /// No description provided for @haulageGoal.
  ///
  /// In en, this message translates to:
  /// **'Capture Rotwall.'**
  String get haulageGoal;

  /// No description provided for @haulageBefore.
  ///
  /// In en, this message translates to:
  /// **'Heavy artillery fires three fields far, but cannot move on its own. Two trucks bring it forward. The anti-aircraft gun keeps the bomber in Rotwall away.'**
  String get haulageBefore;

  /// No description provided for @haulageAfter.
  ///
  /// In en, this message translates to:
  /// **'Rotwall is yours. Trucks turn a gun that only stands there into one that goes along with the advance.'**
  String get haulageAfter;

  /// No description provided for @paradropName.
  ///
  /// In en, this message translates to:
  /// **'Over the Cliffs'**
  String get paradropName;

  /// No description provided for @paradropGoal.
  ///
  /// In en, this message translates to:
  /// **'Capture Adlerhorst.'**
  String get paradropGoal;

  /// No description provided for @paradropBefore.
  ///
  /// In en, this message translates to:
  /// **'Peaks protect the western side of the island in the east. Three helicopters and an air transport simply carry your armies across.'**
  String get paradropBefore;

  /// No description provided for @paradropAfter.
  ///
  /// In en, this message translates to:
  /// **'Adlerhorst has fallen, without a single ship. From the air, no coast is safe.'**
  String get paradropAfter;

  /// No description provided for @stalkingName.
  ///
  /// In en, this message translates to:
  /// **'Silent Running'**
  String get stalkingName;

  /// No description provided for @stalkingGoal.
  ///
  /// In en, this message translates to:
  /// **'Sink both transports.'**
  String get stalkingGoal;

  /// No description provided for @stalkingBefore.
  ///
  /// In en, this message translates to:
  /// **'Four submarines are under way on the surface, where everyone can see them. Submerged they are slower, but hit three times as hard.'**
  String get stalkingBefore;

  /// No description provided for @stalkingAfter.
  ///
  /// In en, this message translates to:
  /// **'Both transports are sunk. On the surface you get there fast, submerged you strike.'**
  String get stalkingAfter;

  /// No description provided for @roadworksName.
  ///
  /// In en, this message translates to:
  /// **'The Mountain Road'**
  String get roadworksName;

  /// No description provided for @roadworksGoal.
  ///
  /// In en, this message translates to:
  /// **'Capture Hinterrot.'**
  String get roadworksGoal;

  /// No description provided for @roadworksBefore.
  ///
  /// In en, this message translates to:
  /// **'A wall of peaks with a mountain pass in the middle. Tanks only get through there on a road. Have your engineers build three fields: before the pass, on the pass and behind it.'**
  String get roadworksBefore;

  /// No description provided for @roadworksAfter.
  ///
  /// In en, this message translates to:
  /// **'The road is done and the tanks are through. Engineers open ways the enemy does not expect.'**
  String get roadworksAfter;

  /// No description provided for @orbitingName.
  ///
  /// In en, this message translates to:
  /// **'In Orbit'**
  String get orbitingName;

  /// No description provided for @orbitingGoal.
  ///
  /// In en, this message translates to:
  /// **'Find and destroy both heavy guns.'**
  String get orbitingGoal;

  /// No description provided for @orbitingBefore.
  ///
  /// In en, this message translates to:
  /// **'Two heavy guns stand on the island next door, but nobody knows exactly where. The satellite finds them, the missiles do the rest.'**
  String get orbitingBefore;

  /// No description provided for @orbitingAfter.
  ///
  /// In en, this message translates to:
  /// **'Both guns are silent. From above nothing stays hidden, and a missile needs no way over land.'**
  String get orbitingAfter;

  /// No description provided for @falloutName.
  ///
  /// In en, this message translates to:
  /// **'Scorched Earth'**
  String get falloutName;

  /// No description provided for @falloutGoal.
  ///
  /// In en, this message translates to:
  /// **'Wipe out Rotfeste.'**
  String get falloutGoal;

  /// No description provided for @falloutBefore.
  ///
  /// In en, this message translates to:
  /// **'Rotfeste is strongly defended and protected by peaks. Four nuclear missiles are ready, but on average every other one fails.'**
  String get falloutBefore;

  /// No description provided for @falloutAfter.
  ///
  /// In en, this message translates to:
  /// **'Rotfeste no longer exists, and nothing will ever stand there again. A captured city would have built for you. Wasteland does not.'**
  String get falloutAfter;

  /// No description provided for @blackGoldName.
  ///
  /// In en, this message translates to:
  /// **'Black Gold'**
  String get blackGoldName;

  /// No description provided for @blackGoldGoal.
  ///
  /// In en, this message translates to:
  /// **'Build two oil fields.'**
  String get blackGoldGoal;

  /// No description provided for @blackGoldBefore.
  ///
  /// In en, this message translates to:
  /// **'There is oil below this island, in two places. Your engineers build oil fields on it, and those deliver supplies to your cities.'**
  String get blackGoldBefore;

  /// No description provided for @blackGoldAfter.
  ///
  /// In en, this message translates to:
  /// **'Both oil fields stand. Their supplies make your cities build faster, as long as nobody takes them from you.'**
  String get blackGoldAfter;

  /// No description provided for @advancedTitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced Course'**
  String get advancedTitle;

  /// No description provided for @advancedIntro.
  ///
  /// In en, this message translates to:
  /// **'Back at the naval school of Lindhaven. Now the ground matters, there are tanks and bombers, and no two cities are alike. Five exercises show you what counts.'**
  String get advancedIntro;

  /// No description provided for @advancedShort.
  ///
  /// In en, this message translates to:
  /// **'Ground, tanks, bombers and air bases in five exercises'**
  String get advancedShort;

  /// No description provided for @advancedDone.
  ///
  /// In en, this message translates to:
  /// **'Course passed. Time for a game with the Advanced rules.'**
  String get advancedDone;

  /// No description provided for @lookoutName.
  ///
  /// In en, this message translates to:
  /// **'The Lookout'**
  String get lookoutName;

  /// No description provided for @lookoutGoal.
  ///
  /// In en, this message translates to:
  /// **'Find and destroy the three heavy guns.'**
  String get lookoutGoal;

  /// No description provided for @lookoutBefore.
  ///
  /// In en, this message translates to:
  /// **'Three heavy guns stand behind the line of hills. Your artillery reaches further than it can see. From up there, your armies have the better view.'**
  String get lookoutBefore;

  /// No description provided for @lookoutAfter.
  ///
  /// In en, this message translates to:
  /// **'All three guns are silent. Whoever stands higher sees the other one first.'**
  String get lookoutAfter;

  /// No description provided for @undergrowthName.
  ///
  /// In en, this message translates to:
  /// **'In the Undergrowth'**
  String get undergrowthName;

  /// No description provided for @undergrowthGoal.
  ///
  /// In en, this message translates to:
  /// **'Capture Waldrot.'**
  String get undergrowthGoal;

  /// No description provided for @undergrowthBefore.
  ///
  /// In en, this message translates to:
  /// **'On the open plain, anti-aircraft guns keep watch, and heavy artillery fires at whatever they report. In the north, a broad forest leads almost up to Waldrot. There your armies are only seen from close by, but so are those of the enemy.'**
  String get undergrowthBefore;

  /// No description provided for @undergrowthAfter.
  ///
  /// In en, this message translates to:
  /// **'Waldrot only noticed you when it was too late. The guns were pointing the wrong way.'**
  String get undergrowthAfter;

  /// No description provided for @expertTitle.
  ///
  /// In en, this message translates to:
  /// **'Master Course'**
  String get expertTitle;

  /// No description provided for @expertIntro.
  ///
  /// In en, this message translates to:
  /// **'The last course. Three exercises show artillery, trenches and trucks, which are part of every game with the Expert rules. Then the options have their turn. Only the capital is missing, it is part of the basic training.'**
  String get expertIntro;

  /// No description provided for @expertShort.
  ///
  /// In en, this message translates to:
  /// **'Artillery, trenches and trucks, and an exercise for each option'**
  String get expertShort;

  /// No description provided for @expertDone.
  ///
  /// In en, this message translates to:
  /// **'There is nothing more anyone here could teach you.'**
  String get expertDone;

  /// No description provided for @courseHint.
  ///
  /// In en, this message translates to:
  /// **'Hints appear as soon as they help. You can play every exercise as often as you like and in any order.'**
  String get courseHint;

  /// No description provided for @rulesOf.
  ///
  /// In en, this message translates to:
  /// **'Rules: {rules}'**
  String rulesOf(String rules);

  /// No description provided for @allCampaigns.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCampaigns;

  /// No description provided for @goalHave.
  ///
  /// In en, this message translates to:
  /// **'{unit}: {n} of {count}'**
  String goalHave(String unit, int n, int count);

  /// No description provided for @goalRaze.
  ///
  /// In en, this message translates to:
  /// **'Wipe out {city}'**
  String goalRaze(String city);

  /// No description provided for @goalSinkGuns.
  ///
  /// In en, this message translates to:
  /// **'Find and destroy the guns'**
  String get goalSinkGuns;

  /// No description provided for @optionLabel.
  ///
  /// In en, this message translates to:
  /// **'Option: {options}'**
  String optionLabel(String options);

  /// No description provided for @firstSnowName.
  ///
  /// In en, this message translates to:
  /// **'First Snow'**
  String get firstSnowName;

  /// No description provided for @firstSnowGoal.
  ///
  /// In en, this message translates to:
  /// **'Conquer Eschental and Steinau.'**
  String get firstSnowGoal;

  /// No description provided for @firstSnowBefore.
  ///
  /// In en, this message translates to:
  /// **'There has been peace for two years. Only Marshal Corvin never accepted the surrender of Varn. He holds the highlands of Tarn with his tanks, and now he has taken the coast as well. Three of our tanks stand in Tarnhafen to win back the valley before winter closes the roads.'**
  String get firstSnowBefore;

  /// No description provided for @firstSnowAfter.
  ///
  /// In en, this message translates to:
  /// **'The valley is free again. In Steinau we find crates of winter gear, enough for a whole army. Corvin does not intend to give up in spring.'**
  String get firstSnowAfter;

  /// No description provided for @firstSnowKeep.
  ///
  /// In en, this message translates to:
  /// **'All three tanks from the beginning survive'**
  String get firstSnowKeep;

  /// No description provided for @eschenPassName.
  ///
  /// In en, this message translates to:
  /// **'The Eschen Pass'**
  String get eschenPassName;

  /// No description provided for @eschenPassGoal.
  ///
  /// In en, this message translates to:
  /// **'Hold Passheim until the time is up.'**
  String get eschenPassGoal;

  /// No description provided for @eschenPassBefore.
  ///
  /// In en, this message translates to:
  /// **'Only a narrow saddle leads through the mountains, and Passheim lies right in front of it. Corvin is sending everything he has. Our reinforcements are still weeks away. Until then nobody may get through the pass.'**
  String get eschenPassBefore;

  /// No description provided for @eschenPassAfter.
  ///
  /// In en, this message translates to:
  /// **'When the reinforcements arrive, Passheim still stands. On a clear day you can see two airstrips in the highlands from the pass that are on no map.'**
  String get eschenPassAfter;

  /// No description provided for @eschenPassOwns.
  ///
  /// In en, this message translates to:
  /// **'Lindenau is yours in the end as well'**
  String get eschenPassOwns;

  /// No description provided for @eschenPassHunt.
  ///
  /// In en, this message translates to:
  /// **'Destroy both tanks that lead the attack'**
  String get eschenPassHunt;

  /// No description provided for @nightRaidName.
  ///
  /// In en, this message translates to:
  /// **'Night Flight'**
  String get nightRaidName;

  /// No description provided for @nightRaidGoal.
  ///
  /// In en, this message translates to:
  /// **'Find and destroy both airbases.'**
  String get nightRaidGoal;

  /// No description provided for @nightRaidBefore.
  ///
  /// In en, this message translates to:
  /// **'Corvin’s bombers attack our ships from two hidden airbases. As long as they fly, no supplies reach Tarn. Five bombers stand ready in Tarnhafen, and a transport is waiting in case it has to be done from the ground.'**
  String get nightRaidBefore;

  /// No description provided for @nightRaidAfter.
  ///
  /// In en, this message translates to:
  /// **'Two fires in the highlands, then the sky is silent. The next morning the first convoy arrives without a shot being fired.'**
  String get nightRaidAfter;

  /// No description provided for @nightRaidKeep.
  ///
  /// In en, this message translates to:
  /// **'The transport and the destroyer from the beginning survive'**
  String get nightRaidKeep;

  /// No description provided for @ironworksName.
  ///
  /// In en, this message translates to:
  /// **'The Works of Eisenthal'**
  String get ironworksName;

  /// No description provided for @ironworksGoal.
  ///
  /// In en, this message translates to:
  /// **'Conquer Eisenthal.'**
  String get ironworksGoal;

  /// No description provided for @ironworksBefore.
  ///
  /// In en, this message translates to:
  /// **'Corvin’s tanks roll off the line in Eisenthal, day and night. Whoever has the works wins the highlands. Three transports are on their way, one of them with tanks on board.'**
  String get ironworksBefore;

  /// No description provided for @ironworksAfter.
  ///
  /// In en, this message translates to:
  /// **'The lines have stopped. In a locked office there are plans that nobody can make sense of. Every page bears the same word: Petrel.'**
  String get ironworksAfter;

  /// No description provided for @ironworksOwns.
  ///
  /// In en, this message translates to:
  /// **'Grauberg is yours in the end as well'**
  String get ironworksOwns;

  /// No description provided for @lastKeepName.
  ///
  /// In en, this message translates to:
  /// **'Krähenfels'**
  String get lastKeepName;

  /// No description provided for @lastKeepGoal.
  ///
  /// In en, this message translates to:
  /// **'Conquer Corvin’s fortress of Krähenfels.'**
  String get lastKeepGoal;

  /// No description provided for @lastKeepBefore.
  ///
  /// In en, this message translates to:
  /// **'Corvin has withdrawn to Krähenfels, behind the highest peaks of Tarn. The direct way is blocked, the detours lead through forest and swamp. He has taken back Eisenthal. Take your time, but not too much.'**
  String get lastKeepBefore;

  /// No description provided for @lastKeepAfter.
  ///
  /// In en, this message translates to:
  /// **'The flag of Halmar flies over Krähenfels. Corvin’s coat is still on its hook, but he is gone. A submarine is missing from the harbour.'**
  String get lastKeepAfter;

  /// No description provided for @lastKeepOwns.
  ///
  /// In en, this message translates to:
  /// **'Tarnhafen and Lindenau are yours in the end'**
  String get lastKeepOwns;

  /// No description provided for @signalName.
  ///
  /// In en, this message translates to:
  /// **'The Signal'**
  String get signalName;

  /// No description provided for @signalGoal.
  ///
  /// In en, this message translates to:
  /// **'Conquer the radio station at Funkfels.'**
  String get signalGoal;

  /// No description provided for @signalBefore.
  ///
  /// In en, this message translates to:
  /// **'Three years after Krähenfels, Sandvik picks up a radio message in Corvin’s old cipher. It comes from Funkfels, an island thought to be deserted. Ships would be too slow. Three helicopters are ready for take-off, each can carry an army.'**
  String get signalBefore;

  /// No description provided for @signalAfter.
  ///
  /// In en, this message translates to:
  /// **'The radio operator has burned the books, but not the last page. It says: “Cargo for Petrel under way, two ships, course for Aalborn.”'**
  String get signalAfter;

  /// No description provided for @signalKeep.
  ///
  /// In en, this message translates to:
  /// **'All three helicopters survive'**
  String get signalKeep;

  /// No description provided for @deepWatersName.
  ///
  /// In en, this message translates to:
  /// **'Silent Running'**
  String get deepWatersName;

  /// No description provided for @deepWatersGoal.
  ///
  /// In en, this message translates to:
  /// **'Sink both transports.'**
  String get deepWatersGoal;

  /// No description provided for @deepWatersBefore.
  ///
  /// In en, this message translates to:
  /// **'Two transports are carrying parts to Corvin, each escorted by a destroyer. Our three boats already lie off Sandvik. Nobody sees you when you are submerged, but submerged you are slow. Choose the right moment.'**
  String get deepWatersBefore;

  /// No description provided for @deepWatersAfter.
  ///
  /// In en, this message translates to:
  /// **'Crates with gyroscopes and tail fins drift among the wreckage. Nobody fits those to aircraft.'**
  String get deepWatersAfter;

  /// No description provided for @deepWatersKeep.
  ///
  /// In en, this message translates to:
  /// **'All three submarines survive'**
  String get deepWatersKeep;

  /// No description provided for @deepWatersHunt.
  ///
  /// In en, this message translates to:
  /// **'Sink both destroyers as well'**
  String get deepWatersHunt;

  /// No description provided for @northRoadName.
  ///
  /// In en, this message translates to:
  /// **'The Road North'**
  String get northRoadName;

  /// No description provided for @northRoadGoal.
  ///
  /// In en, this message translates to:
  /// **'Conquer Nordlager.'**
  String get northRoadGoal;

  /// No description provided for @northRoadBefore.
  ///
  /// In en, this message translates to:
  /// **'Corvin’s people have landed on our island and dug in up north. Swamps and mountains lie in between. Two teams of engineers have started a road. Keep building it, and tanks and guns will get through as well.'**
  String get northRoadBefore;

  /// No description provided for @northRoadAfter.
  ///
  /// In en, this message translates to:
  /// **'Nordlager was a depot, but its tanks are empty. Whatever Corvin is building, it needs more oil than he has.'**
  String get northRoadAfter;

  /// No description provided for @northRoadKeep.
  ///
  /// In en, this message translates to:
  /// **'Both engineers from the beginning survive'**
  String get northRoadKeep;

  /// No description provided for @oilRushName.
  ///
  /// In en, this message translates to:
  /// **'Oil for Petrel'**
  String get oilRushName;

  /// No description provided for @oilRushGoal.
  ///
  /// In en, this message translates to:
  /// **'Have four oil fields at the same time.'**
  String get oilRushGoal;

  /// No description provided for @oilRushBefore.
  ///
  /// In en, this message translates to:
  /// **'There is oil under the desert north-east of Moorby, and Corvin’s engineers are already there. Whoever holds more fields builds faster. Send the engineers ahead, but not on their own.'**
  String get oilRushBefore;

  /// No description provided for @oilRushAfter.
  ///
  /// In en, this message translates to:
  /// **'The oil now flows to Lindhaven. In a deserted derrick there is a map with a circle drawn on it. The circle reaches as far as Halmar.'**
  String get oilRushAfter;

  /// No description provided for @oilRushOwns.
  ///
  /// In en, this message translates to:
  /// **'Teerhagen is yours in the end'**
  String get oilRushOwns;

  /// No description provided for @redSkyName.
  ///
  /// In en, this message translates to:
  /// **'Red Sky'**
  String get redSkyName;

  /// No description provided for @redSkyGoal.
  ///
  /// In en, this message translates to:
  /// **'Conquer Startfeld.'**
  String get redSkyGoal;

  /// No description provided for @redSkyBefore.
  ///
  /// In en, this message translates to:
  /// **'Last night the first missiles hit Halmar. They come from Startfeld, and this is only the rehearsal. We have five missiles of our own, a satellite and two transports off the coast. Scout, fire and land.'**
  String get redSkyBefore;

  /// No description provided for @redSkyAfter.
  ///
  /// In en, this message translates to:
  /// **'The ramps of Startfeld are empty. The satellite finds one last, much larger one, in the middle of a city: Sturmfels.'**
  String get redSkyAfter;

  /// No description provided for @redSkyHunt.
  ///
  /// In en, this message translates to:
  /// **'Destroy both heavy guns on the coast'**
  String get redSkyHunt;

  /// No description provided for @petrelName.
  ///
  /// In en, this message translates to:
  /// **'Petrel'**
  String get petrelName;

  /// No description provided for @petrelGoal.
  ///
  /// In en, this message translates to:
  /// **'Take the city of Sturmfels from Corvin, by conquest or by destruction.'**
  String get petrelGoal;

  /// No description provided for @petrelBefore.
  ///
  /// In en, this message translates to:
  /// **'Petrel is a nuclear missile, and it stands ready in Sturmfels. We have one too, the only one Halmar ever built. It would end things quickly, for Corvin and for everyone who lives there. The other way leads through two forts. The decision is yours.'**
  String get petrelBefore;

  /// No description provided for @petrelAfter.
  ///
  /// In en, this message translates to:
  /// **'Petrel will never fly. Corvin surrenders on the pier, alone, his cap in his hand. Halmar sinks the last of its missiles in the deepest water it can find.'**
  String get petrelAfter;

  /// No description provided for @petrelOwns.
  ///
  /// In en, this message translates to:
  /// **'Sturmfels still stands and is yours in the end'**
  String get petrelOwns;

  /// No description provided for @archipelagoName.
  ///
  /// In en, this message translates to:
  /// **'The Archipelago'**
  String get archipelagoName;

  /// No description provided for @archipelagoGoal.
  ///
  /// In en, this message translates to:
  /// **'Own six cities at the same time.'**
  String get archipelagoGoal;

  /// No description provided for @archipelagoBefore.
  ///
  /// In en, this message translates to:
  /// **'Eleven free cities on seven islands, and nobody has a home. Both sides begin with two full transports and a destroyer. Everything can be seen, all that counts is who is faster.'**
  String get archipelagoBefore;

  /// No description provided for @archipelagoAfter.
  ///
  /// In en, this message translates to:
  /// **'Your flag now flies from island to island.'**
  String get archipelagoAfter;

  /// No description provided for @archipelagoHunt.
  ///
  /// In en, this message translates to:
  /// **'Sink both transports the opponent begins with'**
  String get archipelagoHunt;

  /// No description provided for @carrierDuelName.
  ///
  /// In en, this message translates to:
  /// **'Duel of the Carriers'**
  String get carrierDuelName;

  /// No description provided for @carrierDuelGoal.
  ///
  /// In en, this message translates to:
  /// **'Find and sink the enemy carrier.'**
  String get carrierDuelGoal;

  /// No description provided for @carrierDuelBefore.
  ///
  /// In en, this message translates to:
  /// **'Two carriers, six fighters each, and a lot of empty sea between them. Whoever finds the other first has almost won. Whoever flies too far does not come back.'**
  String get carrierDuelBefore;

  /// No description provided for @carrierDuelAfter.
  ///
  /// In en, this message translates to:
  /// **'Only oil still burns on the water. Your fighters return home.'**
  String get carrierDuelAfter;

  /// No description provided for @carrierDuelKeep.
  ///
  /// In en, this message translates to:
  /// **'Your carrier survives'**
  String get carrierDuelKeep;

  /// No description provided for @blockadeName.
  ///
  /// In en, this message translates to:
  /// **'The Blockade'**
  String get blockadeName;

  /// No description provided for @blockadeGoal.
  ///
  /// In en, this message translates to:
  /// **'Hold Ostkap until the time is up.'**
  String get blockadeGoal;

  /// No description provided for @blockadeBefore.
  ///
  /// In en, this message translates to:
  /// **'One island, two cities, and enemy ships all around. A battleship is shelling the coast, and the first transports are already on their way. Help is coming, but not soon.'**
  String get blockadeBefore;

  /// No description provided for @blockadeAfter.
  ///
  /// In en, this message translates to:
  /// **'Smoke on the horizon, and this time the ships are ours. The blockade is broken.'**
  String get blockadeAfter;

  /// No description provided for @blockadeOwns.
  ///
  /// In en, this message translates to:
  /// **'Leuchtfeld is yours in the end as well'**
  String get blockadeOwns;

  /// No description provided for @blockadeHunt.
  ///
  /// In en, this message translates to:
  /// **'Sink the battleship'**
  String get blockadeHunt;

  /// No description provided for @cauldronName.
  ///
  /// In en, this message translates to:
  /// **'The Pocket'**
  String get cauldronName;

  /// No description provided for @cauldronGoal.
  ///
  /// In en, this message translates to:
  /// **'Own Westfeld, Kesselburg, Nordheim and Hochwart at the same time.'**
  String get cauldronGoal;

  /// No description provided for @cauldronBefore.
  ///
  /// In en, this message translates to:
  /// **'Kesselburg is surrounded. Three ways lead out, and all of them are held by the enemy. Help is coming from the west, but it is weak. Break out before the ring closes, and then strike back.'**
  String get cauldronBefore;

  /// No description provided for @cauldronAfter.
  ///
  /// In en, this message translates to:
  /// **'The ring is broken. Your tanks now roll where the enemy stood yesterday.'**
  String get cauldronAfter;

  /// No description provided for @cauldronKeep.
  ///
  /// In en, this message translates to:
  /// **'The three tanks at Kesselburg survive'**
  String get cauldronKeep;

  /// No description provided for @dividedName.
  ///
  /// In en, this message translates to:
  /// **'Divided Island'**
  String get dividedName;

  /// No description provided for @dividedGoal.
  ///
  /// In en, this message translates to:
  /// **'Conquer Eichfeld, Buchfeld and Osttor.'**
  String get dividedGoal;

  /// No description provided for @dividedBefore.
  ///
  /// In en, this message translates to:
  /// **'A mountain range splits the island into two equal halves. The only ways across are in the north and in the south, and a free city lies on each. Both sides are equally strong.'**
  String get dividedBefore;

  /// No description provided for @dividedAfter.
  ///
  /// In en, this message translates to:
  /// **'The island is divided no more.'**
  String get dividedAfter;

  /// No description provided for @dividedOwns.
  ///
  /// In en, this message translates to:
  /// **'Nordmark, Südmark and Westtor are yours in the end'**
  String get dividedOwns;

  /// No description provided for @theWallName.
  ///
  /// In en, this message translates to:
  /// **'The Wall'**
  String get theWallName;

  /// No description provided for @theWallGoal.
  ///
  /// In en, this message translates to:
  /// **'Conquer Hinterwall.'**
  String get theWallGoal;

  /// No description provided for @theWallBefore.
  ///
  /// In en, this message translates to:
  /// **'Four forts on a chain of hills, and behind them lies Hinterwall. Armies alone will not get you through. You have artillery, engineers and trucks. Pick a spot and shell it until it is ready to fall.'**
  String get theWallBefore;

  /// No description provided for @theWallAfter.
  ///
  /// In en, this message translates to:
  /// **'There is a gap in the wall, and nobody will ever close it again.'**
  String get theWallAfter;

  /// No description provided for @theWallKeep.
  ///
  /// In en, this message translates to:
  /// **'Both heavy guns from the beginning survive'**
  String get theWallKeep;

  /// No description provided for @gusherName.
  ///
  /// In en, this message translates to:
  /// **'Oil Rush'**
  String get gusherName;

  /// No description provided for @gusherGoal.
  ///
  /// In en, this message translates to:
  /// **'Have four oil fields at the same time.'**
  String get gusherGoal;

  /// No description provided for @gusherBefore.
  ///
  /// In en, this message translates to:
  /// **'Ten oil springs, two sides and only one city each. Every oil field gets you ahead, and every one needs guarding. Start drilling early.'**
  String get gusherBefore;

  /// No description provided for @gusherAfter.
  ///
  /// In en, this message translates to:
  /// **'Four derricks are pumping, and the rest of the desert will soon be yours as well.'**
  String get gusherAfter;

  /// No description provided for @gusherOwns.
  ///
  /// In en, this message translates to:
  /// **'Nordbrunn and Südbrunn are yours in the end'**
  String get gusherOwns;

  /// No description provided for @missions.
  ///
  /// In en, this message translates to:
  /// **'Missions'**
  String get missions;

  /// No description provided for @stories.
  ///
  /// In en, this message translates to:
  /// **'Campaigns'**
  String get stories;

  /// No description provided for @scenarios.
  ///
  /// In en, this message translates to:
  /// **'Scenarios'**
  String get scenarios;

  /// No description provided for @courses.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get courses;

  /// No description provided for @scenarioN.
  ///
  /// In en, this message translates to:
  /// **'Scenario: {name}'**
  String scenarioN(String name);

  /// No description provided for @storiesHint.
  ///
  /// In en, this message translates to:
  /// **'Stories in several missions, one after the other'**
  String get storiesHint;

  /// No description provided for @scenariosHint.
  ///
  /// In en, this message translates to:
  /// **'Single games with a special start, in any order'**
  String get scenariosHint;

  /// No description provided for @coursesHint.
  ///
  /// In en, this message translates to:
  /// **'Short exercises with hints, in any order'**
  String get coursesHint;

  /// No description provided for @goalSinkBases.
  ///
  /// In en, this message translates to:
  /// **'Find and destroy the airbases'**
  String get goalSinkBases;

  /// No description provided for @goalSinkCarrier.
  ///
  /// In en, this message translates to:
  /// **'Sink the carrier'**
  String get goalSinkCarrier;

  /// No description provided for @highlandsTitle.
  ///
  /// In en, this message translates to:
  /// **'The Highlands'**
  String get highlandsTitle;

  /// No description provided for @highlandsIntro.
  ///
  /// In en, this message translates to:
  /// **'Two years after the Fog War. Marshal Corvin does not accept the peace and holds the highlands of Tarn with his tanks. You lead the forces of Halmar through valleys, passes and forests, in five missions.'**
  String get highlandsIntro;

  /// No description provided for @highlandsShort.
  ///
  /// In en, this message translates to:
  /// **'Five missions with tanks and bombers in the mountains'**
  String get highlandsShort;

  /// No description provided for @highlandsDone.
  ///
  /// In en, this message translates to:
  /// **'The highlands are free, but Corvin has escaped.'**
  String get highlandsDone;

  /// No description provided for @stormPetrelTitle.
  ///
  /// In en, this message translates to:
  /// **'Petrel'**
  String get stormPetrelTitle;

  /// No description provided for @stormPetrelIntro.
  ///
  /// In en, this message translates to:
  /// **'For three years nothing was heard of Corvin. Then a radio message turns up, and with it a name: Petrel. Six missions, and each uses different options of the “Expert” rules.'**
  String get stormPetrelIntro;

  /// No description provided for @stormPetrelShort.
  ///
  /// In en, this message translates to:
  /// **'Six missions with the options of “Expert”'**
  String get stormPetrelShort;

  /// No description provided for @stormPetrelDone.
  ///
  /// In en, this message translates to:
  /// **'Petrel is history. Thank you for playing!'**
  String get stormPetrelDone;

  /// No description provided for @noneWithRules.
  ///
  /// In en, this message translates to:
  /// **'There is nothing here with these rules yet.'**
  String get noneWithRules;

  /// No description provided for @goalTake.
  ///
  /// In en, this message translates to:
  /// **'Take or destroy {city}'**
  String goalTake(String city);

  /// No description provided for @unnamed.
  ///
  /// In en, this message translates to:
  /// **'Unnamed'**
  String get unnamed;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redo;

  /// No description provided for @listAnd.
  ///
  /// In en, this message translates to:
  /// **'{first} and {last}'**
  String listAnd(String first, String last);

  /// No description provided for @mapFields.
  ///
  /// In en, this message translates to:
  /// **'{width} × {height} fields'**
  String mapFields(int width, int height);

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @howMany.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get howMany;

  /// No description provided for @howManyCities.
  ///
  /// In en, this message translates to:
  /// **'Cities (on the map: {all})'**
  String howManyCities(int all);

  /// No description provided for @moveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get moveDown;

  /// No description provided for @ownWorks.
  ///
  /// In en, this message translates to:
  /// **'My own'**
  String get ownWorks;

  /// No description provided for @workshopHint.
  ///
  /// In en, this message translates to:
  /// **'Draw your own maps, turn them into scenarios and link those to a campaign. Everything stays on this device until you pass it on.'**
  String get workshopHint;

  /// No description provided for @newWork.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newWork;

  /// No description provided for @importWork.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importWork;

  /// No description provided for @importWorkHint.
  ///
  /// In en, this message translates to:
  /// **'Open a file or paste the link or text you were sent. What you already have stays as it is.'**
  String get importWorkHint;

  /// No description provided for @openFile.
  ///
  /// In en, this message translates to:
  /// **'Open file'**
  String get openFile;

  /// No description provided for @pasteWork.
  ///
  /// In en, this message translates to:
  /// **'Or paste the link or text'**
  String get pasteWork;

  /// No description provided for @importNow.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importNow;

  /// No description provided for @workAdded.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is now among your own.'**
  String workAdded(String name);

  /// No description provided for @workUnreadable.
  ///
  /// In en, this message translates to:
  /// **'There is no map in it that this version can read.'**
  String get workUnreadable;

  /// No description provided for @noWorks.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet. The quickest way is a random map or a copy of a mission.'**
  String get noWorks;

  /// No description provided for @workMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get workMap;

  /// No description provided for @workScenario.
  ///
  /// In en, this message translates to:
  /// **'Scenario'**
  String get workScenario;

  /// No description provided for @workCampaign.
  ///
  /// In en, this message translates to:
  /// **'Campaign'**
  String get workCampaign;

  /// No description provided for @workMapHint.
  ///
  /// In en, this message translates to:
  /// **'For ordinary games with two to four players, on this device or online.'**
  String get workMapHint;

  /// No description provided for @workScenarioHint.
  ///
  /// In en, this message translates to:
  /// **'A single assignment against the computer, with a goal, bonus stars and a picture.'**
  String get workScenarioHint;

  /// No description provided for @workCampaignHint.
  ///
  /// In en, this message translates to:
  /// **'Several assignments in a row, each opens the next.'**
  String get workCampaignHint;

  /// No description provided for @missionCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 mission} other{{n} missions}}'**
  String missionCount(int n);

  /// No description provided for @notPlayable.
  ///
  /// In en, this message translates to:
  /// **'Not playable yet'**
  String get notPlayable;

  /// No description provided for @editWork.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editWork;

  /// No description provided for @copyWork.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get copyWork;

  /// No description provided for @copyOf.
  ///
  /// In en, this message translates to:
  /// **'{name} (copy)'**
  String copyOf(String name);

  /// No description provided for @shareWork.
  ///
  /// In en, this message translates to:
  /// **'Pass on'**
  String get shareWork;

  /// No description provided for @shareWorkHint.
  ///
  /// In en, this message translates to:
  /// **'Without a server it works as a file or a long text. Both can be imported under “My own”.'**
  String get shareWorkHint;

  /// No description provided for @asFile.
  ///
  /// In en, this message translates to:
  /// **'Save as file'**
  String get asFile;

  /// No description provided for @asText.
  ///
  /// In en, this message translates to:
  /// **'Copy as text'**
  String get asText;

  /// No description provided for @deleteWork.
  ///
  /// In en, this message translates to:
  /// **'Delete?'**
  String get deleteWork;

  /// No description provided for @deleteWorkQuestion.
  ///
  /// In en, this message translates to:
  /// **'“{name}” and its stars will be gone for good.'**
  String deleteWorkQuestion(String name);

  /// No description provided for @createWork.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get createWork;

  /// No description provided for @originHeading.
  ///
  /// In en, this message translates to:
  /// **'Start with'**
  String get originHeading;

  /// No description provided for @originRolled.
  ///
  /// In en, this message translates to:
  /// **'Random map'**
  String get originRolled;

  /// No description provided for @originRolledHint.
  ///
  /// In en, this message translates to:
  /// **'With cities and starting places, ready to play'**
  String get originRolledHint;

  /// No description provided for @originEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty sea'**
  String get originEmpty;

  /// No description provided for @originEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'You draw everything yourself'**
  String get originEmptyHint;

  /// No description provided for @originMission.
  ///
  /// In en, this message translates to:
  /// **'Mission from the game'**
  String get originMission;

  /// No description provided for @originMissionHint.
  ///
  /// In en, this message translates to:
  /// **'As a copy, with everything to change'**
  String get originMissionHint;

  /// No description provided for @originOwn.
  ///
  /// In en, this message translates to:
  /// **'One of your own maps'**
  String get originOwn;

  /// No description provided for @originOwnHint.
  ///
  /// In en, this message translates to:
  /// **'As a copy, the original stays as it is'**
  String get originOwnHint;

  /// No description provided for @sizeLater.
  ///
  /// In en, this message translates to:
  /// **'You can still change this later.'**
  String get sizeLater;

  /// No description provided for @mapEditor.
  ///
  /// In en, this message translates to:
  /// **'Map in the editor'**
  String get mapEditor;

  /// No description provided for @tryOut.
  ///
  /// In en, this message translates to:
  /// **'Try it out'**
  String get tryOut;

  /// No description provided for @mapSettings.
  ///
  /// In en, this message translates to:
  /// **'Map settings'**
  String get mapSettings;

  /// No description provided for @missionSettings.
  ///
  /// In en, this message translates to:
  /// **'Assignment and settings'**
  String get missionSettings;

  /// No description provided for @changeSize.
  ///
  /// In en, this message translates to:
  /// **'Change size'**
  String get changeSize;

  /// No description provided for @changeSizeHint.
  ///
  /// In en, this message translates to:
  /// **'Adds sea on each side or cuts something off.'**
  String get changeSizeHint;

  /// No description provided for @sideLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get sideLeft;

  /// No description provided for @sideRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get sideRight;

  /// No description provided for @sideTop.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get sideTop;

  /// No description provided for @sideBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get sideBottom;

  /// No description provided for @sizeLimits.
  ///
  /// In en, this message translates to:
  /// **'Allowed are {minW} × {minH} to {maxW} × {maxH} fields.'**
  String sizeLimits(int minW, int minH, int maxW, int maxH);

  /// No description provided for @cutOff.
  ///
  /// In en, this message translates to:
  /// **'Cities and units outside removed: {n}'**
  String cutOff(int n);

  /// No description provided for @unitsDropped.
  ///
  /// In en, this message translates to:
  /// **'Units that no longer fit removed: {n}'**
  String unitsDropped(int n);

  /// No description provided for @unitsWillGo.
  ///
  /// In en, this message translates to:
  /// **'Some units on the map do not exist in these rules. They will disappear when you go back.'**
  String get unitsWillGo;

  /// No description provided for @tooManyUnits.
  ///
  /// In en, this message translates to:
  /// **'A map cannot hold more than {n} units.'**
  String tooManyUnits(int n);

  /// No description provided for @unitNotHere.
  ///
  /// In en, this message translates to:
  /// **'{unit}: cannot stand here.'**
  String unitNotHere(String unit);

  /// No description provided for @toolLook.
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get toolLook;

  /// No description provided for @toolGround.
  ///
  /// In en, this message translates to:
  /// **'Ground'**
  String get toolGround;

  /// No description provided for @toolCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get toolCity;

  /// No description provided for @toolUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get toolUnit;

  /// No description provided for @toolErase.
  ///
  /// In en, this message translates to:
  /// **'Eraser'**
  String get toolErase;

  /// No description provided for @lookHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to move the map. Tap a city or unit to change it.'**
  String get lookHint;

  /// No description provided for @eraseHint.
  ///
  /// In en, this message translates to:
  /// **'Takes units away first, then cities, oil and roads. Two fingers move the map.'**
  String get eraseHint;

  /// No description provided for @brushSize.
  ///
  /// In en, this message translates to:
  /// **'Brush size {n}'**
  String brushSize(int n);

  /// No description provided for @groundSea.
  ///
  /// In en, this message translates to:
  /// **'Sea'**
  String get groundSea;

  /// No description provided for @groundLand.
  ///
  /// In en, this message translates to:
  /// **'Land'**
  String get groundLand;

  /// No description provided for @road.
  ///
  /// In en, this message translates to:
  /// **'Road'**
  String get road;

  /// No description provided for @oil.
  ///
  /// In en, this message translates to:
  /// **'Oil'**
  String get oil;

  /// No description provided for @sideYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get sideYou;

  /// No description provided for @sideOpponent.
  ///
  /// In en, this message translates to:
  /// **'Opponent'**
  String get sideOpponent;

  /// No description provided for @sideNobody.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get sideNobody;

  /// No description provided for @nameOfCity.
  ///
  /// In en, this message translates to:
  /// **'Name of the city'**
  String get nameOfCity;

  /// No description provided for @cityPercent.
  ///
  /// In en, this message translates to:
  /// **'Efficiency in %'**
  String get cityPercent;

  /// No description provided for @cityIsGoal.
  ///
  /// In en, this message translates to:
  /// **'Part of the goal'**
  String get cityIsGoal;

  /// No description provided for @removeCity.
  ///
  /// In en, this message translates to:
  /// **'Remove city'**
  String get removeCity;

  /// No description provided for @removeUnit.
  ///
  /// In en, this message translates to:
  /// **'Remove unit'**
  String get removeUnit;

  /// No description provided for @hitPoints.
  ///
  /// In en, this message translates to:
  /// **'Hit points'**
  String get hitPoints;

  /// No description provided for @tagTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get tagTarget;

  /// No description provided for @tagKeep.
  ///
  /// In en, this message translates to:
  /// **'Protect'**
  String get tagKeep;

  /// No description provided for @tagHunt.
  ///
  /// In en, this message translates to:
  /// **'Bonus star'**
  String get tagHunt;

  /// No description provided for @goalHeading.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goalHeading;

  /// No description provided for @goalKindConquer.
  ///
  /// In en, this message translates to:
  /// **'Conquer cities'**
  String get goalKindConquer;

  /// No description provided for @goalKindDefend.
  ///
  /// In en, this message translates to:
  /// **'Hold a city'**
  String get goalKindDefend;

  /// No description provided for @goalKindAshore.
  ///
  /// In en, this message translates to:
  /// **'Land armies'**
  String get goalKindAshore;

  /// No description provided for @goalKindRaze.
  ///
  /// In en, this message translates to:
  /// **'Take a city from the opponent'**
  String get goalKindRaze;

  /// No description provided for @goalKindSink.
  ///
  /// In en, this message translates to:
  /// **'Destroy certain units'**
  String get goalKindSink;

  /// No description provided for @goalKindHave.
  ///
  /// In en, this message translates to:
  /// **'Build up units'**
  String get goalKindHave;

  /// No description provided for @goalKindOwn.
  ///
  /// In en, this message translates to:
  /// **'Own a number of cities'**
  String get goalKindOwn;

  /// No description provided for @goalSecret.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get goalSecret;

  /// No description provided for @goalSecretHint.
  ///
  /// In en, this message translates to:
  /// **'The player has to find the cities first.'**
  String get goalSecretHint;

  /// No description provided for @goalSinkHint.
  ///
  /// In en, this message translates to:
  /// **'Tap one of the opponent’s units in the editor and mark it as “Target”.'**
  String get goalSinkHint;

  /// No description provided for @noCityYet.
  ///
  /// In en, this message translates to:
  /// **'There is no suitable city on the map yet.'**
  String get noCityYet;

  /// No description provided for @ownGoalConquer.
  ///
  /// In en, this message translates to:
  /// **'Conquer {cities}.'**
  String ownGoalConquer(String cities);

  /// No description provided for @ownGoalFind.
  ///
  /// In en, this message translates to:
  /// **'Find the hidden cities and conquer them.'**
  String get ownGoalFind;

  /// No description provided for @ownGoalDefend.
  ///
  /// In en, this message translates to:
  /// **'Hold {city} until the time is up.'**
  String ownGoalDefend(String city);

  /// No description provided for @ownGoalAshore.
  ///
  /// In en, this message translates to:
  /// **'Bring {n, plural, =1{1 army} other{{n} armies}} to the island of {city}.'**
  String ownGoalAshore(int n, String city);

  /// No description provided for @ownGoalSink.
  ///
  /// In en, this message translates to:
  /// **'Destroy: {units}.'**
  String ownGoalSink(String units);

  /// No description provided for @ownGoalHave.
  ///
  /// In en, this message translates to:
  /// **'Own {n} × {unit} at the same time.'**
  String ownGoalHave(int n, String unit);

  /// No description provided for @ownGoalRaze.
  ///
  /// In en, this message translates to:
  /// **'Take {city} from the opponent.'**
  String ownGoalRaze(String city);

  /// No description provided for @ownGoalOwn.
  ///
  /// In en, this message translates to:
  /// **'Own {n, plural, =1{1 city} other{{n} cities at the same time}}.'**
  String ownGoalOwn(int n);

  /// No description provided for @goalMarked.
  ///
  /// In en, this message translates to:
  /// **'Destroy the targets ({n})'**
  String goalMarked(int n);

  /// No description provided for @bonusHeading.
  ///
  /// In en, this message translates to:
  /// **'Bonus stars'**
  String get bonusHeading;

  /// No description provided for @bonusHint.
  ///
  /// In en, this message translates to:
  /// **'Optional, up to three. They count at the moment the goal is reached.'**
  String get bonusHint;

  /// No description provided for @addBonus.
  ///
  /// In en, this message translates to:
  /// **'Add a bonus star'**
  String get addBonus;

  /// No description provided for @bonusKindWithin.
  ///
  /// In en, this message translates to:
  /// **'Be quick'**
  String get bonusKindWithin;

  /// No description provided for @bonusKindKeep.
  ///
  /// In en, this message translates to:
  /// **'Protect units'**
  String get bonusKindKeep;

  /// No description provided for @bonusKindHunt.
  ///
  /// In en, this message translates to:
  /// **'Destroy units'**
  String get bonusKindHunt;

  /// No description provided for @bonusKindOwns.
  ///
  /// In en, this message translates to:
  /// **'Own cities'**
  String get bonusKindOwns;

  /// No description provided for @tagHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the units in the editor and mark them as “{tag}”.'**
  String tagHint(String tag);

  /// No description provided for @ownBonusKeep.
  ///
  /// In en, this message translates to:
  /// **'None of these is lost: {units}'**
  String ownBonusKeep(String units);

  /// No description provided for @ownBonusHunt.
  ///
  /// In en, this message translates to:
  /// **'Also destroyed: {units}'**
  String ownBonusHunt(String units);

  /// No description provided for @ownBonusOwns.
  ///
  /// In en, this message translates to:
  /// **'In your hands at the end: {cities}'**
  String ownBonusOwns(String cities);

  /// No description provided for @timeHeading.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeHeading;

  /// No description provided for @timeLimit.
  ///
  /// In en, this message translates to:
  /// **'Time limit'**
  String get timeLimit;

  /// No description provided for @timeHint.
  ///
  /// In en, this message translates to:
  /// **'Applies to “Normal”. “Easy” and “Hard” adjust it.'**
  String get timeHint;

  /// No description provided for @noTimeLimit.
  ///
  /// In en, this message translates to:
  /// **'Without a limit it goes on until the goal is reached or nothing is left.'**
  String get noTimeLimit;

  /// No description provided for @opponentHeading.
  ///
  /// In en, this message translates to:
  /// **'Opponent'**
  String get opponentHeading;

  /// No description provided for @opponentHint.
  ///
  /// In en, this message translates to:
  /// **'This is how well it plays on “Normal”; “Easy” and “Hard” are one step below and above.'**
  String get opponentHint;

  /// No description provided for @opponentSleeps.
  ///
  /// In en, this message translates to:
  /// **'Does nothing'**
  String get opponentSleeps;

  /// No description provided for @opponentSleepsHint.
  ///
  /// In en, this message translates to:
  /// **'Its cities and units are there but never act.'**
  String get opponentSleepsHint;

  /// No description provided for @textsHeading.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get textsHeading;

  /// No description provided for @textBefore.
  ///
  /// In en, this message translates to:
  /// **'Before the mission'**
  String get textBefore;

  /// No description provided for @textAfter.
  ///
  /// In en, this message translates to:
  /// **'After the victory'**
  String get textAfter;

  /// No description provided for @supplyAtBegin.
  ///
  /// In en, this message translates to:
  /// **'Supplies per city at the start'**
  String get supplyAtBegin;

  /// No description provided for @pictureHeading.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get pictureHeading;

  /// No description provided for @pictureSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested from the map, the units and the goal'**
  String get pictureSuggested;

  /// No description provided for @pictureChange.
  ///
  /// In en, this message translates to:
  /// **'Design the picture'**
  String get pictureChange;

  /// No description provided for @pictureRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll the dice'**
  String get pictureRoll;

  /// No description provided for @pictureSuggest.
  ///
  /// In en, this message translates to:
  /// **'Back to the suggestion'**
  String get pictureSuggest;

  /// No description provided for @pictureTime.
  ///
  /// In en, this message translates to:
  /// **'Time of day'**
  String get pictureTime;

  /// No description provided for @picturePlace.
  ///
  /// In en, this message translates to:
  /// **'Landscape'**
  String get picturePlace;

  /// No description provided for @pictureSky.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get pictureSky;

  /// No description provided for @pictureExtras.
  ///
  /// In en, this message translates to:
  /// **'Also there'**
  String get pictureExtras;

  /// No description provided for @pictureUnits.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get pictureUnits;

  /// No description provided for @pictureFront.
  ///
  /// In en, this message translates to:
  /// **'In front'**
  String get pictureFront;

  /// No description provided for @pictureBack.
  ///
  /// In en, this message translates to:
  /// **'Behind'**
  String get pictureBack;

  /// No description provided for @pictureShape.
  ///
  /// In en, this message translates to:
  /// **'Other hills and houses'**
  String get pictureShape;

  /// No description provided for @pictureOfGame.
  ///
  /// In en, this message translates to:
  /// **'Or a picture from the game'**
  String get pictureOfGame;

  /// No description provided for @timeDawn.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get timeDawn;

  /// No description provided for @timeDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get timeDay;

  /// No description provided for @timeDusk.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get timeDusk;

  /// No description provided for @timeNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get timeNight;

  /// No description provided for @placeSea.
  ///
  /// In en, this message translates to:
  /// **'Open sea'**
  String get placeSea;

  /// No description provided for @placeCoast.
  ///
  /// In en, this message translates to:
  /// **'Coast'**
  String get placeCoast;

  /// No description provided for @placePlains.
  ///
  /// In en, this message translates to:
  /// **'Plains'**
  String get placePlains;

  /// No description provided for @placeMountains.
  ///
  /// In en, this message translates to:
  /// **'Mountains'**
  String get placeMountains;

  /// No description provided for @placeWinter.
  ///
  /// In en, this message translates to:
  /// **'Winter'**
  String get placeWinter;

  /// No description provided for @placeTown.
  ///
  /// In en, this message translates to:
  /// **'Large city'**
  String get placeTown;

  /// No description provided for @skyClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get skyClear;

  /// No description provided for @skyClouds.
  ///
  /// In en, this message translates to:
  /// **'Clouds'**
  String get skyClouds;

  /// No description provided for @skyFog.
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get skyFog;

  /// No description provided for @skyRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get skyRain;

  /// No description provided for @skySnow.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get skySnow;

  /// No description provided for @extraSmoke.
  ///
  /// In en, this message translates to:
  /// **'Smoke'**
  String get extraSmoke;

  /// No description provided for @extraBlast.
  ///
  /// In en, this message translates to:
  /// **'Explosion'**
  String get extraBlast;

  /// No description provided for @extraLights.
  ///
  /// In en, this message translates to:
  /// **'Searchlights'**
  String get extraLights;

  /// No description provided for @extraBirds.
  ///
  /// In en, this message translates to:
  /// **'Birds'**
  String get extraBirds;

  /// No description provided for @extraPlanes.
  ///
  /// In en, this message translates to:
  /// **'Aircraft'**
  String get extraPlanes;

  /// No description provided for @extraFort.
  ///
  /// In en, this message translates to:
  /// **'Fort'**
  String get extraFort;

  /// No description provided for @extraDerrick.
  ///
  /// In en, this message translates to:
  /// **'Derricks'**
  String get extraDerrick;

  /// No description provided for @extraFlag.
  ///
  /// In en, this message translates to:
  /// **'Flag'**
  String get extraFlag;

  /// No description provided for @editCampaign.
  ///
  /// In en, this message translates to:
  /// **'Edit campaign'**
  String get editCampaign;

  /// No description provided for @campaignIntroLabel.
  ///
  /// In en, this message translates to:
  /// **'What it is about'**
  String get campaignIntroLabel;

  /// No description provided for @campaignDoneLabel.
  ///
  /// In en, this message translates to:
  /// **'After the last mission'**
  String get campaignDoneLabel;

  /// No description provided for @noMissionsYet.
  ///
  /// In en, this message translates to:
  /// **'No missions yet.'**
  String get noMissionsYet;

  /// No description provided for @addMission.
  ///
  /// In en, this message translates to:
  /// **'Add a mission'**
  String get addMission;

  /// No description provided for @removeMission.
  ///
  /// In en, this message translates to:
  /// **'Remove mission'**
  String get removeMission;

  /// No description provided for @problemNoCity.
  ///
  /// In en, this message translates to:
  /// **'{player} has no city.'**
  String problemNoCity(String player);

  /// No description provided for @problemNobody.
  ///
  /// In en, this message translates to:
  /// **'You have neither a city nor a unit.'**
  String get problemNobody;

  /// No description provided for @problemNoOpponent.
  ///
  /// In en, this message translates to:
  /// **'The opponent has neither a city nor a unit.'**
  String get problemNoOpponent;

  /// No description provided for @problemTooMany.
  ///
  /// In en, this message translates to:
  /// **'A scenario is only for you and one opponent. Cities and units of players 3 and 4 have to go.'**
  String get problemTooMany;

  /// No description provided for @problemGoalCities.
  ///
  /// In en, this message translates to:
  /// **'The goal names no city that you do not already own.'**
  String get problemGoalCities;

  /// No description provided for @problemGoalCity.
  ///
  /// In en, this message translates to:
  /// **'The goal lacks its city.'**
  String get problemGoalCity;

  /// No description provided for @problemGoalOwnCity.
  ///
  /// In en, this message translates to:
  /// **'The city you are to hold has to be yours at the start.'**
  String get problemGoalOwnCity;

  /// No description provided for @problemGoalEnemyCity.
  ///
  /// In en, this message translates to:
  /// **'The city in the goal has to belong to the opponent at the start.'**
  String get problemGoalEnemyCity;

  /// No description provided for @problemGoalNeedsTime.
  ///
  /// In en, this message translates to:
  /// **'Holding a city needs a time limit.'**
  String get problemGoalNeedsTime;

  /// No description provided for @problemGoalTargets.
  ///
  /// In en, this message translates to:
  /// **'No unit is marked as “Target”.'**
  String get problemGoalTargets;

  /// No description provided for @problemGoalType.
  ///
  /// In en, this message translates to:
  /// **'The unit in the goal does not exist in these rules.'**
  String get problemGoalType;

  /// No description provided for @problemGoalCount.
  ///
  /// In en, this message translates to:
  /// **'The number in the goal is reached from the start or impossible.'**
  String get problemGoalCount;

  /// No description provided for @problemBonusKeep.
  ///
  /// In en, this message translates to:
  /// **'No unit is marked as “Protect” for the bonus star.'**
  String get problemBonusKeep;

  /// No description provided for @problemBonusHunt.
  ///
  /// In en, this message translates to:
  /// **'No unit is marked as “Bonus star” for the bonus star.'**
  String get problemBonusHunt;

  /// No description provided for @problemBonusCities.
  ///
  /// In en, this message translates to:
  /// **'A bonus star names no city.'**
  String get problemBonusCities;

  /// No description provided for @problemBonusWithin.
  ///
  /// In en, this message translates to:
  /// **'The bonus star for time has to be below the time limit.'**
  String get problemBonusWithin;

  /// No description provided for @manualWorkshop.
  ///
  /// In en, this message translates to:
  /// **'Your own maps'**
  String get manualWorkshop;

  /// No description provided for @manualWorkshopText.
  ///
  /// In en, this message translates to:
  /// **'“Missions”, “My own” is where your own maps, scenarios and campaigns are made. A map is for ordinary games with two to four players, on this device or online. A scenario is an assignment for you alone against the computer. A campaign puts such assignments in a row.\n\nThe easiest start is a random map or a copy of a mission from the game. With “Empty sea” you draw everything yourself.\n\nIn the editor you choose the tool at the bottom. “Ground” paints with your finger, the circle on the left changes the brush size. “City” and “Unit” place something with a tap. Put a unit on a suitable ship to load it. The eraser takes units away first, then cities. Two fingers always move and zoom the map; with “Look”, “City” and “Unit” one is enough. Everything is saved at once and can be undone.\n\nWith “Look”, tap a city or unit to change its name, owner, hit points or cargo. In scenarios this is also where units get their mark: “Target” for what has to be destroyed, “Protect” and “Bonus star” for the stars.\n\nThe sliders at the top open the goal, time limit, opponent, story, picture and rules. The picture is made of painted pieces suggested to suit your map: time of day, landscape, weather and units. You can change each of them, roll the dice or take a picture from the game.\n\nThe arrow at the top starts a trial that saves nothing and earns no stars. If something is missing, it tells you what. Whether an assignment can be won only shows when you play it.\n\nIf you change the goal or the bonus stars, the stars for them are lost. Games already begun go on as they were.\n\n“Pass on” turns your work into a link with a QR code for friends. For this it lies on the server, without a public list. After a change you upload the new version under the same link, and you can delete it at any time. Without a server, a file or a text does it. “Import” accepts any of them. The backup includes everything as well. Your own maps do not count in the career.\n\nOnline: choose “Play online” in the menu of a map, or “Your own map” when you create a game. The map is sent to the server, and the others have nothing to load. Before the start they are told that you know the map, and they only see what they explore. In games visible to everyone, invented names for places take the place of yours.'**
  String get manualWorkshopText;

  /// No description provided for @awardFirstMission.
  ///
  /// In en, this message translates to:
  /// **'First assignment'**
  String get awardFirstMission;

  /// No description provided for @awardFirstMissionHint.
  ///
  /// In en, this message translates to:
  /// **'Completed a campaign mission or a scenario'**
  String get awardFirstMissionHint;

  /// No description provided for @awardTraining.
  ///
  /// In en, this message translates to:
  /// **'Basic training'**
  String get awardTraining;

  /// No description provided for @awardTrainingHint.
  ///
  /// In en, this message translates to:
  /// **'Completed all exercises of the basic training'**
  String get awardTrainingHint;

  /// No description provided for @awardAllCourses.
  ///
  /// In en, this message translates to:
  /// **'Graduate'**
  String get awardAllCourses;

  /// No description provided for @awardAllCoursesHint.
  ///
  /// In en, this message translates to:
  /// **'Completed all exercises of all courses'**
  String get awardAllCoursesHint;

  /// No description provided for @awardFogWar.
  ///
  /// In en, this message translates to:
  /// **'The fog lifts'**
  String get awardFogWar;

  /// No description provided for @awardFogWarHint.
  ///
  /// In en, this message translates to:
  /// **'Completed all missions of “The Fog War”'**
  String get awardFogWarHint;

  /// No description provided for @awardHighlands.
  ///
  /// In en, this message translates to:
  /// **'Peace in the highlands'**
  String get awardHighlands;

  /// No description provided for @awardHighlandsHint.
  ///
  /// In en, this message translates to:
  /// **'Completed all missions of “The Highlands”'**
  String get awardHighlandsHint;

  /// No description provided for @awardStormPetrel.
  ///
  /// In en, this message translates to:
  /// **'After the storm'**
  String get awardStormPetrel;

  /// No description provided for @awardStormPetrelHint.
  ///
  /// In en, this message translates to:
  /// **'Completed all missions of “Petrel”'**
  String get awardStormPetrelHint;

  /// No description provided for @awardAllScenarios.
  ///
  /// In en, this message translates to:
  /// **'In any situation'**
  String get awardAllScenarios;

  /// No description provided for @awardAllScenariosHint.
  ///
  /// In en, this message translates to:
  /// **'Completed all scenarios'**
  String get awardAllScenariosHint;

  /// No description provided for @awardHardMission.
  ///
  /// In en, this message translates to:
  /// **'Under pressure'**
  String get awardHardMission;

  /// No description provided for @awardHardMissionHint.
  ///
  /// In en, this message translates to:
  /// **'Completed a mission on “Hard”'**
  String get awardHardMissionHint;

  /// No description provided for @awardAllStars.
  ///
  /// In en, this message translates to:
  /// **'Starry sky'**
  String get awardAllStars;

  /// No description provided for @awardAllStarsHint.
  ///
  /// In en, this message translates to:
  /// **'Collected all stars of a campaign'**
  String get awardAllStarsHint;

  /// No description provided for @awardHardCampaign.
  ///
  /// In en, this message translates to:
  /// **'Iron will'**
  String get awardHardCampaign;

  /// No description provided for @awardHardCampaignHint.
  ///
  /// In en, this message translates to:
  /// **'Completed every mission of a campaign on “Hard”'**
  String get awardHardCampaignHint;

  /// No description provided for @awardsGames.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get awardsGames;

  /// No description provided for @mapHeading.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get mapHeading;

  /// No description provided for @mapRolled.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get mapRolled;

  /// No description provided for @mapOwn.
  ///
  /// In en, this message translates to:
  /// **'Your own map'**
  String get mapOwn;

  /// No description provided for @noOwnMaps.
  ///
  /// In en, this message translates to:
  /// **'You have no playable map of your own yet. Draw one under “Missions”, “My own”.'**
  String get noOwnMaps;

  /// No description provided for @mapTooFull.
  ///
  /// In en, this message translates to:
  /// **'This map is too crowded for online games: at most {cities} cities and {units} units, including cargo.'**
  String mapTooFull(int cities, int units);

  /// No description provided for @ownMapOnline.
  ///
  /// In en, this message translates to:
  /// **'You play the colour of player 1. Before the start, the others are told that you know the map already. They only see the names of cities they have found.'**
  String get ownMapOnline;

  /// No description provided for @ownMapVisible.
  ///
  /// In en, this message translates to:
  /// **'If the game is visible to everyone, the name of the map and your names for places are left out.'**
  String get ownMapVisible;

  /// No description provided for @drawnMap.
  ///
  /// In en, this message translates to:
  /// **'Map: {name}'**
  String drawnMap(String name);

  /// No description provided for @drawnBy.
  ///
  /// In en, this message translates to:
  /// **'{name} has drawn this map and knows it already.'**
  String drawnBy(String name);

  /// No description provided for @openDrawn.
  ///
  /// In en, this message translates to:
  /// **'Hand-drawn map: whoever created the game knows it already.'**
  String get openDrawn;

  /// No description provided for @playOnline.
  ///
  /// In en, this message translates to:
  /// **'Play online'**
  String get playOnline;

  /// No description provided for @asLink.
  ///
  /// In en, this message translates to:
  /// **'Link and QR code'**
  String get asLink;

  /// No description provided for @shareByLink.
  ///
  /// In en, this message translates to:
  /// **'Pass on by link'**
  String get shareByLink;

  /// No description provided for @publish.
  ///
  /// In en, this message translates to:
  /// **'Create link'**
  String get publish;

  /// No description provided for @publishHint.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is copied to the server, and you get a link and a QR code for it. Whoever has the link can look at it and take it over. There is no public list.'**
  String publishHint(String name);

  /// No description provided for @publishPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Put nothing personal into names and texts, as a link can be passed on. You can delete it at any time. If nobody opens it for a year, it disappears by itself.'**
  String get publishPrivacy;

  /// No description provided for @inviteText.
  ///
  /// In en, this message translates to:
  /// **'Play Fogfront with me: {link}'**
  String inviteText(String link);

  /// No description provided for @mapText.
  ///
  /// In en, this message translates to:
  /// **'Play this map in Fogfront: {link}'**
  String mapText(String link);

  /// No description provided for @shareLinkText.
  ///
  /// In en, this message translates to:
  /// **'“{name}” for Fogfront: {link}'**
  String shareLinkText(String name, String link);

  /// No description provided for @linkHint.
  ///
  /// In en, this message translates to:
  /// **'The link opens in the browser or in the app. It can also be imported under “My own”.'**
  String get linkHint;

  /// No description provided for @publishedOlder.
  ///
  /// In en, this message translates to:
  /// **'You have changed something since. The link still leads to the old version.'**
  String get publishedOlder;

  /// No description provided for @publishAgain.
  ///
  /// In en, this message translates to:
  /// **'Upload the new version'**
  String get publishAgain;

  /// No description provided for @publishedAgain.
  ///
  /// In en, this message translates to:
  /// **'The link now leads to the new version.'**
  String get publishedAgain;

  /// No description provided for @unpublish.
  ///
  /// In en, this message translates to:
  /// **'Delete link'**
  String get unpublish;

  /// No description provided for @unpublishQuestion.
  ///
  /// In en, this message translates to:
  /// **'The link will no longer work. Whoever has taken over the work keeps it, and so do you.'**
  String get unpublishQuestion;

  /// No description provided for @deleteLinkToo.
  ///
  /// In en, this message translates to:
  /// **'Its link is deleted as well.'**
  String get deleteLinkToo;

  /// No description provided for @deleteAnyway.
  ///
  /// In en, this message translates to:
  /// **'The link could not be deleted. Delete the work here anyway? Then you can no longer end the link. It disappears once nobody has opened it for a year.'**
  String get deleteAnyway;

  /// No description provided for @sharedWork.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get sharedWork;

  /// No description provided for @sharedWorkFrom.
  ///
  /// In en, this message translates to:
  /// **'Passed on through {server}'**
  String sharedWorkFrom(String server);

  /// No description provided for @takeWork.
  ///
  /// In en, this message translates to:
  /// **'Add to my own'**
  String get takeWork;

  /// No description provided for @workKnown.
  ///
  /// In en, this message translates to:
  /// **'You have exactly this already.'**
  String get workKnown;

  /// No description provided for @showOwn.
  ///
  /// In en, this message translates to:
  /// **'Show my own'**
  String get showOwn;

  /// No description provided for @workOther.
  ///
  /// In en, this message translates to:
  /// **'You already have another version of this: “{name}”. Replacing it loses your own changes to it.'**
  String workOther(String name);

  /// No description provided for @replaceWork.
  ///
  /// In en, this message translates to:
  /// **'Replace with this one'**
  String get replaceWork;

  /// No description provided for @keepBoth.
  ///
  /// In en, this message translates to:
  /// **'Keep both'**
  String get keepBoth;

  /// No description provided for @reportWork.
  ///
  /// In en, this message translates to:
  /// **'Report content'**
  String get reportWork;

  /// No description provided for @reportWorkQuestion.
  ///
  /// In en, this message translates to:
  /// **'Does it contain anything illegal or insulting? After your report nobody can open it until the operator of the server has checked it.'**
  String get reportWorkQuestion;

  /// No description provided for @reportNow.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportNow;

  /// No description provided for @reported.
  ///
  /// In en, this message translates to:
  /// **'Thank you. The content is blocked until it has been checked.'**
  String get reported;

  /// No description provided for @srvUnknownWork.
  ///
  /// In en, this message translates to:
  /// **'This link no longer exists.'**
  String get srvUnknownWork;

  /// No description provided for @srvBlocked.
  ///
  /// In en, this message translates to:
  /// **'This content was reported and is blocked until the operator has checked it.'**
  String get srvBlocked;

  /// No description provided for @createOnlineHint.
  ///
  /// In en, this message translates to:
  /// **'You get a code, a link and a QR code to invite others.'**
  String get createOnlineHint;

  /// No description provided for @wayOpenGames.
  ///
  /// In en, this message translates to:
  /// **'Join without an invitation, on the public server'**
  String get wayOpenGames;

  /// No description provided for @joinOnlineHint.
  ///
  /// In en, this message translates to:
  /// **'With the code or link you were given'**
  String get joinOnlineHint;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Invitations and maps from friends'**
  String get scanHint;

  /// No description provided for @settingsMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get settingsMap;

  /// No description provided for @settingsTurns.
  ///
  /// In en, this message translates to:
  /// **'Turns'**
  String get settingsTurns;

  /// No description provided for @settingsSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get settingsSound;

  /// No description provided for @settingsApp.
  ///
  /// In en, this message translates to:
  /// **'About the app'**
  String get settingsApp;

  /// No description provided for @autoCargoHint.
  ///
  /// In en, this message translates to:
  /// **'Only for this game'**
  String get autoCargoHint;

  /// No description provided for @severalUnits.
  ///
  /// In en, this message translates to:
  /// **'{count} × {unit}'**
  String severalUnits(int count, String unit);

  /// No description provided for @showEach.
  ///
  /// In en, this message translates to:
  /// **'Show each'**
  String get showEach;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show as one'**
  String get showLess;

  /// No description provided for @optionCapital.
  ///
  /// In en, this message translates to:
  /// **'Capital'**
  String get optionCapital;

  /// No description provided for @optionCapitalHint.
  ///
  /// In en, this message translates to:
  /// **'Whoever loses the city they began in is out. Troops inside defend it'**
  String get optionCapitalHint;

  /// No description provided for @optionHighGround.
  ///
  /// In en, this message translates to:
  /// **'High ground'**
  String get optionHighGround;

  /// No description provided for @optionHighGroundHint.
  ///
  /// In en, this message translates to:
  /// **'From hills and mountains, land units see one field further'**
  String get optionHighGroundHint;

  /// No description provided for @optionWoodland.
  ///
  /// In en, this message translates to:
  /// **'Hidden in the woods'**
  String get optionWoodland;

  /// No description provided for @optionWoodlandHint.
  ///
  /// In en, this message translates to:
  /// **'Land units in forests are only seen from right next to them'**
  String get optionWoodlandHint;

  /// No description provided for @manualCapitalText.
  ///
  /// In en, this message translates to:
  /// **'The city you begin in is your capital, marked by a golden star. If you lose it, you are out at once, no matter how much else you own. Your other cities become neutral and your units disappear. The same goes for your opponents.\n\nYou only learn where the capital of an opponent is once you have discovered the city.\n\nUnlike elsewhere, troops defend the capital they are in: armies, tanks and engineers. Attackers have to beat them one by one before they can take the city. So always leave a few armies there. Bombers and ships that fire at cities can weaken the garrison.\n\nA nuclear missile that wipes out a capital defeats its owner as well.'**
  String get manualCapitalText;

  /// No description provided for @manualHighGroundText.
  ///
  /// In en, this message translates to:
  /// **'Land units on hills and in mountains see one field further than usual. This includes guns and forts, but not troops on board a helicopter.\n\nThis makes high ground a good post: you notice opponents earlier, and guns behind it find their target.'**
  String get manualHighGroundText;

  /// No description provided for @manualWoodlandText.
  ///
  /// In en, this message translates to:
  /// **'Land units in forests are only noticed from right next to them. This goes for everybody: cities, aircraft, ships and troops. Forts and other buildings cannot be hidden.\n\nSo you can wait in the woods or sneak up unnoticed. But there may be somebody in any forest. If everything is visible from the start, the option has no effect.'**
  String get manualWoodlandText;

  /// No description provided for @capitalYours.
  ///
  /// In en, this message translates to:
  /// **'Your capital: if it falls, you are out. Troops inside defend it.'**
  String get capitalYours;

  /// No description provided for @capitalTheirs.
  ///
  /// In en, this message translates to:
  /// **'Capital: if it falls, the opponent is beaten. Beat the troops inside first.'**
  String get capitalTheirs;

  /// No description provided for @planIfEmpty.
  ///
  /// In en, this message translates to:
  /// **'without a garrison'**
  String get planIfEmpty;

  /// No description provided for @groundWideView.
  ///
  /// In en, this message translates to:
  /// **'Troops see one field further from here.'**
  String get groundWideView;

  /// No description provided for @groundHides.
  ///
  /// In en, this message translates to:
  /// **'Troops here are only seen from right next to them.'**
  String get groundHides;

  /// No description provided for @eliminatedCapital.
  ///
  /// In en, this message translates to:
  /// **'Your capital has fallen.'**
  String get eliminatedCapital;

  /// No description provided for @editorCapitalHint.
  ///
  /// In en, this message translates to:
  /// **'One per player. If none is set, the game picks the best city'**
  String get editorCapitalHint;

  /// No description provided for @skirmish.
  ///
  /// In en, this message translates to:
  /// **'Skirmish (trial)'**
  String get skirmish;

  /// No description provided for @skirmishAbout.
  ///
  /// In en, this message translates to:
  /// **'A short battle on land with rules of its own. This is a trial: only one battle is kept, and it does not count in the career.'**
  String get skirmishAbout;

  /// No description provided for @skirmishContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue · turn {n}'**
  String skirmishContinue(int n);

  /// No description provided for @skirmishSize.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get skirmishSize;

  /// No description provided for @skirmishSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get skirmishSmall;

  /// No description provided for @skirmishMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get skirmishMedium;

  /// No description provided for @skirmishFoe.
  ///
  /// In en, this message translates to:
  /// **'Opponent'**
  String get skirmishFoe;

  /// No description provided for @skirmishFog.
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get skirmishFog;

  /// No description provided for @skirmishFogHint.
  ///
  /// In en, this message translates to:
  /// **'You only see opponents within sight, and in the woods only from close by'**
  String get skirmishFogHint;

  /// No description provided for @skirmishStart.
  ///
  /// In en, this message translates to:
  /// **'Start the battle'**
  String get skirmishStart;

  /// No description provided for @skirmishReplace.
  ///
  /// In en, this message translates to:
  /// **'The saved battle will be lost.'**
  String get skirmishReplace;

  /// No description provided for @skirmishRules.
  ///
  /// In en, this message translates to:
  /// **'In short'**
  String get skirmishRules;

  /// No description provided for @skirmishRulesText.
  ///
  /// In en, this message translates to:
  /// **'**Goal:** Capture the enemy headquarters with the golden star, or destroy all troops.\n\n**Supplies:** Each of your cities, barracks and the headquarters bring 10 per turn. Use them to buy new troops in barracks. They move from the next turn on.\n\n**Moving:** Only across and up or down, one troop per field. First choose where to go, then what to do there. Moves that were carried out cannot be taken back.\n\n**Fighting:** Every troop has a strength from 1 to 10. Whoever is attacked and survives strikes back, but only with what is left. So attacking first is an advantage. What to expect is shown beforehand.\n\n**Cover:** Forests, hills, mountains and cities protect. Roads do not.\n\n**Long range:** Artillery and rocket launchers move or fire, never both in one turn. They hit nothing right next to them, but nobody strikes back.\n\n**Capturing:** Only armies and anti-tank troops. At full strength it takes two turns, damaged ones need longer. Whoever leaves starts over.\n\n**Repairs:** In your own cities, up to 2 strength come back each turn, for supplies. Two damaged troops of the same kind can be merged.\n\n**Trucks:** Carry one troop on foot and let it off next to them.'**
  String get skirmishRulesText;

  /// No description provided for @troopAntiTank.
  ///
  /// In en, this message translates to:
  /// **'Anti-tank troops'**
  String get troopAntiTank;

  /// No description provided for @troopScout.
  ///
  /// In en, this message translates to:
  /// **'Scout car'**
  String get troopScout;

  /// No description provided for @troopHeavyTank.
  ///
  /// In en, this message translates to:
  /// **'Heavy tank'**
  String get troopHeavyTank;

  /// No description provided for @troopRockets.
  ///
  /// In en, this message translates to:
  /// **'Rocket launcher'**
  String get troopRockets;

  /// No description provided for @troopArtillery.
  ///
  /// In en, this message translates to:
  /// **'Artillery'**
  String get troopArtillery;

  /// No description provided for @troopInfantryHint.
  ///
  /// In en, this message translates to:
  /// **'Captures cities. Weak against all armor'**
  String get troopInfantryHint;

  /// No description provided for @troopAntiTankHint.
  ///
  /// In en, this message translates to:
  /// **'Strong against tanks and vehicles, captures as well. Slow, but good in the mountains'**
  String get troopAntiTankHint;

  /// No description provided for @troopScoutHint.
  ///
  /// In en, this message translates to:
  /// **'Sees 5 fields far and is fast. Good against troops on foot'**
  String get troopScoutHint;

  /// No description provided for @troopTruckHint.
  ///
  /// In en, this message translates to:
  /// **'Takes a troop on foot to the front quickly. Does not fight'**
  String get troopTruckHint;

  /// No description provided for @troopTankHint.
  ///
  /// In en, this message translates to:
  /// **'Fast and versatile'**
  String get troopTankHint;

  /// No description provided for @troopHeavyTankHint.
  ///
  /// In en, this message translates to:
  /// **'Beats every normal tank, but is expensive'**
  String get troopHeavyTankHint;

  /// No description provided for @troopArtilleryHint.
  ///
  /// In en, this message translates to:
  /// **'Hits at 2 to 3 fields without being struck back. Needs protection'**
  String get troopArtilleryHint;

  /// No description provided for @troopRocketsHint.
  ///
  /// In en, this message translates to:
  /// **'Hits at 3 to 5 fields, very strong. Needs protection'**
  String get troopRocketsHint;

  /// No description provided for @skirmishFunds.
  ///
  /// In en, this message translates to:
  /// **'{n} supplies, {more} more per turn'**
  String skirmishFunds(int n, int more);

  /// No description provided for @skirmishBuy.
  ///
  /// In en, this message translates to:
  /// **'New troop'**
  String get skirmishBuy;

  /// No description provided for @skirmishStats.
  ///
  /// In en, this message translates to:
  /// **'Strength {n} · movement {speed} · sight {sight}'**
  String skirmishStats(int n, int speed, int sight);

  /// No description provided for @skirmishTaking.
  ///
  /// In en, this message translates to:
  /// **'Capturing: {n} of 20'**
  String skirmishTaking(int n);

  /// No description provided for @skirmishPassenger.
  ///
  /// In en, this message translates to:
  /// **'On board: {name}'**
  String skirmishPassenger(String name);

  /// No description provided for @skirmishCover.
  ///
  /// In en, this message translates to:
  /// **'Cover {n}'**
  String skirmishCover(int n);

  /// No description provided for @skirmishStay.
  ///
  /// In en, this message translates to:
  /// **'Stay here'**
  String get skirmishStay;

  /// No description provided for @skirmishTake.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get skirmishTake;

  /// No description provided for @skirmishBoard.
  ///
  /// In en, this message translates to:
  /// **'Get on'**
  String get skirmishBoard;

  /// No description provided for @skirmishMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get skirmishMerge;

  /// No description provided for @skirmishUnload.
  ///
  /// In en, this message translates to:
  /// **'Let off'**
  String get skirmishUnload;

  /// No description provided for @skirmishUnloadWhere.
  ///
  /// In en, this message translates to:
  /// **'Tap the field to let them off.'**
  String get skirmishUnloadWhere;

  /// No description provided for @skirmishAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get skirmishAttack;

  /// No description provided for @skirmishForecast.
  ///
  /// In en, this message translates to:
  /// **'{name}: strength from {before} to {after}'**
  String skirmishForecast(String name, int before, String after);

  /// No description provided for @skirmishYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get skirmishYou;

  /// No description provided for @skirmishNoReturn.
  ///
  /// In en, this message translates to:
  /// **'No return strike'**
  String get skirmishNoReturn;

  /// No description provided for @skirmishHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a troop or barracks.'**
  String get skirmishHint;

  /// No description provided for @skirmishMoveHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a bright field or an opponent marked in red.'**
  String get skirmishMoveHint;

  /// No description provided for @skirmishNext.
  ///
  /// In en, this message translates to:
  /// **'Next ({n})'**
  String skirmishNext(int n);

  /// No description provided for @skirmishTheirTurn.
  ///
  /// In en, this message translates to:
  /// **'The opponent is moving …'**
  String get skirmishTheirTurn;

  /// No description provided for @skirmishHandOver.
  ///
  /// In en, this message translates to:
  /// **'It is the turn of player {n}'**
  String skirmishHandOver(int n);

  /// No description provided for @skirmishAmbush.
  ///
  /// In en, this message translates to:
  /// **'Ambush! Somebody was hiding there.'**
  String get skirmishAmbush;

  /// No description provided for @skirmishGiveUpQuestion.
  ///
  /// In en, this message translates to:
  /// **'The battle will be lost.'**
  String get skirmishGiveUpQuestion;

  /// No description provided for @skirmishEndQuestion.
  ///
  /// In en, this message translates to:
  /// **'{n} troops can still move.'**
  String skirmishEndQuestion(int n);

  /// No description provided for @skirmishPlayerWon.
  ///
  /// In en, this message translates to:
  /// **'Player {n} has won'**
  String skirmishPlayerWon(int n);

  /// No description provided for @skirmishAgain.
  ///
  /// In en, this message translates to:
  /// **'New battle'**
  String get skirmishAgain;

  /// No description provided for @fieldPlain.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get fieldPlain;

  /// No description provided for @fieldRoad.
  ///
  /// In en, this message translates to:
  /// **'Road'**
  String get fieldRoad;

  /// No description provided for @fieldHills.
  ///
  /// In en, this message translates to:
  /// **'Hills'**
  String get fieldHills;

  /// No description provided for @fieldMountain.
  ///
  /// In en, this message translates to:
  /// **'Mountains'**
  String get fieldMountain;

  /// No description provided for @fieldWoods.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get fieldWoods;

  /// No description provided for @fieldCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get fieldCity;

  /// No description provided for @fieldBarracks.
  ///
  /// In en, this message translates to:
  /// **'Barracks'**
  String get fieldBarracks;

  /// No description provided for @fieldHeadquarters.
  ///
  /// In en, this message translates to:
  /// **'Headquarters'**
  String get fieldHeadquarters;

  /// No description provided for @fieldWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get fieldWater;

  /// No description provided for @skirmishWon.
  ///
  /// In en, this message translates to:
  /// **'Victory'**
  String get skirmishWon;

  /// No description provided for @skirmishGiveUp.
  ///
  /// In en, this message translates to:
  /// **'Give up'**
  String get skirmishGiveUp;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
