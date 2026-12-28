# Fogfront bei F-Droid

Stand 28. Dezember 2026: vorbereitet, noch nicht eingereicht.

## Wann einreichen

Laut [Aufnahmeregeln](https://f-droid.org/docs/Inclusion_Policy/) soll eine App seit mindestens sechs Monaten öffentlich entwickelt werden, es sei denn, sie hat nachweislich schon Nutzer. Das Repository ist seit dem 28. Dezember 2026 öffentlich, die Frist endet also Ende Juni 2027.

## Was wo liegt

- `fastlane/metadata/android/<Sprache>/`: Name, Texte, Bilder und Änderungen. F-Droid liest sie bei jeder Version selbst aus. Ein Test in `app/test/version_test.dart` prüft Längen und ob es zur aktuellen Version Änderungstexte gibt.
- `docs/fdroid/io.github.chrbayer.fogfront.yml`: Bauanleitung. Sie gehört im Antrag nach `metadata/` im Repository [fdroiddata](https://gitlab.com/fdroid/fdroiddata).
- `.flutter`: Submodul mit der Flutter-Version, mit der F-Droid baut.

## Jede neue Version

1. `version` in `app/pubspec.yaml` und `app/lib/version.dart` erhöhen.
2. Änderungstexte `changelogs/1xxx.txt`, `2xxx.txt` und `4xxx.txt` anlegen, je Sprache. Die Zahl ist der Versionscode; Flutter zählt je Prozessor 1000, 2000 oder 4000 dazu. Höchstens 500 Zeichen.
3. Tag `v<Version>` auf den Commit setzen und hochladen. F-Droid findet neue Versionen an den Tags.

Nach einem Wechsel der Flutter-Version das Submodul umstellen, ohne es zu laden:

```sh
git update-index --cacheinfo 160000,$(git -C "$(dirname "$(dirname "$(readlink -f "$(which flutter)")")")" rev-parse HEAD),.flutter
```

## Bauanleitung prüfen

Mit [fdroidserver](https://gitlab.com/fdroid/fdroidserver) in einem Ordner, in dem die Datei unter `metadata/` liegt und der ein Git-Repository mit mindestens einem Commit ist:

```sh
fdroid lint io.github.chrbayer.fogfront
fdroid build -v -l io.github.chrbayer.fogfront:2060
```

## Antrag

1. Konto bei GitLab, `fdroiddata` abspalten, einen Zweig `io.github.chrbayer.fogfront` anlegen.
2. In der Bauanleitung Version, Versionscodes und `commit` (volle Prüfsumme, kein Tag) auf die neueste Version setzen.
3. Merge Request „New app: Fogfront“ öffnen und die Vorlage ausfüllen. Dabei angeben:
   - Das Programm ist mit Hilfe einer KI entstanden.
   - Die Titelmusik ist mit Stable Audio 3 Medium erzeugt.
   - Die App enthält weder Google-Dienste noch Werbung oder Auswertung. Benachrichtigungen laufen über UnifiedPush.
   - Der Server für Online-Partien ist frei (AGPL-3.0) und lässt sich in der App ändern.

## Signatur

`tool/make_key.sh` erzeugt einmalig den Schlüssel für fertige Versionen und legt ihn samt Passwort nach `~/.config/fogfront`, außerhalb des Repositorys. Gibt es ihn, signiert `flutter build apk --release` damit, sonst mit dem Debug-Schlüssel. Mit `FOGFRONT_KEY` lässt sich eine andere `key.properties` angeben. Der Ordner muss gesichert werden: Ohne ihn gibt es keine Updates mehr.

Ohne weiteres Zutun signiert F-Droid mit einem eigenen Schlüssel. Baut F-Droid dagegen nachweislich dasselbe wie wir (*Reproducible Builds*), übernimmt es unsere Signatur. Das lässt sich nach der Aufnahme nicht mehr nachholen.
