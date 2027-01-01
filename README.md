# Fogfront

*[Deutsche Fassung](README.de.md)*

A turn-based strategy game in the tradition of *Empire*, the classic about exploring an unknown world, capturing cities and building armies, fleets and aircraft.

**Play in the browser:** <https://fogfront.criby.de>

- **Alone** against the computer, in several strengths
- **Hotseat** for two to four players on one device
- **Missions** for one player: three campaigns with a story (*The Fog War*, *The Highlands*, *Petrel*), seven single scenarios with a special start, and three courses that teach the game in short exercises. There are some for each stage of the rules.
- **Editor** for your own maps, scenarios and campaigns, to pass on by link, QR code or file; maps can also be played online
- **Online**, live or one turn at a time with a time limit of your choice. No account needed: a code, link or QR code is enough. Games can also be open to everyone.
- **Four sets of rules**, from *Basic* for a first game to *Expert* with artillery, roads, supplies and satellites. The manual is part of the app.
- In English and German, without advertising or tracking

The main platform is Android. The game also runs on the web, on Linux and on Windows. Files for Android, Linux and Windows are attached to every [release](https://github.com/chrbayer/Fogfront/releases).

- **Linux:** download the `.AppImage`, allow running it in the properties of the file (or `chmod +x`) and double-click it. If it does not start, take the `.tar.gz`: unpack it and start `fogfront`.
- **Windows:** unpack the `.zip` and start `fogfront.exe`. Windows warns the first time because the program is not signed.

## Your own server

The app suggests the public server, but any other can be entered. A server is one container, which also delivers the web version:

```sh
docker run -d --name fogfront -p 8080:8080 -v fogfront-data:/data chrbayer/fogfront-server
```

Use it like this only in your own network. How to run it on the internet, and all settings: [docs/server.md](docs/server.md) (in German).

## Development

Needs the Flutter version in `.flutter-version`. The Dart packages are still called `empire_*`, the first name of the project.

| Folder | Content |
|---|---|
| `app` | the game for all platforms |
| `packages/empire_core` | rules, game state, map generator |
| `packages/empire_ai` | computer players |
| `packages/empire_protocol` | messages between app and server |
| `frame` | what our games have in common, a [repository of its own](https://github.com/chrbayer/rundenspiel-geruest) as a submodule |
| `server` | server for online games |
| `tool` | makes the sounds and icons |

```sh
git clone --recurse-submodules https://github.com/chrbayer/Fogfront.git
cd Fogfront
flutter pub get                       # in the main folder, for all packages
(cd packages/empire_core && dart test)
(cd app && flutter test)
(cd app && flutter run)
(cd app && flutter build apk --release --target-platform android-arm64)
```

Texts are in `app/lib/l10n/*.arb`; run `flutter gen-l10n` in `app` after changing them.

The documents are in German: [rules](docs/regelwerk.md), [architecture](docs/architektur.md), [balance](docs/balance.md).

## License

Copyright © 2026 Christoph Bayer

- App and packages: [GNU GPL, version 3](LICENSE)
- `server`: [GNU AGPL, version 3](server/LICENSE)
- Font *Oswald*: [SIL Open Font License](app/assets/fonts/OFL.txt)
- The title music was generated with Stable Audio 3 Medium by Stability AI. All other sounds, the pictures and the icon are computed by programs in this repository.

Fogfront is an independent project and contains no material from other *Empire* games. It is not connected with their makers.
