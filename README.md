# Empire

Rundenbasiertes Strategiespiel nach dem Vorbild von *Empire: Wargame of the Century*.

**Status:** Der Regelkern ist fertig und getestet. Die App ist noch ein leeres Gerüst.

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
```
