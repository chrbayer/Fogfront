# Fogfront

*[English version](README.md)*

Rundenbasiertes Strategiespiel in der Tradition von *Empire*, dem Klassiker, in dem man eine unbekannte Welt erkundet, Städte erobert und Armeen, Flotten und Flugzeuge baut.

**Im Browser spielen:** <https://fogfront.criby.de>

- **Allein** gegen den Computer, in mehreren Stärken
- **Hotseat** für zwei bis vier Spieler an einem Gerät
- **Missionen** für einen Spieler: drei Kampagnen mit einer Geschichte (*Der Nebelkrieg*, *Das Hochland*, *Sturmvogel*), sieben einzelne Szenarien mit besonderer Ausgangslage und drei Lehrgänge, die das Spiel in kurzen Übungen zeigen. Es gibt sie für jede Stufe der Regeln.
- **Editor** für eigene Karten, Szenarien und Kampagnen, die sich per Link, QR-Code oder Datei weitergeben lassen; Karten auch für Online-Partien
- **Online**, live oder Zug um Zug mit wählbarer Frist. Ein Konto ist nicht nötig, ein Code, Link oder QR-Code genügt. Offenen Partien kann jeder beitreten.
- **Vier Regelsätze**, von *Basis* für die erste Partie bis *Experte* mit Artillerie, Straßen, Nachschub und Satelliten. Die Anleitung steckt in der App.
- Auf Deutsch und Englisch, ohne Werbung und ohne Auswertung deines Verhaltens

Hauptplattform ist Android. Das Spiel läuft auch im Browser, unter Linux und unter Windows. Fertige Dateien für Android, Linux und Windows hängen an jedem [Release](https://github.com/chrbayer/Fogfront/releases).

- **Linux:** die `.AppImage`-Datei laden, in den Eigenschaften der Datei das Ausführen erlauben (oder `chmod +x`), doppelklicken. Startet sie nicht, geht es mit der `.tar.gz`: entpacken und `fogfront` starten.
- **Windows:** die `.zip` entpacken und `fogfront.exe` starten. Windows warnt beim ersten Mal, weil das Programm nicht signiert ist.

## Eigener Server

Die App schlägt den öffentlichen Server vor, jeder andere lässt sich eintragen. Ein Server ist ein einziger Container, der auch die Web-Version ausliefert:

```sh
docker run -d --name fogfront -p 8080:8080 -v fogfront-data:/data chrbayer/fogfront-server
```

So nur im eigenen Netz verwenden. Betrieb im Internet und alle Einstellungen: [docs/server.md](docs/server.md).

## Entwicklung

Benötigt die Flutter-Version aus `.flutter-version`. Die Dart-Pakete heißen weiter `empire_*`, nach dem ersten Namen des Projekts.

| Ordner | Inhalt |
|---|---|
| `app` | das Spiel für alle Plattformen |
| `packages/empire_core` | Regeln, Spielstand, Kartengenerator |
| `packages/empire_ai` | Computerspieler |
| `packages/empire_protocol` | Nachrichten zwischen App und Server |
| `frame` | was unsere Spiele gemeinsam haben, ein [eigenes Repository](https://github.com/chrbayer/rundenspiel-geruest) als Submodul |
| `server` | Server für Online-Partien |
| `tool` | erzeugt Klänge und Icons |

```sh
git clone --recurse-submodules https://github.com/chrbayer/Fogfront.git
cd Fogfront
flutter pub get                       # im Hauptordner, für alle Pakete
(cd packages/empire_core && dart test)
(cd app && flutter test)
(cd app && flutter run)
(cd app && flutter build apk --release --target-platform android-arm64)
```

Texte stehen in `app/lib/l10n/*.arb`. Nach Änderungen in `app` `flutter gen-l10n` ausführen.

Dokumente: [Regelwerk](docs/regelwerk.md), [Architektur](docs/architektur.md), [Balance](docs/balance.md).

## Lizenz

Copyright © 2026 Christoph Bayer

- App und Pakete: [GNU GPL, Version 3](LICENSE)
- `server`: [GNU AGPL, Version 3](server/LICENSE)
- Schrift *Oswald*: [SIL Open Font License](app/assets/fonts/OFL.txt)
- Die Titelmusik wurde mit Stable Audio 3 Medium von Stability AI erzeugt. Alle anderen Klänge, die Bilder und das Icon werden von Programmen in diesem Repository berechnet.

Fogfront ist ein eigenständiges Projekt, enthält kein Material anderer *Empire*-Spiele und steht in keiner Verbindung zu deren Herstellern.
