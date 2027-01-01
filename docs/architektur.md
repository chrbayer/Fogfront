# Architektur

## Entscheidungen

| Thema | Entscheidung |
|---|---|
| App | Flutter: Android, Web, Linux, Windows |
| Regelkern, KI, Server | Dart |
| Server | ein Container, SQLite, Tickets statt Konten |
| Spielreihenfolge | nacheinander, 2 bis 4 Spieler |
| Verbreitung | zunächst privat, F-Droid soll möglich bleiben |

## Aufbau

Ein Repository als Dart-Workspace:

```
app/                    Flutter-App
server/                 Spielserver
packages/
  empire_core/          Regeln, Spielzustand, Kartengenerator
  empire_ai/            Computergegner
  empire_protocol/      Nachrichten zwischen App und Server
docs/
```

`empire_core` hängt von nichts ab. `empire_ai` und `empire_protocol` kennen nur
`empire_core`. App und Server kennen einander nicht.

### Das gemeinsame Gerüst

Was Fogfront und Weltraumschlacht gemeinsam haben, liegt in `frame`, einem eigenen Repository als Submodul; was darin steckt, steht in `frame/README.md`. Hier bleibt, was nur Fogfront braucht: Regeln, Karten, Computergegner, Missionen, Statistik, Rückblick, Karteneditor, Bilder und Spieltexte. Die App holt alles über `app/lib/frame.dart`, damit an einer Stelle steht, welche Namen Fogfront selbst belegt.

Schlüssel und Formate der gespeicherten Daten gibt Fogfront vor, das Gerüst ändert sie nicht. `app/test/old_data_test.dart` prüft mit Daten und einer Sicherung aus 0.58.1, dass alles lesbar bleibt; die Dateien in `app/test/data` werden nie neu erzeugt.

Die App fragt den Server im Hintergrund mit `news`, was neu ist. Server bis 0.58.1 kennen das nicht, dann bleiben Benachrichtigungen aus. Deshalb wird der Server immer vor der App erneuert.

## Regelkern

```
applyCommand(Zustand, Spieler, Befehl) -> neuer Zustand + Ereignisse je Spieler | Regelverstoß
viewFor(Zustand, Spieler) -> Spielersicht
```

- Reines Dart ohne Flutter, Ein-/Ausgabe oder Uhrzeit.
- Jede Änderung läuft über einen Befehl, etwa `MoveUnit`, `SetProduction`, `EndTurn`.
- **Deterministisch:** Derselbe Startzustand und dieselben Befehle ergeben dasselbe Spiel. Das ermöglicht Wiederholungen und einfache Fehlersuche.
- **Eigener Zufallsgenerator**, dessen Zustand zum Spielzustand gehört. `dart:math` garantiert keine gleichbleibenden Folgen über Versionen. Er muss nativ und im Web gleich rechnen; ganze Zahlen sind in JavaScript nur bis 53 Bit exakt.
- Spielstände und Regelsätze tragen eine Versionsnummer.
- Ereignisse entstehen getrennt je Spieler und enthalten nur, was dieser wissen darf. Einheitennummern werden je Spieler gezählt, damit sie nichts verraten.
- App und KI arbeiten nur mit der Spielersicht, nie mit dem vollen Zustand.

## Computergegner

`ComputerPlayer.next(Spielersicht) -> Befehl`, wiederholt bis `EndTurn`.

