# Architektur

## Entscheidungen

| Thema | Entscheidung |
|---|---|
| App | Flutter: Android, Web, Linux, Windows |
| Regelkern, KI, Server | Dart |
| Datenbank | PostgreSQL |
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
- Hat sie keine Stadt mehr und keine Aussicht auf eine, gibt sie auf.
- Träger baut sie nicht, Transporter fahren ohne Geleitschutz.
- `packages/empire_ai/tool/arena.dart` lässt Stufen gegeneinander antreten.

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

## Server

- HTTP für Konten, Partien und Einladungen; WebSocket für laufende Partien.
- Der Server ist maßgeblich: Er prüft jeden Befehl, würfelt und speichert.
- Jeder Spieler erhält nur seine Sicht. Verdeckte Einheiten und der Zustand des Zufallsgenerators verlassen den Server nie.
- Befehle gehen einzeln an den Server, weil Kampf und Erkundung sofort Ergebnisse liefern. Für einen Online-Zug ist daher eine Verbindung nötig; man kann ihn jederzeit unterbrechen und fortsetzen.
- Befehle sind nummeriert, damit eine Wiederholung nach Verbindungsabbruch nichts doppelt ausführt.
- Gespeichert werden das Befehlsprotokoll und der aktuelle Zustand.
- Betrieb als Container, Serveradresse in der App einstellbar.

## App

- `GameSession` ist die Schnittstelle zum Spiel, `LocalSession` die Umsetzung für alle Spiele auf einem Gerät. `GameController` enthält Auswahl und Tipp-Logik, die Bildschirme zeigen nur an.
- Hat sonst niemand etwas zu tun, bleibt derselbe Spieler ohne Übergabe dran. Das Überspringen selbst entscheidet der Regelkern (`_playedAlone`).
- Während der Übergabe ist die Sitzung gesperrt, und die Karte wird gar nicht erst aufgebaut.
- Gespeichert wird automatisch: nach jedem Zug, kurz nach jedem Befehl und wenn die App in den Hintergrund geht. Ablage über `shared_preferences`.
- Symbole der Einheiten sind im Code gezeichnet (`app/lib/map/glyphs.dart`).
- Tippen neben die Einheit zieht oder greift an. Entfernte Ziele zeigen erst den Weg und werden mit einem zweiten Tipp bestätigt. Vor fremden Städten und Gegnern hält die Einheit an.

- Karte als eigene, gekachelte Zeichenfläche mit Zoom und Verschieben; nur der sichtbare Ausschnitt wird gezeichnet.
- Hoch- und Querformat, Touch zuerst. Maus und Tastatur auf Desktop und Web.
- Oberfläche von Anfang an übersetzbar, zuerst Deutsch und Englisch.
- Die KI rechnet nativ in einem Isolate. Im Web gibt es keine Isolates, dort rechnet sie in kleinen Schritten (`app/lib/session/computers.dart`).
- Spielt nur ein Mensch mit, entfällt der Sperrbildschirm.

## F-Droid

- App und alle Abhängigkeiten müssen freie Software sein. Lizenz vor der Veröffentlichung wählen.
- **Kein Firebase.** Zugbenachrichtigungen über UnifiedPush, ersatzweise regelmäßige Abfrage.
- Keine Werbung, kein Tracking.
- Grafik, Ton und Schriften selbst erstellt oder frei lizenziert. Material aus Empire Deluxe scheidet aus, es darf nur nichtkommerziell genutzt werden.
- Vor der Veröffentlichung braucht das Spiel einen eigenen Namen: *Empire Deluxe* ist laut Lizenztext eine eingetragene Marke.

## Bekannte Grenzen

- Die Web-Version muss mit `--no-web-resources-cdn` gebaut werden, sonst lädt sie Dateien von Google-Servern.
- Karten ab 100 x 60 mit 60 % Land brauchen beim Erzeugen auf dem Desktop bis zu mehrere Sekunden. Die Voreinstellung braucht etwa 30 ms.
- Jeder Befehl kopiert den Spielzustand. Bei rund 250 Einheiten kostete ein Befehl samt Sicht im Desktop-Test etwa 5 ms.

## Tests

- Regelkern: Unit-Tests je Regel, dazu zufällige Partien, die Grundregeln wie „höchstens eine Einheit pro Feld“ prüfen.
- Gleiche Befehlsfolge nativ und im Web muss denselben Zustand ergeben.
- Sicht: Test, dass keine verdeckten Informationen enthalten sind.
- KI gegen KI als Dauertest.
- Server: Tests mit echter PostgreSQL-Datenbank, besonders für Fristen und Wiederverbindung.

## Meilensteine

1. **Regelkern** *(fertig)*: Karte, Einheiten, Bewegung, Kampf, Produktion, Sicht; KI-freie Partie per Test spielbar
2. **App mit Hotseat** *(fertig)*: auf Android spielbar, mit Speichern und Laden
3. **Einzelspieler** *(fertig)*: Computergegner in zwei Stufen, auch gemischt mit mehreren Menschen
4. **Online:** Konten, Einladungen, Live-Partien
5. **Asynchron:** Fristen und Benachrichtigungen
6. **Feinschliff:** Web, Linux, Windows, Vorbereitung für F-Droid
