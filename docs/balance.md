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

Die Standardregeln bleiben, wie sie sind: Sie sind das Original, und beide Seiten haben dieselben Möglichkeiten. Änderungen gehören in einen eigenen, wählbaren Regelsatz. Panzer sind dafür geeignet: Sie kippen das Spiel nicht. Eine Regel für Besatzungen hat den erhofften Nutzen nicht gezeigt, siehe unten. Vor dem Einbau mit `compare.dart` prüfen.

## Probe: Panzer und Besatzung

Beides nur simuliert, nicht im Spiel. 44 x 32, 35 % Land, je 160 Partien, rund ± 4 bis 5. Die KI setzt Panzer nur auf der eigenen Landmasse ein und verschifft sie nicht.

| Panzer (Bauzeit, Bewegung, Trefferpunkte, Schaden) | Siege gegen eine KI ohne Panzer |
|---|---:|
| 10, 2, 2, 1; bis 2 je Landmasse | 51 % |
| 10, 2, 2, 1; bis 4 | 49 % |
| 10, 2, 2, 1; bis 3, Karte 60 x 40 (100 Partien) | 48 % |
| 7, 2, 2, 1 | 50 % |
| 10, 3, 3, 1 | 51 % |
| Gegenprobe, absichtlich zu stark: 4, 4, 4, 2 | 62 % |

| Besatzung | Siege gegen eine KI ohne Besatzungen |
|---|---:|
| Eroberungschance sinkt mit 1 / 2 / 3 Armeen auf 40 / 33 / 29 %; die KI hält 1 / 2 / 3 zurück | 50 / 46 / 42 % |
| sinkt auf 33 / 25 / 20 % | 50 / 49 / 42 % |
| Besatzung muss zuerst einzeln besiegt werden | 49 / 49 / 49 % |
| dasselbe mit Panzern gegen dasselbe ohne | 54 % |

Auch wenn Kreuzer und Schlachtschiffe die Besatzung beschießen dürfen, bleiben reine Schlachtschiff-Flotten schwach (42 %) und Träger ohne Gewinn (50 %). Wer in Zug 100 führt, gewinnt weiter rund 90 %.

# Balance von *Erweitert*

Stand Dezember 2026, Version 0.29.0, *Schwer* gegen fast gleich starke Varianten von sich, 44 x 32, 35 % Land, sechs Vergleiche zusammen.

- **Fair:** Wer anfängt, gewinnt 536 von 1129 Partien (47 %).
- **Länge:** im Schnitt rund 240 Züge gegen 210 im *Original*. Etwa 7 % sind nach 400 Zügen noch offen. Das sind keine Hänger: Die Führung wechselt in den angesehenen Partien hin und her.
- **Vorsprünge halten:** Wer in Zug 100 mehr Städte hat, gewinnt 878 von 999 Partien (88 %, wie im *Original*).

Geschenke für 150 Züge Bauzeit in Zug 80, je 90 Partien, rund ± 7:

| Geschenk | Siege |
|---|---:|
| Kreuzer | 83 % |
| Bomber | 69 % |
| Jäger | 67 % |
| Panzer | 55 % |
| Armeen | 55 % |

Bomber sind so viel wert wie Jäger, Panzer so viel wie Armeen. Beide neuen Einheiten sind also weder Pflicht noch nutzlos. Landeinheiten bringen auf einmal weniger als im *Original* (63 %), weil sie die Produktionsbremse auslösen. An den Zahlen der Regeln wird deshalb nichts geändert.

# Balance von *Experte*, erster Block

Version 0.30.0, *Schwer* gegen sich selbst. Erste Messung mit wenigen Partien, denn der Satz ist im Aufbau.

- Auf 44 x 32 mit 35 % Land dauern Partien im Schnitt 244 Züge, 6 von 64 sind nach 400 Zügen offen. Der erste Spieler gewinnt 16 von 29 verschiedenen Partien.
- Je Partie und Spieler rund 41 Salven, 3,2 leichte und 0,2 schwere Geschütze, 1,7 Flugabwehrstellungen.

Geschenke für 150 Züge Bauzeit in Zug 80, 40 x 28 mit 40 % Land, je 80 Partien:

| Geschenk | Siege |
|---|---:|
| Kreuzer | 84 % ± 7 |
| Flugabwehr | 50 % ± 4 |
| leichte Artillerie | 48 % ± 7 |