- Die KI kennt nur die Spielersicht, schummelt also nicht, und hält sich an dieselben Regeln.
- Sie merkt sich zwischen zwei Zügen nichts. Spielstände brauchen keine Zusatzdaten, und der Server kann sie jederzeit einen Spieler übernehmen lassen.
- Sie spielt deterministisch: gleiche Lage, gleicher Zug.
- Aufgaben entstehen je Landmasse: Wo fremde Städte sind, werden Armeen gebraucht; überzählige sammeln sich an der Küste und werden verschifft.
- Stufe *Leicht*: Einheiten außer Jägern setzen in rund 40 % der Züge aus, keine Kriegsschiffe.
- Stufe *Schwer* (seit 0.13.0) erkundet erst die eigene Insel mit bis zu vier Armeen, bevor sie Schiffe baut, und sucht Orte, an denen es viel zu entdecken gibt. Sie baut Kreuzer statt einer gemischten Flotte, begleitet beladene Transporter mit Geleitschutz, meidet feindliche Kriegsschiffe, überwacht mit Jägern die eigene Küste, klärt feindliche Städte auf und bombardiert die mit teurer Produktion. Bedrohte Städte bauen Armeen.
- *Schwer* gewinnt rund 60 % der Partien gegen *Normal*: 61 % auf 30 x 24 (1067 Partien), 59 % auf 44 x 32 (407), 65 % auf 60 x 40 (191), je Karte mit vertauschten Seiten.
- Die Unterschiede der Stufen stehen in `strategy.dart`. Zum Vergleich, was entscheidet: Eine Seite, die die Karte von Anfang an kennt, gewinnt 83 %, eine mit 20 % mehr Produktion 80 %.
- Ohne messbaren Nutzen und deshalb nicht enthalten: mehr Kriegsschiffe, Hafenblockaden, geplante Rundflüge, frühe Zerstörer zum Erkunden, Warten vor statt in den Städten, festes Verhältnis von Armeen zu Transportern.
- Hat sie keine Stadt mehr und keine Aussicht auf eine, gibt sie auf.
- Seit 0.20.0 setzt *Schwer* Flugrouten von hinten zur Front und baut je 12 Städte einen Träger mit vier Jägern. Stärker wird sie davon nicht: 49,5 % (± 2,2) gegen sich selbst ohne beides auf 44 x 32 (520 Partien), 50,8 % (± 3,5) auf 60 x 40 (260).
- Warum Träger sich nicht lohnen: Mehr davon schadet (ein Träger je 5 Städte: 43 %). Ein geschenkter Träger mit vier Jägern bringt 57 %, die vier Jäger allein 61 %, 16 Armeen vom gleichen Bauwert 58 %, zwei Kreuzer und ein Jäger 69 % (je 160 Partien, ± 5). Städte fallen zu 50 %, egal wer darin steht, deshalb hilft Bombardieren kaum beim Erobern. Flugrouten nützen der KI nichts, weil sie Jäger ohnehin von Hand nach vorn verlegt.
- Mehr Kreuzer machen *Schwer* ebenfalls nicht stärker, obwohl geschenkte so viel bringen: Bei anderthalbfacher Flotte mit Vorrang vor Armeen und doppelter Jagdweite sind es 48,6 % (± 2,5) auf 44 x 32 und 50,2 % (± 2,9) auf 60 x 40 (je 520 Partien), bei dreifacher Flotte 45 %, bei halber 46 % (± 5). Auch Risikofreude, Reparaturschwelle, weiterer Geleitschutz und eine Flotte mit Zerstörern ändern nichts. Einzelne Varianten lagen im ersten Versuch bei 53 bis 55 %, das hielt auf neuen Karten nicht stand: Verbesserungen deshalb immer mit frischen Karten bestätigen.
- Stufe *Sehr schwer* (seit 0.21.0) ist *Schwer* mit 60 statt 50 % Produktion und gewinnt damit 75 % (± 5, 200 Partien) gegen *Schwer*. Sie ist nur eine Vorgabe in den Formularen (`opponent.dart`); Spielstände und Server kennen sie nicht.
- Mit bekannter Karte oder voller Sicht (`Sight`) gewinnt *Schwer* noch 54 % (± 4, je 300 Partien) gegen *Normal*, denn sein Vorsprung kommt vor allem vom Erkunden. Beide nutzen das Wissen von selbst: Partien sind rund 30 Züge kürzer. Rund 30 Änderungen brachten nichts, darunter frühere Transporter, Jäger zum Jagen, Alarm bei nahenden Transportern, Landen bei vielen freien Städten, Meiden sichtbarer Gegner, umkämpfte Städte zuerst.
- In *Erweitert* bauen *Normal* und *Schwer* Panzer, wo Gegner auf derselben Landmasse sind (im Rennen um freie Städte sind Armeen besser: 44 bis 47 %). *Schwer* baut dazu einen Bomber je 4 Städte und schickt ihn gegen Städte, nutzt Spezialisierungen und legt bis zu 2 Fliegerhorste an, im Schnitt 0,4 je Partie auf 44 x 32 und 0,9 auf 60 x 40. Stärker wird die KI dadurch nicht: 49,6 % ± 2,7 in 340 Partien auf neuen Karten, 51,9 % ± 5,9 in 80 auf 60 x 40. Sie tut es, damit man den neuen Einheiten auch begegnet.
- Ohne Nutzen und deshalb abgeschaltet: Städte ruhen lassen, sobald es 50 % zu viele Einheiten sind (`crowd`, 49,5 % ± 3,0), mehr Panzer bei Produktionsbremse (`brakedTanks`, 50,0 % ± 2,8).
- Die Produktionsbremse (40 Partien) greift bis Zug 50 kaum, ab Zug 100 bei gut der Hälfte der Spieler. Im Schnitt dauert der Bau dann 20 bis 27 % länger.
- In *Experte* baut *Schwer* 2 leichte Geschütze je 12 Armeen, wo Gegner auf derselben Landmasse sind, eine Flugabwehr je 6 Städte, sobald Flugzeuge gesehen wurden, und eine schwere Artillerie neben feindlichen Städten. Kreuzer feuern, wenn das mehr bringt als ein Angriff, Armeen ohne Aufgabe graben sich ein. Stärker wird die KI dadurch nicht: 50,0 % (± 8,5, 72 Partien) gegen sich selbst ohne all das. Mehr Geschütze (`guns5`) und keine Flugabwehr (`flak0`, 50,8 % ± 3,1 in 120 Partien) ändern ebenso wenig.
- *Schwer* baut in *Experte* einen Pionier je 6 Städte (`_engineer`): Minen um frontnahe Städte, Straßen durch schweres Gelände. Alle Stufen gehen um bekannte Minen herum. Dazu bis zu 2 Forts vor bedrohten Städten (`_fortSite`), in die eine Armee einzieht (`_garrison`), und je 12 Städte einen Hafen nahe am Gegner, den ein Seepionier baut (`_portSite`) und den beschädigte Schiffe ansteuern (`_toDock`). Die anderen Stufen bauen nichts davon, erobern und zerstören können sie alles.
- Mit *Raketen* und *Atomwaffen* baut *Schwer* Satelliten, die reihum feindliche Städte ansehen (`_satellite`), und Raketen (`_orbital`). Gestartet wird erst, wenn eine lohnende Stadt in Reichweite ist (`_strikeWorth`) und keine eigene Rakete dicht davor fliegt. Höchstens eine Stadt zugleich baut etwas für die Umlaufbahn (seit 0.35.1). Atomraketen meiden Städte, vor denen schon eigene Truppen stehen.
- Mit *Wirtschaft* baut *Schwer* ab 9 Städten Ölfelder (`_drill`, `citiesForOil`), mit eigens dafür gebauten Pionieren und mit Seepionieren. Den Nachschub verbrauchen alle Stufen von selbst. Früher begonnen kosten sie Tempo beim Erobern, siehe [balance.md](balance.md).
- Patrouillen benutzt keine Stufe.
- Wie ausgewogen die Einheiten sind, steht in [balance.md](balance.md).
- `packages/empire_ai/tool/arena.dart` lässt Stufen gegeneinander antreten, `tool/compare.dart` Varianten von *Schwer* auf mehreren Kernen und mit vertauschten Seiten.

## Spielmodi

Alle Modi nutzen dieselbe Schnittstelle `GameSession`: Sicht abonnieren, Befehl senden.

| Modus | Umsetzung |
|---|---|
| Einzelspieler | lokale Sitzung, Gegner von `empire_ai` |
| Hotseat | lokale Sitzung, Sperrbildschirm beim Spielerwechsel |
| Online live | Server-Sitzung mit kurzer oder ohne Frist |
| Online asynchron | Server-Sitzung mit langer Frist, Vorgabe 24 Stunden |

Lokale Modi laufen vollständig offline.

## Zugfrist

- Beendet ein Spieler seinen Zug, ist **sofort** der nächste dran. Die Frist ist nur die Obergrenze.
- Sie ist pro Partie einstellbar, Vorgabe 24 Stunden.
- Bei Ablauf beendet der Server den Zug. Bereits gesendete Befehle gelten, Produktion und Dauerbefehle laufen weiter.
- Nach drei versäumten Zügen in Folge übernimmt die KI, bis der Spieler zurückkehrt.
- Fristen stehen in der Datenbank und überstehen einen Neustart.

## Offene Partien

- Jeder freie Platz ist entweder für Eingeladene (`SeatKind.open`) oder für alle (`SeatKind.forAll`). Partien mit einem freien Platz für alle stehen in der Liste (`api/open`), höchstens 100, die neuesten zuerst.
- Die Liste (`OpenGame`) enthält Einstellungen und Plätze, aber weder Namen noch Code. Beigetreten wird mit einer eigenen Kennung (`api/joinOpen`), die sonst zu nichts taugt.
- Wer mit Code, Link oder QR-Code kommt, erhält zuerst einen Platz für Eingeladene und erst danach einen für alle. Wer aus der Liste kommt, nie einen für Eingeladene. Verlässt jemand die Partie wieder, ist der Platz so frei wie vorher.
- Alles steht in der Datenbank. Tickets denkt sich die App aus und schickt sie mit: Geht die Antwort verloren, etwa weil der Server gerade neu startet, fragt sie mit demselben Ticket noch einmal und belegt keinen zweiten Platz. Fällt der Server zwischen dem letzten Beitritt und dem Start aus, holt er den Start nach.
- Eine gelöschte Partie nimmt Listeneintrag, Code und Tickets mit, denn alles hängt an ihrer Zeile.

