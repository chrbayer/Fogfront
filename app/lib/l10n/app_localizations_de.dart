// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Fogfront';

  @override
  String get newGame => 'Neues Spiel';

  @override
  String turnN(int n) {
    return 'Zug $n';
  }

  @override
  String get finished => 'Beendet';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get loadFailed => 'Dieser Spielstand ist nicht lesbar.';

  @override
  String get saveFailed => 'Das Spiel konnte nicht gespeichert werden.';

  @override
  String get players => 'Spieler';

  @override
  String playerN(int n) {
    return 'Spieler $n';
  }

  @override
  String get mapSize => 'Kartengröße';

  @override
  String get sizeSmall => 'Klein';

  @override
  String get sizeMedium => 'Mittel';

  @override
  String get sizeLarge => 'Groß';

  @override
  String get landShare => 'Land';

  @override
  String get landLow => 'Inseln';

  @override
  String get landMedium => 'Gemischt';

  @override
  String get landHigh => 'Kontinente';

  @override
  String get startGame => 'Spiel starten';

  @override
  String get mapFailed =>
      'Keine passende Karte gefunden. Bitte noch einmal versuchen.';

  @override
  String get passDevice => 'Gib das Gerät an';

  @override
  String get startTurn => 'Zug beginnen';

  @override
  String get backToMenu => 'Hauptmenü';

  @override
  String gameWon(String name) {
    return '$name gewinnt';
  }

  @override
  String gameWonDetail(int n) {
    return 'Der Krieg war in Zug $n entschieden.';
  }

  @override
  String get showMap => 'Karte ansehen';

  @override
  String get army => 'Armee';

  @override
  String get fighter => 'Jäger';

  @override
  String get destroyer => 'Zerstörer';

  @override
  String get submarine => 'U-Boot';

  @override
  String get transport => 'Transporter';

  @override
  String get cruiser => 'Kreuzer';

  @override
  String get carrier => 'Träger';

  @override
  String get battleship => 'Schlachtschiff';

  @override
  String get city => 'Stadt';

  @override
  String get cities => 'Städte';

  @override
  String get neutralCity => 'Neutrale Stadt';

  @override
  String cityOf(String name) {
    return 'Stadt von $name';
  }

  @override
  String get nothing => 'Nichts';

  @override
  String get production => 'Produktion';

  @override
  String turnsLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'noch $n Züge',
      one: 'noch 1 Zug',
    );
    return '$_temp0';
  }

  @override
  String turns(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Züge',
      one: '1 Zug',
    );
    return '$_temp0';
  }

  @override
  String get progressWarning =>
      'Ein Wechsel verwirft den bisherigen Fortschritt. Bis zum Ende des Zuges kannst du ihn zurücknehmen.';

  @override
  String get rallyPoint => 'Sammelpunkt';

  @override
  String get setRallyPoint => 'Sammelpunkt setzen';

  @override
  String get clearRallyPoint => 'Sammelpunkt entfernen';

  @override
  String get unitsHere => 'Einheiten hier';

  @override
  String movesOf(int a, int b) {
    return 'Bewegung $a/$b';
  }

  @override
  String hpOf(int a, int b) {
    return 'Treffer $a/$b';
  }

  @override
  String fuelOf(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Züge',
      one: '1 Zug',
    );
    return 'Treibstoff für $_temp0';
  }

  @override
  String cargoOf(int a, int b) {
    return 'Ladung $a/$b';
  }

  @override
  String get orderSentry => 'Auf Wache';

  @override
  String get orderExplore => 'Erkundet';

  @override
  String get orderRefuels => 'Erkundet (tankt)';

  @override
  String get orderMoves => 'Erkundet (verlegt)';

  @override
  String get orderGoTo => 'Unterwegs';

  @override
  String get orderPatrol => 'Auf Patrouille';

  @override
  String get skip => 'Aussetzen';

  @override
  String get sentry => 'Wache';

  @override
  String get explore => 'Erkunden';

  @override
  String get patrol => 'Patrouille';

  @override
  String get disband => 'Auflösen';

  @override
  String get cancelOrder => 'Befehl aufheben';

  @override
  String get loadAll => 'Beladen';

  @override
  String get unloadAll => 'Ausladen';

  @override
  String get goAshore => 'An Land';

  @override
  String get disbandQuestion => 'Diese Einheit samt Ladung auflösen?';

  @override
  String get go => 'Los';

  @override
  String get open => 'Öffnen';

  @override
  String routeTurns(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Zügen',
      one: '1 Zug',
    );
    return 'Ankunft in $_temp0';
  }

  @override
  String get arrivesNow => 'Ankunft in diesem Zug';

  @override
  String get noRoute => 'Kein Weg dorthin';

  @override
  String get choosePatrol => 'Tippe auf den Endpunkt der Patrouille.';

  @override
  String get chooseRally => 'Tippe auf das Ziel für neue Einheiten.';

  @override
  String nextUnit(int n) {
    return 'Nächste ($n)';
  }

  @override
  String get endTurn => 'Zug beenden';

  @override
  String get endTurnQuestion => 'Zug wirklich beenden?';

  @override
  String warnUnits(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Einheiten haben',
      one: '1 Einheit hat',
    );
    return '$_temp0 noch keinen Befehl.';
  }

  @override
  String warnCities(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Städte bauen',
      one: '1 Stadt baut',
    );
    return '$_temp0 nichts.';
  }

  @override
  String warnFuel(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Einheiten stürzen',
      one: '1 Einheit stürzt',
    );
    return '$_temp0 ohne Treibstoff ab.';
  }

  @override
  String get fastForward => 'Vorspulen';

  @override
  String get fastForwardHint =>
      'Zug beenden und Dauerbefehle ausführen, bis etwas passiert';

  @override
  String yourTurnAgain(int n) {
    return 'Zug $n: Du bist gleich wieder dran.';
  }

  @override
  String evSkipped(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Züge',
      one: '1 Zug',
    );
    return '$_temp0 übersprungen';
  }

  @override
  String get sight => 'Sicht';

  @override
  String get sightFog => 'Nebel';

  @override
  String get sightMap => 'Karte bekannt';

  @override
  String get sightAll => 'Alles';

  @override
  String get sightFogHint =>
      'Du musst die Karte erst erkunden. So ist das Spiel gedacht.';

  @override
  String get sightMapHint =>
      'Land und Städte kennen alle von Anfang an. Einheiten und eroberte Städte siehst du nur in der Nähe.';

  @override
  String get sightAllHint =>
      'Alle sehen alles, außer U-Booten und dem Inneren fremder Städte.';

  @override
  String get skipIdle => 'Leere Züge überspringen';

  @override
  String get skipIdleHint =>
      'Solange ein Spieler keine Einheiten hat und alle seine Städte bauen';

  @override
  String get human => 'Mensch';

  @override
  String get computerEasy => 'Leicht';

  @override
  String get computerNormal => 'Normal';

  @override
  String get computerHard => 'Schwer';

  @override
  String get computerVeryHard => 'Sehr schwer';

  @override
  String get computerVeryHardHint =>
      '„Sehr schwer“ spielt wie „Schwer“, baut aber ein Fünftel schneller als du.';

  @override
  String computerN(int n) {
    return 'Computer $n';
  }

  @override
  String get needsHuman => 'Mindestens ein Mensch muss mitspielen.';

  @override
  String get computerThinking => 'Der Computer ist am Zug …';

  @override
  String get defeat => 'Niederlage';

  @override
  String defeatDetail(int n) {
    return 'In Zug $n ist kein menschlicher Spieler mehr übrig.';
  }

  @override
  String get report => 'Bericht';

  @override
  String get reportEmpty => 'Seit deinem letzten Zug ist nichts passiert.';

  @override
  String get close => 'Schließen';

  @override
  String get resign => 'Aufgeben';

  @override
  String get playOut => 'KI weiterspielen lassen';

  @override
  String get playOutHint =>
      'Die KI kann deine Seite auch übernehmen und zu Ende spielen. Danach siehst du im Zeitraffer, wie es ausgegangen wäre.';

  @override
  String get playOutOnline =>
      'Dein Gerät holt dafür den Spielstand vom Server. Das Ergebnis liegt danach unter „Gespeicherte Spiele“.';

  @override
  String get playingOut => 'Die KI spielt zu Ende …';

  @override
  String get playedOutWon => 'Die KI hätte noch gewonnen';

  @override
  String get playedOutOpen => 'Keine Entscheidung';

  @override
  String playedOutDetail(int from, int to) {
    return 'Du hast in Zug $from aufgegeben, die KI hat bis Zug $to weitergespielt.';
  }

  @override
  String playedOutSince(int n, String name) {
    return 'Ab Zug $n spielt die KI für $name.';
  }

  @override
  String get resignQuestion =>
      'Wirklich aufgeben? Deine Einheiten verschwinden, deine Städte werden neutral.';

  @override
  String get helpMap => 'Karte';

  @override
  String get helpMapText =>
      'Verschiebe die Karte mit einem Finger, zoome mit zweien.\n\nDie Übersichtskarte unten zeigt die ganze Karte. Tippe oder ziehe darauf, um den Ausschnitt zu verschieben. Bist du ganz unten rechts auf der Karte, wechselt sie auf die linke Seite.\n\nJede Stadt hat einen Namen. Er steht auf der Karte, im Bericht und in den Listen: „Armee bei Norhaven“ sagt dir, welche gemeint ist. Alle Spieler sehen dieselben Namen. In den Einstellungen kannst du sie auf der Karte ausblenden.\n\nDas kleine Zeichen unten rechts an einer Stadt zeigt, was sie gerade baut.\n\nHalte eine Stadt oder Einheit gedrückt, um sie zu öffnen. Hältst du ein leeres Feld gedrückt, legst du dort eine Sammelfläche an. In einer Sammelfläche öffnest du so ihre Verwaltung. Hältst du eine Einheit gedrückt und ziehst dann weiter, entsteht ein Rahmen, mit dem du mehrere wählst.\n\nHelle Felder erreicht die gewählte Einheit noch in diesem Zug.\n\nBlasse Einheiten sind nicht mehr in Sicht. Kam eine nur vorbei, zeigen Punkte ihren Weg bis dorthin, wo du sie zuletzt gesehen hast. Im Bericht steht sie als „Vorbeigekommen“, und ein Tipp darauf führt zu dieser Stelle. Nach deinem Zug verschwindet sie wieder.\n\nZu Beginn deines Zuges siehst du kurz, wie sich die Gegner in deiner Sicht bewegt haben, danach die Kämpfe. Ein Tipp überspringt das, und in den Einstellungen kannst du es abschalten.\n\nRauch und Wracks zeigen, wo du in den letzten drei Zügen einen Kampf gesehen hast. Eine eigene Stadt ist umso größer gezeichnet, je besser sie arbeitet. Rauch und das bewegte Wasser kannst du unter „Einstellungen“ abschalten.';

  @override
  String get helpOrders => 'Ziehen und Befehle';

  @override
  String get helpOrdersText =>
      'Tippe auf ein Feld neben der Einheit, um zu ziehen oder anzugreifen.\n\nTippe auf ein entferntes Feld, um den Weg zu sehen, und noch einmal oder auf „Los“, um loszugehen. „Abbrechen“ verwirft den Plan, danach kannst du eine andere Einheit antippen. Genauso planst du Patrouillen, Straßen und Sammelpunkte.\n\nDas Kreuz neben der Einheit oder ein Tipp auf sie selbst wählt sie ab. Sie wartet weiter, und du kannst in Ruhe Städte und andere Einheiten antippen. Hast du eine Einheit selbst ausgewählt, springt die App nach ihrem Befehl nicht zur nächsten.\n\nStehen in einer Stadt oder auf einem Schiff eigene Einheiten, kannst du sie nach dem ersten Tipp unten direkt auswählen.\n\nIst die Karte stark verkleinert, fragt die App auch vor einem Schritt auf das Nachbarfeld nach.\n\nDas Kästchen-Symbol rechts neben den Befehlen zeigt alle auf einmal.\n\n„Nächste“ führt reihum zu allen Einheiten ohne Befehl und danach zu Städten, die nichts bauen. Wartet nur noch die aktive Einheit, wählt der Knopf sie ab und beim nächsten Mal wieder aus.\n\nMehreren Einheiten gibst du mit „Mehrere wählen“ gemeinsam einen Befehl: Tippe sie an oder ziehe einen Rahmen um sie. Der Rahmen nimmt nur, wer ohne Befehl ist oder auf Wache steht. „Losschicken“ gibt allen zusammen ein Ziel, und jede bekommt dort ihr eigenes Feld. In der Einheitenliste geht das mit „Mehrere“ genauso.\n\nDer Helm oben öffnet die Liste aller Einheiten. Ein Tipp wählt eine aus, auch wenn sie gerade einen Befehl ausführt. Gleiche Einheiten am selben Ort stehen in einer Zeile, ein Tipp klappt sie auf.\n\nIn den Einstellungen der Partie legst du fest, ob Transporter von selbst be- und entladen.\n\n„Vorspulen“ beendet den Zug und führt Dauerbefehle weiter aus, bis etwas passiert oder eine Einheit einen Befehl braucht. Kannst du in dem Zug nichts mehr ausrichten, zum Beispiel weil eine Armee angekommen ist und keine Bewegung mehr hat, bist du erst im nächsten wieder dran, dann mit voller Bewegung.\n\n„Zur Sammelfläche“ schickt eine Einheit zu den anderen, sobald du eine Sammelfläche angelegt hast.\n\n„Heimkehren“ schickt Schiffe zur nächsten eigenen Stadt. „Auf Ladung warten“ lässt ein Schiff Einheiten ohne Befehl aufnehmen, die neben ihm stehen, bis es voll ist.\n\n„Erkunden“ schickt eine Einheit selbst auf die Suche. Erkunden mehrere Einheiten, teilen sie sich auf und suchen in verschiedenen Richtungen.';

  @override
  String get helpShips => 'Schiffe';

  @override
  String get helpShipsText =>
      'Transporter nehmen beim Auslaufen Armeen ohne Befehl mit und setzen sie in eigenen Städten ab. Vor einer Küste schickt „Ausladen“ die Armeen nacheinander an Land.\n\n„Geleitschutz“ lässt ein Schiff einem anderen folgen. Taucht neben einem der beiden ein Gegner auf, hält das Geleitschiff an. Steht der Gegner direkt daneben, siehst du die Gewinnchance und kannst sofort angreifen. Am Ende des Zuges geht es von selbst zurück ins Geleit, auch wenn du es selbst bewegt hast. Schickst du es in einen Hafen, bleibt es dort. Ein anderer Befehl oder „Geleit beenden“ hebt den Geleitschutz auf.\n\nHalb zerstörte Schiffe fahren nur noch 1 Feld pro Zug, bis sie in einer Stadt repariert sind. Transporter sind im Kampf schwach. Kreuzer und Schlachtschiffe können Armeen an der Küste beschießen.';

  @override
  String get helpFighters => 'Jäger';

  @override
  String get helpFightersText =>
      'Jäger müssen rechtzeitig in einer Stadt oder auf einem Träger landen.\n\nDer gelbe Rahmen zeigt, wie weit sie kommen und danach noch landen können. Der rot gestrichelte zeigt, wie weit der Treibstoff ohne Rückflug reicht. Von dunklen Feldern gibt es keinen Weg zurück.\n\nEin Flug über den gelben Rahmen hinaus hält am letzten Punkt zur Umkehr an. Wählst du das Ziel dort noch einmal, fliegt der Jäger ohne Rückweg weiter.\n\nBeginnt eine Patrouille in einer Stadt, tankt der Jäger dort nach jeder Runde.\n\nAuch über dem Wasser sind Jäger nicht sicher, wenn direkt daneben an Land feindliche Truppen stehen.\n\nEin Jäger neben einer feindlichen Stadt sieht, was sie baut.\n\nJäger können Städte bombardieren, aber nicht erobern.';

  @override
  String get hints => 'Hinweise';

  @override
  String get hintsOff => 'Keine Hinweise';

  @override
  String get gotIt => 'Verstanden';

  @override
  String get lessonProduction =>
      'Das ist deine erste Stadt. Tippe sie an und wähle, was sie bauen soll. Für den Anfang ist eine Armee am besten.';

  @override
  String get lessonEndTurn =>
      'Die Stadt baut jetzt. Tippe auf „Zug beenden“. Runden, in denen du nichts tun kannst, werden übersprungen.';

  @override
  String get lessonMove =>
      'Deine Einheit wartet auf dich. Tippe auf ein Feld daneben, um zu ziehen.';

  @override
  String get lessonJourney =>
      'Weite Wege gehen einfacher: Tippe auf ein entferntes Feld und dann auf „Los“.';

  @override
  String get lessonCapture =>
      'Eine freie Stadt! Stell eine Armee daneben und tippe auf die Stadt. Die Zahl zeigt die Chance. Die Armee wird dabei in jedem Fall verbraucht.';

  @override
  String get lessonFailed =>
      'Diesmal hat die Stadt standgehalten. Das gehört dazu: Schick einfach die nächste Armee, am besten gleich mehrere.';

  @override
  String get lessonCaptured =>
      'Die Stadt gehört dir! Tippe sie an und lass sie auch etwas bauen. Mehr Städte bedeuten mehr Einheiten.';

  @override
  String get lessonNext =>
      'Mehrere Einheiten warten. „Nächste“ führt dich von einer zur anderen. „Wache“ lässt eine Einheit stehen, ohne jeden Zug zu fragen.';

  @override
  String get lessonFastForward =>
      'Alle sind beschäftigt. „Vorspulen“ lässt die Runden laufen, bis etwas passiert oder jemand einen Befehl braucht.';

  @override
  String get lessonSail =>
      'Ein Transporter nimmt beim Auslaufen Armeen aus der Stadt mit, die keinen Befehl haben. Schick ihn an eine fremde Küste.';

  @override
  String get lessonLand =>
      'Land in Sicht! „Ausladen“ schickt die Armeen nacheinander von Bord. Tippe für jede auf ein Landfeld.';

  @override
  String get lessonFighter =>
      'Jäger sind schnell, müssen aber rechtzeitig in einer Stadt oder auf einem Träger landen. Von dunklen Feldern kommen sie nicht mehr zurück.';

  @override
  String get lessonEnemy =>
      'Ein Gegner! Steht deine Einheit daneben, zeigt die Karte ihre Siegchance. Ein Tipp greift an.';

  @override
  String get lessonDamaged =>
      'Dieses Schiff ist beschädigt. In einer eigenen Stadt wird es repariert. „Heimkehren“ bringt es zur nächsten.';

  @override
  String get lessonUnits =>
      'Deine Truppe wächst. Der Helm oben öffnet eine Liste aller Einheiten und zeigt, was jede gerade tut.';

  @override
  String seenInTurn(String unit, String name, int n) {
    return '$unit von $name, gesehen in Zug $n';
  }

  @override
  String evAttackWon(String a, String b, String name) {
    return 'Angriff gewonnen: $a gegen $b ($name)';
  }

  @override
  String evAttackLost(String a, String b, String name) {
    return 'Angriff verloren: $a gegen $b ($name)';
  }

  @override
  String evDefenseWon(String a, String b, String name) {
    return 'Abgewehrt: $a gegen $b ($name)';
  }

  @override
  String evDefenseLost(String a, String b, String name) {
    return 'Einheit verloren: $a gegen $b ($name)';
  }

  @override
  String evUnharmed(String unit) {
    return '$unit unbeschädigt';
  }

  @override
  String evNotHit(String unit, int a, int b) {
    return '$unit nicht getroffen: weiterhin $a von $b Trefferpunkten';
  }

  @override
  String evDamaged(String unit, int a, int b) {
    return '$unit beschädigt: noch $a von $b Trefferpunkten';
  }

  @override
  String evBattleSeen(String a, String b) {
    return 'Kampf zwischen $a und $b';
  }

  @override
  String evCityCaptured(String city) {
    return '$city erobert';
  }

  @override
  String evCityRepelled(String city) {
    return 'Angriff auf $city gescheitert';
  }

  @override
  String evCityLost(String city, String name) {
    return '$city an $name verloren';
  }

  @override
  String evCityHeld(String city, String name) {
    return '$city gegen $name gehalten';
  }

  @override
  String evRaidUnit(String city) {
    return 'Luftangriff auf $city: Einheit zerstört';
  }

  @override
  String evRaidProduction(String city) {
    return 'Luftangriff auf $city: Produktion zurückgeworfen';
  }

  @override
  String evCitySeen(String name, String city) {
    return '$name greift $city an';
  }

  @override
  String evBuilt(String unit) {
    return 'Gebaut: $unit';
  }

  @override
  String evLostFuel(String unit) {
    return '$unit ohne Treibstoff abgestürzt';
  }

  @override
  String evLostSpace(String unit) {
    return '$unit fand keinen Landeplatz';
  }

  @override
  String evLostShip(String unit) {
    return '$unit mit dem Schiff gesunken';
  }

  @override
  String evLostCity(String unit, String city) {
    return '$unit in $city verloren';
  }

  @override
  String evHaltEnemy(String unit) {
    return '$unit hält an: Gegner in Sicht';
  }

  @override
  String evHaltRoute(String unit) {
    return '$unit hält an: kein Weg';
  }

  @override
  String evHaltExplored(String unit) {
    return '$unit: in Reichweite ist nichts mehr zu erkunden';
  }

  @override
  String evHaltFuel(String unit) {
    return '$unit hält an: Treibstoff reicht gerade für den Rückweg';
  }

  @override
  String evSighted(String unit, String name) {
    return 'Gesichtet: $unit ($name)';
  }

  @override
  String evDiscovered(String city) {
    return 'Stadt entdeckt: $city';
  }

  @override
  String evEliminated(String name) {
    return '$name ist ausgeschieden';
  }

  @override
  String get errNoMoves => 'Diese Einheit kann nicht mehr ziehen.';

  @override
  String get errImpassable => 'Dorthin kann diese Einheit nicht.';

  @override
  String get errOccupied => 'Dort steht schon eine Einheit.';

  @override
  String get errCannotAttack => 'Das kann diese Einheit nicht angreifen.';

  @override
  String get errOther => 'Das geht nicht.';

  @override
  String get unit => 'Einheit';

  @override
  String get online => 'Online';

  @override
  String get createOnline => 'Online-Partie erstellen';

  @override
  String get joinOnline => 'Online-Partie beitreten';

  @override
  String get server => 'Server';

  @override
  String get serverInvalid => 'Bitte eine Serveradresse eingeben.';

  @override
  String get serverPassword => 'Serverpasswort';

  @override
  String get codeOrLink => 'Code oder Link';

  @override
  String get codeInvalid => 'Das ist kein gültiger Code oder Link.';

  @override
  String get join => 'Beitreten';

  @override
  String get scan => 'QR-Code scannen';

  @override
  String get scanPrompt => 'QR-Code der Partie scannen';

  @override
  String get scanInvalid => 'Dieser QR-Code gehört zu keiner Partie.';

  @override
  String get openInApp => 'In der App öffnen';

  @override
  String get seatOpen => 'Freier Platz';

  @override
  String get timeForTurn => 'Zeit pro Zug';

  @override
  String get limitHint =>
      'Wer die Zeit dreimal hintereinander verpasst, wird vom Computer vertreten, bis er zurückkommt.';

  @override
  String get limitNone => 'Ohne Frist';

  @override
  String limitDays(int n) {
    return '$n Tage';
  }

  @override
  String limitHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Stunden',
      one: '1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String limitMinutes(int n) {
    return '$n Minuten';
  }

  @override
  String leftDays(int n) {
    return 'noch $n Tage';
  }

  @override
  String leftHours(int n) {
    return 'noch $n Std.';
  }

  @override
  String leftMinutes(int n) {
    return 'noch $n Min.';
  }

  @override
  String get createGame => 'Partie erstellen';

  @override
  String get waitingForPlayers => 'Warten auf Mitspieler';

  @override
  String get gameCode => 'Code';

  @override
  String get inviteHint =>
      'Schick den anderen den Code oder den Link. Sind alle da, geht es von selbst los.';

  @override
  String get copied => 'Kopiert.';

  @override
  String get startNow => 'Jetzt starten';

  @override
  String get startNowHint => 'Freie Plätze übernimmt der Computer.';

  @override
  String get leaveGame => 'Partie verlassen';

  @override
  String get leaveCreatorQuestion => 'Die Partie wird für alle gelöscht.';

  @override
  String get leaveQuestion => 'Dein Platz wird wieder frei.';

  @override
  String get connecting => 'Verbindung wird aufgebaut …';

  @override
  String get connectionLost => 'Verbindung unterbrochen, neuer Versuch läuft …';

  @override
  String get reconnect => 'Hier weiterspielen';

  @override
  String get retry => 'Noch einmal versuchen';

  @override
  String get unreachable => 'Der Server ist nicht erreichbar.';

  @override
  String get statusYourTurn => 'Du bist dran';

  @override
  String statusTurnOf(String name) {
    return '$name ist dran';
  }

  @override
  String get statusLobby => 'Wartet auf Mitspieler';

  @override
  String get remove => 'Entfernen';

  @override
  String get alerts => 'Über Online-Partien benachrichtigen';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get computerForYou => 'Der Computer spielt für dich.';

  @override
  String get takeOver => 'Selbst weiterspielen';

  @override
  String get eliminatedDetail => 'Du hast keine Städte und Einheiten mehr.';

  @override
  String get seatYou => 'Du';

  @override
  String get seatConnected => 'Verbunden';

  @override
  String get seatOffline => 'Nicht verbunden';

  @override
  String get seatAway => 'Vom Computer vertreten';

  @override
  String seatMissed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Züge',
      one: '1 Zug',
    );
    return '$_temp0 versäumt';
  }

  @override
  String get otherDevice => 'Auf anderem Gerät weiterspielen';

  @override
  String get newTicket => 'Neues Ticket';

  @override
  String newTicketQuestion(String name) {
    return 'Das alte Ticket von $name gilt dann nicht mehr. Alle Mitspieler sehen, dass du ein neues ausgegeben hast.';
  }

  @override
  String noticeNewTicket(String name) {
    return 'Neues Ticket ausgegeben für $name';
  }

  @override
  String noticeMissed(String name) {
    return 'Zeit abgelaufen: $name';
  }

  @override
  String noticeAway(String name) {
    return 'Der Computer vertritt jetzt $name';
  }

  @override
  String noticeReturned(String name) {
    return 'Wieder da: $name';
  }

  @override
  String get srvVersion =>
      'App und Server haben unterschiedliche Versionen. Bitte aktualisieren.';

  @override
  String get srvPassword =>
      'Dieser Server verlangt zum Erstellen ein Passwort. Bitte prüfe deine Eingabe.';

  @override
  String get srvUnknownCode => 'Zu diesem Code wartet keine Partie.';

  @override
  String get srvUnknownTicket => 'Dieses Ticket gilt nicht mehr.';

  @override
  String get srvTooLate => 'Dafür ist es zu spät, die Partie läuft schon.';

  @override
  String get srvFull => 'Auf diesem Server laufen schon zu viele Partien.';

  @override
  String get srvTooMany => 'Zu viele Versuche. Bitte warte ein paar Minuten.';

  @override
  String get srvReplaced => 'Du spielst inzwischen auf einem anderen Gerät.';

  @override
  String get srvOther => 'Der Server konnte das nicht ausführen.';

  @override
  String get seatOut => 'Ausgeschieden';

  @override
  String get sound => 'Töne';

  @override
  String get autoCargo => 'Transporter automatisch be- und entladen';

  @override
  String get repeatBuild => 'Serienbau, geht schneller';

  @override
  String evLostOverboard(String unit) {
    return '$unit über Bord: Schiff beschädigt';
  }

  @override
  String willBoard(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Beim Auslaufen steigen $n Armeen zu',
      one: 'Beim Auslaufen steigt 1 Armee zu',
    );
    return '$_temp0';
  }

  @override
  String evRepaired(String unit) {
    return '$unit ist voll repariert';
  }

  @override
  String get goAboard => 'An Bord';

  @override
  String get onBoard => 'An Bord';

  @override
  String get show => 'Anzeigen';

  @override
  String get rallySet => 'Neue Einheiten gehen jetzt dorthin.';

  @override
  String get orderHome => 'Auf Heimweg';

  @override
  String get orderLoading => 'Wartet auf Ladung';

  @override
  String get goHome => 'Heimkehren';

  @override
  String get waitForCargo => 'Auf Ladung warten';

  @override
  String evLoaded(String unit) {
    return '$unit ist voll beladen';
  }

  @override
  String get airRoute => 'Flugroute';

  @override
  String get airRouteHint =>
      'Flugzeuge, die hier gebaut werden oder landen, fliegen von selbst weiter. Wer bleiben soll, bekommt den Befehl „Wache“.';

  @override
  String get setAirRoute => 'Flugroute setzen';

  @override
  String get clearAirRoute => 'Flugroute entfernen';

  @override
  String chooseAirRoute(int n) {
    return 'Tippe auf eine eigene Stadt, höchstens $n Felder entfernt.';
  }

  @override
  String get airRouteSet => 'Jäger fliegen jetzt von selbst dorthin.';

  @override
  String get errOutOfRange => 'Das ist zu weit für einen Jäger.';

  @override
  String scouted(String what, int n) {
    return 'Baut: $what (gesehen in Zug $n)';
  }

  @override
  String get efficiency => 'Effizienz';

  @override
  String get efficiencyEven => 'Alle gleich stark';

  @override
  String get efficiencyHint =>
      '50 % ist normal. Bei 100 % Produktion baut ein Spieler doppelt so schnell, bei 25 % halb so schnell. Beim Kampf zählt das Verhältnis: Wer doppelt so viel hat wie der Gegner, trifft doppelt so oft.';

  @override
  String get combat => 'Kampf';

  @override
  String efficiencyOf(int production, int combat) {
    return 'Produktion $production %, Kampf $combat %';
  }

  @override
  String evHaltCity(String unit) {
    return '$unit hält an: Stadt entdeckt';
  }

  @override
  String get units => 'Einheiten';

  @override
  String get unitsIdle => 'Ohne Befehl';

  @override
  String get unitsResting => 'Auf Posten';

  @override
  String get unitsNone => 'Du hast noch keine Einheiten.';

  @override
  String get settings => 'Einstellungen';

  @override
  String get showOverview => 'Übersichtskarte';

  @override
  String get showOverviewHint =>
      'Zeigt unten die ganze Karte. Ein Tipp darauf springt dorthin.';

  @override
  String get showReach => 'Reichweite';

  @override
  String get showReachHint =>
      'Hell: in diesem Zug erreichbar. Dunkel: Von dort kommt der Jäger nicht mehr zurück. Gelbe Linie: so weit kann er noch fliegen und zurückkehren.';

  @override
  String get showSigns => 'Spieler leichter unterscheiden';

  @override
  String get showSignsHint =>
      'Zeichen und kräftige Farben, auch bei Farbfehlsichtigkeit gut zu erkennen';

  @override
  String get sortByTime => 'Bald fertig';

  @override
  String get sortByType => 'Nach Art';

  @override
  String get chooseSeveral => 'Mehrere';

  @override
  String get chooseAll => 'Alle';

  @override
  String changeProduction(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Städte umstellen',
      one: '1 Stadt umstellen',
      zero: 'Produktion ändern',
    );
    return '$_temp0';
  }

  @override
  String get coastal => 'am Meer';

  @override
  String get shipsNeedCoast =>
      'Schiffe gibt es nur zur Wahl, wenn alle gewählten Städte am Meer liegen.';

  @override
  String get reportImportant => 'Wichtig';

  @override
  String get reportHalted => 'Angehalten';

  @override
  String get reportSeen => 'Gesehen';

  @override
  String get reportBuilt => 'Gebaut';

  @override
  String evBuiltMany(int n, String unit) {
    return 'Gebaut: $n × $unit';
  }

  @override
  String get music => 'Musik';

  @override
  String get ambience => 'Wellen und Wind';

  @override
  String get ambienceHint =>
      'Leise im Hintergrund, passend zum Kartenausschnitt, auch im Karteneditor';

  @override
  String get musicHint =>
      'Vor und zwischen den Partien, in der Anleitung leiser';

  @override
  String get vibration => 'Vibration';

  @override
  String get vibrationHint =>
      'Bei Kämpfen, Verlusten und wenn dein Zug beginnt';

  @override
  String get restore => 'Sicherung einlesen';

  @override
  String get review => 'Rückblick';

  @override
  String get losses => 'Verluste';

  @override
  String get play => 'Abspielen';

  @override
  String get pause => 'Anhalten';

  @override
  String reviewSince(int n) {
    return 'Aufgezeichnet seit Zug $n';
  }

  @override
  String get messages => 'Nachrichten';

  @override
  String get messagesHint => 'Kurze Grüße an die anderen';

  @override
  String saidBy(String name, String text) {
    return '$name: „$text“';
  }

  @override
  String get phraseHello => 'Hallo zusammen!';

  @override
  String get phraseGoodMove => 'Guter Zug!';

  @override
  String get phraseOuch => 'Autsch!';

  @override
  String get phraseThanks => 'Danke!';

  @override
  String get phraseSorry => 'Tut mir leid.';

  @override
  String get phraseComeOn => 'Weiter geht’s!';

  @override
  String get phraseSoon => 'Bin gleich wieder da.';

  @override
  String get phraseTomorrow => 'Bin erst morgen wieder da.';

  @override
  String get phraseGoodGame => 'Gutes Spiel!';

  @override
  String get showOdds => 'Siegchancen anzeigen';

  @override
  String get replayFights => 'Kämpfe ansehen';

  @override
  String get replaySkip => 'Tippen zum Beenden';

  @override
  String get escort => 'Geleitschutz';

  @override
  String get orderEscort => 'Im Geleit';

  @override
  String get chooseEscorted =>
      'Tippe auf das Schiff, das begleitet werden soll.';

  @override
  String evHaltEscort(String unit) {
    return '$unit: begleitetes Schiff ist nicht mehr da';
  }

  @override
  String evSurrender(String name) {
    return '$name bietet die Kapitulation an';
  }

  @override
  String get surrenderTitle => 'Kapitulation';

  @override
  String surrenderText(String name) {
    return '$name sieht keine Chance mehr und will aufgeben. Nimmst du an, hast du gewonnen.';
  }

  @override
  String get surrenderAccept => 'Annehmen';

  @override
  String get surrenderRefuse => 'Weiterkämpfen';

  @override
  String percentOf(int n) {
    return '$n %';
  }

  @override
  String get guideBuildTime => 'Bauzeit';

  @override
  String get guideMoves => 'Bewegung pro Zug';

  @override
  String guideFields(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Felder',
      one: '1 Feld',
    );
    return '$_temp0';
  }

  @override
  String get guideHits => 'Trefferpunkte';

  @override
  String get guideDamage => 'Schaden pro Treffer';

  @override
  String get guideFuel => 'Treibstoff';

  @override
  String get guideCargo => 'Trägt';

  @override
  String get guideChances => 'Siegchancen';

  @override
  String get guideChancesHint =>
      'Beide unbeschädigt und mit gleicher Kampfeffizienz. Ein Strich heißt: kein Angriff möglich.';

  @override
  String get guideAttacking => 'greift an';

  @override
  String get guideDefending => 'wehrt ab';

  @override
  String get guideArmy =>
      'Erobert als einzige Einheit Städte und wird dabei immer verbraucht. Kann U-Boote nicht angreifen. Gegen Beschuss von Kreuzern und Schlachtschiffen verteidigt sie sich nur halb so gut. Greift von Land aus auch Schiffe und Flugzeuge über dem Wasser an, von Bord aus nur Ziele an Land.';

  @override
  String get guideFighter =>
      'Fliegt über Land und Meer und muss rechtzeitig in einer eigenen Stadt oder auf einem Träger landen. Bombardiert feindliche Städte und sieht daneben, was sie bauen.';

  @override
  String get guideDestroyer =>
      'Das schnellste Schiff. Sieht U-Boote und eignet sich gut als Geleitschutz. Kann keine Armeen an Land angreifen.';

  @override
  String get guideSubmarine =>
      'Nur Städte, Zerstörer, Kreuzer und andere U-Boote sehen es. Selbst bemerkt es keine Flugzeuge. Trifft hart, verteidigt sich aber nur halb so gut. Kann keine Armeen an Land angreifen.';

  @override
  String get guideTransport =>
      'Bringt Armeen übers Meer. Kämpft nur mit halber Stärke und verliert mit jedem Schaden Platz. Sinkt es, geht die Ladung mit unter.';

  @override
  String get guideCruiser =>
      'Beschießt Armeen, die an der Küste neben ihm stehen, und sieht U-Boote.';

  @override
  String get guideCarrier =>
      'Schwimmender Landeplatz für Jäger. Greift nur mit halber Stärke an und verliert mit jedem Schaden Platz. Kann keine Armeen an Land angreifen.';

  @override
  String get guideBattleship =>
      'Das stärkste Schiff. Beschießt Armeen, die an der Küste neben ihm stehen. Sieht keine U-Boote.';

  @override
  String get manual => 'Anleitung';

  @override
  String get rules => 'Regeln';

  @override
  String get rulesBasic => 'Basis';

  @override
  String get rulesOriginal => 'Original';

  @override
  String get rulesBasicHint =>
      'Fünf Einheiten, und alles ist von Anfang an zu sehen. Gut zum Kennenlernen.';

  @override
  String get rulesOriginalHint =>
      'Die klassischen Regeln mit Jägern, U-Booten und Trägern. Die Karte musst du erst erkunden.';

  @override
  String get manualGoal => 'Ziel und Ablauf';

  @override
  String get manualGoalText =>
      'Es gewinnt, wer als Letzter noch Städte hat oder erobern kann.\n\nJeder beginnt mit einer Stadt an der Küste. Alle anderen Städte sind frei. Wer eine erobert, kann auch dort bauen.\n\nDie Spieler ziehen nacheinander. In deinem Zug bewegst du deine Einheiten, greifst an und legst fest, was deine Städte bauen. „Zug beenden“ gibt weiter.\n\nIst der letzte Computergegner geschlagen, bietet er dir die Kapitulation an. Du kannst sie ablehnen und zu Ende spielen.';

  @override
  String get manualCities => 'Städte';

  @override
  String get manualCitiesText =>
      'Jede Stadt baut immer nur eine Art von Einheit, eine nach der anderen. Tippe auf die Stadt, um das zu ändern.\n\nWechselst du mitten im Bau, beginnt das Neue von vorn. Kehrst du gleich zum Alten zurück, ist dessen Fortschritt noch da.\n\nSchiffe bauen nur Städte an der Küste. Dort werden beschädigte Schiffe auch repariert: 1 Trefferpunkt pro Zug, solange sie sich nicht bewegen.\n\nEin Sammelpunkt schickt neue Einheiten einer Stadt von selbst auf ein bestimmtes Feld.\n\nMit Sammelflächen geht das für alle Städte zugleich. Halte ein leeres Feld gedrückt, um dort eine anzulegen, oder tippe oben auf das gestrichelte Quadrat. Dort siehst du auch alle Sammelflächen auf einmal. Ziehst du gleich weiter, wird sie größer. Bis zum Speichern kannst du sie am Rand größer und kleiner ziehen und in der Mitte verschieben. Es gehen auch mehrere auf verschiedenen Kontinenten. Jede neue Einheit geht zur nächsten Fläche, die sie erreichen kann und die noch Platz hat, und wartet dort auf Wache. Armeen nutzen die Landfelder, Schiffe das Wasser. Eine Fläche an der Küste kannst du auf „Nur Land“ oder „Nur Wasser“ beschränken. Flugzeuge bleiben in der Stadt. Ist nirgends Platz, fragt die Einheit wie sonst nach einem Befehl.\n\nHalte ein Feld der Sammelfläche gedrückt, um zu sehen, wer da ist, und um sie zu ändern. „Losschicken“ gibt allen zusammen ein Ziel, „Wecken“ lässt sie nacheinander nach Befehlen fragen, „Alle auf Wache“ macht das Gegenteil. Willst du zum Beispiel erst mit sechs Armeen angreifen, stelle „Bescheid geben“ auf 6: Sobald die sechste ankommt, steht es im Bericht, und das Vorspulen hält an. Landeinheiten und Schiffe zählen getrennt.\n\nWillst du bei einer Stadt selbst entscheiden, stelle dort „Neue Einheiten“ auf „Jedes Mal fragen“. Dann warten sie in der Stadt auf deinen Befehl. Ein eigener Sammelpunkt der Stadt geht vor.\n\nIn einer Stadt ist Platz für beliebig viele Einheiten. Sie helfen aber nicht bei der Verteidigung, und fällt die Stadt, sind sie verloren.\n\nDas Städtesymbol oben öffnet die Liste aller Städte. Dort kannst du auch mehrere auf einmal umstellen. Unter „Eroberte Städte bauen sofort“ legst du fest, was eine Stadt sofort baut, sobald du sie erobert hast. Schiffe baut sie nur, wenn sie am Meer liegt, sonst fragt sie wie gewohnt.';

  @override
  String get manualRepeat =>
      'Baut eine Stadt dasselbe noch einmal, geht es rund ein Sechstel schneller.';

  @override
  String get manualHome =>
      '„Heimkehren“ schickt Jäger zur nächsten eigenen Stadt oder zu einem Träger. „Erkunden“ lässt Flugzeuge von selbst zum Tanken heimfliegen und danach weitersuchen. Lohnt es sich, ziehen sie dafür zu einer anderen Stadt oder einem Träger um. Sie melden sich, wenn von keinem Landeplatz aus, den sie erreichen, noch etwas Neues zu finden ist.';

  @override
  String get manualFights => 'Kampf';

  @override
  String get manualFightsText =>
      'Wer auf das Feld eines Gegners zieht, greift ihn an. Gekämpft wird in Runden, bis einer zerstört ist. In jeder Runde trifft entweder der Angreifer oder der Verteidiger, meistens mit 50 %. Schiffe treffen Flugzeuge nur mit 33 %, wenn sie selbst angreifen. Lass sie also lieber kommen.\n\nTruppen an Land greifen alles direkt neben sich an, auch Schiffe und Flugzeuge über dem Wasser, nur keine U-Boote. Nach einem Sieg auf See bleiben sie an Land. An Bord eines Schiffs kämpfen sie nur um Felder, auf die sie aussteigen könnten.\n\nNur Armeen erobern Städte. Jeder Versuch gelingt mit 50 %, und die Armee ist danach in jedem Fall verbraucht. Schick also am besten mehrere.\n\nStehen Gegner oder fremde Städte neben der gewählten Einheit, zeigt die Karte die Siegchance. Sie gilt gegen einen unbeschädigten Gegner und lässt sich in den Einstellungen abschalten.\n\nSchäden bleiben, bis sie in einer Stadt repariert sind.\n\nAuf einem Feld steht am Ende des Zuges nur eine Einheit, außer in Städten und an Bord von Schiffen.\n\nWer gegen wen gut ist, steht unter „Einheiten“.';

  @override
  String get manualSubmarines =>
      'U-Boote sehen nur Städte, Zerstörer, Kreuzer und andere U-Boote. Selbst bemerken sie keine Flugzeuge. Sie treffen hart, verteidigen sich aber schwach.\n\nTräger nehmen bis zu 8 Jäger auf. Beim Angriff kämpfen sie nur mit halber Stärke.';

  @override
  String get manualSightText =>
      'Beim Anlegen einer Partie wählst du, was alle sehen:\n\nNebel: Die Karte ist anfangs dunkel und wird durch Bewegung aufgedeckt. Gegner siehst du nur direkt neben deinen Einheiten und Städten. Was dort nicht mehr steht, bleibt blass als letzte Sichtung stehen.\n\nKarte bekannt: Land und Städte kennen alle von Anfang an. Einheiten und eroberte Städte siehst du nur in der Nähe.\n\nAlles: Alle sehen alles, außer U-Booten und dem Inneren fremder Städte.';

  @override
  String get manualReach =>
      'Von dunklen Feldern kommt ein Jäger nicht mehr zurück. Die gelbe Linie zeigt, wie weit er mit Rückweg fliegen kann.';

  @override
  String get manualComputers => 'Computergegner';

  @override
  String get manualComputersText =>
      'Leicht: zögert oft und baut keine Kriegsschiffe.\n\nNormal: spielt ohne Pausen.\n\nSchwer: erkundet besser, begleitet seine Transporter und nutzt mehr Möglichkeiten.\n\nSehr schwer: spielt wie „Schwer“ und baut ein Fünftel schneller als du.\n\nKeiner sieht mehr als du an seiner Stelle.\n\nMit „Effizienz“ kannst du jeden Spieler schneller oder langsamer bauen und besser oder schlechter kämpfen lassen, auch dich selbst.';

  @override
  String get manualOthers => 'Mit anderen spielen';

  @override
  String get manualOthersText =>
      'An einem Gerät: Stell bei „Neues Spiel“ mehrere Spieler auf „Mensch“. Vor jedem Wechsel ist die Karte verdeckt, bis der Nächste seinen Zug beginnt.\n\nOnline geht es über „Online spielen“ auf dem Startbildschirm: Wer eine Partie erstellt, bekommt einen Code zum Weitergeben. Die anderen tippen ihn ein oder scannen das Bild dazu. Eine Anmeldung gibt es nicht.\n\nMit „Für alle sichtbar“ steht deine Partie unter „Offene Partien“, ohne Namen, und jeder kann beitreten. Für jeden freien Platz legst du fest, ob er für alle ist oder nur für Eingeladene. So trefft ihr euch auch auf dem öffentlichen Server: Wer deinen Code, Link oder das Bild hat, bekommt seinen Platz. Sind alle Plätze besetzt, geht es los. Partien, auf die sieben Tage lang niemand mehr kommt, verschwinden von selbst. Wartet eine Partie auf deinen Zug, steht sie auf dem Startbildschirm ganz oben.\n\nDie Android-App meldet sich, wenn jemand deiner Partie beitritt, wenn sie beginnt und wenn du am Zug bist.\n\nGleiche Karte, getrennt gespielt: „Karte für Freunde würfeln“ unter „Neues Spiel“ gibt dir einen Code. Wer ihn unter „Karte von Freunden“ eingibt oder scannt, spielt auf genau derselben Karte. Auch nach dem Ende lässt sich die Karte teilen, während der Partie nicht: Sonst könnte man sie vorher ansehen.\n\nJeder kann sofort ziehen, sobald er dran ist. Mit einer Frist endet ein versäumter Zug von selbst. Nach drei versäumten Zügen übernimmt der Computer, bis der Spieler zurückkommt.\n\nUnter „Nachrichten“ könnt ihr euch kurze Sätze schicken.';

  @override
  String get manualAfter => 'Aufgeben und Rückblick';

  @override
  String get manualAfterText =>
      '„Aufgeben“ steht im Menü der Partie. Spielst du allein gegen Computer, kann die KI deine Seite übernehmen und zu Ende spielen.\n\nNach dem Ende zeigt der Rückblick die ganze Karte im Zeitraffer, dazu Kurven für Städte, Einheiten und Verluste.\n\nPartien auf dem Gerät werden von selbst gespeichert. „Spiele sichern“ auf dem Startbildschirm schreibt alle in eine Datei, auch für ein neues Gerät.\n\n„Statistik“ im Menü zeigt, wie oft du Kämpfe gewonnen und verloren hast, auch nach Einheiten. Während der Partie siehst du nur deine eigenen Zahlen, nach dem Ende die von allen.\n\n„Bilanz“ auf dem Startbildschirm zählt alle beendeten Partien zusammen, nach Regeln und nach dem stärksten Gegner. Deine Erfolge stehen auf dem Startbildschirm gleich über den gespeicherten Spielen: Goldene Orden hast du schon, ein Tipp darauf zeigt, wofür es die anderen gibt.';

  @override
  String get manualKeys => 'Tastatur';

  @override
  String get manualKeysText =>
      'Pfeile oder Ziffernblock: ziehen und angreifen, ohne gewählte Einheit die Karte verschieben\nLeertaste: aussetzen\nN: nächste Einheit\nM: mehrere wählen\nS: Wache\nE: erkunden\nH: heimkehren\nL: auf Ladung warten\nG: Geleitschutz\nP: Patrouille\nEingabe: Plan ausführen\nEsc: Auswahl abbrechen\nT: Zug beenden\nV: vorspulen\nPlus und Minus: Karte vergrößern und verkleinern\n\nMit der Maus: Ein Rechtsklick schickt die gewählte Einheit sofort dorthin und bricht alles andere ab. Reicht der Treibstoff nicht für den Rückweg, siehst du erst den Plan. Bleibt der Zeiger auf einem Feld stehen, erfährst du, was dort ist.';

  @override
  String get lessonScout =>
      'Neben einer feindlichen Stadt sieht ein Jäger, was sie baut. Er kann sie auch bombardieren und so ihre Arbeit zunichtemachen, aber nicht erobern.';

  @override
  String get lessonSubmarine =>
      'Dein U-Boot sehen nur Städte, Zerstörer, Kreuzer und andere U-Boote. Greif damit an, verteidigen kann es sich schlecht.';

  @override
  String get lessonCapital =>
      'Der goldene Stern zeigt deine Hauptstadt. Fällt sie, hast du verloren. Lass deshalb immer ein paar Armeen darin, sie verteidigen die Stadt.';

  @override
  String get lessonGarrison =>
      'Vor dir liegt die gegnerische Hauptstadt. Anders als sonst musst du zuerst alle Truppen darin besiegen, eine nach der anderen. Greif mit mehreren Armeen kurz hintereinander an.';

  @override
  String get lessonLookout =>
      'Von Hügeln und Gebirge sehen deine Landeinheiten ein Feld weiter. Stell eine Armee hinauf, dann sieht sie Ziele für deine Artillerie.';

  @override
  String get lessonCover =>
      'Im Wald sieht der Gegner deine Truppen erst, wenn er direkt daneben steht. Das gilt auch umgekehrt: Dort kann jemand auf dich warten.';

  @override
  String get lessonCarrier =>
      'Auf einem Träger landen und tanken bis zu 8 Jäger. So kommen sie auch weit weg von deinen Städten zum Einsatz.';

  @override
  String get lessonFog =>
      'Dunkle Felder kennst du noch nicht. Mit jeder Bewegung deckst du ein Stück der Karte auf.';

  @override
  String get lessonExplore =>
      '„Erkunden“ lässt eine Einheit selbst auf die Suche gehen, bis sie etwas findet.';

  @override
  String get lessonRepeat =>
      'Baut eine Stadt dasselbe noch einmal, geht es ein Sechstel schneller. Wechsle also nicht ohne Grund.';

  @override
  String get rulesAdvanced => 'Erweitert';

  @override
  String get rulesAdvancedHint =>
      'Gelände, Panzer, Bomber und Fliegerhorste. Städte bauen unterschiedlich gut, und zu viele Einheiten bremsen den Bau.';

  @override
  String get manualGround => 'Gelände';

  @override
  String get manualGroundText =>
      'Land ist nicht überall gleich. Tippe in der Partie auf ein leeres Feld, um zu sehen, was dort gilt. Ist gerade eine Einheit gewählt, wähle sie vorher mit dem Kreuz ab.\n\nDeckung zählt für den, der angegriffen wird. Städte liegen immer auf Ebenen.';

  @override
  String get groundClear => 'Ebene';

  @override
  String get groundForest => 'Wald';

  @override
  String get groundHills => 'Hügel';

  @override
  String get groundRiver => 'Fluss';

  @override
  String get groundSwamp => 'Sumpf';

  @override
  String get groundDesert => 'Wüste';

  @override
  String get groundMountain => 'Gebirge';

  @override
  String get groundPeak => 'Gipfel';

  @override
  String get groundPlain => 'Keine Besonderheiten.';

  @override
  String get groundBlocked => 'Für Armeen unpassierbar.';

  @override
  String get groundCover =>
      'Deckung gegen Flugzeuge: Sie treffen Landeinheiten hier nur zu 33 statt 50 %.';

  @override
  String get tank => 'Panzer';

  @override
  String get bomber => 'Bomber';

  @override
  String get airbase => 'Fliegerhorst';

  @override
  String guideSummary(int speed, int hp, int damage) {
    return 'Bewegung $speed · Trefferpunkte $hp · Schaden $damage';
  }

  @override
  String guideAnyNumber(String unit) {
    return 'beliebig viele: $unit';
  }

  @override
  String guestsOf(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Flugzeuge',
      one: '1 Flugzeug',
      zero: 'leer',
    );
    return '$_temp0';
  }

  @override
  String get guideArmyAdvanced =>
      'Billig und überall zu gebrauchen, nur Gipfel sind ihr zu steil. Erobert Städte und wird dabei immer verbraucht. Auf Ebene und Wüste kann sie zum Fliegerhorst werden. Greift von Land aus auch Schiffe und Flugzeuge über dem Wasser an, von Bord aus nur Ziele an Land.';

  @override
  String get guideFighterAdvanced =>
      'Schnell, muss aber nach 3 Zügen in einer Stadt, auf einem Träger oder einem Fliegerhorst landen. Bombern in der Luft überlegen. Bombardiert feindliche Städte und sieht daneben, was sie bauen.';

  @override
  String get guideTank =>
      'Doppelt so schnell und zäh wie eine Armee, aber nur auf Ebenen. Anderes Gelände kostet ihn 2 Bewegungen, Sumpf und Gebirge sind gesperrt. Erobert Städte zu 75 % und wird dabei verbraucht. Bleibt er dabei unbeschädigt, steht danach eine Armee in der Stadt. Braucht auf einem Transporter 2 Plätze.';

  @override
  String get guideBomber =>
      'Fliegt langsamer als ein Jäger, aber doppelt so lange. Trifft hart und ist damit auch für Schiffe gefährlich. Senkt mit jedem Treffer die Effizienz feindlicher Städte. Gegen Jäger zieht er den Kürzeren. Passt nicht auf Träger.';

  @override
  String get guideAirbase =>
      'Entsteht aus einer Armee oder einem Panzer, auf Ebene oder Wüste. Bewegt sich nicht. Beliebig viele Jäger und Bomber landen und tanken hier. Fällt er, sind sie mit verloren.';

  @override
  String get buildAirbase => 'Fliegerhorst bauen';

  @override
  String get buildAirbaseQuestion =>
      'Die Einheit wird hier zu einem festen Landeplatz für Jäger und Bomber. Das lässt sich nicht rückgängig machen.';

  @override
  String get violWrongGround => 'Dieses Gelände ist dafür nicht geeignet.';

  @override
  String get groundSlow => 'Kostet Panzer 2 Bewegungen.';

  @override
  String get groundNoTanks => 'Für Panzer gesperrt.';

  @override
  String get groundCoverTanks =>
      'Deckung gegen Panzer: Sie treffen Landeinheiten hier nur zu 33 statt 50 %.';

  @override
  String get groundBase => 'Hier kann ein Fliegerhorst entstehen.';

  @override
  String get manualAdvancedAir =>
      'Bomber fliegen langsamer, aber weiter als Jäger. Im Luftkampf treffen sie Jäger nur zu 33 %.\n\nEin Fliegerhorst gibt beiden einen Landeplatz fern deiner Städte. Wähle dazu eine Armee oder einen Panzer auf Ebene oder Wüste und tippe auf „Fliegerhorst bauen“. Das braucht den ganzen Zug der Einheit.';

  @override
  String get resting => 'Ruht';

  @override
  String get rest => 'Ruhen';

  @override
  String get specialty => 'Spezialität';

  @override
  String restHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Meldet sich in $n Zügen',
      one: 'Meldet sich im nächsten Zug',
    );
    return 'Baut nichts und erholt sich. $_temp0 mit 100 %.';
  }

  @override
  String restMore(int max) {
    return 'Baut nichts und wird langsam noch besser, bis $max %.';
  }

  @override
  String cityEfficiency(int percent) {
    return 'Effizienz $percent %';
  }

  @override
  String citySpecialty(String unit) {
    return 'Spezialität: $unit';
  }

  @override
  String unitsOfLimit(int units, int limit) {
    return '$units Einheiten, versorgt bis $limit';
  }

  @override
  String buildsSlower(int percent) {
    return 'Neues dauert $percent % länger';
  }

  @override
  String evRaidEfficiency(String city, int loss) {
    return 'Bomber über $city: Produktion zurückgeworfen, Effizienz um $loss % gesenkt';
  }

  @override
  String evRecovered(String city, int percent) {
    return '$city ist ausgeruht und hat wieder $percent % Effizienz';
  }

  @override
  String get manualAdvancedCities =>
      'Nicht jede Stadt baut gleich gut. Bei 80 % Effizienz dauert alles ein Viertel länger, über 100 % geht es schneller. Beim Erobern verliert eine Stadt ein Zehntel, jeder Treffer eines Bombers kostet sie ebenfalls ein Zehntel.\n\nReparieren lässt sich das mit „Ruhen“: Die Stadt baut nichts und erholt sich um 1 % pro Zug, ab 103 % nur noch jeden zweiten, ab 115 % jeden dritten Zug, höchstens bis 120 %. Sie meldet sich von selbst, wenn sie bei 100 % ist. Das lohnt sich vor allem bei stark beschädigten Städten und wenn du ohnehin zu viele Einheiten hast.\n\nManche Städte haben eine Spezialität. Diese Einheit bauen sie um ein Fünftel schneller, alle anderen um ein Zehntel langsamer.\n\nZu viele Einheiten bremsen den Bau. Versorgt sind 4, dazu 2 für jede bauende und 4 für jede andere Stadt. Darüber dauert Neues entsprechend länger. Wie es steht, zeigt die Liste der Städte.';

  @override
  String get manualAdvancedDamage =>
      'Wer die Hälfte seiner Trefferpunkte oder mehr verloren hat, kämpft schlechter und kommt nur noch 1 Feld weit.';

  @override
  String get lessonGround =>
      'Hier zählt das Gelände. Gipfel sind gesperrt, Panzer mögen nur Ebenen, und Wald, Hügel oder Gebirge schützen vor Flugzeugen. Alles dazu steht in der Anleitung unter „Gelände“.';

  @override
  String get lessonTank =>
      'Ein Panzer zieht auf Ebenen 2 Felder weit und erobert Städte mit 75 %. Durch Sumpf und Gebirge kommt er nicht.';

  @override
  String get lessonBomber =>
      'Bomber treffen hart, auch Schiffe. Jeder Treffer auf eine feindliche Stadt lässt sie auf Dauer langsamer bauen. Halte sie von Jägern fern.';

  @override
  String get lessonAirbase =>
      'Diese Einheit steht auf gutem Boden. „Fliegerhorst bauen“ macht aus ihr einen Landeplatz für deine Flugzeuge. Das lohnt sich fern deiner Städte.';

  @override
  String get lessonSpecialty =>
      'Diese Stadt hat eine Spezialität. Diese Einheit baut sie um ein Fünftel schneller, alle anderen langsamer. Tippe sie an, um zu sehen, welche.';

  @override
  String get lessonQuality =>
      'Diese Stadt arbeitet nicht mit voller Kraft, deshalb dauert dort alles länger. Mit „Ruhen“ erholt sie sich um 1 % pro Zug, baut solange aber nichts.';

  @override
  String get manualCityWork => 'Effizienz der Städte';

  @override
  String get manualAirBases => 'Bomber und Fliegerhorste';

  @override
  String get lightArtillery => 'Leichte Artillerie';

  @override
  String get heavyArtillery => 'Schwere Artillerie';

  @override
  String get antiAir => 'Flugabwehr';

  @override
  String get fire => 'Feuern';

  @override
  String get digIn => 'Eingraben';

  @override
  String get leaveTrench => 'Graben verlassen';

  @override
  String get orderDugIn => 'Eingegraben';

  @override
  String get chooseTarget => 'Zum Feuern ein markiertes Feld antippen';

  @override
  String get readiness0 => 'erschöpft';

  @override
  String get readiness1 => 'müde';

  @override
  String get readiness2 => 'angeschlagen';

  @override
  String get readiness3 => 'bereit';

  @override
  String get readiness4 => 'ausgeruht';

  @override
  String get readiness5 => 'frisch';

  @override
  String get experienceGreen => 'unerfahren';

  @override
  String get experienceProven => 'erprobt';

  @override
  String get experienceHardened => 'kampferfahren';

  @override
  String get violNotInTheOpen =>
      'Das geht nur im Freien, nicht in einer Stadt oder an Bord.';

  @override
  String get violDugIn =>
      'Diese Einheit ist eingegraben. Sie muss den Graben zuerst verlassen.';

  @override
  String get rulesExpert => 'Experte';

  @override
  String get rulesExpertHint =>
      'Wie „Erweitert“, dazu Artillerie, Flugabwehr, Schützengräben, Erfahrung und Lastwagen. Mehr gibt es als Optionen.';

  @override
  String get guideRange => 'Reichweite';

  @override
  String get guideFireDamage => 'Schaden pro Fernschuss';

  @override
  String get guideDigsIn =>
      'Kann sich eingraben und ist dann schwerer zu treffen.';

  @override
  String get guideShipFires =>
      'Feuert auch 2 Felder weit auf Schiffe, Einheiten an Land und Städte, ohne dass jemand zurückschießt. In Städten wirft das die Produktion zurück, ihre Effizienz bleibt.';

  @override
  String get guideLightArtillery =>
      'Beschießt Einheiten an Land, Schiffe und Städte bis 2 Felder weit, ohne Gegenwehr. Muss dafür den ganzen Zug im Freien stehen. Kann nicht direkt angreifen und verteidigt sich nur halb so gut. Treffer senken die Effizienz feindlicher Städte.';

  @override
  String get guideHeavyArtillery =>
      'Schießt 3 Felder weit auf Land, Städte und Schiffe, doppelt so stark wie die leichte Artillerie. Fährt nicht selbst: Sie lässt sich nur aus einer Stadt oder von einem Schiff oder Lastwagen auf ein Nachbarfeld ziehen und zurück.';

  @override
  String get guideAntiAir =>
      'Schießt 2 Felder weit auf Flugzeuge, im eigenen Zug und auch dann, wenn ein Gegner in seinem Zug vorbeifliegt: einmal je Gegner und Runde. Muss dafür im Freien stehen. Kann nicht direkt angreifen und verteidigt sich nur halb so gut.';

  @override
  String evFireWon(String gun, String target, String name) {
    return 'Beschossen: $gun zerstört $target ($name)';
  }

  @override
  String evFireHit(String gun, String target, String name, int n) {
    return 'Beschossen: $gun trifft $target ($name), $n Schaden';
  }

  @override
  String evFireMissed(String gun, String target, String name) {
    return 'Beschossen: $gun verfehlt $target ($name)';
  }

  @override
  String evShellNothing(String gun) {
    return '$gun: niemand getroffen';
  }

  @override
  String evShellSeen(String name) {
    return '$name feuert aus der Ferne';
  }

  @override
  String evShelledLost(String target, String gun, String name) {
    return 'Einheit verloren: $target durch $gun ($name)';
  }

  @override
  String evShelledHit(String target, String gun, String name, int a, int b) {
    return 'Beschuss durch $gun ($name): $target hat noch $a von $b Trefferpunkten';
  }

  @override
  String evShelledMissed(String target, String gun, String name) {
    return 'Beschuss durch $gun ($name): $target nicht getroffen';
  }

  @override
  String evShellMissed(String city) {
    return 'Beschuss von $city: kein Treffer';
  }

  @override
  String evShellUnit(String city) {
    return 'Beschuss von $city: Einheit zerstört';
  }

  @override
  String evShellCity(String city, int loss) {
    return 'Beschuss von $city: Produktion zurückgeworfen, Effizienz um $loss % gesenkt';
  }

  @override
  String get manualFire => 'Fernkampf';

  @override
  String get manualFireText =>
      'Artillerie, Kreuzer und Schlachtschiffe treffen aus der Ferne, und niemand schießt zurück. „Feuern“ zeigt alle Felder in Reichweite. Tippe auf eines davon.\n\nGefeuert wird auf ein Feld, nicht auf eine Einheit. Du kannst also auch dorthin schießen, wo du nur jemanden vermutest. Getroffene Gegner werden dir gemeldet.\n\nEine Salve geht weiter, solange jeder Schuss trifft. Der erste Fehlschuss beendet sie.\n\nWer feuern will, darf in diesem Zug noch nicht gezogen sein und muss im Freien stehen, nicht in einer Stadt oder an Bord. Danach ist sein Zug vorbei.\n\nWald und Gebirge schützen Einheiten an Land vor Artillerie. Ein Treffer auf eine Stadt zerstört eine Einheit darin oder wirft die Produktion zurück. Artillerie senkt dabei auch ihre Effizienz, Schiffe nicht.\n\nSchwere Artillerie fährt nicht selbst. Zieh sie aus der Stadt oder vom Schiff auf ein Nachbarfeld, oder lade sie auf einen Lastwagen.';

  @override
  String get manualFlak =>
      'Flugabwehr schießt auf Flugzeuge, auch im Zug des Gegners: sobald eines in Reichweite kommt, einmal je Gegner und Runde. Das tut sie nur, wenn sie in deinem Zug weder gezogen ist noch gefeuert hat. Stell sie dafür neben die Stadt, nicht hinein.';

  @override
  String get manualDigIn => 'Eingraben und Erfahrung';

  @override
  String get manualDigInText =>
      'Armeen können sich im Freien eingraben. Dann trifft ein Angreifer nur noch mit 33 statt 50 %, in Wald und Gebirge schützt der Graben auch vor Artillerie noch besser: 25 %.\n\nEingraben kostet einen ganzen Zug, die Armee darf also noch nicht gezogen sein. Den Graben zu verlassen kostet ebenfalls den Zug. Solange kann die Armee weder ziehen noch angreifen. Gräben sieht jeder.';

  @override
  String get manualTired =>
      'Jeder Kampf ermüdet: Wer kämpft oder feuert, verliert eine von sechs Stufen, von frisch bis erschöpft. Wer einen ganzen Zug ruht, gewinnt eine zurück. Jede Stufe Unterschied zwischen zwei Gegnern verschiebt die Trefferchance um 3 Prozentpunkte.\n\nWer Schaden anrichtet, sammelt Erfahrung. Neue Einheiten werden höchstens „bereit“, erprobte „ausgeruht“ und kampferfahrene „frisch“. Beides steht unten bei der ausgewählten Einheit.';

  @override
  String get truck => 'Lastwagen';

  @override
  String get helicopter => 'Hubschrauber';

  @override
  String get airTransport => 'Lufttransporter';

  @override
  String get patrolBoat => 'Patrouillenboot';

  @override
  String get surfacedSub => 'U-Boot (aufgetaucht)';

  @override
  String get deepSub => 'U-Boot (Tiefsee)';

  @override
  String get guideTruck =>
      'Bringt zwei Armeen oder eine schwerere Einheit schnell voran, auch schwere Artillerie. Auf Ebenen fährt er 2 Felder, anderes Gelände kostet beide Bewegungen, Sumpf und Gebirge sind gesperrt. Kann nicht angreifen, verteidigt sich schlecht und sieht nur sein eigenes Feld. Wird er zerstört, ist die Ladung mit verloren.';

  @override
  String get guideHelicopter =>
      'Trägt eine Armee oder eine leichte Artillerie. Auf Ebene und Wüste steht er am Boden: Dort lädt er ein und aus und braucht keinen Treibstoff. Anderswo setzt er seine Ladung nur ab, sie kann erst im nächsten Zug weiter. Gebirge und Gipfel sind ihm zu hoch. Darf auch mit Ladung auf einen Träger.';

  @override
  String get guideAirTransport =>
      'Fliegt langsam, aber weit: 12 Züge. Trägt zwei Armeen oder eine schwerere Einheit. Lädt nur in Städten und Fliegerhorsten ein. Aus der Luft setzt er seine Ladung auf ein freies Nachbarfeld ab, wo sie erst im nächsten Zug weiter kann. Kämpft nur mit halber Stärke.';

  @override
  String get guidePatrolBoat =>
      'Billiges Boot für flaches Wasser, das auch Flüsse und Sümpfe befährt. Dort und in der Tiefsee kommt es nur 1 Feld weit, und in der Tiefsee verteidigt es sich halb so gut. Trägt eine Armee und beschießt Einheiten an der Küste.';

  @override
  String get guideSurfacedSub =>
      'So verlässt jedes U-Boot die Stadt. Schnell und ein ordentlicher Kämpfer, aber für alle zu sehen. Es kann tauchen: Das kostet den ganzen Zug.';

  @override
  String get guideDeepSub =>
      'Das beste Versteck: Niemand sieht es, und Flugzeuge und Artillerie erreichen es nicht. Nur ein Schiff, das genau auf sein Feld fährt, stößt darauf. Kommt nur in der Tiefsee vor, greift mit halber Stärke an und verteidigt sich voll. Bemerkt keine Flugzeuge.';

  @override
  String get guideBaseTroops =>
      'Hier finden auch Landeinheiten Platz, geschützt sind sie aber nicht.';

  @override
  String get guideCarrierHelicopters =>
      'Nimmt auch Hubschrauber auf. Deren Ladung braucht zusätzlich Platz.';

  @override
  String get guideEverything => 'beliebig viele Land- und Flugeinheiten';

  @override
  String get groundDeep => 'Tiefsee';

  @override
  String get groundDeepHint =>
      'Nur hier können U-Boote tief tauchen. Patrouillenboote sind hier langsam und verwundbar.';

  @override
  String get groundBoats => 'Patrouillenboote können hierher fahren.';

  @override
  String get groundNoHelicopters => 'Für Hubschrauber zu hoch.';

  @override
  String get dive => 'Tauchen';

  @override
  String get diveDeep => 'Tief tauchen';

  @override
  String get rise => 'Auftauchen';

  @override
  String get manualCarriers => 'Lastwagen';

  @override
  String get manualTruck =>
      'Ein Lastwagen nimmt zwei Armeen oder eine schwerere Einheit mit. Fahr ihn aus der Stadt, dann steigen Einheiten ohne Befehl von selbst ein. Im Freien ziehst du sie auf sein Feld. So kommt auch schwere Artillerie vom Fleck. Mit „Ausladen“ steigen sie nacheinander aus.';

  @override
  String get manualLift =>
      'Lufttransporter laden nur in Städten und Fliegerhorsten. In der Luft setzen sie Einheiten auf ein freies Nachbarfeld ab. Wer abgesetzt wurde, kann erst im nächsten Zug weiter und darf nicht auf Gegnern oder fremden Städten landen.';

  @override
  String get manualHelicopter =>
      'Hubschrauber fliegen 8 Züge weit und tragen eine Armee oder eine leichte Artillerie. Über Gipfel kommen sie nicht. Auf Ebene und Wüste landen sie von selbst: Dort verbrauchen sie keinen Treibstoff, und ihre Ladung steigt ganz normal ein und aus. Vollgetankt wird nur in Städten, Fliegerhorsten und auf Trägern.';

  @override
  String get manualDepthsText =>
      'Mehr als 2 Felder vom Land entfernt ist das Meer tief. Die Karte zeigt es dunkler.\n\nU-Boote verlassen die Stadt aufgetaucht: schnell, aber für alle zu sehen. „Tauchen“ macht sie zu den bekannten Jägern unter Wasser. In der Tiefsee können sie noch tiefer. Dort sieht sie niemand, und Flugzeuge erreichen sie nicht, aber sie greifen nur mit halber Stärke an.\n\nJede Stufe kostet den ganzen Zug: Das U-Boot darf vorher nicht gefahren sein.';

  @override
  String get manualBoats =>
      'Patrouillenboote fahren auch Flüsse hinauf und durch Sümpfe und bringen eine Armee mit. In der Tiefsee sind sie langsam und leichter zu treffen.';

  @override
  String get manualFarSight =>
      'In diesen Regeln sehen Städte, Fliegerhorste, Flugzeuge und die Flugabwehr 2 Felder weit, ein Lastwagen nur sein eigenes Feld. U-Boote bemerkt man weiterhin nur direkt daneben.';

  @override
  String get engineer => 'Pionier';

  @override
  String get seaBee => 'Seepionier';

  @override
  String get port => 'Hafen';

  @override
  String get fort => 'Fort';

  @override
  String get guideEngineer =>
      'Kämpft und erobert Städte wie eine Armee, kommt aber auch über Gipfel. Baut Straßen, Minen, Fliegerhorste, Häfen, Forts und auf Rohstoffen Ölfelder. Sieht Minen auf den Feldern um sich, löst sie nicht aus und kann sie räumen.';

  @override
  String get guideSeaBee =>
      'Fährt auf jedem Meer und geht auch an Land: auf Ebenen, Flüsse und in Sümpfe. Baut dort Straßen, an der Küste Häfen, legt und räumt Minen. Greift Einheiten an der Küste an, kann aber keine Städte erobern.';

  @override
  String get guidePort =>
      'Wird von Pionieren und Seepionieren gebaut, an Land oder in flachem Wasser. Nimmt Schiffe und Landeinheiten in beliebiger Zahl auf und repariert Schiffe wie eine Stadt. Häfen nebeneinander sind ein Kanal durch das Land. Wird er zerstört, gehen alle darin mit unter.';

  @override
  String get guideFort =>
      'Wird von Pionieren gebaut und nimmt beliebig viele Landeinheiten auf. Ein Angreifer trifft jedes Mal auf eine zufällige Einheit darin, die sich wie aus einem Schützengraben verteidigt. Erst wenn alle besiegt sind, kann das Fort selbst fallen.';

  @override
  String get build => 'Bauen';

  @override
  String get buildWhat => 'Was soll hier entstehen?';

  @override
  String get buildHint =>
      'Der Pionier bleibt so lange hier. Zieht er weiter, ist die Arbeit verloren.';

  @override
  String get workRoad => 'Straße';

  @override
  String get workRoadTo => 'Straße bis …';

  @override
  String get workRoadToHint => 'Baut Feld für Feld bis zum Ziel';

  @override
  String get workMine => 'Mine legen';

  @override
  String get workClearMine => 'Mine räumen';

  @override
  String get chooseRoad => 'Tippe auf das Feld, zu dem die Straße führen soll.';

  @override
  String orderWork(String work) {
    return 'Baut: $work';
  }

  @override
  String get orderClears => 'Räumt die Mine';

  @override
  String get orderLays => 'Legt eine Mine';

  @override
  String get orderRoadTo => 'Baut eine lange Straße';

  @override
  String get razeRoad => 'Straße zerstören';

  @override
  String get razeRoadQuestion =>
      'Das kostet eine Bewegung und lässt sich nicht rückgängig machen.';

  @override
  String get abandonTank => 'Zu Fuß weiter';

  @override
  String get abandonTankQuestion =>
      'Die Besatzung lässt den Panzer stehen und ist ab jetzt eine Armee. Das kostet den ganzen Zug und lässt sich nicht rückgängig machen.';

  @override
  String get hasRoad => 'Hier führt eine Straße entlang.';

  @override
  String get hasMine => 'Hier liegt eine Mine. Sie trifft jeden, auch dich.';

  @override
  String get evRoad => 'Straße fertig';

  @override
  String get evMineLaid => 'Mine gelegt';

  @override
  String get evMineCleared => 'Mine geräumt';

  @override
  String evMineLost(String unit) {
    return '$unit auf eine Mine gelaufen und zerstört';
  }

  @override
  String evMineSurvived(String unit) {
    return '$unit auf eine Mine gelaufen und durchgekommen';
  }

  @override
  String evMineSeen(String unit, String enemy) {
    return '$unit von $enemy auf eine Mine gelaufen';
  }

  @override
  String get groundEngineers => 'Nur Pioniere kommen hier durch.';

  @override
  String get manualRoadsText =>
      'Pioniere bauen Straßen: 2 Züge auf Ebenen, 3 in Wald und Hügeln, bis zu 12 auf Gipfeln. „Straße bis …“ baut Feld für Feld weiter. Seepioniere bauen auch im flachen Wasser.\n\nAuf einer Straße kostet jedes Feld nur eine Bewegung, und Panzer und Lastwagen kommen damit durch Sumpf und Gebirge. In solches Gelände führt die Straße aber nur, wenn sie zusammenhängt, und nur auf ihr geht es wieder hinaus.\n\nStraßen gehören niemandem, auch der Gegner darf sie benutzen. Landeinheiten können die Straße unter sich zerstören, und Artilleriefeuer auf ein leeres Feld trifft sie manchmal auch.';

  @override
  String get manualMinesText =>
      'Eine Mine sieht nur, wer sie gelegt hat, wer schon hineingelaufen ist und wer Pioniere daneben hat. Sie trifft jeden, der auf das Feld zieht, auch die eigenen Einheiten, und kämpft wie eine Armee. Nach zwei Kämpfen ist sie verbraucht. Flugzeuge, U-Boote in der Tiefe und Pioniere lösen sie nicht aus. Einheiten mit einem Ziel gehen um bekannte Minen herum.';

  @override
  String get manualFortsText =>
      'Pioniere bauen auch Fliegerhorste (9 Züge), Häfen und Forts (je 12 Züge). Die Arbeit läuft jeden Zug weiter, solange der Pionier stehen bleibt, und er ist danach in dem neuen Bau.\n\nEin Hafen nimmt Schiffe und Landeinheiten auf und repariert Schiffe. Er kann an Land oder in flachem Wasser stehen, aber nicht auf Hügeln und Bergen. Mehrere Häfen nebeneinander verbinden zwei Meere.\n\nEin Fort schützt Landeinheiten: Der Angreifer muss erst jeden darin besiegen. Ohne Besatzung fällt es leicht.';

  @override
  String get unitsWorking => 'Beim Bauen';

  @override
  String get optionAirborne => 'Luftlandung';

  @override
  String get optionAirborneHint =>
      'Hubschrauber und Lufttransporter bringen Truppen durch die Luft';

  @override
  String get optionDeepSea => 'Tiefsee';

  @override
  String get optionDeepSeaHint =>
      'U-Boote, die in drei Stufen tauchen, und Patrouillenboote für flaches Wasser';

  @override
  String get optionBuilding => 'Bauen';

  @override
  String get optionBuildingHint =>
      'Pioniere und Seepioniere bauen Straßen, Minen, Häfen und Forts';

  @override
  String get options => 'Optionen';

  @override
  String get optionsHint => 'Jede für sich zuschaltbar, das Buch erklärt sie';

  @override
  String get manualOptions => 'Optionen';

  @override
  String get manualOptionsHint =>
      'Was eine Option zusätzlich bringt, steht vollständig in ihrem Kapitel.';

  @override
  String get optionOn => 'In dieser Partie eingeschaltet';

  @override
  String get optionOff => 'In dieser Partie nicht eingeschaltet';

  @override
  String aboutOption(String option) {
    return 'Anleitung: $option';
  }

  @override
  String rulesWith(String rules, String options) {
    return '$rules mit $options';
  }

  @override
  String get lessonFire =>
      'Diese Einheit kann schießen, solange sie nicht gezogen ist und im Freien steht. „Feuern“ zeigt die Felder in Reichweite. Niemand schießt zurück.';

  @override
  String get lessonTruck =>
      'Fahr den Lastwagen aus der Stadt, dann nimmt er Einheiten ohne Befehl mit: zwei Armeen oder eine schwere wie die Artillerie. „Ausladen“ lässt sie aussteigen.';

  @override
  String get lessonDig =>
      'Bleibt diese Armee hier? Dann lass sie sich eingraben. Wer sie angreift, trifft nur noch mit 33 statt 50 %.';

  @override
  String get lessonTired =>
      'Kämpfen macht müde, und Müde treffen schlechter. Ein ganzer Zug Ruhe hilft eine Stufe auf. Wer Schaden anrichtet, sammelt dafür Erfahrung.';

  @override
  String get lessonDrop =>
      'Belade das Flugzeug in der Stadt und flieg los. „Ausladen“ setzt die Truppen auf ein freies Feld daneben ab. Kämpfen können sie erst im nächsten Zug.';

  @override
  String get lessonDive =>
      'Dieses U-Boot ist für alle zu sehen. „Tauchen“ versteckt es, kostet aber den ganzen Zug. In dunklem Wasser kann es noch tiefer.';

  @override
  String get lessonConstruct =>
      'Dein Pionier steht im Freien. „Bauen“ zeigt, was hier möglich ist und wie lange es dauert. Solange er arbeitet, bleibt er stehen.';

  @override
  String get manualAirborneText =>
      'Ohne diese Option kommen Truppen nur mit Schiffen über das Meer. Mit ihr bauen Städte zwei Flugzeuge, die Truppen tragen.';

  @override
  String get manualDeepSeaText =>
      'Ohne diese Option ist alles Wasser gleich, und U-Boote sind immer unter Wasser. Mit ihr gibt es drei Tauchstufen und ein kleines Boot für Küste und Flüsse.';

  @override
  String get manualBuildingText =>
      'Ohne diese Option bleibt die Karte, wie sie ist. Mit ihr bauen Städte Pioniere und Seepioniere, die sie verändern.';

  @override
  String get scoutSatellite => 'Aufklärungssatellit';

  @override
  String get armedSatellite => 'Bewaffneter Satellit';

  @override
  String get shortMissile => 'Kurzstreckenrakete';

  @override
  String get longMissile => 'Langstreckenrakete';

  @override
  String get shortNuke => 'Atomrakete (kurz)';

  @override
  String get longNuke => 'Atomrakete (lang)';

  @override
  String get guideScoutSatellite =>
      'Umkreist die Welt über allem hinweg, sieht 4 Felder weit und bleibt für immer oben. Kann nicht kämpfen.';

  @override
  String get guideArmedSatellite =>
      'Beschießt Satelliten und Raketen in der Umlaufbahn, auch wenn sie im Zug der Gegner vorbeikommen. Raketen im Anflug trifft er ebenso. Ziele am Boden erreicht er nicht.';

  @override
  String get guideShortMissile =>
      'Fliegt 3 Züge lang je 3 Felder durch die Umlaufbahn, kommt herunter und schlägt ein. Danach ist sie weg, ob sie trifft oder nicht. Sieht selbst nichts.';

  @override
  String get guideLongMissile =>
      'Wie die Kurzstreckenrakete, fliegt aber 4 Züge lang je 4 Felder und kommt so über ganze Meere.';

  @override
  String get guideShortNuke =>
      'Fliegt wie die Kurzstreckenrakete. Zündet sie, vernichtet sie alles auf einem Feld, auch eine ganze Stadt, und hinterlässt Ödland. Jede zweite versagt.';

  @override
  String get guideLongNuke =>
      'Wie die kurze Atomrakete, mit der Reichweite einer Langstreckenrakete. Die teuerste Einheit im Spiel.';

  @override
  String get optionMissiles => 'Raketen';

  @override
  String get optionMissilesHint =>
      'Satelliten zur Aufklärung und Raketen, die aus der Umlaufbahn einschlagen';

  @override
  String get optionNukes => 'Atomwaffen';

  @override
  String get optionNukesHint =>
      'Raketen, die ganze Städte auslöschen und Ödland hinterlassen. Braucht „Raketen“';

  @override
  String get launch => 'Starten';

  @override
  String get reenter => 'Wiedereintritt';

  @override
  String get detonate => 'Einschlagen';

  @override
  String get chooseStrike =>
      'Ziel antippen: Dort schlägt die Rakete ein und ist danach weg';

  @override
  String get inOrbit => 'in der Umlaufbahn';

  @override
  String get inReentry => 'im Anflug';

  @override
  String seenInOrbit(String unit, String name) {
    return '$unit von $name in der Umlaufbahn';
  }

  @override
  String seenInReentry(String unit, String name) {
    return '$unit von $name im Anflug';
  }

  @override
  String get violNotLaunched =>
      'Diese Einheit muss erst gestartet werden: in einer eigenen Stadt oder einem Fliegerhorst.';

  @override
  String get groundWaste => 'Ödland';

  @override
  String get groundWasteHint =>
      'Verstrahlt für immer. Nur Flugzeuge, Raketen und Satelliten kommen darüber hinweg.';

  @override
  String evLostNuked(String unit) {
    return '$unit durch eine Atomrakete vernichtet';
  }

  @override
  String evNukeFailed(String name) {
    return 'Atomrakete von $name hat versagt';
  }

  @override
  String evNukeCity(String name, int units) {
    String _temp0 = intl.Intl.pluralLogic(
      units,
      locale: localeName,
      other: 'eine Stadt und $units Einheiten',
      one: 'eine Stadt und 1 Einheit',
      zero: 'eine Stadt',
    );
    return 'Atomrakete von $name: $_temp0 ausgelöscht';
  }

  @override
  String evNukeUnits(String name, int units) {
    String _temp0 = intl.Intl.pluralLogic(
      units,
      locale: localeName,
      other: '$units Einheiten',
      one: '1 Einheit',
    );
    return 'Atomrakete von $name: $_temp0 vernichtet';
  }

  @override
  String evNukeField(String name) {
    return 'Atomrakete von $name: ein Feld ist jetzt Ödland';
  }

  @override
  String get manualOrbitText =>
      'Satelliten und Raketen werden in Städten gebaut und stehen dort zunächst am Boden. „Starten“ bringt sie in die Umlaufbahn, wenn das Feld darüber frei ist. Das geht auch in einem Fliegerhorst, zu dem sie Lastwagen, Transporter oder Lufttransporter bringen.\n\nIn der Umlaufbahn stört niemand, was darunter liegt: Land, Meer, Städte und Einheiten zählen nicht. Auf der Karte sind sie kleiner und nach oben versetzt. Steht darunter noch jemand, wählt ein zweiter Tipp auf das Feld die andere Einheit aus.';

  @override
  String get manualSatellitesText =>
      'Satelliten bleiben für immer oben und können auf Patrouille gehen. Sie sehen 4 Felder weit, aber keine getauchten U-Boote.\n\nWas in der Umlaufbahn fliegt, bemerken nur Satelliten, Städte und Fliegerhorste, alle bis zu 4 Felder weit, und Forts direkt daneben.\n\nBewaffnete Satelliten feuern bis zu 3 Felder weit auf andere in der Umlaufbahn, auch von selbst, wenn jemand vorbeikommt. Dafür müssen sie in deinem Zug stillgestanden haben.';

  @override
  String get manualMissilesText =>
      'Eine Rakete schlägt in drei Schritten ein:\n\n1. „Starten“ und zum Ziel fliegen. Der Treibstoff reicht für 3 oder 4 Züge, der Start zählt mit.\n2. „Wiedereintritt“ kostet einen Zugpunkt und beendet ihren Zug. Jetzt kann auch die Flugabwehr auf sie feuern.\n3. Im nächsten Zug „Einschlagen“ und ein Ziel antippen, so weit entfernt, wie sie sonst zieht. Wer das versäumt, verliert sie.\n\nReisen halten von selbst an, solange der letzte Zugpunkt noch für den Wiedereintritt reicht.';

  @override
  String get manualStrikeText =>
      'Beim Einschlag trifft eine Rakete mit 50 %. In einer Stadt zerstört sie eine Einheit, oder sie wirft die Produktion zurück und senkt die Effizienz um ein Fünftel. Gegen Schiffe mit mehreren Trefferpunkten schlägt sie weiter zu, bis sie einmal verfehlt.\n\nIn der Umlaufbahn kann eine Rakete auch einen Satelliten rammen. Sie ist danach in jedem Fall verloren.\n\nSchutz bieten Flugabwehr in der Nähe der Ziele und bewaffnete Satelliten darüber.';

  @override
  String get manualNukesText =>
      'Atomraketen fliegen wie die anderen, werden aber erst nach sehr langer Zeit fertig. Jede zweite versagt beim Einschlag.\n\nZündet sie, ist auf dem Feld alles verloren: alle Einheiten, Straßen und die ganze Stadt. Zurück bleibt Ödland, das an Land wie auf See für immer gesperrt ist. Nur wer fliegt, kommt darüber hinweg. Eine Stadt zu vernichten heißt also auch, sie nie erobern zu können.\n\nJeder auf der Welt erfährt davon.';

  @override
  String get lessonLaunch =>
      'Hier steht etwas für die Umlaufbahn. „Starten“ schickt es nach oben, wo ihm weder Meer noch Berge im Weg sind.';

  @override
  String get lessonComeDown =>
      'Deine Rakete kreist. Flieg sie in die Nähe des Ziels und tippe auf „Wiedereintritt“, bevor der Treibstoff ausgeht. Einschlagen kann sie erst im Zug danach.';

  @override
  String get lessonStrike =>
      'Die Rakete ist im Anflug und muss in diesem Zug einschlagen, sonst ist sie verloren. Tippe auf „Einschlagen“ und dann auf ein markiertes Feld.';

  @override
  String get oilfield => 'Ölfeld';

  @override
  String get supply => 'Nachschub';

  @override
  String get guideOilfield =>
      'Wird von Pionieren und Seepionieren auf einem Rohstofffeld gebaut. Fördert Nachschub für die nächste Stadt: den ersten nach 12 Zügen, dann alle 10. Hast du zu viele Einheiten, versorgt es stattdessen 4 davon. Wehrt sich nur schwach.';

  @override
  String get guideSupply =>
      'Kommt nicht auf die Karte, sondern ins Lager der Stadt. Spart dort einen Zug beim Bauen oder versorgt einen Zug lang 4 Einheiten.';

  @override
  String get optionEconomy => 'Wirtschaft';

  @override
  String get optionEconomyHint =>
      'Rohstofffelder, Ölfelder und Nachschub. Braucht „Bauen“';

  @override
  String get lessonOil =>
      'Auf diesem Feld gibt es Öl. Schicke einen Pionier hin und wähle „Bauen“, dann „Ölfeld“. Um den Rest kümmert sich das Ölfeld selbst.';

  @override
  String get lessonSupply =>
      'In dieser Stadt liegt Nachschub. Von selbst baut sie damit schneller. Unten im Stadtfenster kannst du ihn auch aufheben oder weiterschicken.';

  @override
  String get supplyBuild => 'Schneller bauen';

  @override
  String get supplySave => 'Aufheben';

  @override
  String get supplySend => 'Weiterschicken';

  @override
  String get supplyBuildHint =>
      'Jeder Nachschub spart hier einen Zug. Hast du zu viele Einheiten, hilft er zuerst dagegen.';

  @override
  String get supplySaveHint =>
      'Bleibt im Lager, bis du zu viele Einheiten hast. Dann versorgt jeder einen Zug lang 4 davon.';

  @override
  String get supplySendHint =>
      'Alles geht von selbst in eine andere Stadt, 4 Felder pro Zug.';

  @override
  String get chooseSupplyRoute =>
      'Tippe auf die eigene Stadt, die den Nachschub bekommt.';

  @override
  String get supplyRouteSet => 'Nachschub geht jetzt von selbst dorthin.';

  @override
  String get setOilRoute => 'Nachschub schicken';

  @override
  String get clearOilRoute => 'Zur nächsten Stadt';

  @override
  String evSuppliesLost(int amount, String city) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: '$amount Nachschub',
      one: '1 Nachschub',
    );
    return '$_temp0 verloren: $city gehört dir nicht mehr';
  }

  @override
  String evSupplyRelief(int n) {
    return 'Zu viele Einheiten: $n Nachschub verbraucht';
  }

  @override
  String evSupplyHurried(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Züge',
      one: '1 Zug',
    );
    return 'Nachschub spart $_temp0 beim Bauen';
  }

  @override
  String supplyStored(int n) {
    return '$n auf Lager';
  }

  @override
  String supplyComing(int n, int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'nächster in $turns Zügen',
      one: 'nächster im nächsten Zug',
    );
    return '$n unterwegs, $_temp0';
  }

  @override
  String scrapStored(int n, int max) {
    return 'Schrott $n von $max';
  }

  @override
  String oilfieldRelieves(int n) {
    return 'versorgt $n Einheiten';
  }

  @override
  String oilfieldPumps(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Zügen',
      one: '1 Zug',
    );
    return 'Nachschub in $_temp0';
  }

  @override
  String disbandScrap(int n) {
    return 'Ergibt $n Schrott. Aus 6 Schrott wird hier ein Nachschub.';
  }

  @override
  String get manualEconomyText =>
      'Auf manchen Feldern gibt es Rohstoffe, auch in flachem Wasser. Du siehst sie, sobald du das Feld erkundet hast. In der Nähe jeder Startstadt liegt mindestens eines.\n\nPioniere und Seepioniere bauen dort in 12 Zügen ein Ölfeld.';

  @override
  String get manualOilText =>
      'Ein Ölfeld arbeitet von selbst. Hast du mehr Einheiten, als deine Städte versorgen können, versorgt es 4 davon. Sonst fördert es Nachschub, den ersten nach 12 Zügen, dann alle 10, und schickt ihn in die nächste Stadt. Tippe es an, um eine andere zu wählen.\n\nEs zählt selbst als Einheit und wehrt sich nur schwach. Gegner können es zerstören, aber nicht übernehmen.';

  @override
  String get manualSupplyText =>
      'Nachschub liegt im Lager einer Stadt und wird zu Beginn deines Zuges gebraucht. Hast du zu viele Einheiten, versorgt jeder einen Zug lang 4 davon, egal in welcher Stadt er liegt. Was übrig bleibt, spart der Stadt je einen Zug beim Bauen.\n\nIm Stadtfenster kannst du das ändern: „Aufheben“ spart ihn für später, „Weiterschicken“ bringt alles in eine andere Stadt. Unterwegs schafft er 4 Felder pro Zug. Fällt das Ziel, ist er verloren.\n\nStädte können Nachschub auch selbst herstellen. Das lohnt sich, wenn eine ruhige Stadt für eine an der Front arbeiten soll.';

  @override
  String get manualScrapText =>
      'Löst du eine Einheit in einer Stadt auf, bleibt Schrott übrig, umso mehr, je länger ihr Bau dauert. Aus 6 Schrott wird im nächsten Zug ein Nachschub.';

  @override
  String get volume => 'Lautstärke';

  @override
  String get licenses => 'Lizenzen';

  @override
  String get licensesHint =>
      'Freie Software und Klänge, die in der App stecken';

  @override
  String get domainLand => 'An Land';

  @override
  String get domainAir => 'In der Luft';

  @override
  String get domainSea => 'Auf See';

  @override
  String get domainOrbit => 'Im All';

  @override
  String get legal => 'Impressum und Datenschutz';

  @override
  String legalese(String url) {
    return '© 2026 Christoph Bayer\nFreie Software unter der GNU GPL, Version 3, ohne jede Gewährleistung.\nQuellcode: $url';
  }

  @override
  String get stats => 'Statistik';

  @override
  String statsTotal(int won, int lost) {
    return '$won gewonnen, $lost verloren';
  }

  @override
  String statsQuota(String share, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$share von $n Kämpfen gewonnen',
      one: '$share von 1 Kampf gewonnen',
    );
    return '$_temp0';
  }

  @override
  String get statsAttacks => 'Eigene Angriffe';

  @override
  String get statsDefenses => 'Verteidigungen';

  @override
  String get statsByUnit => 'Nach Einheiten';

  @override
  String statsAttackOf(int won, int lost) {
    return 'Angriff: $won gewonnen, $lost verloren';
  }

  @override
  String statsDefenseOf(int won, int lost) {
    return 'Verteidigung: $won gewonnen, $lost verloren';
  }

  @override
  String get statsCities => 'Städte';

  @override
  String get statsCaptured => 'Erobert';

  @override
  String get statsBombed => 'Mit Bomben oder Geschützen getroffen';

  @override
  String get statsFailed => 'Gescheiterte Angriffe';

  @override
  String get statsHeld => 'Angreifer abgewehrt';

  @override
  String get statsCityLost => 'An Gegner verloren';

  @override
  String get statsFire => 'Beschuss';

  @override
  String get statsFireWon => 'Gegner zerstört';

  @override
  String get statsFireLost => 'Eigene Einheiten verloren';

  @override
  String get statsNone => 'Noch keine Kämpfe zwischen Einheiten.';

  @override
  String statsSince(int n) {
    return 'Gezählt ab Zug $n';
  }

  @override
  String get statsMissing =>
      'Für diese Partie gibt es keine Zahlen. Der Server zählt sie erst ab Version 0.41.0.';

  @override
  String get reachReturn => 'mit Rückflug';

  @override
  String get reachOneWay => 'ohne Rückflug';

  @override
  String get allActions => 'Alle Befehle';

  @override
  String get planStep => 'Auf dieses Feld ziehen';

  @override
  String get planAttack => 'Angriff';

  @override
  String planRoad(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Felder',
      one: '1 Feld',
    );
    return 'Straße über $_temp0';
  }

  @override
  String get planRally => 'Neue Einheiten gehen hierher.';

  @override
  String get planFireBlind => 'Hier ist kein Ziel bekannt. Trotzdem feuern?';

  @override
  String get planStrikeBlind =>
      'Hier ist kein Ziel bekannt. Trotzdem einschlagen?';

  @override
  String get planReturns => 'Der Treibstoff reicht auch für den Rückflug.';

  @override
  String get planNoReturn =>
      'Kein Rückflug möglich: hält am letzten Umkehrpunkt an.';

  @override
  String get planLastChance => 'Ab hier gibt es kein Zurück mehr!';

  @override
  String get planTooFar => 'So weit reicht der Treibstoff nicht.';

  @override
  String get planNoRefuel =>
      'Hier am Startpunkt kann die Einheit nicht tanken.';

  @override
  String get deselect => 'Abwählen';

  @override
  String get planBoard => 'An Bord gehen';

  @override
  String get pickInstead => 'Oder stattdessen auswählen:';

  @override
  String evPassed(String unit, String name) {
    return 'Vorbeigekommen: $unit ($name)';
  }

  @override
  String get areas => 'Sammelflächen';

  @override
  String get areasNone =>
      'Noch keine. Sobald es eine gibt, schicken alle Städte ihre neuen Einheiten zur nächsten mit freiem Platz.';

  @override
  String get areasHint =>
      'Neue Einheiten gehen zur nächsten erreichbaren Fläche mit freiem Platz und warten dort. In jeder Stadt kannst du das ändern.';

  @override
  String get areaNew => 'Sammelfläche anlegen';

  @override
  String areaName(String name) {
    return 'Sammelfläche $name';
  }

  @override
  String get areaChange => 'Ändern';

  @override
  String get areaRemove => 'Entfernen';

  @override
  String get areaSend => 'Losschicken';

  @override
  String get areaWake => 'Wecken';

  @override
  String get areaEmpty => 'Noch niemand da.';

  @override
  String areaComing(int count) {
    return '$count unterwegs';
  }

  @override
  String areaRoomLand(int count) {
    return 'Platz für $count an Land';
  }

  @override
  String areaRoomSea(int count) {
    return '$count auf dem Wasser';
  }

  @override
  String get areaNoRoom => 'Hier ist kein Platz bekannt.';

  @override
  String areaSize(int side) {
    return '$side × $side Felder. Ziehe am Rand für die Größe, in der Mitte zum Verschieben.';
  }

  @override
  String get areaCallsNever =>
      'Bescheid geben, wenn genug Einheiten da sind: aus';

  @override
  String areaCallsAt(int count) {
    return 'Bescheid ab $count';
  }

  @override
  String get areaChoose => 'Tippe auf die Mitte der Sammelfläche.';

  @override
  String get areaSet => 'Neue Einheiten gehen jetzt zur nächsten Sammelfläche.';

  @override
  String get areaFull => 'Keine erreichbare Sammelfläche hat noch Platz.';

  @override
  String get areaNearest => 'Zur Sammelfläche';

  @override
  String get areaStay => 'Jedes Mal fragen';

  @override
  String get areaOwnPoint => 'Der eigene Sammelpunkt geht vor.';

  @override
  String get newUnits => 'Neue Einheiten';

  @override
  String get orderGather => 'Zur Sammelfläche';

  @override
  String groupChoose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einheiten',
      one: '1 Einheit',
    );
    return 'Tippe auf das Ziel für $_temp0.';
  }

  @override
  String groupPlan(int count, int all) {
    String _temp0 = intl.Intl.pluralLogic(
      all,
      locale: localeName,
      other:
          '$count von $all Einheiten gehen dorthin. Jede bekommt ihr eigenes Feld.',
      one: 'Die Einheit geht dorthin.',
    );
    return '$_temp0';
  }

  @override
  String evHaltRoom(String unit) {
    return '$unit: Keine erreichbare Sammelfläche hat noch Platz';
  }

  @override
  String evAreaTroops(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Landeinheiten sind',
      one: '1 Landeinheit ist',
    );
    return 'Sammelfläche $name: $_temp0 da';
  }

  @override
  String evAreaShips(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Schiffe sind',
      one: '1 Schiff ist',
    );
    return 'Sammelfläche $name: $_temp0 da';
  }

  @override
  String get less => 'Weniger';

  @override
  String get more => 'Mehr';

  @override
  String get save => 'Speichern';

  @override
  String get areaGuard => 'Alle auf Wache';

  @override
  String get escortEnd => 'Geleit beenden';

  @override
  String get escortResumes => 'Geht am Zugende zurück ins Geleit';

  @override
  String areaCallsWhen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bescheid geben, sobald $count Einheiten da sind',
      one: 'Bescheid geben, sobald 1 Einheit da ist',
    );
    return '$_temp0';
  }

  @override
  String get areaCallsHint =>
      'Steht dann im Bericht und hält das Vorspulen an. Landeinheiten und Schiffe zählen getrennt.';

  @override
  String get areaForBoth => 'Land und Wasser';

  @override
  String get areaForLand => 'Nur Land';

  @override
  String get areaForSea => 'Nur Wasser';

  @override
  String get areaStayHint =>
      'Neue Einheiten warten in der Stadt auf deinen Befehl.';

  @override
  String evBuiltIn(String city, String unit) {
    return '$city hat gebaut: $unit';
  }

  @override
  String placeIn(String city) {
    return 'in $city';
  }

  @override
  String placeNear(String city) {
    return 'bei $city';
  }

  @override
  String get showCityNames => 'Städtenamen';

  @override
  String get playAgain => 'Noch einmal';

  @override
  String get playAgainHint => 'Gleiche Regeln, Gegner und Kartengröße.';

  @override
  String get newMap => 'Neue Karte';

  @override
  String get sameMap => 'Dieselbe Karte';

  @override
  String get enemyMovesTitle => 'Was die Gegner in deiner Sicht getan haben';

  @override
  String get marchSkip => 'Tippen überspringt';

  @override
  String get showEnemyMoves => 'Gegnerische Züge zeigen';

  @override
  String get showEnemyMovesHint =>
      'Zu Beginn deines Zuges bewegen sich die Gegner, die du gesehen hast, noch einmal kurz über die Karte.';

  @override
  String get pickMore => 'Mehrere wählen';

  @override
  String get pickOnMap => 'Auf der Karte';

  @override
  String get pickHint =>
      'Tippe auf Einheiten oder ziehe einen Rahmen um sie. Zwei Finger verschieben die Karte.';

  @override
  String pickedN(int count) {
    return '$count gewählt';
  }

  @override
  String get capturedBuild => 'Eroberte Städte bauen sofort';

  @override
  String get capturedAsk => 'Jedes Mal fragen';

  @override
  String capturedBuilds(String city, String unit) {
    return '$city baut jetzt: $unit';
  }

  @override
  String turningPoint(int n, String name) {
    return 'Wendepunkt in Zug $n: Ab da hatte $name immer die meisten Städte.';
  }

  @override
  String bestUnit(String unit, int won, int lost) {
    String _temp0 = intl.Intl.pluralLogic(
      won,
      locale: localeName,
      other: '$won Kämpfe',
      one: '1 Kampf',
    );
    return 'Erfolgreichste Einheit: $unit, $_temp0 gewonnen, $lost verloren.';
  }

  @override
  String get openGames => 'Offene Partien';

  @override
  String get openGamesHint =>
      'Partien, denen jeder beitreten kann. Die Namen siehst du nach dem Beitreten.';

  @override
  String get openGamesNone =>
      'Gerade wartet hier keine Partie auf Mitspieler. Mach den Anfang und lass deine für alle sichtbar.';

  @override
  String freeSeats(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Plätze frei',
      one: '1 Platz frei',
    );
    return '$_temp0';
  }

  @override
  String openGameSeats(int humans, int free) {
    return '$humans dabei, $free frei';
  }

  @override
  String invitedSeats(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Plätze für Eingeladene',
      one: '1 Platz für Eingeladene',
    );
    return '$_temp0';
  }

  @override
  String computerSeats(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Computer',
      one: '1 Computer',
    );
    return '$_temp0';
  }

  @override
  String unevenEfficiency(String list) {
    return 'Nicht alle gleich stark. $list';
  }

  @override
  String get visibleToAll => 'Für alle sichtbar';

  @override
  String get visibleToAllHint =>
      'Die Partie steht unter „Offene Partien“, ohne Namen. Freunde einladen kannst du trotzdem.';

  @override
  String get seatForAll => 'Für alle';

  @override
  String get seatInvited => 'Nur mit Einladung';

  @override
  String get seatFreeForAll => 'Freier Platz für alle';

  @override
  String get seatFreeInvited => 'Freier Platz für Eingeladene';

  @override
  String get visibleNeedsSeat =>
      'Ist kein Platz für alle, erscheint die Partie nicht in der Liste.';

  @override
  String get visibleNeedsLimit =>
      'Ohne Zeitlimit hält jeder, der nicht mehr kommt, die Partie auf.';

  @override
  String get listedHint =>
      'Diese Partie steht auch unter „Offene Partien“. Ist der letzte freie Platz besetzt, geht es los.';

  @override
  String openMap(int width, int height, int land) {
    return '$width × $height Felder, $land % Land';
  }

  @override
  String seatN(int n) {
    return 'Platz $n';
  }

  @override
  String get shareMap => 'Karte teilen';

  @override
  String get shareMapHint =>
      'Mit diesem Code beginnt ein anderes Gerät auf genau dieser Karte, mit denselben Regeln und Startplätzen. Eingeben oder scannen lässt er sich unter „Neues Spiel“.';

  @override
  String get shareNewMap => 'Karte für Freunde würfeln';

  @override
  String get shareNewMapHint =>
      'Mit den Einstellungen oben. Alle bekommen dieselbe Karte, und ihr vergleicht am Ende.';

  @override
  String get copyCode => 'Code kopieren';

  @override
  String get enterMap => 'Karte von Freunden';

  @override
  String get enterMapHint => 'Gib den Code ein, den du bekommen hast.';

  @override
  String get mapCodeInvalid =>
      'Das ist kein Karten-Code dieser Version. Prüfe ihn auf Tippfehler.';

  @override
  String sharedMap(String code) {
    return 'Karte $code';
  }

  @override
  String get sharedMapHint =>
      'Regeln, Spielerzahl, Effizienz und Karte stehen fest. Namen und Gegner wählst du selbst.';

  @override
  String get dropMap => 'Andere Karte';

  @override
  String playersN(int n) {
    return '$n Spieler';
  }

  @override
  String get career => 'Bilanz';

  @override
  String careerScore(int won, int lost) {
    return '$won gewonnen, $lost verloren';
  }

  @override
  String get careerRivals => 'Stärkster Gegner';

  @override
  String get careerDeeds => 'Auf dem Schlachtfeld';

  @override
  String get careerFights => 'Gewonnene Gefechte';

  @override
  String get rivalHuman => 'Mensch';

  @override
  String get awardFirstCity => 'Erste Eroberung';

  @override
  String get awardFirstCityHint => 'Eine Stadt erobert';

  @override
  String get awardFirstWin => 'Erster Sieg';

  @override
  String get awardFirstWinHint => 'Eine Partie gewonnen';

  @override
  String get awardHardWin => 'Harte Nuss';

  @override
  String get awardHardWinHint => 'Gegen „Schwer“ oder stärker gewonnen';

  @override
  String get awardVeryHardWin => 'Gegen jede Chance';

  @override
  String get awardVeryHardWinHint => 'Gegen „Sehr schwer“ gewonnen';

  @override
  String get awardHumanWin => 'Von Mensch zu Mensch';

  @override
  String get awardHumanWinHint => 'Online gegen einen Menschen gewonnen';

  @override
  String get awardThreeRivals => 'Einer gegen drei';

  @override
  String get awardThreeRivalsHint => 'Gegen drei Gegner gewonnen';

  @override
  String get awardLargeMap => 'Weltreich';

  @override
  String get awardLargeMapHint => 'Auf einer großen Karte gewonnen';

  @override
  String get awardQuickWin => 'Im Eiltempo';

  @override
  String awardQuickWinHint(int turns) {
    return 'In höchstens $turns Zügen gewonnen';
  }

  @override
  String get awardNoCityLost => 'Unbezwungen';

  @override
  String get awardNoCityLostHint => 'Gewonnen, ohne eine Stadt zu verlieren';

  @override
  String get awardTenWins => 'Feldherr';

  @override
  String get awardTenWinsHint => 'Zehn Partien gewonnen';

  @override
  String get awardAllRules => 'Kennt alle Regeln';

  @override
  String get awardAllRulesHint => 'Mit jedem Regelsatz gewonnen';

  @override
  String get awardHundredCities => 'Hundert Städte';

  @override
  String get awardHundredCitiesHint => 'Insgesamt hundert Städte erobert';

  @override
  String get liveMap => 'Lebendige Karte';

  @override
  String get liveMapHint =>
      'Rauch und Wracks nach Kämpfen, bewegtes Wasser. Im Stromsparmodus steht beides still.';

  @override
  String get useMap => 'Übernehmen';

  @override
  String get careerCities => 'Eroberte Städte';

  @override
  String get campaignTitle => 'Der Nebelkrieg';

  @override
  String get campaignIntro =>
      'Die Inselrepublik Halmar lebt vom Handel. Das Reich Varn im Osten rüstet seit Jahren auf. In einer nebligen Herbstnacht landet Varn auf der Insel Sandvik. Du führst Halmars Streitkräfte, sechs Missionen lang.';

  @override
  String get campaignHint =>
      'Jede Mission hat ihre eigene Aufstellung, mitgenommen wird nichts. Sterne sammelst du auch nacheinander. Wer zweimal scheitert, darf weiterziehen.';

  @override
  String missionN(int n, String name) {
    return 'Mission $n: $name';
  }

  @override
  String get missionLocked => 'Noch verschlossen';

  @override
  String get missionNext => 'Nächste Mission';

  @override
  String get missionAgain => 'Noch einmal';

  @override
  String get missionWon => 'Auftrag erfüllt';

  @override
  String get missionLost => 'Auftrag gescheitert';

  @override
  String get missionLostTime => 'Die Zeit ist abgelaufen.';

  @override
  String get missionLostForces =>
      'Mit diesen Kräften ist das Ziel nicht mehr zu erreichen.';

  @override
  String get missionMaySkip =>
      'Die nächste Mission steht dir jetzt trotzdem offen.';

  @override
  String missionLimit(int n) {
    return 'Frist: $n Züge';
  }

  @override
  String get missionEasy => 'Leicht';

  @override
  String get missionNormal => 'Normal';

  @override
  String get missionHard => 'Schwer';

  @override
  String missionWonOn(String level) {
    return 'Geschafft auf „$level“';
  }

  @override
  String missionLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'noch $n Züge',
      one: 'letzter Zug',
    );
    return '$_temp0';
  }

  @override
  String goalCities(int n, int all) {
    return 'Städte: $n von $all';
  }

  @override
  String goalAshore(int n, int all) {
    return 'An Land: $n von $all Armeen';
  }

  @override
  String goalHold(String city) {
    return '$city halten';
  }

  @override
  String get goalSink => 'Schlachtschiff versenken';

  @override
  String bonusWithin(int n) {
    return 'In höchstens $n Zügen';
  }

  @override
  String get sandvikName => 'Nebel über Sandvik';

  @override
  String get sandvikGoal =>
      'Erobere alle drei Städte der Insel: Sandvik, Torsund und Kieley.';

  @override
  String get sandvikBefore =>
      'Seit heute Nacht antwortet Sandvik nicht mehr. Ein Fischer hat fremde Schiffe im Nebel gesehen. Vier Armeen sind schon auf See. Hol die Insel zurück, bevor Varn sich dort eingräbt.';

  @override
  String get sandvikAfter =>
      'Sandvik ist frei. In der Kommandantur liegt eine Seekarte, auf der Brennholm rot eingekreist ist. Daneben steht ein Datum: übermorgen.';

  @override
  String get sandvikKeep => 'Transporter und Zerstörer vom Anfang überleben';

  @override
  String get brennholmName => 'Haltet Brennholm';

  @override
  String get brennholmGoal =>
      'Halte Brennholm, bis die Flotte kommt. Fällt die Stadt, ist alles verloren.';

  @override
  String get brennholmBefore =>
      'Varn kommt von zwei Seiten. Die Flotte braucht einen Monat bis hierher. Bis dahin ist Brennholm auf sich gestellt.';

  @override
  String get brennholmAfter =>
      'Der Strand ist gehalten. Aber auf der belagerten Insel Ostkap gehen die Vorräte zu Ende, und der Weg dorthin führt durch Varns Gewässer.';

  @override
  String get brennholmOwns => 'Südhaven gehört am Ende dir';

  @override
  String get brennholmHunt => 'Beide Transporter der ersten Welle versenkt';

  @override
  String get convoyName => 'Der Geleitzug';

  @override
  String get convoyGoal => 'Bring sechs Armeen auf der Insel Ostkap an Land.';

  @override
  String get convoyBefore =>
      'Zwei Transporter, zehn Armeen, drei Begleitschiffe. Der kurze Weg führt mitten hindurch, dort lauern U-Boote. Der Umweg kostet Zeit. Entscheide selbst.';

  @override
  String get convoyAfter =>
      'Ostkap hält. Die Überlebenden berichten von einem Schlachtschiff, das allein eine ganze Vorhut vernichtet hat. Die Matrosen nennen es die Eiserne Krähe.';

  @override
  String get convoyKeep => 'Bis dahin keine der zehn Armeen verloren';

  @override
  String get convoyHunt => 'Beide U-Boote versenkt';

  @override
  String get crowName => 'Die Eiserne Krähe';

  @override
  String get crowGoal => 'Finde und versenke das Schlachtschiff.';

  @override
  String get crowBefore =>
      'Die Krähe ist auf eine Mine gelaufen. Zuletzt wurde sie östlich von Mittelgrund gesehen. In fünf Wochen ist sie wieder voll einsatzbereit, so verwundbar wie jetzt wird sie nie wieder sein.';

  @override
  String get crowAfter =>
      'Ohne die Krähe ist Varns Küste offen. Zum ersten Mal in diesem Krieg fahren die Schiffe nach Osten.';

  @override
  String get crowKeep => 'Der Träger überlebt';

  @override
  String get shipyardsName => 'Hinter den Linien';

  @override
  String get shipyardsGoal => 'Besitze Kolm und Rasvik zur selben Zeit.';

  @override
  String get shipyardsBefore =>
      'In Kolm und Rasvik baut Varn die Schiffe für das Frühjahr. Zwölf Armeen gehen heute Nacht an Land. Eine eigene Stadt hast du dort nicht, aber wer eine erobert, kann in ihr bauen.';

  @override
  String get shipyardsAfter =>
      'Die Werften stehen still. Varn bietet Verhandlungen an und zieht gleichzeitig Truppen vor der Hauptstadt zusammen. Halmar antwortet nicht mehr mit Briefen.';

  @override
  String get shipyardsOwns => 'Dann gehört dir auch Eisental';

  @override
  String get varnstadtName => 'Varns letzter Hafen';

  @override
  String get varnstadtGoal => 'Erobere die Hauptstadt Varnstadt.';

  @override
  String get varnstadtBefore =>
      'Eine Stadt noch. Sie ist besser geschützt als jede zuvor, und diesmal weiß Varn, dass wir kommen.';

  @override
  String get varnstadtAfter =>
      'Am Morgen hebt sich der Nebel über Varnstadt. Zum ersten Mal seit dem Herbst sieht man bis zum Horizont, und dort ist nichts als Wasser.';

  @override
  String get varnstadtOwns =>
      'Halmar, Lindhaven und Brennholm gehören am Ende dir';

  @override
  String missionLostCity(String city) {
    return '$city ist gefallen.';
  }

  @override
  String get missionLostGaveUp => 'Du hast den Auftrag abgebrochen.';

  @override
  String get trainingTitle => 'Grundausbildung';

  @override
  String get trainingIntro =>
      'Ein Jahr vor dem Krieg. Du bist neu an der Marineschule von Lindhaven. Acht kurze Übungen zeigen dir Schritt für Schritt, wie Fogfront gespielt wird.';

  @override
  String get trainingHint =>
      'Hinweise erscheinen, sobald sie helfen. Es gibt keine Frist, und du kannst jede Übung beliebig oft und in jeder Reihenfolge spielen.';

  @override
  String get trainingDone => 'Ausbildung bestanden. Der Nebelkrieg wartet.';

  @override
  String get trainingShort => 'Das Spiel lernen, in acht kurzen Übungen';

  @override
  String get trainingStart => 'Neu hier? Fang hier an.';

  @override
  String get fogWarShort => 'Sechs Missionen im Krieg zwischen Halmar und Varn';

  @override
  String get campaignNew => 'Neu hier? Die Lehrgänge zeigen dir das Spiel.';

  @override
  String get lessonEndMoves =>
      'Alle Armeen sind für diesen Zug fertig. Tippe auf „Zug beenden“, dann können sie weiterziehen.';

  @override
  String get lessonDestroyer =>
      'Zerstörer sind schnell und sehen auch U-Boote. Lass ihn vorausfahren, damit deine anderen Schiffe nicht überrascht werden.';

  @override
  String get goalFind => 'Versteckte Stadt finden';

  @override
  String get goalSinkAll => 'Transporter versenken';

  @override
  String get stepsName => 'Erste Schritte';

  @override
  String get stepsGoal =>
      'Führe deine Armeen nach Moorby und erobere die Stadt.';

  @override
  String get stepsBefore =>
      'Fünf Armeen, eine freie Stadt, kein Gegner weit und breit. Hier lernst du, wie man zieht und wie man eine Stadt einnimmt.';

  @override
  String get stepsAfter =>
      'Moorby gehört dir. Jede eroberte Stadt kostet eine Armee, sie bleibt als Besatzung zurück. Deshalb brauchst du Nachschub, und den bauen Städte.';

  @override
  String get townName => 'Die eigene Stadt';

  @override
  String get townGoal =>
      'Baue Armeen und erobere die freien Städte Moorby und Ekwall.';

  @override
  String get townBefore =>
      'Lindhaven ist deine Stadt. Sie baut, was du ihr sagst, und jede weitere Stadt baut mit.';

  @override
  String get townAfter =>
      'Drei Städte bauen schneller als eine. Mehr Städte, mehr Einheiten: Darum dreht sich das ganze Spiel.';

  @override
  String get overseasName => 'Übers Meer';

  @override
  String get overseasGoal =>
      'Setze mit dem Transporter über und erobere Strandby.';

  @override
  String get overseasBefore =>
      'Strandby liegt auf der Nachbarinsel. Im Hafen von Lindhaven warten ein Transporter und fünf Armeen.';

  @override
  String get overseasAfter =>
      'Beladen, übersetzen, ausladen: So beginnt fast jede Eroberung. Bisher hat sich niemand gewehrt. Das ändert sich jetzt.';

  @override
  String get contactName => 'Feindberührung';

  @override
  String get contactGoal => 'Erobere Rotby, die Stadt der Übungsgegner.';

  @override
  String get contactBefore =>
      'Das rote Team stellt den Gegner. Achte vor jedem Angriff auf die Siegchance. Dein Zerstörer ist beschädigt und muss in den Hafen.';

  @override
  String get contactAfter =>
      'Gut gekämpft. Wer mit mehreren Armeen angreift, verlässt sich nicht auf sein Glück.';

  @override
  String get fogName => 'Im Nebel';

  @override
  String get fogGoal => 'Finde die versteckte Stadt Nebelby und erobere sie.';

  @override
  String get fogBefore =>
      'Ab jetzt siehst du nur, was deine Einheiten sehen. Zwei Jäger helfen dir beim Suchen. Achte auf ihren Treibstoff.';

  @override
  String get fogAfter =>
      'Gefunden und genommen. Aufklärung kostet Zeit, aber Überraschungen kosten mehr.';

  @override
  String get depthsName => 'Unter Wasser';

  @override
  String get depthsGoal => 'Versenke beide Transporter des roten Teams.';

  @override
  String get depthsBefore =>
      'Das rote Team will auf deiner Insel landen. Deine beiden U-Boote sind schwer zu sehen, aber auch drüben ist eins unterwegs.';

  @override
  String get depthsAfter =>
      'Kein roter Soldat hat trockene Füße behalten. Ein Transporter mit Ladung ist immer das lohnendste Ziel.';

  @override
  String get capitalsName => 'Zwei Hauptstädte';

  @override
  String get capitalsGoal => 'Erobere die rote Hauptstadt Rotburg.';

  @override
  String get capitalsBefore =>
      'Heute gilt eine Zusatzregel: Wer seine Hauptstadt verliert, hat verloren. Rotby und Rotfels kannst du also links liegen lassen. Aber pass auf Lindhaven auf, für dich gilt dasselbe.';

  @override
  String get capitalsAfter =>
      'Mit Rotburg fällt das ganze rote Team, auch ohne die anderen Städte. In eigenen Partien schaltest du „Hauptstadt“ bei den Regeln ein.';

  @override
  String get carrierName => 'Der Träger';

  @override
  String get carrierGoal => 'Erobere die Inselfestung Rotburg.';

  @override
  String get carrierBefore =>
      'Die Abschlussprüfung. Ein Träger mit fünf Jägern, ein voller Transporter, zwei Begleitschiffe. Alles, was du gelernt hast, in einem Angriff.';

  @override
  String get carrierAfter =>
      'Prüfung bestanden, Lindhaven salutiert. Genieß die ruhigen Tage: Im Osten rüstet Varn auf.';

  @override
  String get campaignDone => 'Der Krieg ist vorbei.';

  @override
  String missionStars(int n, int all) {
    return '$n von $all Sternen';
  }

  @override
  String careerBest(String unit) {
    return 'Erfolgreichste Einheit: $unit';
  }

  @override
  String get careerHint =>
      'Zählt beendete Partien, die du allein an diesem Gerät gespielt hast, auch online. Missionen haben ihre eigenen Erfolge und zählen sonst nicht, ebenso Partien auf eigenen Karten und zu mehreren an einem Gerät. Aufgeben zählt als Niederlage. Alles bleibt auf diesem Gerät und ist in der Sicherung enthalten.';

  @override
  String get manualCampaignText =>
      '„Missionen“ auf dem Startbildschirm hat vier Bereiche. Überall steht, nach welchen Regeln gespielt wird, und oben kannst du danach filtern.\n\n„Kampagnen“ erzählen eine Geschichte, Mission für Mission: „Der Nebelkrieg“ mit den Regeln „Original“, „Das Hochland“ mit „Erweitert“ und „Sturmvogel“ mit „Experte“. Jede Mission öffnet die nächste. Wer zweimal scheitert, darf trotzdem weiterziehen.\n\n„Szenarien“ sind einzelne Partien mit besonderer Ausgangslage. Sie sind alle von Anfang an offen.\n\n„Lehrgänge“ bringen dir das Spiel mit kurzen Übungen und Hinweisen bei: die „Grundausbildung“ für „Basis“ und „Original“, der „Aufbaulehrgang“ für „Erweitert“ und der „Meisterlehrgang“ für „Experte“. Zu jeder Option gibt es eine Übung, die für die „Hauptstadt“ schon in der Grundausbildung.\n\nUnter „Eigene“ stehen Karten, Szenarien und Kampagnen, die du selbst gemacht hast. Dazu gibt es ein eigenes Kapitel.\n\nJede Mission hat einen Auftrag, er steht über der Karte. Ein goldener Rahmen zeigt, um welche Städte es geht. Ein Tipp auf den Auftrag zeigt alles noch einmal.\n\nIn Kampagnen und Szenarien gibt es außerdem eine Frist und zwei Zusatzaufgaben, die je einen Stern bringen. Die Schwierigkeit wählst du vor jeder Mission: Sie ändert den Computer und die Frist. In der Bilanz zählen Missionen nicht, aber es gibt eigene Auszeichnungen dafür.';

  @override
  String get passesName => 'Über die Berge';

  @override
  String get passesGoal => 'Erobere Bergrot jenseits der Berge.';

  @override
  String get passesBefore =>
      'Gipfel versperren den direkten Weg. Armeen kommen in der Mitte über das Gebirge, Panzer müssen im Norden herum.';

  @override
  String get passesAfter =>
      'Das Gelände entscheidet, wer wo durchkommt und wer Deckung hat. Ein Blick auf die Karte vor dem Abmarsch spart viele Züge.';

  @override
  String get workshopsName => 'Drei Werkstätten';

  @override
  String get workshopsGoal => 'Stelle drei Panzer auf.';

  @override
  String get workshopsBefore =>
      'Nicht jede Stadt kann alles gleich gut. Panzerau baut Panzer besonders schnell, Lindhaven Jäger, und Moorby arbeitet nur mit 70 %. Verteile die Aufträge klug.';

  @override
  String get workshopsAfter =>
      'Drei Panzer sind bereit. Wer jede Stadt das bauen lässt, was sie am besten kann, hat bald die größere Streitmacht.';

  @override
  String get bombingName => 'Bomber im Anflug';

  @override
  String get bombingGoal => 'Versenke beide Transporter.';

  @override
  String get bombingBefore =>
      'Zwei Transporter halten auf Lindhaven zu, ein Zerstörer begleitet sie. Sechs Bomber stehen bereit. Achte auf den Treibstoff, sie müssen auch zurück.';

  @override
  String get bombingAfter =>
      'Beide Transporter sind gesunken, und kein Gegner kam an Land. Gegen Schiffe ist kaum etwas so stark wie Bomber.';

  @override
  String get outpostName => 'Der Fliegerhorst';

  @override
  String get outpostGoal => 'Baue einen Fliegerhorst auf der Insel im Osten.';

  @override
  String get outpostBefore =>
      'Von Lindhaven aus kommen deine Jäger nicht weit. Setze mit drei Armeen über und lass eine davon einen Landeplatz bauen.';

  @override
  String get outpostAfter =>
      'Der Fliegerhorst steht. Er hat eine Armee gekostet und bringt deine Flugzeuge ein ganzes Stück näher an den Gegner.';

  @override
  String get pincerName => 'Alles zusammen';

  @override
  String get pincerGoal => 'Erobere Rotburg und Rotby.';

  @override
  String get pincerBefore =>
      'Panzer, Armeen, Bomber und Jäger: Diesmal hast du alles. Zwei Städte auf der Insel gegenüber warten auf dich, und sie sind besetzt.';

  @override
  String get pincerAfter =>
      'Beide Städte gehören dir. Mehr braucht es nicht für eine Partie nach den Regeln „Erweitert“.';

  @override
  String get barrageName => 'Feuer aus der Ferne';

  @override
  String get barrageGoal => 'Erobere Rotfels.';

  @override
  String get barrageBefore =>
      'Im Wald vor Rotfels haben sich Gegner in Deckung begeben. Drei leichte Geschütze treffen sie aus zwei Feldern Entfernung. Erst feuern, dann vorrücken.';

  @override
  String get barrageAfter =>
      'Rotfels ist gefallen. Wer schießt, bevor er stürmt, verliert weniger Armeen.';

  @override
  String get trenchesName => 'Eingegraben';

  @override
  String get trenchesGoal => 'Halte Lindhaven zwölf Züge lang.';

  @override
  String get trenchesBefore =>
      'Der Gegner kommt von beiden Seiten. Du bist in der Unterzahl, aber du hast Zeit für Gräben.';

  @override
  String get trenchesAfter =>
      'Lindhaven hat gehalten. Eingegrabene Einheiten sind schwer zu treffen, und ausgeruhte kämpfen besser als müde.';

  @override
  String get haulageName => 'Schweres Gerät';

  @override
  String get haulageGoal => 'Erobere Rotwall.';

  @override
  String get haulageBefore =>
      'Schwere Artillerie schießt drei Felder weit, kommt allein aber nicht vom Fleck. Zwei Lastwagen bringen sie nach vorn. Die Flugabwehr hält den Bomber in Rotwall fern.';

  @override
  String get haulageAfter =>
      'Rotwall gehört dir. Lastwagen machen aus einem Geschütz, das nur steht, eines, das den Vormarsch begleitet.';

  @override
  String get paradropName => 'Über die Klippen';

  @override
  String get paradropGoal => 'Erobere Adlerhorst.';

  @override
  String get paradropBefore =>
      'Die Insel im Osten ist nach Westen durch Gipfel geschützt. Drei Hubschrauber und ein Lufttransporter bringen deine Armeen einfach darüber hinweg.';

  @override
  String get paradropAfter =>
      'Adlerhorst ist gefallen, ohne ein einziges Schiff. Aus der Luft gibt es keine Küste, die sicher ist.';

  @override
  String get stalkingName => 'Auf Tauchstation';

  @override
  String get stalkingGoal => 'Versenke beide Transporter.';

  @override
  String get stalkingBefore =>
      'Vier U-Boote sind aufgetaucht unterwegs, und so sieht sie jeder. Getaucht sind sie langsamer, treffen aber dreimal so hart.';

  @override
  String get stalkingAfter =>
      'Beide Transporter sind gesunken. Aufgetaucht kommt man schnell hin, getaucht schlägt man zu.';

  @override
  String get roadworksName => 'Die Passstraße';

  @override
  String get roadworksGoal => 'Erobere Hinterrot.';

  @override
  String get roadworksBefore =>
      'Eine Wand aus Gipfeln, in der Mitte ein Gebirgspass. Panzer kommen dort nur auf einer Straße durch. Lass deine Pioniere drei Felder bauen: vor dem Pass, auf dem Pass und dahinter.';

  @override
  String get roadworksAfter =>
      'Die Straße steht, und die Panzer sind hindurch. Pioniere öffnen Wege, mit denen der Gegner nicht rechnet.';

  @override
  String get orbitingName => 'In der Umlaufbahn';

  @override
  String get orbitingGoal => 'Finde und zerstöre beide schweren Geschütze.';

  @override
  String get orbitingBefore =>
      'Auf der Nachbarinsel stehen zwei schwere Geschütze, aber niemand weiß genau, wo. Der Satellit findet sie, die Raketen erledigen den Rest.';

  @override
  String get orbitingAfter =>
      'Beide Geschütze schweigen. Von oben bleibt nichts verborgen, und eine Rakete braucht keinen Weg über Land.';

  @override
  String get falloutName => 'Verbrannte Erde';

  @override
  String get falloutGoal => 'Lösche Rotfeste aus.';

  @override
  String get falloutBefore =>
      'Rotfeste ist stark besetzt und durch Gipfel geschützt. Vier Atomraketen stehen bereit, aber im Schnitt versagt jede zweite.';

  @override
  String get falloutAfter =>
      'Rotfeste gibt es nicht mehr, und dort wird nie wieder etwas stehen. Eine eroberte Stadt hätte für dich gebaut. Ödland tut das nicht.';

  @override
  String get blackGoldName => 'Schwarzes Gold';

  @override
  String get blackGoldGoal => 'Baue zwei Ölfelder.';

  @override
  String get blackGoldBefore =>
      'Unter dieser Insel liegt Öl, an zwei Stellen. Deine Pioniere bauen Ölfelder darauf, und die liefern Nachschub für deine Städte.';

  @override
  String get blackGoldAfter =>
      'Beide Ölfelder stehen. Ihr Nachschub lässt deine Städte schneller bauen, solange niemand sie dir wegnimmt.';

  @override
  String get advancedTitle => 'Aufbaulehrgang';

  @override
  String get advancedIntro =>
      'Zurück an der Marineschule von Lindhaven. Jetzt zählt das Gelände, es gibt Panzer und Bomber, und keine Stadt gleicht der anderen. Fünf Übungen zeigen dir, worauf es ankommt.';

  @override
  String get advancedShort =>
      'Gelände, Panzer, Bomber und Fliegerhorste in fünf Übungen';

  @override
  String get advancedDone =>
      'Lehrgang bestanden. Zeit für eine Partie nach den Regeln „Erweitert“.';

  @override
  String get lookoutName => 'Der Feldherrnhügel';

  @override
  String get lookoutGoal => 'Finde und zerstöre die drei schweren Geschütze.';

  @override
  String get lookoutBefore =>
      'Hinter der Hügelkette stehen drei schwere Geschütze. Deine Artillerie reicht weiter, als sie sehen kann. Von oben haben deine Armeen den besseren Blick.';

  @override
  String get lookoutAfter =>
      'Alle drei Geschütze schweigen. Wer oben steht, sieht den anderen zuerst.';

  @override
  String get undergrowthName => 'Im Unterholz';

  @override
  String get undergrowthGoal => 'Erobere Waldrot.';

  @override
  String get undergrowthBefore =>
      'Auf der offenen Ebene hält die Flugabwehr Ausschau, und schwere Artillerie schießt auf alles, was sie meldet. Im Norden führt ein breiter Wald fast bis nach Waldrot. Dort sieht man deine Armeen erst aus der Nähe, die des Gegners aber auch.';

  @override
  String get undergrowthAfter =>
      'Waldrot hat dich erst bemerkt, als es zu spät war. Die Geschütze zeigten in die falsche Richtung.';

  @override
  String get expertTitle => 'Meisterlehrgang';

  @override
  String get expertIntro =>
      'Der letzte Lehrgang. Drei Übungen zeigen Artillerie, Gräben und Lastwagen, die für alle Partien nach den Regeln „Experte“ gelten. Danach kommen die Optionen an die Reihe. Nur die Hauptstadt fehlt, die gehört schon zur Grundausbildung.';

  @override
  String get expertShort =>
      'Artillerie, Gräben und Lastwagen, dazu eine Übung je Option';

  @override
  String get expertDone => 'Mehr kann dir hier niemand beibringen.';

  @override
  String get courseHint =>
      'Hinweise erscheinen, sobald sie helfen. Du kannst jede Übung beliebig oft und in jeder Reihenfolge spielen.';

  @override
  String rulesOf(String rules) {
    return 'Regeln: $rules';
  }

  @override
  String get allCampaigns => 'Alle';

  @override
  String goalHave(String unit, int n, int count) {
    return '$unit: $n von $count';
  }

  @override
  String goalRaze(String city) {
    return '$city auslöschen';
  }

  @override
  String get goalSinkGuns => 'Geschütze finden und zerstören';

  @override
  String optionLabel(String options) {
    return 'Option: $options';
  }

  @override
  String get firstSnowName => 'Der erste Schnee';

  @override
  String get firstSnowGoal => 'Erobere Eschental und Steinau.';

  @override
  String get firstSnowBefore =>
      'Zwei Jahre ist Frieden. Nur Marschall Corvin hat Varns Kapitulation nie anerkannt. Mit seinen Panzern hält er das Hochland von Tarn, und nun hat er auch die Küste besetzt. Drei unserer Panzer stehen in Tarnhafen, um das Tal zurückzuholen, bevor der Winter die Wege schließt.';

  @override
  String get firstSnowAfter =>
      'Das Tal ist wieder frei. In Steinau finden wir Kisten voller Winterausrüstung, genug für eine ganze Armee. Corvin hat nicht vor, im Frühjahr aufzugeben.';

  @override
  String get firstSnowKeep => 'Alle drei Panzer vom Anfang überleben';

  @override
  String get eschenPassName => 'Der Eschenpass';

  @override
  String get eschenPassGoal => 'Halte Passheim, bis die Frist abgelaufen ist.';

  @override
  String get eschenPassBefore =>
      'Nur ein schmaler Sattel führt durch das Gebirge, und Passheim liegt genau davor. Corvin schickt alles, was er hat. Unsere Verstärkung braucht noch Wochen. Bis dahin darf niemand durch den Pass.';

  @override
  String get eschenPassAfter =>
      'Als die Verstärkung eintrifft, steht Passheim noch. Vom Pass aus sieht man bei klarem Wetter zwei Landebahnen im Hochland, die auf keiner Karte stehen.';

  @override
  String get eschenPassOwns => 'Auch Lindenau gehört am Ende dir';

  @override
  String get eschenPassHunt =>
      'Beide Panzer an der Spitze des Angriffs zerstören';

  @override
  String get nightRaidName => 'Nachtflug';

  @override
  String get nightRaidGoal => 'Finde und zerstöre beide Fliegerhorste.';

  @override
  String get nightRaidBefore =>
      'Von zwei versteckten Fliegerhorsten aus greifen Corvins Bomber unsere Schiffe an. Solange sie fliegen, kommt kein Nachschub nach Tarn. Fünf Bomber stehen in Tarnhafen bereit, und ein Transporter wartet, falls es vom Boden aus sein muss.';

  @override
  String get nightRaidAfter =>
      'Zwei Feuer im Hochland, dann ist es still am Himmel. Am nächsten Morgen läuft der erste Geleitzug ein, ohne einen Schuss.';

  @override
  String get nightRaidKeep => 'Transporter und Zerstörer vom Anfang überleben';

  @override
  String get ironworksName => 'Die Werke von Eisenthal';

  @override
  String get ironworksGoal => 'Erobere Eisenthal.';

  @override
  String get ironworksBefore =>
      'In Eisenthal laufen Corvins Panzer vom Band, Tag und Nacht. Wer die Werke hat, gewinnt das Hochland. Drei Transporter sind unterwegs, einer davon mit Panzern an Bord.';

  @override
  String get ironworksAfter =>
      'Die Bänder stehen still. In einem verschlossenen Büro liegen Pläne, mit denen niemand etwas anfangen kann. Auf jeder Seite steht dasselbe Wort: Sturmvogel.';

  @override
  String get ironworksOwns => 'Auch Grauberg gehört am Ende dir';

  @override
  String get lastKeepName => 'Krähenfels';

  @override
  String get lastKeepGoal => 'Erobere Corvins Festung Krähenfels.';

  @override
  String get lastKeepBefore =>
      'Corvin hat sich nach Krähenfels zurückgezogen, hinter die höchsten Gipfel von Tarn. Der direkte Weg ist versperrt, die Umwege führen durch Wald und Sumpf. Eisenthal hat er sich zurückgeholt. Nimm dir Zeit, aber nicht zu viel.';

  @override
  String get lastKeepAfter =>
      'Über Krähenfels weht Halmars Fahne. Corvins Mantel hängt noch am Haken, er selbst ist fort. Im Hafen fehlt ein Unterseeboot.';

  @override
  String get lastKeepOwns => 'Tarnhafen und Lindenau gehören am Ende dir';

  @override
  String get signalName => 'Das Signal';

  @override
  String get signalGoal => 'Erobere die Funkstation Funkfels.';

  @override
  String get signalBefore =>
      'Drei Jahre nach Krähenfels fängt Sandvik einen Funkspruch auf, verschlüsselt mit Corvins altem Schlüssel. Er kommt von Funkfels, einer Insel, die als verlassen galt. Mit Schiffen wären wir zu langsam. Drei Hubschrauber sind startklar, jeder trägt eine Armee.';

  @override
  String get signalAfter =>
      'Der Funker hat die Bücher verbrannt, aber nicht das letzte Blatt. Darauf steht: „Ladung für Sturmvogel unterwegs, zwei Schiffe, Kurs Aalborn.“';

  @override
  String get signalKeep => 'Alle drei Hubschrauber überleben';

  @override
  String get deepWatersName => 'Stille Fahrt';

  @override
  String get deepWatersGoal => 'Versenke beide Transporter.';

  @override
  String get deepWatersBefore =>
      'Zwei Transporter bringen Bauteile zu Corvin, jeder mit einem Zerstörer als Geleit. Unsere drei Boote liegen schon vor Sandvik. Getaucht sieht euch niemand, aber getaucht seid ihr langsam. Wähle den richtigen Augenblick.';

  @override
  String get deepWatersAfter =>
      'Zwischen den Trümmern treiben Kisten mit Kreiseln und Leitwerken. So etwas baut man nicht in Flugzeuge ein.';

  @override
  String get deepWatersKeep => 'Alle drei U-Boote überleben';

  @override
  String get deepWatersHunt => 'Auch beide Zerstörer versenken';

  @override
  String get northRoadName => 'Die Straße nach Norden';

  @override
  String get northRoadGoal => 'Erobere Nordlager.';

  @override
  String get northRoadBefore =>
      'Corvins Leute sind auf unserer Insel gelandet und haben sich im Norden verschanzt. Dazwischen liegen Sumpf und Gebirge. Zwei Pioniertrupps haben mit einer Straße begonnen. Baut sie weiter, dann kommen auch Panzer und Geschütze durch.';

  @override
  String get northRoadAfter =>
      'Nordlager war ein Vorratslager, aber die Tanks sind leer. Was immer Corvin baut, es braucht mehr Öl, als er hat.';

  @override
  String get northRoadKeep => 'Beide Pioniere vom Anfang überleben';

  @override
  String get oilRushName => 'Öl für Sturmvogel';

  @override
  String get oilRushGoal => 'Bringe es auf vier Ölfelder zugleich.';

  @override
  String get oilRushBefore =>
      'Nordöstlich von Moorby liegt Öl unter der Wüste, und Corvins Pioniere sind auch schon da. Wer mehr Felder besetzt, baut schneller. Schick die Pioniere voraus, aber nicht allein.';

  @override
  String get oilRushAfter =>
      'Das Öl fließt jetzt nach Lindhaven. In einem verlassenen Bohrturm hängt eine Karte mit einem Kreis darum. Der Kreis reicht bis Halmar.';

  @override
  String get oilRushOwns => 'Teerhagen gehört am Ende dir';

  @override
  String get redSkyName => 'Roter Himmel';

  @override
  String get redSkyGoal => 'Erobere Startfeld.';

  @override
  String get redSkyBefore =>
      'In der Nacht sind die ersten Raketen auf Halmar gefallen. Sie kommen von Startfeld, und das ist erst die Probe. Fünf eigene Raketen haben wir, einen Satelliten und zwei Transporter vor der Küste. Klär auf, schieß und lande.';

  @override
  String get redSkyAfter =>
      'Die Rampen von Startfeld sind leer. Der Satellit findet eine letzte, viel größere, mitten in einer Stadt: Sturmfels.';

  @override
  String get redSkyHunt => 'Beide schweren Geschütze an der Küste zerstören';

  @override
  String get petrelName => 'Sturmvogel';

  @override
  String get petrelGoal =>
      'Nimm Corvin die Stadt Sturmfels, durch Eroberung oder durch Zerstörung.';

  @override
  String get petrelBefore =>
      'Sturmvogel ist eine Atomrakete, und sie steht in Sturmfels bereit. Auch wir haben eine, die einzige, die Halmar je gebaut hat. Mit ihr wäre es schnell vorbei, für Corvin und für alle, die dort leben. Der andere Weg führt durch zwei Festungen. Du entscheidest.';

  @override
  String get petrelAfter =>
      'Sturmvogel wird nie fliegen. Corvin ergibt sich auf der Mole, allein, die Mütze in der Hand. Halmar versenkt seine letzten Raketen im tiefsten Wasser, das es finden kann.';

  @override
  String get petrelOwns => 'Sturmfels steht noch und gehört am Ende dir';

  @override
  String get archipelagoName => 'Das Archipel';

  @override
  String get archipelagoGoal => 'Besitze sechs Städte zugleich.';

  @override
  String get archipelagoBefore =>
      'Elf freie Städte auf sieben Inseln, und niemand hat eine Heimat. Beide Seiten beginnen mit zwei vollen Transportern und einem Zerstörer. Alles ist zu sehen, es zählt nur, wer schneller ist.';

  @override
  String get archipelagoAfter => 'Von Insel zu Insel weht jetzt deine Fahne.';

  @override
  String get archipelagoHunt =>
      'Beide Transporter versenken, mit denen der Gegner beginnt';

  @override
  String get carrierDuelName => 'Duell der Träger';

  @override
  String get carrierDuelGoal => 'Finde und versenke den feindlichen Träger.';

  @override
  String get carrierDuelBefore =>
      'Zwei Träger, je sechs Jäger, und dazwischen viel leeres Meer. Wer den anderen zuerst findet, hat fast schon gewonnen. Wer zu weit fliegt, kommt nicht zurück.';

  @override
  String get carrierDuelAfter =>
      'Auf dem Wasser brennt nur noch Öl. Deine Jäger kehren heim.';

  @override
  String get carrierDuelKeep => 'Dein Träger überlebt';

  @override
  String get blockadeName => 'Die Blockade';

  @override
  String get blockadeGoal => 'Halte Ostkap, bis die Frist abgelaufen ist.';

  @override
  String get blockadeBefore =>
      'Eine Insel, zwei Städte, und ringsum feindliche Schiffe. Ein Schlachtschiff beschießt die Küste, und die ersten Transporter sind schon unterwegs. Hilfe kommt, aber nicht bald.';

  @override
  String get blockadeAfter =>
      'Rauch am Horizont, diesmal sind es die eigenen Schiffe. Die Blockade ist gebrochen.';

  @override
  String get blockadeOwns => 'Auch Leuchtfeld gehört am Ende dir';

  @override
  String get blockadeHunt => 'Das Schlachtschiff versenken';

  @override
  String get cauldronName => 'Der Kessel';

  @override
  String get cauldronGoal =>
      'Besitze Westfeld, Kesselburg, Nordheim und Hochwart zugleich.';

  @override
  String get cauldronBefore =>
      'Kesselburg ist eingeschlossen. Drei Wege führen hinaus, und alle sind besetzt. Von Westen rückt Hilfe an, doch sie ist schwach. Brich aus, bevor sich der Ring schließt, und schlag dann zurück.';

  @override
  String get cauldronAfter =>
      'Der Ring ist gesprengt. Wo gestern noch der Gegner stand, rollen jetzt deine Panzer.';

  @override
  String get cauldronKeep => 'Die drei Panzer in Kesselburg überleben';

  @override
  String get dividedName => 'Geteilte Insel';

  @override
  String get dividedGoal => 'Erobere Eichfeld, Buchfeld und Osttor.';

  @override
  String get dividedBefore =>
      'Ein Gebirge teilt die Insel in zwei gleiche Hälften. Wege hinüber gibt es nur im Norden und im Süden, und an beiden liegt eine freie Stadt. Beide Seiten sind gleich stark.';

  @override
  String get dividedAfter => 'Die Insel ist nicht mehr geteilt.';

  @override
  String get dividedOwns => 'Nordmark, Südmark und Westtor gehören am Ende dir';

  @override
  String get theWallName => 'Die Mauer';

  @override
  String get theWallGoal => 'Erobere Hinterwall.';

  @override
  String get theWallBefore =>
      'Vier Festungen auf einer Hügelkette, dahinter liegt Hinterwall. Mit Armeen allein kommst du nicht durch. Du hast Artillerie, Pioniere und Lastwagen. Such dir eine Stelle aus und schieß sie sturmreif.';

  @override
  String get theWallAfter =>
      'In der Mauer klafft ein Loch, und niemand wird es wieder schließen.';

  @override
  String get theWallKeep => 'Beide schweren Geschütze vom Anfang überleben';

  @override
  String get gusherName => 'Ölrausch';

  @override
  String get gusherGoal => 'Bringe es auf vier Ölfelder zugleich.';

  @override
  String get gusherBefore =>
      'Zehn Ölquellen, zwei Seiten und je eine einzige Stadt. Jedes Ölfeld bringt dich voran, und jedes will bewacht sein. Fang früh mit dem Bohren an.';

  @override
  String get gusherAfter =>
      'Vier Türme pumpen, und der Rest der Wüste gehört auch bald dir.';

  @override
  String get gusherOwns => 'Nordbrunn und Südbrunn gehören am Ende dir';

  @override
  String get missions => 'Missionen';

  @override
  String get stories => 'Kampagnen';

  @override
  String get scenarios => 'Szenarien';

  @override
  String get courses => 'Lehrgänge';

  @override
  String scenarioN(String name) {
    return 'Szenario: $name';
  }

  @override
  String get storiesHint =>
      'Geschichten in mehreren Missionen, eine nach der anderen';

  @override
  String get scenariosHint =>
      'Einzelne Partien mit besonderer Ausgangslage, in beliebiger Reihenfolge';

  @override
  String get coursesHint =>
      'Kurze Übungen mit Hinweisen, in beliebiger Reihenfolge';

  @override
  String get goalSinkBases => 'Fliegerhorste finden und zerstören';

  @override
  String get goalSinkCarrier => 'Träger versenken';

  @override
  String get highlandsTitle => 'Das Hochland';

  @override
  String get highlandsIntro =>
      'Zwei Jahre nach dem Nebelkrieg. Marschall Corvin erkennt den Frieden nicht an und hält mit seinen Panzern das Hochland von Tarn. Du führst Halmars Truppen durch Täler, Pässe und Wälder, fünf Missionen lang.';

  @override
  String get highlandsShort =>
      'Fünf Missionen mit Panzern und Bombern im Gebirge';

  @override
  String get highlandsDone =>
      'Das Hochland ist frei, aber Corvin ist entkommen.';

  @override
  String get stormPetrelTitle => 'Sturmvogel';

  @override
  String get stormPetrelIntro =>
      'Drei Jahre lang war es still um Corvin. Dann taucht ein Funkspruch auf und mit ihm ein Name: Sturmvogel. Sechs Missionen, und in jeder gelten andere Optionen der Regeln „Experte“.';

  @override
  String get stormPetrelShort =>
      'Sechs Missionen mit den Optionen von „Experte“';

  @override
  String get stormPetrelDone =>
      'Sturmvogel ist Geschichte. Danke fürs Spielen!';

  @override
  String get noneWithRules => 'Mit diesen Regeln gibt es hier noch nichts.';

  @override
  String goalTake(String city) {
    return '$city einnehmen oder zerstören';
  }

  @override
  String get unnamed => 'Ohne Namen';

  @override
  String get none => 'Nichts';

  @override
  String get apply => 'Übernehmen';

  @override
  String get undo => 'Rückgängig';

  @override
  String get redo => 'Wiederholen';

  @override
  String listAnd(String first, String last) {
    return '$first und $last';
  }

  @override
  String mapFields(int width, int height) {
    return '$width × $height Felder';
  }

  @override
  String get nameLabel => 'Name';

  @override
  String get howMany => 'Anzahl';

  @override
  String howManyCities(int all) {
    return 'Städte (auf der Karte: $all)';
  }

  @override
  String get moveUp => 'Nach oben';

  @override
  String get moveDown => 'Nach unten';

  @override
  String get ownWorks => 'Eigene';

  @override
  String get workshopHint =>
      'Zeichne eigene Karten, mach Szenarien daraus und verbinde sie zu einer Kampagne. Alles bleibt auf diesem Gerät, bis du es weitergibst.';

  @override
  String get newWork => 'Neu';

  @override
  String get importWork => 'Einlesen';

  @override
  String get importWorkHint =>
      'Öffne eine Datei oder füge den Link oder Text ein, den du bekommen hast. Vorhandenes bleibt erhalten.';

  @override
  String get openFile => 'Datei öffnen';

  @override
  String get pasteWork => 'Oder Link oder Text einfügen';

  @override
  String get importNow => 'Übernehmen';

  @override
  String workAdded(String name) {
    return '„$name“ ist jetzt bei deinen eigenen.';
  }

  @override
  String get workUnreadable =>
      'Darin steckt keine Karte, die diese Version lesen kann.';

  @override
  String get noWorks =>
      'Noch nichts da. Am schnellsten geht es mit einer gewürfelten Karte oder der Kopie einer Mission.';

  @override
  String get workMap => 'Karte';

  @override
  String get workScenario => 'Szenario';

  @override
  String get workCampaign => 'Kampagne';

  @override
  String get workMapHint =>
      'Für gewöhnliche Partien mit zwei bis vier Spielern, an diesem Gerät oder online.';

  @override
  String get workScenarioHint =>
      'Ein einzelner Auftrag gegen den Computer, mit Ziel, Zusatzsternen und Bild.';

  @override
  String get workCampaignHint =>
      'Mehrere Aufträge nacheinander, jeder öffnet den nächsten.';

  @override
  String missionCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Missionen',
      one: '1 Mission',
    );
    return '$_temp0';
  }

  @override
  String get notPlayable => 'Noch nicht spielbar';

  @override
  String get editWork => 'Bearbeiten';

  @override
  String get copyWork => 'Kopieren';

  @override
  String copyOf(String name) {
    return '$name (Kopie)';
  }

  @override
  String get shareWork => 'Weitergeben';

  @override
  String get shareWorkHint =>
      'Ohne Server geht es als Datei oder als langer Text. Einlesen lässt sich beides unter „Eigene“.';

  @override
  String get asFile => 'Als Datei sichern';

  @override
  String get asText => 'Als Text kopieren';

  @override
  String get deleteWork => 'Löschen?';

  @override
  String deleteWorkQuestion(String name) {
    return '„$name“ und die Sterne dafür verschwinden für immer.';
  }

  @override
  String get createWork => 'Anlegen';

  @override
  String get originHeading => 'Womit beginnen?';

  @override
  String get originRolled => 'Gewürfelte Karte';

  @override
  String get originRolledHint =>
      'Mit Städten und Startplätzen, sofort spielbar';

  @override
  String get originEmpty => 'Leeres Meer';

  @override
  String get originEmptyHint => 'Du zeichnest alles selbst';

  @override
  String get originMission => 'Mission aus dem Spiel';

  @override
  String get originMissionHint => 'Als Kopie, mit allem zum Umbauen';

  @override
  String get originOwn => 'Eine eigene Karte';

  @override
  String get originOwnHint => 'Als Kopie, das Vorbild bleibt, wie es ist';

  @override
  String get sizeLater => 'Das lässt sich später noch ändern.';

  @override
  String get mapEditor => 'Karte im Editor';

  @override
  String get tryOut => 'Ausprobieren';

  @override
  String get mapSettings => 'Einstellungen der Karte';

  @override
  String get missionSettings => 'Auftrag und Einstellungen';

  @override
  String get changeSize => 'Größe ändern';

  @override
  String get changeSizeHint =>
      'Fügt an jeder Seite Meer an oder schneidet etwas ab.';

  @override
  String get sideLeft => 'Links';

  @override
  String get sideRight => 'Rechts';

  @override
  String get sideTop => 'Oben';

  @override
  String get sideBottom => 'Unten';

  @override
  String sizeLimits(int minW, int minH, int maxW, int maxH) {
    return 'Erlaubt sind $minW × $minH bis $maxW × $maxH Felder.';
  }

  @override
  String cutOff(int n) {
    return 'Städte und Einheiten außerhalb entfernt: $n';
  }

  @override
  String unitsDropped(int n) {
    return 'Einheiten, die hier nicht mehr hinpassen, entfernt: $n';
  }

  @override
  String get unitsWillGo =>
      'Einige Einheiten auf der Karte gibt es in diesen Regeln nicht. Sie verschwinden, wenn du zurückgehst.';

  @override
  String tooManyUnits(int n) {
    return 'Mehr als $n Einheiten passen nicht auf eine Karte.';
  }

  @override
  String unitNotHere(String unit) {
    return '$unit: kann hier nicht stehen.';
  }

  @override
  String get toolLook => 'Ansehen';

  @override
  String get toolGround => 'Gelände';

  @override
  String get toolCity => 'Stadt';

  @override
  String get toolUnit => 'Einheit';

  @override
  String get toolErase => 'Radierer';

  @override
  String get lookHint =>
      'Ziehen verschiebt die Karte. Tippe auf eine Stadt oder Einheit, um sie zu ändern.';

  @override
  String get eraseHint =>
      'Nimmt zuerst Einheiten weg, dann Städte, Öl und Straßen. Zwei Finger verschieben die Karte.';

  @override
  String brushSize(int n) {
    return 'Pinselgröße $n';
  }

  @override
  String get groundSea => 'Meer';

  @override
  String get groundLand => 'Land';

  @override
  String get road => 'Straße';

  @override
  String get oil => 'Öl';

  @override
  String get sideYou => 'Du';

  @override
  String get sideOpponent => 'Gegner';

  @override
  String get sideNobody => 'Frei';

  @override
  String get nameOfCity => 'Name der Stadt';

  @override
  String get cityPercent => 'Effizienz in %';

  @override
  String get cityIsGoal => 'Gehört zum Ziel';

  @override
  String get removeCity => 'Stadt entfernen';

  @override
  String get removeUnit => 'Einheit entfernen';

  @override
  String get hitPoints => 'Trefferpunkte';

  @override
  String get tagTarget => 'Ziel';

  @override
  String get tagKeep => 'Schützen';

  @override
  String get tagHunt => 'Zusatzstern';

  @override
  String get goalHeading => 'Ziel';

  @override
  String get goalKindConquer => 'Städte erobern';

  @override
  String get goalKindDefend => 'Eine Stadt halten';

  @override
  String get goalKindAshore => 'Armeen anlanden';

  @override
  String get goalKindRaze => 'Dem Gegner eine Stadt nehmen';

  @override
  String get goalKindSink => 'Bestimmte Einheiten vernichten';

  @override
  String get goalKindHave => 'Einheiten aufbauen';

  @override
  String get goalKindOwn => 'Eine Anzahl Städte besitzen';

  @override
  String get goalSecret => 'Versteckt';

  @override
  String get goalSecretHint => 'Der Spieler muss die Städte erst finden.';

  @override
  String get goalSinkHint =>
      'Tippe im Editor auf eine Einheit des Gegners und gib ihr das Zeichen „Ziel“.';

  @override
  String get noCityYet => 'Auf der Karte ist noch keine passende Stadt.';

  @override
  String ownGoalConquer(String cities) {
    return 'Erobere $cities.';
  }

  @override
  String get ownGoalFind => 'Finde die versteckten Städte und erobere sie.';

  @override
  String ownGoalDefend(String city) {
    return 'Halte $city, bis die Zeit um ist.';
  }

  @override
  String ownGoalAshore(int n, String city) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Bringe $n Armeen',
      one: 'Bringe 1 Armee',
    );
    return '$_temp0 auf die Insel von $city.';
  }

  @override
  String ownGoalSink(String units) {
    return 'Vernichte: $units.';
  }

  @override
  String ownGoalHave(int n, String unit) {
    return 'Besitze zugleich $n × $unit.';
  }

  @override
  String ownGoalRaze(String city) {
    return 'Nimm dem Gegner $city.';
  }

  @override
  String ownGoalOwn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Besitze $n Städte zugleich',
      one: 'Besitze 1 Stadt',
    );
    return '$_temp0.';
  }

  @override
  String goalMarked(int n) {
    return 'Ziele vernichten ($n)';
  }

  @override
  String get bonusHeading => 'Zusatzsterne';

  @override
  String get bonusHint =>
      'Freiwillig und bis zu drei. Gezählt wird in dem Augenblick, in dem das Ziel erreicht ist.';

  @override
  String get addBonus => 'Zusatzstern hinzufügen';

  @override
  String get bonusKindWithin => 'Schnell sein';

  @override
  String get bonusKindKeep => 'Einheiten schützen';

  @override
  String get bonusKindHunt => 'Einheiten vernichten';

  @override
  String get bonusKindOwns => 'Städte besitzen';

  @override
  String tagHint(String tag) {
    return 'Tippe im Editor auf die Einheiten und gib ihnen das Zeichen „$tag“.';
  }

  @override
  String ownBonusKeep(String units) {
    return 'Nichts davon geht verloren: $units';
  }

  @override
  String ownBonusHunt(String units) {
    return 'Auch vernichtet: $units';
  }

  @override
  String ownBonusOwns(String cities) {
    return 'Am Ende in deiner Hand: $cities';
  }

  @override
  String get timeHeading => 'Zeit';

  @override
  String get timeLimit => 'Frist';

  @override
  String get timeHint =>
      'Gilt für „Normal“. „Leicht“ und „Schwer“ rechnen sie um.';

  @override
  String get noTimeLimit =>
      'Ohne Frist geht es, bis das Ziel erreicht oder nichts mehr übrig ist.';

  @override
  String get opponentHeading => 'Gegner';

  @override
  String get opponentHint =>
      'So stark spielt er auf „Normal“; „Leicht“ und „Schwer“ gehen eine Stufe darunter und darüber.';

  @override
  String get opponentSleeps => 'Tut nichts';

  @override
  String get opponentSleepsHint =>
      'Städte und Einheiten sind da, handeln aber nie.';

  @override
  String get textsHeading => 'Geschichte';

  @override
  String get textBefore => 'Vor der Mission';

  @override
  String get textAfter => 'Nach dem Sieg';

  @override
  String get supplyAtBegin => 'Nachschub je Stadt am Anfang';

  @override
  String get pictureHeading => 'Bild';

  @override
  String get pictureSuggested => 'Vorgeschlagen nach Karte, Einheiten und Ziel';

  @override
  String get pictureChange => 'Bild gestalten';

  @override
  String get pictureRoll => 'Würfeln';

  @override
  String get pictureSuggest => 'Wieder vorschlagen lassen';

  @override
  String get pictureTime => 'Tageszeit';

  @override
  String get picturePlace => 'Landschaft';

  @override
  String get pictureSky => 'Wetter';

  @override
  String get pictureExtras => 'Dazu';

  @override
  String get pictureUnits => 'Einheiten';

  @override
  String get pictureFront => 'Im Vordergrund';

  @override
  String get pictureBack => 'Dahinter';

  @override
  String get pictureShape => 'Andere Hügel und Häuser';

  @override
  String get pictureOfGame => 'Oder ein Bild aus dem Spiel';

  @override
  String get timeDawn => 'Morgen';

  @override
  String get timeDay => 'Tag';

  @override
  String get timeDusk => 'Abend';

  @override
  String get timeNight => 'Nacht';

  @override
  String get placeSea => 'Hohe See';

  @override
  String get placeCoast => 'Küste';

  @override
  String get placePlains => 'Ebene';

  @override
  String get placeMountains => 'Berge';

  @override
  String get placeWinter => 'Winter';

  @override
  String get placeTown => 'Große Stadt';

  @override
  String get skyClear => 'Klar';

  @override
  String get skyClouds => 'Wolken';

  @override
  String get skyFog => 'Nebel';

  @override
  String get skyRain => 'Regen';

  @override
  String get skySnow => 'Schnee';

  @override
  String get extraSmoke => 'Rauch';

  @override
  String get extraBlast => 'Einschlag';

  @override
  String get extraLights => 'Scheinwerfer';

  @override
  String get extraBirds => 'Vögel';

  @override
  String get extraPlanes => 'Flugzeuge';

  @override
  String get extraFort => 'Festung';

  @override
  String get extraDerrick => 'Bohrtürme';

  @override
  String get extraFlag => 'Flagge';

  @override
  String get editCampaign => 'Kampagne bearbeiten';

  @override
  String get campaignIntroLabel => 'Worum es geht';

  @override
  String get campaignDoneLabel => 'Nach der letzten Mission';

  @override
  String get noMissionsYet => 'Noch keine Mission.';

  @override
  String get addMission => 'Mission hinzufügen';

  @override
  String get removeMission => 'Mission entfernen';

  @override
  String problemNoCity(String player) {
    return '$player hat keine Stadt.';
  }

  @override
  String get problemNobody => 'Du hast weder Stadt noch Einheit.';

  @override
  String get problemNoOpponent => 'Der Gegner hat weder Stadt noch Einheit.';

  @override
  String get problemTooMany =>
      'Ein Szenario kennt nur dich und einen Gegner. Städte und Einheiten von Spieler 3 und 4 müssen weg.';

  @override
  String get problemGoalCities =>
      'Zum Ziel gehört keine Stadt, die dir noch fehlt.';

  @override
  String get problemGoalCity => 'Zum Ziel fehlt die Stadt.';

  @override
  String get problemGoalOwnCity =>
      'Die Stadt, die du halten sollst, muss dir am Anfang gehören.';

  @override
  String get problemGoalEnemyCity =>
      'Die Stadt im Ziel muss am Anfang dem Gegner gehören.';

  @override
  String get problemGoalNeedsTime =>
      'Um eine Stadt zu halten, braucht es eine Frist.';

  @override
  String get problemGoalTargets => 'Keine Einheit trägt das Zeichen „Ziel“.';

  @override
  String get problemGoalType =>
      'Die Einheit im Ziel gibt es in diesen Regeln nicht.';

  @override
  String get problemGoalCount =>
      'Die Anzahl im Ziel ist schon am Anfang erreicht oder nicht möglich.';

  @override
  String get problemBonusKeep =>
      'Für den Zusatzstern trägt keine Einheit das Zeichen „Schützen“.';

  @override
  String get problemBonusHunt =>
      'Für den Zusatzstern trägt keine Einheit das Zeichen „Zusatzstern“.';

  @override
  String get problemBonusCities => 'Ein Zusatzstern nennt keine Stadt.';

  @override
  String get problemBonusWithin =>
      'Der Zusatzstern für die Zeit muss unter der Frist liegen.';

  @override
  String get manualWorkshop => 'Eigene Karten';

  @override
  String get manualWorkshopText =>
      'Unter „Missionen“, „Eigene“ entstehen eigene Karten, Szenarien und Kampagnen. Eine Karte ist für gewöhnliche Partien mit zwei bis vier Spielern, an diesem Gerät oder online. Ein Szenario ist ein Auftrag für dich allein gegen den Computer. Eine Kampagne reiht solche Aufträge aneinander.\n\nAm leichtesten beginnst du mit einer gewürfelten Karte oder der Kopie einer Mission aus dem Spiel. Mit „Leeres Meer“ zeichnest du alles selbst.\n\nIm Editor wählst du unten das Werkzeug. „Gelände“ malt mit dem Finger, der Kreis links ändert die Pinselgröße. „Stadt“ und „Einheit“ setzen mit einem Tipp. Wer eine Einheit auf ein passendes Schiff setzt, lädt sie ein. Der Radierer nimmt zuerst Einheiten weg, dann Städte. Zwei Finger verschieben und vergrößern die Karte immer, mit „Ansehen“, „Stadt“ und „Einheit“ genügt einer. Alles wird sofort gespeichert und lässt sich rückgängig machen.\n\nTippe mit „Ansehen“ auf eine Stadt oder Einheit, um Namen, Besitzer, Trefferpunkte oder Ladung zu ändern. In Szenarien bekommen Einheiten dort auch ihr Zeichen: „Ziel“ für das, was vernichtet werden muss, „Schützen“ und „Zusatzstern“ für die Sterne.\n\nDie Regler oben öffnen Auftrag, Frist, Gegner, Geschichte, Bild und Regeln. Das Bild entsteht aus gemalten Teilen, die zu deiner Karte vorgeschlagen werden: Tageszeit, Landschaft, Wetter und Einheiten. Du kannst jedes davon ändern, würfeln oder ein Bild aus dem Spiel nehmen.\n\nDer Pfeil oben startet einen Versuch, der nichts speichert und keine Sterne bringt. Fehlt noch etwas, sagt er dir, was. Ob ein Auftrag zu schaffen ist, zeigt aber nur das Spielen.\n\nÄnderst du Ziel oder Zusatzsterne, verfallen die Sterne dafür. Begonnene Spiele laufen mit dem alten Stand weiter.\n\n„Weitergeben“ macht aus deinem Werk einen Link mit QR-Code für Freunde. Dafür liegt es auf dem Server, ohne öffentliche Liste. Nach einer Änderung lädst du unter demselben Link die neue Fassung hoch, und löschen kannst du ihn jederzeit. Ohne Server geht es als Datei oder Text. „Einlesen“ nimmt alles davon an. Auch die Sicherung enthält alles. In der Bilanz zählen eigene Karten nicht.\n\nOnline: „Online spielen“ im Menü einer Karte oder „Eigene Karte“ beim Erstellen einer Partie. Die Karte geht dabei an den Server, deine Mitspieler müssen nichts laden. Sie lesen vor dem Start, dass du die Karte kennst, und sehen von ihr nur, was sie erkunden. In Partien, die für alle sichtbar sind, erscheinen erfundene Ortsnamen statt deiner eigenen.';

  @override
  String get awardFirstMission => 'Erster Auftrag';

  @override
  String get awardFirstMissionHint =>
      'Eine Mission einer Kampagne oder ein Szenario geschafft';

  @override
  String get awardTraining => 'Grundausbildung';

  @override
  String get awardTrainingHint => 'Alle Übungen der Grundausbildung geschafft';

  @override
  String get awardAllCourses => 'Ausgelernt';

  @override
  String get awardAllCoursesHint => 'Alle Übungen aller Lehrgänge geschafft';

  @override
  String get awardFogWar => 'Der Nebel lichtet sich';

  @override
  String get awardFogWarHint => 'Alle Missionen von „Der Nebelkrieg“ geschafft';

  @override
  String get awardHighlands => 'Frieden im Hochland';

  @override
  String get awardHighlandsHint =>
      'Alle Missionen von „Das Hochland“ geschafft';

  @override
  String get awardStormPetrel => 'Nach dem Sturm';

  @override
  String get awardStormPetrelHint =>
      'Alle Missionen von „Sturmvogel“ geschafft';

  @override
  String get awardAllScenarios => 'In jeder Lage';

  @override
  String get awardAllScenariosHint => 'Alle Szenarien geschafft';

  @override
  String get awardHardMission => 'Unter Druck';

  @override
  String get awardHardMissionHint => 'Eine Mission auf „Schwer“ geschafft';

  @override
  String get awardAllStars => 'Sternenhimmel';

  @override
  String get awardAllStarsHint => 'Alle Sterne einer Kampagne gesammelt';

  @override
  String get awardHardCampaign => 'Eiserner Wille';

  @override
  String get awardHardCampaignHint =>
      'Jede Mission einer Kampagne auf „Schwer“ geschafft';

  @override
  String get awardsGames => 'Partien';

  @override
  String get mapHeading => 'Karte';

  @override
  String get mapRolled => 'Gewürfelt';

  @override
  String get mapOwn => 'Eigene Karte';

  @override
  String get noOwnMaps =>
      'Du hast noch keine spielbare eigene Karte. Zeichne eine unter „Missionen“, „Eigene“.';

  @override
  String mapTooFull(int cities, int units) {
    return 'Diese Karte ist für Online-Partien zu voll: höchstens $cities Städte und $units Einheiten, Ladung mitgezählt.';
  }

  @override
  String get ownMapOnline =>
      'Du spielst die Farbe von Spieler 1. Deine Mitspieler lesen vor dem Start, dass du die Karte schon kennst. Ortsnamen sehen sie erst, wenn sie die Stadt gefunden haben.';

  @override
  String get ownMapVisible =>
      'Ist die Partie für alle sichtbar, bleiben der Name der Karte und deine Ortsnamen weg.';

  @override
  String drawnMap(String name) {
    return 'Karte: $name';
  }

  @override
  String drawnBy(String name) {
    return '$name hat die Karte selbst gezeichnet und kennt sie schon.';
  }

  @override
  String get openDrawn =>
      'Selbst gezeichnete Karte: Wer die Partie erstellt hat, kennt sie schon.';

  @override
  String get playOnline => 'Online spielen';

  @override
  String get asLink => 'Link und QR-Code';

  @override
  String get shareByLink => 'Per Link weitergeben';

  @override
  String get publish => 'Link erstellen';

  @override
  String publishHint(String name) {
    return '„$name“ wird auf den Server kopiert, und du bekommst einen Link und einen QR-Code dazu. Wer den Link hat, kann es sich ansehen und übernehmen. Es gibt keine öffentliche Liste.';
  }

  @override
  String get publishPrivacy =>
      'Schreib nichts Persönliches in Namen und Texte, denn ein Link lässt sich weitergeben. Löschen kannst du ihn jederzeit. Öffnet ihn ein Jahr lang niemand, verschwindet er von selbst.';

  @override
  String inviteText(String link) {
    return 'Spiel mit mir Fogfront: $link';
  }

  @override
  String mapText(String link) {
    return 'Spiel diese Karte in Fogfront: $link';
  }

  @override
  String shareLinkText(String name, String link) {
    return '„$name“ für Fogfront: $link';
  }

  @override
  String get linkHint =>
      'Der Link öffnet sich im Browser oder in der App. Einlesen lässt er sich auch unter „Eigene“.';

  @override
  String get publishedOlder =>
      'Du hast seitdem etwas geändert. Hinter dem Link steht noch die alte Fassung.';

  @override
  String get publishAgain => 'Neue Fassung hochladen';

  @override
  String get publishedAgain => 'Der Link führt jetzt zur neuen Fassung.';

  @override
  String get unpublish => 'Link löschen';

  @override
  String get unpublishQuestion =>
      'Der Link funktioniert dann nicht mehr. Wer das Werk schon übernommen hat, behält es. Bei dir bleibt es auch.';

  @override
  String get deleteLinkToo => 'Der Link dazu wird ebenfalls gelöscht.';

  @override
  String get deleteAnyway =>
      'Der Link ließ sich nicht löschen. Trotzdem hier löschen? Dann kannst du ihn nicht mehr beenden. Er verschwindet, wenn ihn ein Jahr lang niemand öffnet.';

  @override
  String get sharedWork => 'Für dich';

  @override
  String sharedWorkFrom(String server) {
    return 'Weitergegeben über $server';
  }

  @override
  String get takeWork => 'Zu meinen hinzufügen';

  @override
  String get workKnown => 'Genau das hast du schon.';

  @override
  String get showOwn => 'Eigene anzeigen';

  @override
  String workOther(String name) {
    return 'Du hast davon schon eine andere Fassung: „$name“. Beim Ersetzen gehen deine eigenen Änderungen daran verloren.';
  }

  @override
  String get replaceWork => 'Durch diese ersetzen';

  @override
  String get keepBoth => 'Beide behalten';

  @override
  String get reportWork => 'Inhalt melden';

  @override
  String get reportWorkQuestion =>
      'Steht darin etwas Verbotenes oder Beleidigendes? Nach deiner Meldung kann es niemand mehr öffnen, bis der Betreiber des Servers es geprüft hat.';

  @override
  String get reportNow => 'Melden';

  @override
  String get reported => 'Danke, der Inhalt ist gesperrt, bis er geprüft ist.';

  @override
  String get srvUnknownWork => 'Diesen Link gibt es nicht mehr.';

  @override
  String get srvBlocked =>
      'Dieser Inhalt wurde gemeldet und ist gesperrt, bis der Betreiber ihn geprüft hat.';

  @override
  String get createOnlineHint =>
      'Du bekommst einen Code, einen Link und einen QR-Code zum Einladen.';

  @override
  String get wayOpenGames =>
      'Ohne Einladung mitspielen, auf dem öffentlichen Server';

  @override
  String get joinOnlineHint => 'Mit dem Code oder Link, den du bekommen hast';

  @override
  String get scanHint => 'Einladungen und Karten von Freunden';

  @override
  String get settingsMap => 'Karte';

  @override
  String get settingsTurns => 'Züge';

  @override
  String get settingsSound => 'Klang';

  @override
  String get settingsApp => 'Über die App';

  @override
  String get autoCargoHint => 'Gilt nur für diese Partie';

  @override
  String severalUnits(int count, String unit) {
    return '$count × $unit';
  }

  @override
  String get showEach => 'Einzeln zeigen';

  @override
  String get showLess => 'Zusammenfassen';

  @override
  String get optionCapital => 'Hauptstadt';

  @override
  String get optionCapitalHint =>
      'Wer die Stadt verliert, in der er begonnen hat, scheidet aus. Truppen darin verteidigen sie';

  @override
  String get optionHighGround => 'Weitblick';

  @override
  String get optionHighGroundHint =>
      'Von Hügeln und Gebirge sehen Landeinheiten ein Feld weiter';

  @override
  String get optionWoodland => 'Versteck im Wald';

  @override
  String get optionWoodlandHint =>
      'Landeinheiten im Wald sieht der Gegner erst, wenn er direkt daneben ist';

  @override
  String get manualCapitalText =>
      'Die Stadt, in der du beginnst, ist deine Hauptstadt. Ein goldener Stern zeigt sie an. Verlierst du sie, scheidest du sofort aus, auch wenn dir sonst noch viel gehört. Deine übrigen Städte werden frei, deine Einheiten verschwinden. Für deine Gegner gilt dasselbe.\n\nWo die Hauptstadt eines Gegners liegt, weißt du erst, wenn du die Stadt entdeckt hast.\n\nAnders als sonst verteidigen Truppen die Hauptstadt, in der sie stehen: Armeen, Panzer und Pioniere. Angreifer müssen sie erst einzeln besiegen, bevor sie die Stadt erobern können. Lass dort also immer ein paar Armeen. Bomber und Schiffe, die auf Städte schießen, können die Besatzung schwächen.\n\nEine Atomrakete, die eine Hauptstadt auslöscht, besiegt ihren Besitzer ebenfalls.';

  @override
  String get manualHighGroundText =>
      'Landeinheiten auf Hügeln und im Gebirge sehen ein Feld weiter als sonst. Das gilt auch für Geschütze und Forts, aber nicht für Truppen an Bord eines Hubschraubers.\n\nAnhöhen sind damit gute Posten: Du bemerkst Gegner früher, und Geschütze dahinter finden ihr Ziel.';

  @override
  String get manualWoodlandText =>
      'Landeinheiten im Wald bemerkt nur, wer direkt daneben ist. Das gilt für alle: Städte, Flugzeuge, Schiffe und Truppen. Forts und andere Bauwerke lassen sich nicht verstecken.\n\nIm Wald kannst du also unbemerkt warten oder dich anschleichen. Umgekehrt kann in jedem Wald jemand stehen. Ist in der Partie von Anfang an alles zu sehen, hat die Option keine Wirkung.';

  @override
  String get capitalYours =>
      'Deine Hauptstadt: Fällt sie, scheidest du aus. Truppen darin verteidigen sie.';

  @override
  String get capitalTheirs =>
      'Hauptstadt: Fällt sie, ist der Gegner besiegt. Truppen darin musst du zuerst schlagen.';

  @override
  String get planIfEmpty => 'ohne Besatzung';

  @override
  String get groundWideView => 'Truppen sehen von hier ein Feld weiter.';

  @override
  String get groundHides => 'Truppen sieht hier nur, wer direkt daneben ist.';

  @override
  String get eliminatedCapital => 'Deine Hauptstadt ist gefallen.';

  @override
  String get editorCapitalHint =>
      'Eine je Spieler. Ohne Angabe wählt das Spiel die beste Stadt';

  @override
  String get skirmish => 'Gefecht (Probe)';

  @override
  String get skirmishAbout =>
      'Kurze Schlacht an Land mit eigenen Regeln. Eine Probe: Gespeichert wird immer nur eine Partie, und sie zählt nicht in der Bilanz.';

  @override
  String skirmishContinue(int n) {
    return 'Weiterspielen · Zug $n';
  }

  @override
  String get skirmishSize => 'Karte';

  @override
  String get skirmishSmall => 'Klein';

  @override
  String get skirmishMedium => 'Mittel';

  @override
  String get skirmishFoe => 'Gegner';

  @override
  String get skirmishFog => 'Nebel';

  @override
  String get skirmishFogHint =>
      'Gegner siehst du nur in Sichtweite. Im Wald erst aus der Nähe';

  @override
  String get skirmishStart => 'Gefecht beginnen';

  @override
  String get skirmishReplace => 'Die gespeicherte Partie geht dabei verloren.';

  @override
  String get skirmishRules => 'Kurz erklärt';

  @override
  String get skirmishRulesText =>
      '**Ziel:** Erobere das gegnerische Hauptquartier mit dem goldenen Stern oder vernichte alle Truppen.\n\n**Nachschub:** Jede eigene Stadt, Kaserne und das Hauptquartier bringen je Zug 10. Damit kaufst du in Kasernen neue Truppen. Sie ziehen ab dem nächsten Zug.\n\n**Ziehen:** Nur waagerecht und senkrecht, eine Truppe je Feld. Wähle erst das Ziel, dann was dort geschieht. Ausgeführte Züge lassen sich nicht zurücknehmen.\n\n**Kämpfen:** Jede Truppe hat eine Stärke von 1 bis 10. Wer angegriffen wird und überlebt, schlägt zurück, aber nur mit dem, was übrig ist. Wer zuerst angreift, ist also im Vorteil. Was zu erwarten ist, steht vorher da.\n\n**Deckung:** Wald, Hügel, Gebirge und Städte schützen. Straßen nicht.\n\n**Fernwaffen:** Artillerie und Raketenwerfer fahren oder schießen, nie beides im selben Zug. Direkt neben sich treffen sie nichts, dafür schlägt niemand zurück.\n\n**Erobern:** Nur Armeen und Panzerabwehr. Bei voller Stärke dauert es zwei Züge, angeschlagen länger. Wer weggeht, fängt von vorn an.\n\n**Reparieren:** In eigenen Städten kommen je Zug bis zu 2 Stärke zurück, das kostet Nachschub. Zwei angeschlagene Truppen gleicher Art kannst du zusammenlegen.\n\n**Lastwagen:** Nehmen eine Fußtruppe mit und setzen sie daneben wieder ab.';

  @override
  String get troopAntiTank => 'Panzerabwehr';

  @override
  String get troopScout => 'Spähwagen';

  @override
  String get troopHeavyTank => 'Schwerer Panzer';

  @override
  String get troopRockets => 'Raketenwerfer';

  @override
  String get troopArtillery => 'Artillerie';

  @override
  String get troopInfantryHint =>
      'Erobert Städte. Schwach gegen alles mit Panzerung';

  @override
  String get troopAntiTankHint =>
      'Stark gegen Panzer und Fahrzeuge, erobert auch. Langsam, aber gut im Gebirge';

  @override
  String get troopScoutHint =>
      'Sieht 5 Felder weit und ist schnell. Gut gegen Fußtruppen';

  @override
  String get troopTruckHint =>
      'Bringt eine Fußtruppe schnell nach vorn. Kämpft nicht';

  @override
  String get troopTankHint => 'Schnell und vielseitig';

  @override
  String get troopHeavyTankHint =>
      'Schlägt jeden normalen Panzer, ist aber teuer';

  @override
  String get troopArtilleryHint =>
      'Trifft auf 2 bis 3 Felder, ohne Gegenschlag. Braucht Schutz';

  @override
  String get troopRocketsHint =>
      'Trifft auf 3 bis 5 Felder, sehr stark. Braucht Schutz';

  @override
  String skirmishFunds(int n, int more) {
    return '$n Nachschub, $more mehr je Zug';
  }

  @override
  String get skirmishBuy => 'Neue Truppe';

  @override
  String skirmishStats(int n, int speed, int sight) {
    return 'Stärke $n · Bewegung $speed · Sicht $sight';
  }

  @override
  String skirmishTaking(int n) {
    return 'Erobert: $n von 20';
  }

  @override
  String skirmishPassenger(String name) {
    return 'An Bord: $name';
  }

  @override
  String skirmishCover(int n) {
    return 'Deckung $n';
  }

  @override
  String get skirmishStay => 'Hier bleiben';

  @override
  String get skirmishTake => 'Erobern';

  @override
  String get skirmishBoard => 'Aufsitzen';

  @override
  String get skirmishMerge => 'Zusammenlegen';

  @override
  String get skirmishUnload => 'Absetzen';

  @override
  String get skirmishUnloadWhere => 'Tippe auf das Feld zum Absetzen.';

  @override
  String get skirmishAttack => 'Angreifen';

  @override
  String skirmishForecast(String name, int before, String after) {
    return '$name: Stärke von $before auf $after';
  }

  @override
  String get skirmishYou => 'Du';

  @override
  String get skirmishNoReturn => 'Kein Gegenschlag';

  @override
  String get skirmishHint => 'Tippe auf eine Truppe oder eine Kaserne.';

  @override
  String get skirmishMoveHint =>
      'Tippe auf ein helles Feld oder einen rot markierten Gegner.';

  @override
  String skirmishNext(int n) {
    return 'Nächste ($n)';
  }

  @override
  String get skirmishTheirTurn => 'Der Gegner zieht …';

  @override
  String skirmishHandOver(int n) {
    return 'Spieler $n ist an der Reihe';
  }

  @override
  String get skirmishAmbush => 'Hinterhalt! Da war jemand versteckt.';

  @override
  String get skirmishGiveUpQuestion => 'Das Gefecht ist dann verloren.';

  @override
  String skirmishEndQuestion(int n) {
    return '$n Truppen können noch ziehen.';
  }

  @override
  String skirmishPlayerWon(int n) {
    return 'Spieler $n hat gewonnen';
  }

  @override
  String get skirmishAgain => 'Neues Gefecht';

  @override
  String get fieldPlain => 'Ebene';

  @override
  String get fieldRoad => 'Straße';

  @override
  String get fieldHills => 'Hügel';

  @override
  String get fieldMountain => 'Gebirge';

  @override
  String get fieldWoods => 'Wald';

  @override
  String get fieldCity => 'Stadt';

  @override
  String get fieldBarracks => 'Kaserne';

  @override
  String get fieldHeadquarters => 'Hauptquartier';

  @override
  String get fieldWater => 'Wasser';

  @override
  String get skirmishWon => 'Sieg';

  @override
  String get skirmishGiveUp => 'Aufgeben';
}