Mit Artillerie und Flugabwehr gewinnt die KI also nichts. Das kann an den Werten des Handbuchs liegen oder daran, dass sie Geschütze nicht mit Armeen zusammen einsetzt. Kreuzer bleiben trotz der längeren Bauzeit von 36 Zügen so stark wie in *Erweitert*.

# Balance von *Experte*, zweiter Block

Version 0.31.0, *Schwer* gegen sich selbst, 44 x 32 mit 35 % Land, noch dieselbe Einschränkung: wenige Partien.

Die neuen Einheiten machen die KI nicht stärker, sondern etwas schwächer: Mit ihnen gewinnt sie 47 % ± 1,6 gegen dieselbe KI ohne (960 Partien bis Zug 260). Einzeln gemessen, je 240 Partien:

| Mit gegen ohne | Siege |
|---|---:|
| Patrouillenboot | 49 % ± 3 |
| Lastwagen, Lufttransport und Tauchen | 49 % ± 2 |

Zuerst waren es 46 %. Seither baut sie schwere Geschütze mit Lastwagen erst ab 10 Städten, Lufttransport ab 12 und ein Patrouillenboot erst, wenn auf der eigenen Insel nichts mehr zu erobern ist. Der kleine Rest ist in Kauf genommen, damit sie alles nutzt, was die Regeln bieten.

Geschenke für 150 Züge Bauzeit in Zug 80, je 80 Partien bis Zug 250, vor dieser Anpassung:

| Geschenk | Siege |
|---|---:|
| U-Boot | 73 % ± 5 |
| Patrouillenboot | 63 % ± 4 |
| Hubschrauber | 53 % ± 4 |
| Lufttransporter | 51 % ± 4 |
| Lastwagen | 29 % ± 5 |

30 geschenkte Lastwagen schaden, weil sie die Produktionsbremse auslösen und die KI nur einen je schwerem Geschütz gebraucht. Das sagt also wenig über einen einzelnen. Die KI baut U-Boote selten (0,1 bis 0,2 je Partie), obwohl sie als Geschenk viel wert sind: ein Ansatz für später.

# Balance von *Experte*, dritter Block

Version 0.32.0, *Schwer* gegen dieselbe KI ohne Pioniere, 44 x 32 mit 35 % Land. *Schwer* baut einen Pionier je 6 Städte, wo Gegner auf derselben Landmasse sind. Er legt Minen auf jedes zweite Feld um frontnahe Städte und baut Straßen durch schweres Gelände dorthin.

| Einstellung | Siege | Partien |
|---|---:|---:|
| ein Pionier je 6 Städte (gewählt, frische Karten, bis Zug 300) | 49 % ± 1,3 | 360 |
| je 4 Städte | 49 % ± 1,5 | 200 |
| je 2 Städte | 48 % ± 2,2 | 200 |
| je 2 Städte, ohne Minen | 47 % ± 2,1 | 200 |
| je 2 Städte, ohne Straßen | 48 % ± 2,1 | 200 |

Im Schnitt entstehen nur 0,3 bis 0,4 Pioniere je Partie. Geschenkte Pioniere für 150 Züge Bauzeit bringen 46 % ± 5 (80 Partien, viele offen). Stärker wird die KI also nicht, sie nutzt nur, was es gibt. Häfen, Forts und Seepioniere baut sie nicht.

# Balance von *Experte*, Häfen, Forts und U-Boote

Version 0.33.1. *Schwer* baut jetzt jedes zweite Kriegsschiff als U-Boot (vorher jedes vierte), bis zu 2 Forts und je 12 Städte einen Hafen. Gegen dieselbe KI in der Fassung von 0.33.0, frische Karten:

| Karte | Siege | Partien |
|---|---:|---:|
| 44 x 32, 35 % Land | 48,6 % ± 1,6 | 360 |
| 40 x 28, 50 % Land | 51,1 % ± 1,5 | 180 |
| nur Forts, 40 x 28, 50 % Land | 51,4 % ± 1,4 | 180 |
| 44 x 32, 25 % Land (Forts noch ohne Besatzung) | 47,5 % ± 3,0 | 180 |

Mehr davon schadet: Häfen schon ab 8 Städten und U-Boote im strengen Wechsel mit Kreuzern 45 % ± 2,6. Je Partie entstehen im Schnitt 0,3 bis 0,8 U-Boote, 0,1 bis 0,2 Forts und auf Karten mit viel Meer 0,1 Häfen. Dass geschenkte U-Boote 73 % brachten, heißt also nicht, dass sich ihr Bau anstelle von Kreuzern lohnt.