## Server

Reines Dart (`server/`), ein Prozess, eine SQLite-Datei. Betrieb: [server.md](server.md).

**Tickets statt Konten**

- Ein sechsstelliger **Code** führt in eine wartende Partie. Mit dem Start verfällt er.
- Jeder Spieler erhält ein geheimes **Ticket** für seinen Platz. Die App speichert es; wer es hat, spielt diesen Platz. Der Server kennt nur den Hash.
- Links tragen Code oder Ticket hinter dem `#`. Browser senden diesen Teil nicht, er landet also in keinem Protokoll.
- Verlorenes Ticket: Der Ersteller gibt ein neues aus, das alte gilt nicht mehr. Alle Mitspieler sehen das im Bericht, denn so könnte er auch einen Platz übernehmen.
- Öffnet jemand sein Ticket auf einem zweiten Gerät, wird das erste getrennt.

**Ablauf**

- HTTP (`/api/...`) zum Erstellen, Beitreten, Starten und für die Übersicht; WebSocket (`/api/play`) für die Partie.
- Der Server ist maßgeblich: Er prüft jeden Befehl, würfelt und speichert, bevor er antwortet.
- Jeder Spieler erhält nur seine Sicht (`PlayerView`), nach jeder Änderung vollständig. Verdeckte Einheiten und der Zustand des Zufallsgenerators verlassen den Server nie.
- Für einen Online-Zug ist eine Verbindung nötig; man kann ihn jederzeit unterbrechen und fortsetzen.
- Befehle tragen eine Kennung. Geht die Antwort verloren, wiederholt die App den Befehl, und der Server führt ihn nur einmal aus.
- Alles, was eine Partie ändert, läuft nacheinander (`Room`). Computer und Kartengenerator rechnen in einem eigenen Isolate.
- Ist kein Mensch mehr anwesend (alle vom Computer vertreten), ruht die Partie.
- Nach einem Neustart bleibt für den laufenden Zug mindestens eine Stunde oder die ganze Frist, wenn sie kürzer ist.
- `protocolVersion` in `empire_protocol` erhöhen, sobald alte Apps und neue Server sich nicht mehr verstehen. Das gilt auch für Regeländerungen.

## App

- `GameSession` ist die Schnittstelle zum Spiel, `LocalSession` die Umsetzung für alle Spiele auf einem Gerät. `GameController` enthält Auswahl und Tipp-Logik, die Bildschirme zeigen nur an.
- Hat sonst niemand etwas zu tun, bleibt derselbe Spieler ohne Übergabe dran. Das Überspringen selbst entscheidet der Regelkern (`_playedAlone`).
- Während der Übergabe ist die Sitzung gesperrt, und die Karte wird gar nicht erst aufgebaut.
- Gespeichert wird automatisch: nach jedem Zug, kurz nach jedem Befehl und wenn die App in den Hintergrund geht. Ablage über `shared_preferences`.
- Symbole der Einheiten sind im Code gezeichnet (`app/lib/map/glyphs.dart`).
- Tippen neben die Einheit zieht oder greift an. Entfernte Ziele zeigen erst den Weg und werden mit einem zweiten Tipp bestätigt. Vor fremden Städten und Gegnern hält die Einheit an.
- Alles, was sich frei auf der Karte wählen lässt, wird erst geplant (`RoutePreview`, `PlanKind`) und dann bestätigt: Patrouille, Straße, Sammelpunkt, Raketeneinschlag und Schüsse auf leere Felder. Sind die Felder kleiner als 32 Punkte, gilt das bei Berührung auch für den Schritt aufs Nachbarfeld und den Angriff. „Abbrechen“ ist immer sichtbar (seit 0.43.0).
- Eine aktive Einheit lässt sich mit dem Kreuz, einem Tipp auf sie selbst oder Esc abwählen (`GameController.deselect`), sie wartet dann weiter. Zur nächsten geht es nach einem Befehl nur von selbst, wenn die App zu ihr geführt hat (`_led`), sonst ist danach keine aktiv. Stehen auf einem Nachbarfeld in einer Stadt oder auf einem Schiff eigene Einheiten, wird auch dieser Schritt erst geplant, und die Leiste bietet sie zum Auswählen an (`othersAt`, seit 0.44.0).
- Hat die gewählte Einheit einen Befehl mit einem Weg, zeigt die Karte Weg und Ziel in Gelb, bei einer Patrouille beide Enden; das Feld unten nennt die Ankunft.
- Neben der gewählten Einheit zeigt die Karte die Chance jedes möglichen Angriffs (`PlayerView.attackChance`), gerechnet gegen einen unbeschädigten Gegner. Ein Tipp greift weiterhin sofort an. Im Menü abschaltbar.
- Zu Zugbeginn werden fremde Angriffe auf eigene Einheiten und Städte noch einmal gezeigt; jeder Tipp und jede Taste beendet das. Städte zeigt die Karte dabei mit dem Besitzer zu diesem Zeitpunkt (`GameController.ownerOf`). Aus dem Bericht lässt es sich wiederholen.
- Die Einheitenliste ordnet alle Einheiten danach, was sie tun, und filtert nach Typ. Ein Tipp wählt die Einheit auf der Karte aus.

- Karte als eigene, gekachelte Zeichenfläche mit Zoom und Verschieben; nur der sichtbare Ausschnitt wird gezeichnet.
- Hoch- und Querformat, Touch zuerst. Maus und Tastatur auf Desktop und Web.
- Oberfläche von Anfang an übersetzbar, zuerst Deutsch und Englisch.
- Die KI rechnet nativ in einem Isolate. Im Web gibt es keine Isolates, dort rechnet sie in kleinen Schritten (`app/lib/session/computers.dart`).
- Spielt nur ein Mensch mit, entfällt der Sperrbildschirm.

## F-Droid

