# Balance der Standardregeln

Stand Dezember 2026, Version 0.21.1. Gemessen mit Computergegnern der Stufe *Schwer*, jede Karte zweimal mit vertauschten Seiten. Das zeigt, was Einheiten **in der Hand dieser KI** wert sind; ein Mensch kann mehr oder weniger daraus machen. Die Werkzeuge liegen in `packages/empire_ai/tool` (`balance.dart`, `compare.dart`).

## Ergebnis

- **Fair zwischen den Spielern:** Wer anfängt, gewinnt 206 von 430 Partien (48 %).
- **Vorsprünge halten:** Wer in Zug 100 mehr Städte hat, gewinnt 346 von 391 Partien (88 %), mit doppelt so vielen 149 von 150. Partien dauern im Schnitt 210 (44 x 32) bis 264 Züge (60 x 40).
- **Kreuzer, Zerstörer und U-Boote sind gleichwertig**, obwohl der Kreuzer im Duell weit überlegen ist.
- **Träger lohnen sich nicht**, auch nicht für weniger Bauzeit. **Schlachtschiffe** sind als einzige Kriegsschiffe zu teuer.

## Geschenke von gleichem Bauwert

Einheiten für 150 Züge Bauzeit (Folgebau) in Zug 80, 44 x 32, 30 % Land, je 160 Partien, Genauigkeit rund ± 6.

| Geschenk | Siege |
|---|---:|
| 5 Kreuzer | 82 % |
| 8 Zerstörer | 79 % |
| 3 Schlachtschiffe | 79 % |
| 8 U-Boote | 75 % |
| 15 Jäger | 75 % |
| 6 Transporter | 70 % |
| 30 Armeen | 63 % |
| 4 Träger ohne Jäger | 48 % |

Armeen sind hier unterschätzt: Davon hat jede Seite schon viele, und auf einmal braucht man keine 30.

## Selbst gebaut statt geschenkt

Gegen *Schwer*, das nur Kreuzer baut, je 160 Partien, rund ± 4 bis 5.

| Kriegsschiffe | Siege |
|---|---:|
| nur Zerstörer | 50 % |
| nur U-Boote | 48 % |
| keine | 45 % |
| nur Schlachtschiffe | 40 % |
| nur Zerstörer, Kreuzer kosten 42 statt 35 Züge | 52 % |
| Träger je 6 Städte, Bauzeit 48 / 30 / 20 Züge | 46 / 46 / 44 % |
| Träger je 6 Städte, Bauzeit 30, Inselkarte 60 x 40 | 50 % |

## Duelle

Siegchance des Angreifers (Zeile) in Prozent, unbeschädigt. Volle Tabelle mit Kosten: `dart run tool/balance.dart`.

| | Armee | Jäger | Zerstörer | U-Boot | Transporter | Kreuzer | Träger | Schlachtschiff |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Armee | 50 | 50 | 13 | – | 30 | 0 | 0 | 0 |
| Jäger | 50 | 50 | 13 | 45 | 30 | 0 | 0 | 0 |
| Zerstörer | – | 70 | 50 | 45 | 80 | 2 | 5 | 0 |
| U-Boot | – | 55 | 75 | 67 | 89 | 13 | 31 | 6 |
| Transporter | – | 49 | 20 | 25 | 50 | 0 | 0 | 0 |
| Kreuzer | 100 | 96 | 98 | 96 | 100 | 50 | 89 | 14 |
| Träger | – | 83 | 69 | 69 | 95 | 1 | 8 | 0 |
| Schlachtschiff | 100 | 99 | 100 | 99 | 100 | 86 | 99 | 50 |

## Deutung

Städte fallen immer mit 50 %, egal wer darin steht. Schiffe und Flugzeuge helfen beim Erobern deshalb nur mittelbar: Sie schützen eigene Transporter und versenken fremde. Dafür genügen billige Schiffe. Träger und Schlachtschiffe haben keine Aufgabe, die billigere Einheiten nicht auch erfüllen, und niedrigere Kosten ändern daran nichts.

## Empfehlung

Die Standardregeln bleiben, wie sie sind: Sie sind das Original, und beide Seiten haben dieselben Möglichkeiten. Änderungen gehören in einen eigenen, wählbaren Regelsatz. Am meisten versprechen dort Regeln, die der Besatzung einer Stadt Gewicht geben, denn dann lohnt es sich, sie vorher zu bombardieren oder zu beschießen. Vor dem Einbau mit `compare.dart` prüfen.