# Balance von *Experte*, Raketen und Atomwaffen

Version 0.34.0. *Schwer* baut mit *Raketen* je 12 Städte einen Aufklärungssatelliten und hält je 8 Städte eine Rakete vorrätig, mit *Atomwaffen* je 12 Städte eine Atomrakete. Sieht sie feindliche Satelliten, kommt je 12 Städte ein bewaffneter dazu. Gegen dieselbe KI ohne all das, jeweils frische Karten:

| Karte und Optionen | Siege | Partien |
|---|---:|---:|
| 44 x 32, 35 % Land, nur *Raketen* | 48,6 % ± 2,7 | 180 |
| 44 x 32, 35 % Land, mit *Atomwaffen* | 48,1 % ± 2,1 | 180 |
| dasselbe, mit bewaffneten Satelliten (gewählt) | 50,8 % ± 3,7 | 120 |
| 40 x 28, 50 % Land, alle Optionen (gewählt) | 49,2 % ± 2,3 | 120 |

Mehr davon schadet eher: eine Rakete je 3 Städte 43 % ± 9, eine Atomrakete je 8 Städte 43 % ± 7 (je 48 Partien). Je Partie entstehen im Schnitt 1 bis 1,5 Raketen und 0,1 Satelliten, Atomraketen nur ganz selten: 78 Züge Bauzeit sind auf Karten dieser Größe ein Drittel der Partie. Eine Rakete ist ihren Preis ungefähr wert: 50 % Chance auf 20 Punkte Effizienz (seit 0.35.0 ein Fünftel) und die laufende Produktion einer Stadt.

# Balance von *Experte*, Wirtschaft

Version 0.35.0. *Schwer* baut Ölfelder erst ab einer bestimmten Zahl von Städten. Gegen dieselbe KI ohne Ölfelder, mit den Optionen *Bauen* und *Wirtschaft*, jeweils frische Karten:

| Ölfelder ab | 44 x 32, 35 % Land | 40 x 28, 50 % Land |
|---|---:|---:|
| 3 Städten | 43,8 % ± 5,9 | 48,4 % ± 4,9 |
| 6 Städten | 49,4 % ± 4,8 | |
| 9 Städten (gewählt) | 51,9 % ± 3,7 | 50,0 % ± 1,8 |
| 12 Städten | 49,4 % ± 1,2 | |

Je Partie entstehen 1 bis 1,7 Ölfelder. Stärker wird die KI dadurch nicht: Ein Pionier braucht 18 Züge, das Ölfeld weitere 12, und nach nochmals 12 Zügen spart der erste Nachschub einen einzigen Zug. Lohnend wird es erst, wenn die Produktionsbremse greift, denn dann versorgt ein Ölfeld 4 Einheiten in jedem Zug.

# Balance von *Experte*: alle Optionen gegen das Grundgerüst

Version 0.35.0 und 0.35.1. Partien mit *Luftlandung*, *Tiefsee*, *Raketen* und *Atomwaffen*, ohne *Bauen* und *Wirtschaft*. Eine Seite (*Schwer*) nutzt alles, die andere nur Einheiten des Grundgerüsts (`noboats+lift0+divers0+satellites0+missiles0+nukes0`). Offene Partien zählen halb.

| Karte | 0.35.0 | 0.35.1 |
|---|---:|---:|
| 44 x 32, 35 % Land | 48,9 % ± 2,0 (800) | 47,4 % ± 3,0 (400) |
| 40 x 28, 50 % Land | 49,6 % ± 3,0 (400) | |
| 44 x 32, 25 % Land | 50,0 % ± 2,8 (400) | |
| 60 x 40, 35 % Land, Karten ab 30000 | 41,1 % ± 3,5 (220) | 43,9 % ± 3,8 (220) |
| 60 x 40, 35 % Land, andere Karten | 42,3 % ± 4,1 (200) | 46,1 % ± 3,9 (220) |

Einzeln gegen das Grundgerüst mit 0.35.0:

| Mit | 44 x 32 (je 500) | 60 x 40 (je 220) |
|---|---:|---:|
| Patrouillenboot | 52,5 % ± 2,3 | 48,2 % ± 3,5 |
| Hubschrauber, Lufttransporter | 50,0 % ± 0,6 | 50,5 % ± 2,8 |
| U-Boote | 48,5 % ± 1,2 | 48,9 % ± 2,6 |
| Satelliten | 50,3 % ± 0,6 | 49,5 % ± 2,4 |
| Raketen | 50,0 % ± 1,2 | 48,9 % ± 2,0 |
| Atomraketen | 50,3 % ± 0,5 | 49,3 % ± 2,0 |
| die letzten drei zusammen | | 44,8 % ± 3,0 |

Geschenke für 150 Züge Bauzeit in Zug 80, 44 x 32, je 200 Partien bis Zug 300, rund ± 4: Kreuzer 85 %, Bomber 72 %, U-Boot 71 %, Jäger 68 %, Patrouillenboot 67 %, Armee 58 %, Aufklärungssatellit 53 %, Lufttransporter 53 %, bewaffneter Satellit 52 %, Hubschrauber 50 %, Atomraketen 53 und 49 %. Raketen (47 und 49 %) sind verfälscht, weil sie sich gegenseitig im Weg waren.

Gründe:

- Nur Armeen und Panzer erobern, immer zu 50 %. Aufklären und die Besatzung schwächen hilft dabei nicht. Eine eroberte Stadt kostet im Schnitt 28 Züge Bauzeit an Armeen.
- Die neuen Einheiten kommen im Schnitt erst um Zug 160 bis 210 (Patrouillenboote um 60), wenn die Führung meist feststeht.
- Sie verdrängen Kreuzer und Armeen: auf 60 x 40 3,8 statt 6,7 Kreuzer, 121 statt 145 Armeen. Der Wert des Kreuzers ist die Seeherrschaft, nicht der Beschuss: Ohne Fernkampf gewinnt die KI ebenso oft (49,2 % ± 2,0).
- Bis 0.35.0 verglühte ein Teil der Raketen, weil eine andere im Weg war oder das Ziel weggezogen war. Seit 0.35.1 nicht mehr, und nur eine Stadt zugleich baut Satelliten oder Raketen. Auf 60 x 40 bleibt trotzdem ein Rückstand.

Weniger U-Boote ändern daran nichts, es bleibt also bei jedem zweiten Kriegsschiff. Gegen *Schwer* aus 0.35.1, frische Karten:

| U-Boote | Karte | Siege | Partien |
|---|---|---:|---:|
| jedes vierte Kriegsschiff | 60 x 40, 35 % Land | 50,5 % ± 1,9 | 400 |
| jedes vierte Kriegsschiff | 44 x 32, 35 % Land | 50,2 % ± 1,2 | 600 |
| jedes vierte Kriegsschiff | 44 x 32, 25 % Land | 51,2 % ± 1,7 | 400 |
| keine | 60 x 40, 35 % Land | 51,1 % ± 2,1 | 220 |

# Hauptstadt als Siegbedingung

Vor dem Einbau in 0.60.0 gemessen, *Schwer* gegen *Schwer*, 35 % Land.

Ohne die Option: Wer zuerst seine Hauptstadt verliert, verliert meist ohnehin (100 Partien auf 44 x 32: 94 %, 133 auf 60 x 40: 100 %). Danach dauert die Partie im Median noch 20 und 33 Züge, in 28 und 38 % der Fälle 50 oder mehr.

Mit der Option, Ende der Partie im Median (dieselben Karten):

| Regeln | Karte | Partien | ohne | mit |
|---|---|---:|---:|---:|
| Original | 60 x 40 | 30 | 270 | 215 |
| Original, 4 Spieler | 44 x 32 | 60 | 220 | 198 |
| Erweitert | 44 x 32 | 60 | 220 | 185 |
| Experte | 44 x 32 | 40 | 218 | 199 |

Mit und ohne Verteidigung durch die Besatzung (Original, 44 x 32, je 60 Partien): Ende im Median Zug 185 und 168, der Sieger hatte in 8 und 13 % der Partien weniger Städte. Gewählt ist die Fassung mit Besatzung, sonst ließe sich eine Hauptstadt nicht verteidigen.

Ein Überfall lohnt sich für die KI nicht: Wer keine Wache hält und alles auf die Hauptstadt wirft, gewinnt 49 % ± 5 (120 Partien). Die KI hält 3 Armeen in der Hauptstadt (*Normal* 2, *Leicht* 1) und geht für eine fremde 12 Schritte weiter (*Normal* 6).

Mit der Option *Belagerung* darüber: [belagerung.md](belagerung.md).