- App und alle Abhängigkeiten müssen freie Software sein. App und Pakete stehen unter der GPL-3.0, der Server unter der AGPL-3.0; beide dürfen nach Abschnitt 13 zusammen verwendet werden.
- **Kein Firebase.** Benachrichtigungen siehe unten.
- Keine Werbung, kein Tracking.
- Grafik, Ton und Schriften selbst erstellt oder frei lizenziert. Material aus Empire Deluxe scheidet aus, es darf nur nichtkommerziell genutzt werden.
- Name: **Fogfront**, denn *Empire Deluxe* ist laut Lizenztext eine eingetragene Marke. Android-Kennung `io.github.chrbayer.fogfront`. Nur die Dart-Pakete heißen intern weiter `empire_…`.

## Beitreten mit der Kamera

Nur in der Android-App (Paket `turn_frame_scanner` im Gerüst): Sie liest den QR-Code aus der Lobby mit ZXing auf dem Gerät selbst, ohne Google-Dienste. Ist der Name schon bekannt, tritt man sofort bei. Ein Code für einen vergebenen Platz (Ticket) fragt vorher nach. Ohne die App öffnet derselbe Code mit jeder Kamera die Web-Version.

## Regelsätze

`RuleSet.all` listet alle auf, vom einfachsten zum reichsten: *Basis* (`basic-1`) und *Original* (`standard-2`, im Code `standard`). Ein Satz enthält nur seine eigenen Einheiten (`RuleSet.types`, `has`); Listen in der App müssen darüber gehen, nicht über `UnitType.values`. Unbekannte Sätze lehnt `RuleSet.byId` ab, deshalb gehört zu jedem neuen Satz eine höhere `protocolVersion`.

Für einen neuen Satz sind nötig: Eintrag in `RuleSet.all`, Name und Texte in `texts.dart` (`rulesName`, `rulesHint`), eigene Kapitel in der Anleitung und ein Lehrgang mit neuen `Lesson`s.

## Fracht

Was eine Einheit trägt, steht in `UnitStats.hosts`, wie viel Platz jemand braucht in `weight`. Gezählt wird mit `loadOf`, nicht mit der Zahl der Einheiten. Ein Fliegerhorst ist eine Einheit mit Bewegung 0, die Flugzeuge trägt wie ein Träger; `BuildAirbase` macht ihn aus einer Armee oder einem Panzer mit derselben Kennung. In Städten baut man nur `RuleSet.buildable`.

## Städte in *Erweitert*

`RuleSet.citiesDiffer` schaltet Effizienz, Spezialisierung, Ruhen und Produktionsbremse gemeinsam ein. Alles fließt in `RuleSet.buildTime`. Die App fragt immer `PlayerView.turnsLeft`, das mit derselben Funktion `drainOf` rechnet wie die Engine. `City.isIdle` heißt, dass die Stadt auf eine Entscheidung wartet; `production == null` allein reicht dafür nicht, denn sie kann ruhen. Die Unterschiede werden mit eigenen Würfeln erzeugt, die Karte bleibt also dieselbe wie ohne.

## Gelände

Nur in Sätzen mit `usesGround` (bisher *Erweitert*, `advanced-0`). `Terrain` bleibt Land oder Meer, `Ground` ist eine eigene Schicht darunter (`GameState.ground`, sonst leer). `createGround` würfelt mit eigenen Würfeln, deshalb haben alle Sätze zum selben Startwert dieselbe Küste und dieselben Städte. Gipfel, die Armeen von etwas abschneiden würden, werden zu Gebirge.

`RuleSet.moveCost` sagt, was ein Feld kostet, `hasCover`, ob es Deckung gibt. Für Einheiten mit `wheels` sucht `findNearest` nach Kosten statt nach Schritten. Das sind bisher nur Panzer.

Gezeichnet wird in `terrain_art.dart` (`_GroundArt`), jede Art mit eigener Form. `landscape.dart` mischt die Hintergrundklänge danach, was im Bild ist; Flüsse zählen dreifach.

## Fernkampf, Gräben, Erfahrung

Nur in *Experte*. Optionen (`RuleOption`) sind Teil der Kennung, zum Beispiel `expert-3+deepSea+building`. `RuleSet.expertWith` nimmt aus `fullExpert` heraus, was nicht gewählt ist, und liefert für dieselbe Auswahl immer dasselbe Objekt. Engine, KI und App fragen nur Merkmale (`depths`, `builds`) und `rules.has`, nie die Option selbst. `RuleSet.plain` ist der Satz ohne Optionen, etwa für Namen und die Reihenfolge der geführten Spiele. Die Anleitung zeigt jede Option immer als eigenes Kapitel.

- `Fire` beschießt ein Feld, `Shelled` berichtet davon. Das Ereignis wird je Spieler gebaut: Den Standort des Schützen und ein verfehltes Ziel erfährt nur, wer sie sieht. Auch Ablehnungen dürfen nichts verraten, etwa eine unbekannte Stadt.
- `_answer` lässt nach jedem Schritt Einheiten mit `firesBack` schießen. Eine Einheit kann also mitten in ihrem Befehl verschwinden; `_runOrder` prüft das nach jedem Schritt.
- `DigIn` ist ein Befehl wie `Sentry`, wird aber von Gegnern in Sicht nicht beendet.
- `PlayerView.canAct` statt `movesLeft > 0` fragen, denn schwere Artillerie (`towed`) hat Bewegung 0. `UnitStats.isBuilding` trifft nur auf den Fliegerhorst zu.

## Transport, Tiefen, Tauchen

- `Ground.deep` steht für Tiefsee, alles andere Wasser ist `clear`. Es gibt sie nur bei `RuleSet.depths`; ältere Partien bekommen sie beim Laden aus `addDepths`.
- `RuleSet.enterCost` sagt für jede Einheit, was ein Feld kostet und ob sie hinein darf. Regelkern, Wegsuche und KI fragen alle dort.
- Ladung kann verschachtelt sein (Geschütz im Lastwagen auf dem Schiff). `loadOf` zählt alles mit, und wer in etwas steckt, das selbst an Bord ist, kommt nur in Stadt oder Fliegerhorst heraus.
- `canLandOn` entscheidet, ob man bei einem Flugzeug normal ein- und aussteigt. Sonst wird abgesetzt (`_isDropped`).
- Ein tiefes U-Boot (`UnitStats.deep`) darf nie in einer Spieleransicht auftauchen. Dafür fragt der Regelkern `notices` statt `sees`. Flugzeuge dürfen auf demselben Feld stehen (`_met`).
- `ChangeDepth` ersetzt die Einheit durch eine mit derselben Nummer.

## Bauen, Straßen, Minen

