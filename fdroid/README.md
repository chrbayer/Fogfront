# Aufnahme bei F-Droid

`io.github.chrbayer.fogfront.yml` ist die Bauanleitung für den Merge Request. Nach der Aufnahme pflegt F-Droid sie selbst. Wie eine Version entsteht, steht in [RELEASE.md](../RELEASE.md). Namen, Texte, Bilder und Änderungen liest F-Droid aus `fastlane/`.

## Einreichen

1. Das GitHub-Release muss es geben, gebaut mit `build_android.sh --github`.
2. In der Anleitung prüfen: Version, die drei Codes, `commit` (voller Hash des Tags) und `AllowedAPKSigningKeys` (Fingerabdruck des Schlüssels, klein geschrieben, ohne Doppelpunkte).
3. In der Abspaltung von [fdroiddata](https://gitlab.com/fdroid/fdroiddata) einen Zweig `io.github.chrbayer.fogfront` anlegen, die Datei nach `metadata/` kopieren und den Merge Request „New app: Fogfront“ öffnen.

Die geforderten sechs Monate öffentlicher Entwicklung entfallen für Autoren, die schon eine App bei F-Droid pflegen. Das gehört in den Antrag, mit Verweis auf `com.chrbayer.mathe_trainer`.

Der Text dafür steht in [MERGE_REQUEST.md](MERGE_REQUEST.md). Offen angesprochen werden dort:

- Die Titelmusik ist mit Stable Audio 3 Medium erzeugt.
- Das Programm ist mit Hilfe einer KI entstanden.
- Der Server für Online-Partien ist frei (AGPL-3.0) und in der App austauschbar. Benachrichtigungen laufen über UnifiedPush, ohne Google.

## Warum die Anleitung den Ordner verschiebt

Absolute Pfade landen im kompilierten Programm. Unser Release entsteht in `/home/chrbayer/Empire`, also baut F-Droid dort auch. **Deshalb `fdroid build -l` nie direkt auf dem eigenen Rechner aufrufen**, es würde in den echten Projektordner schreiben, sondern nur in einem Container.
