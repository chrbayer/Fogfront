# Fogfront

Rundenbasiertes Strategiespiel nach dem Vorbild von *Empire: Wargame of the Century*.

**Status:** Einzelspieler, Hotseat für 2 bis 4 Spieler und Online-Partien sind spielbar. Intern heißt das Projekt weiter `empire` (Pakete, Server, Docker-Image).

- [Regelwerk](docs/regelwerk.md)
- [Architektur](docs/architektur.md)

## Plattformen

- Android (Hauptplattform)
- Web, Linux, Windows
- iOS: vorerst nicht geplant

## Spielmodi

- Einzelspieler
- Hotseat an einem Gerät
- Online über Server, live Zug um Zug
- Asynchron über Server, mit einstellbarer Zugfrist (Vorgabe 24 Stunden)

## Entwicklung

Benötigt Flutter 3.50 oder neuer.

```sh
flutter pub get                 # im Hauptordner, für alle Pakete
cd packages/empire_core
dart test                       # Regelkern nativ
dart test -p chrome             # Regelkern im Browser
cd ../../app
flutter test                    # App
flutter run                     # App starten
flutter build apk --release --target-platform android-arm64
```

Texte stehen in `app/lib/l10n/*.arb`. Nach Änderungen `flutter gen-l10n` ausführen.