- `RuleSet.workTime` sagt, was eine Einheit auf welchem Gelände bauen kann und wie lange. Der Befehl `Construct` (oder `RoadTo` für viele Felder) läuft über `_work` am Zugende; `Unit.worked` zählt die Züge.
- `GameState.roads` und `mines` sind die Wahrheit, `PlayerState.roads` und `mines` das Wissen eines Spielers. Nur dieses steht in der `PlayerView`. `_survey` gleicht es ab: Straßen in Sichtweite, Minen neben Pionieren.
- Ob ein Schritt erlaubt ist, hängt bei Straßen auch vom Feld davor ab. Regelkern: `_costFor`. Wegsuche: der Parameter `link`. KI: `World._leadsTo`. Alle drei müssen dasselbe sagen.
- Häfen und Forts sind Einheiten mit `isBuilding` wie der Fliegerhorst. `repairsShips` und `shields` machen den Unterschied.

## Wirtschaft

- `GameState.resources` sind die Rohstofffelder, bei der Kartenerzeugung von `createResources` gesetzt. Die `PlayerView` enthält nur die erkundeten.
- `UnitType.supply` steht nur in der Bauliste (`UnitStats.goods`). Fertiger Nachschub zählt in `City.supply`, unterwegs ist er als `Delivery` in `PlayerState.deliveries`.
- Alles läuft am Zugbeginn in `engine.dart`: `_runEconomy` (Ankunft, Schrott, Ölfelder), `_relieve` (zu viele Einheiten), nach dem Bauen `_hurry` und `_sendOn`. Ein einziges Ereignis `SupplyUsed` fasst den Verbrauch zusammen.
- Befehle: `SetSupply` für eine Stadt, `SetOilRoute` für ein Ölfeld. In der App wählt `TapMode.supply` das Ziel auf der Karte.

## Umlaufbahn, Raketen, Ödland

- `Unit.flight` ist `orbit`, `reentry` oder null (am Boden). `unitsAt` liefert nur, wer nicht fliegt; `skyAt` die eine Einheit darüber. Wer Einheiten nach Feld sucht, muss an beides denken.
- `GameState.spots` sagt, ob jemand eine Einheit bemerkt, und berücksichtigt die Ebene. `PlayerState.sky` enthält nur, was gerade zu sehen ist: Erinnerungen an Fliegendes wären sofort falsch.
- Befehle: `Launch`, `Reenter`, `Detonate`. Der Einschlag benutzt `_shell` und `_shellCity` wie Artillerie, Atomraketen `_nuke` mit dem Ereignis `NuclearStrike`.
- Zerstörte Städte verschwinden aus `cities`. `GameState.ruins` merkt sich ihren Platz in der Reihenfolge, damit der Rückblick (`allCities`) weiter stimmt; dort steht `Frame.gone` als Besitzer.
- `GameState.ground` wird durch Ödland als ganze Liste ersetzt, nie verändert: Ansichten teilen sie sich.
- `RuleOption.early` gilt auch in *Original* und *Erweitert* (`standard-2+capital`). `possible` nennt, was ein Satz zulässt, `withOptions` baut ihn. `fullExpert` enthält nur die Optionen mit Einheiten.
- Die Hauptstadt steht in `PlayerState.capital`, sichtbar über `PlayerView.capitals`. Kartencodes haben mit einer der Optionen aus 0.60.0 Version 2, mit der Belagerung Version 3, sonst bleiben sie gleich. Eine Version kennt immer genau dieselben Optionen (`MapCode._optionsOf`), eine neue Option braucht also eine neue.
- `RuleOption.needs` nennt die Option, die eine andere voraussetzt. `expertWith` lässt sonst weg, was nicht geht, `byId` lehnt ab.
- Gezeichnet wird über allem anderen und versetzt (`paintInSky`, `skyRect`). Ein zweiter Tipp auf ein Feld wählt die andere Ebene.

## Anleitung

`manual_screen.dart` zeigt Kapitel passend zum Regelsatz. Die Einheiten sind ein Kapitel wie jedes andere (`unit_details.dart`), kein eigener Bildschirm; `ManualScreen.open(unit: …)` öffnet die Anleitung gleich an dieser Stelle. `ManualButton` gehört in jede Titelleiste, während der Partie steht sie im Menü. Was nur in manchen Sätzen gilt, steht in eigenen Texten. Die Bilder (`MapFigure`) zeichnet die App aus kleinen Karten mit denselben Grafiken wie im Spiel.

## Hinweise

`Coach` (`app/lib/coach.dart`) wählt in den Lehrgängen aus, was gerade geschieht, den dringendsten Hinweis (`Lesson`). Was der Spieler schon von selbst getan hat, wird nie erklärt. Welche Hinweise eine Übung zulässt, steht in `Mission.lessons`. Der Fortschritt (`Guide`) liegt im Spielstand; gewöhnliche Partien haben keinen.

Bis 0.52.0 gab es dazu ganze Partien mit Hinweisen (geführte Spiele, zuletzt Lehrpartien). Neue lassen sich nicht mehr anlegen, begonnene öffnen sich weiter.

## Rückblick

`GameState.history` enthält pro Runde einen `Frame` (`packages/empire_core/lib/src/history.dart`): Besitzer aller Städte, Einheiten auf der Karte und je Spieler Städte, Einheiten und Verluste. Er verrät alles, steht deshalb in keiner `PlayerView` und wird erst nach dem Ende herausgegeben (`LocalSession.review`, online `api/review`). Der Server legt die Bilder in der Tabelle `frames` ab, damit nicht jeder Befehl den ganzen Verlauf neu schreibt. Partien von vor 0.17.0 zeichnen ab der ersten Runde nach dem Update auf.

### Aufgeben und zuschauen

Wer allein gegen Computer spielt, kann beim Aufgeben die KI weiterspielen lassen (`LocalSession.playOut`, höchstens 400 Runden). Sie übernimmt auf der Stufe des stärksten Gegners, mindestens *Normal*. Bis zum Ende ändert sich an der Partie nichts, Abbrechen führt also zurück ins Spiel. Danach startet der Rückblick beim Zug der Aufgabe.

Online geht das ebenso, sobald kein anderer Mensch mehr mitspielt: Die App holt den vollen Stand (`api/takeHome`), rechnet selbst, legt die Partie unter den gespeicherten Spielen ab und gibt erst dann auf dem Server auf. Solange noch ein anderer Mensch lebt, verweigert der Server den Stand, denn er verrät alles.

## Nachrichten

Spieler können sich nur feste Sätze schicken (`Phrase`), freien Text gibt es absichtlich nicht. Der Server hebt die letzten 20 auf. Wer nicht da ist, liest sie im Bericht des nächsten Zuges.

## Spiele sichern

`app/lib/session/backup.dart` schreibt alle gespeicherten Spiele und die Tickets der Online-Partien in eine JSON-Datei. Beim Einlesen geht nichts verloren: Von demselben Spiel bleibt der neuere Stand, vorhandene Tickets bleiben. Die Bilanz ist auch dabei. Datei, Warnung und Meldungen kommen aus dem Gerüst.

