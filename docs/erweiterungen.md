# Vorschlag: weitere Regelsätze

Stand Dezember 2026. Etappe 1 ist seit 0.25.0 umgesetzt, Etappe 2 seit 0.26.0, Etappe 3 seit 0.27.0, Etappe 4 seit 0.28.0, Etappe 5 seit 0.29.0, der Fernkampf aus *Experte* seit 0.30.0, die Sätze heißen in der App *Basis* und *Original*. Grundlage ist das Handbuch der *Empire Deluxe Combined Edition* und die mitgelieferten Vorgaben der vier Spielarten. Dort bauen die Sätze aufeinander auf: Basic, Standard, Advanced, Enhanced.

## Was die Sätze unterscheidet

| Regel | Basis (Basic) | Original (Standard) | Erweitert (Advanced) | Experte (Enhanced) |
|---|---|---|---|---|
| Erkunden | nein | ja | ja | ja |
| Folgebau schneller | nein | ja | ja | ja |
| Gelände wirkt | nein | nein | ja | ja |
| Stadteffizienz, Spezialisierung | nein | nein | ja | ja |
| Produktionsbremse bei vielen Einheiten | nein | nein | ja | ja |
| Beschädigte kämpfen schlechter | nein | nein (nur langsamer) | ja | ja |
| Fernkampf, Eingraben, Erfahrung | nein | nein | nein | ja |
| Straßen, Minen, Rohstoffe, Nachschub | nein | nein | nein | ja |
| Atomwaffen | nein | nein | nein | ja |
| Einheiten | ohne Jäger, U-Boot, Träger | 8 | 11 | rund 30 |

## Erweitert (Advanced)

Schiffe bleiben, wie sie sind.

| Einheit | Bauzeit | Bewegung | Trefferpunkte | Schaden | Besonderheit |
|---|---:|---:|---:|---:|---|
| Infanterie | 6 | 1 | 1 | 1 | wie die Armee, kann zum Fliegerhorst werden |
| Panzer | 12 | 2 | 2 | 1 | erobert Städte, belegt 2 Plätze; bleibt er beim Sieg unbeschädigt, steht danach eine Infanterie in der Stadt; kann zum Fliegerhorst werden |
| Jäger | 12 | 6 | 1 | 1 | nur 3 Züge in der Luft, im Vorteil gegen Bomber |
| Bomber | 12 | 4 | 1 | 2 | 6 Züge in der Luft, senkt die Effizienz von Städten |
| Fliegerhorst | – | 0 | 1 | 1 | entsteht nur aus Infanterie oder Panzer, auf Ebene und Wüste; nimmt beliebig viele Flugzeuge auf |

Gelände:

- Ebene kostet Panzer 1 Bewegung, anderes erlaubtes Gelände 2. Sumpf, Gebirge und Gipfel sind für Panzer gesperrt, Gipfel auch für Infanterie.
- Die Trefferchance sinkt von 50 auf 33 %, wenn Panzer eine Landeinheit in Wald, Fluss, Sumpf oder Gebirge angreifen und wenn Flugzeuge eine in Wald, Hügeln oder Gebirge angreifen.

Städte:

- Effizienz: Sie wächst um etwa 1 % je Zug ohne Produktion und sinkt bei Eroberung um ein Zehntel.
- Spezialisierung: Manche Städte bauen eine Einheit schneller und alle anderen langsamer.
- Produktionsbremse: grob 2 Einheiten je bauender und 4 je ruhender Stadt sind frei, darüber dauert der Bau länger.

Nicht im Handbuch, müssen wir festlegen: Verteilung und Höhe von Effizienz und Spezialisierung, genaue Formel der Bremse, Vorteil der Jäger gegen Bomber, Dauer der Umwandlung in einen Fliegerhorst, Nachteil beschädigter Einheiten im Kampf.

## Experte (Enhanced)

Zusätzlich zu allem aus *Erweitert*:

- **Fernkampf** (umgesetzt, siehe [regelwerk.md](regelwerk.md)): leichte und schwere Artillerie, Flugabwehr; Kreuzer und Schlachtschiffe schießen 2 Felder weit; Eingraben, Bereitschaft und Erfahrung
- **Bauen** (umgesetzt mit 0.32.0): Pioniere und Seepioniere, Straßen, Minen, Häfen, Forts
- **Transport und See** (umgesetzt mit 0.31.0): Lastwagen, Hubschrauber, Lufttransporter, Patrouillenboot, U-Boote mit drei Tauchtiefen
- **Wirtschaft** (umgesetzt mit 0.35.0): Rohstofffelder, Ölfelder, Nachschub und Nachschubwege
- **Umlaufbahn** (umgesetzt mit 0.34.0): Satelliten, Raketen, Atomraketen

## Etappen

1. **Regelsatz wählbar**, dazu *Basis* als erster kleiner Satz. Neue Partien merken sich ihren Satz, laufende bleiben bei *Original*. Alle Mitspieler brauchen danach das Update.
2. **Gelände:** Karten mit Wald, Hügeln, Sumpf, Wüste und Gebirge, Bewegung, Wegsuche, Kampf, Grafik.
3. **Einheiten:** Infanterie, Panzer, Jäger, Bomber, Fliegerhorst mit Symbolen und Einheitenkunde.
4. **Städte:** Effizienz, Spezialisierung, Produktionsbremse mit Anzeige in Stadt und Städteliste.
5. **KI und Balance** für *Erweitert*, geprüft mit `compare.dart`.
   Zu jedem Satz gehören eine Einführung mit Hinweisen und eigene Kapitel in der Anleitung.
6. *Experte*: Grundgerüst und die Optionen *Luftlandung*, *Tiefsee* und *Bauen* sind seit 0.33.0 fertig, mit geführtem Spiel. Seit 0.33.1 nutzt die KI auch Häfen, Forts und Seepioniere. Seit 0.34.0 gibt es *Raketen* und *Atomwaffen* (eigener Schalter, anfangs aus). Seit 0.35.0 gibt es *Wirtschaft* (braucht *Bauen*, weitgehend automatisch). Damit sind alle geplanten Optionen fertig.
