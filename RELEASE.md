# Eine neue Version veröffentlichen

Aufbau und Gründe sind dieselben wie beim Mathe-Trainer (`mt`), der schon bei F-Droid ist. F-Droid baut die App selbst, vergleicht sie Byte für Byte mit dem GitHub-Release und übernimmt unsere Signatur nur, wenn beides gleich ist. Fast jede Regel hier dient diesem Vergleich.

## Einmalig: der Schlüssel

Im **eigenen Terminal**; `keytool` fragt nach dem neuen Kennwort:

```bash
keytool -genkeypair -keystore ~/keys/fogfront-release.jks -alias fogfront \
  -keyalg RSA -keysize 4096 -validity 20000 -dname 'CN=Christoph Bayer'
```

Datei und Kennwort **an zwei getrennten Orten sichern**. Ohne sie gibt es keine Updates mehr, weder bei F-Droid noch bei den eigenen APKs.

## Jede Version

1. **Version** in `app/pubspec.yaml` und `app/lib/version.dart` anheben. Der Code hinter dem `+` ist `Major * 10000 + Minor * 100 + Patch`: `0.39.0+3900`.
2. **Änderungstexte** in `fastlane/metadata/android/<Sprache>/changelogs/`: je Sprache drei Dateien mit gleichem Inhalt, `<Code>1.txt`, `<Code>2.txt` und `<Code>3.txt`, höchstens 500 Zeichen. Bei sichtbaren Änderungen auch die Bilder erneuern.
3. **Prüfen**: `flutter analyze` und `flutter test` in `app`, `dart test` in den Paketen und in `server`. Die Tests prüfen auch Code und Änderungstexte.
4. **Gerüst**: Der Stand in `frame` muss auf GitHub liegen, sonst bricht `build_android.sh --github` ab. In der Bauanleitung für F-Droid braucht jeder Eintrag ab der ersten Version mit Gerüst `submodules: true`.
5. **Committen, taggen, hochladen**:
   ```bash
   git tag -a v0.39.0 -m "Fogfront 0.39.0"
   git push origin main v0.39.0
   ```
   Danach bis zum Ende von Schritt 6 nichts mehr committen.
6. **Bauen und veröffentlichen**, im eigenen Terminal:
   ```bash
   cd ~/Empire
   export FOGFRONT_KEYSTORE_PATH=~/keys/fogfront-release.jks
   export FOGFRONT_KEYSTORE_PASS="$(systemd-ask-password 'Kennwort:')"
   ./build_android.sh --github
   ```
   Das Skript prüft vorher Schlüssel, Flutter-Version, Arbeitsbaum und Tag. Es ersetzt nie eine veröffentlichte Datei. Ist etwas schiefgegangen, eine neue Version machen.
7. **Linux und Windows** baut GitHub danach von selbst und hängt beide an das Release (`.github/workflows/desktop.yml`). Nachsehen mit `gh run list`. Zur Probe ohne Release: `gh workflow run desktop.yml`; die Dateien und je ein Bild des gestarteten Spiels liegen dann beim Lauf. Für ein Release, dem Dateien fehlen: `gh workflow run desktop.yml -f tag=v0.58.1`; vorhandene ersetzt der Lauf nie.
8. **Server** (bei neuen Anfragen der App vor Schritt 6): `server/build_docker.sh --push`, siehe [docs/server.md](docs/server.md).

F-Droid findet die neue Version nach einigen Tagen selbst über den Tag.

## Linux und Windows

Für Linux gibt es ein AppImage (eine Datei, ausführbar machen und starten; gepackt von `app/linux/appimage/build.sh`) und dasselbe als `.tar.gz` für Systeme ohne FUSE, für Windows eine `.zip` mit `fogfront.exe`. Alle sind nicht signiert, deshalb warnt Windows beim ersten Start vor einem unbekannten Herausgeber. Linux braucht GTK 3 und für den Ton GStreamer. Gebaut wird auf Ubuntu 22.04, damit das Spiel auch auf älteren Systemen läuft.

Spielstände liegen unter Linux in `~/.local/share/io.github.chrbayer.fogfront`, unter Windows in `%APPDATA%\io.github.chrbayer\Fogfront`. `APPLICATION_ID` sowie `CompanyName` und `ProductName` in `Runner.rc` dürfen sich deshalb nicht mehr ändern.

## Flutter aktualisieren

`.flutter-version` auf die neue Fassung setzen, alles prüfen und einmal `./build_android.sh` laufen lassen, denn die Tests merken nicht, wenn Gradle zu alt ist.