## Bilanz und Erfolge

`app/lib/session/career.dart` hält zu jeder beendeten Partie ein `Outcome` fest, unabhängig davon, ob der Spielstand später gelöscht wird. Gezählt wird nur, wer allein am Gerät spielt; Missionen zählen nicht, Aufgeben ist eine Niederlage. Erfolge (`Award`) stehen nirgends, sie werden aus den Partien und den Sternen der mitgelieferten Missionen berechnet. Eigene Missionen bringen keine, sie könnten beliebig leicht sein. Beendete Spielstände aus der Zeit davor kommen beim Öffnen der Seite dazu. Auf dem Startbildschirm zeigt `AwardStrip` alle Orden, die erreichten in Gold.

## Missionen

Siehe [kampagne.md](kampagne.md). Jeder Teil (`CampaignPart`) hat eine Art (`CampaignKind`), und jede Art hat auf der Seite „Missionen“ einen eigenen Bereich. Aufbau und Reihenfolge gibt das Gerüst vor (`MissionsHome`: Übungen, Kampagnen, dann der Rest), ebenso die Knöpfe der Startseite (`PlayMenu`). So sieht es in allen Spielen gleich aus.

- `story`: Kampagnen mit einer Geschichte. Eine Mission öffnet die nächste.
- `scenario`: einzelne Partien, alle von Anfang an offen, ohne „Nächste Mission“ am Ende.
- `course`: Übungen mit Hinweisen in drei Lehrgängen (`teaches`), ohne Frist und Schwierigkeit, alle offen. Diesen Bereich sieht man zuerst, bis alle Übungen geschafft sind oder eine Mission einer Kampagne gewonnen ist.

Nach welchen Regeln ein Teil gespielt wird, ergibt sich aus seinen Missionen (`CampaignPart.rules`). Der Filter nach Regeln gilt für alle drei Bereiche.

## Eigene Karten, Szenarien und Kampagnen

Der vierte Bereich „Eigene“ gehört den Spielern.

- **Daten:** `app/lib/session/workshop.dart`. Ein Werk (`OwnWork`) ist eine Karte, ein Szenario oder eine Kampagne mit bis zu 20 Missionen. Jede Karte ist ein `Draft`: Gelände, Städte, Einheiten, Regeln, Auftrag, Texte und Bild. Erlaubt sind 12 × 10 bis 100 × 80 Felder und 300 Einheiten. Jedes Werk hat einen eigenen Eintrag im Speicher und ist in der Sicherung dabei.
- **Spielen:** `Draft.toMission` macht daraus eine gewöhnliche `Mission`. `MissionRef` ist der gemeinsame Name für mitgelieferte (`MissionId`) und eigene (`OwnMission`). Ein Test kopiert jede mitgelieferte Mission in einen `Draft` und prüft, dass sie genau gleich beginnt.
- **Begonnene Partien** tragen ihre Mission und die Ortsnamen selbst in sich. Sie laufen weiter, auch wenn das Werk geändert oder gelöscht wird.
- **Editor:** `editor_screen.dart` zeichnet mit denselben Bildern wie die Partie (`draft_view.dart`). Rückgängig merkt sich ganze Stände als Text.
- **Bilder:** `picture.dart` beschreibt ein Bild mit wenigen Angaben (Tageszeit, Landschaft, Wetter, Beiwerk, zwei Einheiten), `own_scenery.dart` malt es aus den Teilen der mitgelieferten Bilder. `Picture.suggest` schlägt eines nach Karte, Einheiten und Ziel vor. So braucht niemand eine Bilddatei, und ein Werk bleibt klein genug, um es als Text zu verschicken.
- **Per Link:** siehe unten.
- **Weitergeben:** als Datei oder als Text (`FOGFRONT:` und gepacktes JSON). Beim Einlesen wird alles geprüft, denn es kommt von Fremden; ein schon vorhandenes Werk bleibt neben dem neuen bestehen.
- **Online:** Eigene Karten (keine Szenarien) gehen beim Erstellen als `StartMap` an den Server, siehe unten.
- **Grenzen:** In der Bilanz zählen sie nicht, auch online nicht. Ob ein Auftrag zu schaffen ist, prüft die App nicht.

### Weitergeben per Link

- `PublishScreen` legt ein Werk auf den Server (`api/publish`), `WorkScreen` öffnet einen Link (`…#/work/CODE`, in der App `fogfront://open/work/CODE`). Beides steht in `app/lib/online/work_share.dart`.
- Der Code hat zwölf Zeichen und ist nicht zu erraten. Es gibt bewusst keine Liste und keine Suche.
- Den Schlüssel zum Ändern und Löschen denkt sich die App aus (`Published`). Er steht im eigenen Speicher und in der Sicherung, nie im Werk selbst; sonst bekäme ihn jeder mit. Der Server kennt nur seinen Hash. Die App merkt ihn sich vor dem Senden: Geht die Antwort verloren, führt der nächste Versuch zum selben Link.
- Der Server prüft nur grob, ob es ein Werk ist (`isWork`). Genau prüft die App, die es öffnet, denn nur sie kennt die Regeln für Missionen.
- Ein Werk behält seine Kennung. So merkt die App beim Öffnen, dass es schon da ist, und fragt bei einer anderen Fassung, ob sie ersetzen soll.
- Eine Meldung sperrt sofort; der Betreiber entscheidet danach (`docs/server.md`).
- Die Protokollversion blieb gleich. Ältere Apps spielen also weiter mit, nur das Weitergeben braucht einen Server ab 0.57.0.

### Online auf eigenen Karten

- `StartMap` (`packages/empire_core/lib/src/start_map.dart`) ist der Anfang einer Partie auf einer gezeichneten Karte. Missionen, der Editor und der Server stellen damit auf; die Regeln, wo etwas stehen darf, gibt es deshalb nur einmal.
- Der Server vertraut der App nicht: `StartMap.fromJson` prüft alles. Dazu kommen höchstens 250 Städte und 500 Einheiten samt Ladung, damit eine Partie den Server nicht aufhält. Nur `create` nimmt mehr als 64 KB an (256 KB).
- Die Karte steht mit den Einstellungen in der Datenbank und übersteht so jeden Neustart.
- Mitspieler bekommen die Karte nie, nur ihre gewöhnliche Sicht. Ortsnamen schickt der Server erst, wenn der Spieler die Stadt kennt: Schon das Feld eines Namens würde sonst verraten, wo eine Stadt liegt. Nach dem Ende kommen alle.
- Lobby und Liste sagen, dass der Ersteller die Karte kennt.
- Fremde schreiben einander nirgends freien Text. In Partien mit einem Platz für alle fallen deshalb Kartenname und Ortsnamen weg, die App erfindet dann wie sonst welche.

