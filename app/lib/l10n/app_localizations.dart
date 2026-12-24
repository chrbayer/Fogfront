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
  /// **'Empire'**
  String get appTitle;

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get newGame;

  /// No description provided for @savedGames.
  ///
  /// In en, this message translates to:
  /// **'Saved games'**
  String get savedGames;

  /// No description provided for @noSavedGames.
  ///
  /// In en, this message translates to:
  /// **'No games yet.'**
  String get noSavedGames;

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

  /// No description provided for @deleteGame.
  ///
  /// In en, this message translates to:
  /// **'Delete game'**
  String get deleteGame;

  /// No description provided for @deleteGameQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this game for good?'**
  String get deleteGameQuestion;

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
  /// **'Changing the unit discards the progress so far.'**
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
  /// **'{n, plural, =1{1 fighter will} other{{n} fighters will}} crash without fuel.'**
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

  /// No description provided for @resignQuestion.
  ///
  /// In en, this message translates to:
  /// **'Give up? Your units disappear and your cities become neutral.'**
  String get resignQuestion;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get help;

  /// No description provided for @helpText.
  ///
  /// In en, this message translates to:
  /// **'Tap a field next to the unit to move or attack.\n\nTap a field further away to see the route, tap it again to go.\n\nTouch and hold a city or unit to open it.\n\nDrag to move the map, pinch to zoom.\n\n“Fast forward” ends the turn and keeps carrying out standing orders until something happens or a unit needs an order.\n\nArmies capture cities and are used up doing so. Fighters must land in a city or on a carrier in time.'**
  String get helpText;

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

  /// No description provided for @evBattleSeen.
  ///
  /// In en, this message translates to:
  /// **'Battle between {a} and {b}'**
  String evBattleSeen(String a, String b);

  /// No description provided for @evCityCaptured.
  ///
  /// In en, this message translates to:
  /// **'City captured'**
  String get evCityCaptured;

  /// No description provided for @evCityRepelled.
  ///
  /// In en, this message translates to:
  /// **'Attack on the city failed'**
  String get evCityRepelled;

  /// No description provided for @evCityLost.
  ///
  /// In en, this message translates to:
  /// **'City lost to {name}'**
  String evCityLost(String name);

  /// No description provided for @evCityHeld.
  ///
  /// In en, this message translates to:
  /// **'City held against {name}'**
  String evCityHeld(String name);

  /// No description provided for @evRaidUnit.
  ///
  /// In en, this message translates to:
  /// **'Air raid: unit in the city destroyed'**
  String get evRaidUnit;

  /// No description provided for @evRaidProduction.
  ///
  /// In en, this message translates to:
  /// **'Air raid: production set back'**
  String get evRaidProduction;

  /// No description provided for @evCitySeen.
  ///
  /// In en, this message translates to:
  /// **'{name} attacks a city'**
  String evCitySeen(String name);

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
  /// **'{unit} lost in the city'**
  String evLostCity(String unit);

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
  /// **'{unit}: nothing left to explore'**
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
  /// **'City discovered'**
  String get evDiscovered;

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