## Karten teilen

`app/lib/session/map_code.dart` packt die `GameConfig` in etwa 20 Zeichen mit Prüfsumme; dasselbe Alphabet wie bei den Codes der Online-Partien. Er enthält alles, womit eine Partie beginnt, aber nicht, wer sie spielt. Geteilt werden kann beim Anlegen und nach dem Ende, nie während der Partie. Online würfelt der Server die Karte, dort gibt es keinen Code.

Derselbe Code muss immer dieselbe Karte ergeben. Ein Test hält das fest; wer ihn ändern muss, erhöht die Version im Code.

## Lebendige Karte

- Die Karte liegt in Ebenen: Boden und Nebel, Wasser, Spuren von Kämpfen im Freien, alles andere, Rauch über Städten. So zeichnen Wasser und Rauch sonst nichts neu. Beide laufen mit derselben Uhr und stehen zusammen still.
- Das Wasser (`water.dart`) bekommt acht Bilder pro Sekunde, nur auf sichtbaren Feldern und ab einer gewissen Vergrößerung. Es steht still, wenn das Handy Strom spart, Animationen abgeschaltet sind, die Karte verdeckt ist oder eine Minute lang niemand sie berührt hat.
- Spuren von Kämpfen (`traces.dart`) entstehen nur aus dem Bericht des Spielers, verraten also nichts. Sie werden nicht gespeichert. Der Rauch lässt die Zahl der Einheiten an einer Stadt frei.
- Wie groß eine Stadt gezeichnet wird, hängt von ihrer Effizienz ab. Bei fremden Städten kennt sie der Spieler nicht, sie sehen deshalb alle gleich aus.

## Benachrichtigungen

Nur auf Android, und dort ganz in Kotlin (`Alerts.kt` im Gerüst), damit im Hintergrund keine Flutter-Umgebung starten muss. Dart übergibt nur die Liste der Tickets und die Wünsche des Spielers (`TurnAlerts`).

- **Regelmäßig:** Android ruft etwa alle 15 Minuten den Status aller Partien ab, bei ruhendem Handy seltener.
- **Sofort:** Ist eine UnifiedPush-App wie ntfy installiert, bekommt der Server deren Adresse (`/api/notify`) und schickt ein Wecksignal: bei Zugbeginn, an den Ersteller, wenn jemand beitritt, und an alle, wenn die Partie beginnt. Es ist immer gleich und enthält nichts; die App fragt danach selbst beim Server nach. Der Push-Dienst erfährt so nichts über die Partie.
- Ausstehende Signale merkt sich der Server in der Datenbank (`tickets.wake`), zusammen mit der Änderung, um die es geht. Nach einem Neustart holt er sie nach, bei Fehlern versucht er es bis zu fünfmal.
- Was neu ist, erkennt die App selbst: Sie merkt sich, wie viele Leute in einer wartenden Partie waren.
- Der Server verbindet sich nur mit öffentlichen Adressen, weil Spieler die Adresse frei wählen (`Waker` im Gerüst). Für einen Dienst im eigenen Netz gibt es `FOGFRONT_LOCAL_PUSH`.
- Je Zug gibt es höchstens einen Hinweis, und keinen, solange die App offen ist oder der Zug schon gesehen wurde.

## Bekannte Grenzen

- Die Web-Version muss mit `--no-web-resources-cdn` gebaut werden, sonst lädt sie Dateien von Google-Servern.
- Karten ab 100 x 60 mit 60 % Land brauchen beim Erzeugen auf dem Desktop bis zu mehrere Sekunden. Die Voreinstellung braucht etwa 30 ms.
- Jeder Befehl kopiert den Spielzustand. Bei rund 250 Einheiten kostete ein Befehl samt Sicht im Desktop-Test etwa 5 ms.

## Tests

- Regelkern: Unit-Tests je Regel, dazu zufällige Partien, die Grundregeln wie „höchstens eine Einheit pro Feld“ prüfen.
- Gleiche Befehlsfolge nativ und im Web muss denselben Zustand ergeben.
- Sicht: Test, dass keine verdeckten Informationen enthalten sind.
- KI gegen KI als Dauertest.
- Server: Tests über echte Verbindungen mit der Verbindungsschicht der App, besonders für Fristen, Neustart und Wiederverbindung.

## Meilensteine

1. **Regelkern** *(fertig)*: Karte, Einheiten, Bewegung, Kampf, Produktion, Sicht; KI-freie Partie per Test spielbar
2. **App mit Hotseat** *(fertig)*: auf Android spielbar, mit Speichern und Laden
3. **Einzelspieler** *(fertig)*: Computergegner in zwei Stufen, auch gemischt mit mehreren Menschen
4. **Online** *(fertig)*: Server im Container, Tickets, Einladungen, Fristen
5. **Benachrichtigungen** *(fertig, nur Android)*: Hinweis, wenn man am Zug ist und die App nicht offen hat
6. **Feinschliff:** Web, Linux, Windows, Vorbereitung für F-Droid

## Grafik und Klang

Alles außer der Titelmusik ist selbst gemacht, damit eine Veröffentlichung auf F-Droid offen bleibt.

- **Karte:** `app/lib/map/terrain_art.dart` zeichnet Küsten, Meer, Wald und
  Nebel aus dem, was der Spieler kennt, und verrät deshalb nichts. Je 8 x 8
  Felder werden als Bild aufbewahrt und nur bei Änderungen neu gezeichnet.
  Wald und Gras sind nur Schmuck, für die Regeln ist alles Land gleich.
- **Übersichtskarte:** `app/lib/map/overview.dart`, zeigt nur, was der Spieler kennt. Unten rechts auf der Karte weicht sie nach links aus (`MapCamera.cornerIsLeft`), sonst wären die letzten Felder nie zu sehen.
- **Kartenrand:** `MapCamera.within` hält die Karte so, dass sie das Bild füllt; eine kleinere steht mittig. Nur Meldungen über dem oberen Rand schaffen zusätzlichen Platz.
- **Städtenamen:** `cityName` (`app/lib/city_names.dart`) leitet den Namen allein aus dem Feld ab. So kennen alle Spieler dieselben Namen, ohne dass Spielstand oder Protokoll sie enthalten.
- **Querformat:** Listen und Städte öffnen sich in der Seitenleiste (`_SideSheet`), „Nächste“ und „Zug beenden“ stehen fest unten.
- **Noch einmal:** `LocalSession.config` merkt sich, wie eine Partie angelegt wurde. Bei Missionen und älteren Partien fehlt sie, dann gibt es den Knopf nicht.
- **Sammelflächen (seit 0.46.0):** `RallyArea` liegt je Spieler im Zustand (`PlayerState.areas`), der Befehl `Gather` merkt sich das gewählte Feld. `RoutePlanner.gather` wählt Fläche und Feld für Regeln und App gleich, `RoutePlanner.spread` verteilt eine Gruppe auf Felder um ein Ziel. Das gemeinsame Losschicken ist reine Bedienung: Die App gibt jeder Einheit ein eigenes `GoTo`.
- **Geleitschutz:** `Unit.guards` merkt sich das begleitete Schiff, solange das Geleitschiff angehalten ist oder vom Spieler selbst bewegt wird. `_resumeEscorts` macht daraus am Zugende wieder `Escort`. Die App wählt solche Schiffe zuerst aus und schlägt den Angriff nur vor (`GameController._offerDefence`, seit 0.47.0).
- **Vorbeigekommene Einheiten:** `app/lib/passages.dart` setzt aus `UnitMoved` und `EnemySighted` im Bericht den Weg jeder fremden Einheit zusammen. Der Bericht hat je Einheit eine Zeile. Wer das Sichtfeld wieder verlassen hat, erscheint in diesem Zug blass am letzten gesehenen Feld, mit Punkten für den Weg davor (`GameController.passedBy`). Für Regeln und Computer zählt das nicht (seit 0.44.1).
- **Reichweite:** `RoutePlanner.reach` im Regelkern, mit demselben Wissen wie die Wegsuche. Bei Jägern zählt der Rückweg zur nächsten Stadt oder zum Träger mit (gelb), `oneWay` nennt die Felder ohne Rückweg (rot gestrichelt). `fuelOn` beurteilt einen geplanten Weg, `isLastChance` den Punkt, an dem der Kern eine Reise anhält. Weiter geht es von dort nur mit einem einzelnen Schritt, den die App beim Bestätigen selbst voranstellt.
- **Spieler unterscheiden:** Auf Wunsch Zeichen und eine zweite Palette (`theme.dart`), deren Farben auch bei Protan-, Deutan- und Tritanopie deutlich auseinanderliegen. In der normalen Palette sind sich Spieler 2 und 3 bei Deuteranopie sehr ähnlich.
- **Einheiten und Städte:** Formen in `app/lib/map/glyphs.dart`.
- **Titelbild:** `app/lib/screens/scenery.dart`.
- **Icon:** `tool/art/make_icons.py` erzeugt alle Größen für Android, Web,
  Linux und Windows (braucht `rsvg-convert` und ImageMagick). Das Schiff ist
  das Schlachtschiff von der Karte.
- **Mehrere Einheiten (seit 0.49.0):** `TapMode.pick` sammelt Einheiten durch
  Antippen oder mit einem Rahmen (`GameController.frame`). `orderAll` gibt allen
  denselben Befehl, für ein gemeinsames Ziel verteilt `RoutePlanner.spread` sie
  auf eigene Felder. Der Server kennt nur die einzelnen Befehle.
- **Gegnerische Züge (seit 0.49.0):** `passagesOf` setzt aus dem Bericht
  zusammen, wer sich in Sicht bewegt hat, `scenesOf` fasst zusammen, was auf
  einen Bildschirm passt (höchstens vier Szenen). `FightReplay.march` zeigt sie
  vor den Kämpfen. Es wird nichts gezeigt, was der Spieler nicht gesehen hat.
- **Eroberte Städte (seit 0.49.0):** Die Bauvorgabe ist eine Einstellung des
  Geräts. `GameController.onCaptured` fragt sie ab, danach geht ein normales
  `SetProduction` hinaus.
- **Spielende (seit 0.49.0):** `ResultScreen` bekommt den Rückblick und rechnet
  Wendepunkt und beste Einheit daraus (`session/highlights.dart`). Online wird er
  still nachgeladen. Der Klang für Sieg oder Niederlage kommt 0,9 Sekunden nach
  dem letzten Kampf, die Landschaft schweigt so lange.
- **Klänge:** `tool/art/make_sounds.py` berechnet alle Dateien in
  `app/assets/sounds`. `app/lib/sound/sounds.dart` entscheidet, was wann zu
  hören ist, und spielt sie mit `audioplayers` ab (MIT-Lizenz). Unter Linux
  braucht der Bau dafür die Entwicklerpakete von GStreamer.
- **Linux und Windows:** `.github/workflows/desktop.yml` baut beide zu jedem
  Release, startet sie zur Probe und hängt sie an, siehe RELEASE.md. Sehr große
  Kreise mit Farbverlauf zeichnet Flutter unter Linux als Quadrat; `_orbiting`
  in `mission_scenery.dart` zeichnet deshalb nur den sichtbaren Bogen.
- **Lautstärke:** je ein Regler für Töne, Musik und Landschaft (`Volume` in
  `settings.dart`). Die Töne liegen zwischen etwa -22 und -15 LUFS.
- **Titelmusik:** mit Stable Audio 3 Medium erzeugt. Laut Stability AI gehört
  das Ergebnis dem, der es erzeugt hat; die Herkunft steht in der App unter
  „Lizenzen“. `tool/art/make_music.sh` macht aus dem Original in
  `tool/art/music`, einer nahtlosen Schleife, die Dateien in
  `app/assets/music`: Ogg, dazu MP3 für Windows und ältere Safari-Versionen. `Music` aus dem Gerüst
  spielt sie überall, wo keine Karte offen ist, in der Anleitung halb so laut.
  Partie und Karteneditor blenden sie aus (`enterMap`)
  und schweigt, wenn auf Android schon eine andere App Musik spielt. Auf
  Android übernimmt das `Music.kt` im Gerüst mit `AudioTrack`, denn `MediaPlayer`
  (`audioplayers`) macht bei jeder Wiederholung eine hörbare Pause.
- **Landschaft:** `tool/art/make_ambience.py` berechnet Wellen, Dünung der Tiefsee, Wind mit Vögeln,
  Wald, Gebirge, Wüste, Fluss, Sumpf, Hafen, Baustelle und ein dumpfes Rauschen
  für Unbekanntes als nahtlose Schleifen.
  Im Karteneditor sind sie halb so laut, auf Probe.
  `landscape.dart` misst, was im Bild ist (Häfen in Sicht und eigene
  Baustellen zählen dabei wie zehn Felder), und `music.dart` mischt danach.
  Beim Überblenden bleibt die Summe der Leistungen gleich, damit weder Stufen
  noch Löcher zu hören sind. Bei der Übergabe des Geräts ist es still.
- **Schrift:** Oswald für Überschriften, SIL Open Font License, Text in
  `app/assets/fonts/OFL.txt`.
