# Belagerung einer Hauptstadt

Option seit dem 1. Januar 2027, noch in keiner Veröffentlichung. Entworfen [A] und vom Nutzer freigegeben.

## Warum

Mit der Option *Hauptstadt* entscheidet der Fall einer einzigen Stadt die Partie. Trotzdem kann sie in einem Zug fallen: Wer genug Armeen daneben stehen hat, schlägt die Besatzung nacheinander und nimmt die Stadt. Der Verteidiger sieht es kommen oder nicht, antworten kann er nicht mehr.

Mit der Belagerung wird daraus eine Schlacht über mehrere Züge, in der beide Seiten etwas tun können. Sie verwendet nur, was Fogfront schon kennt: Felder, Einheiten, Trefferchancen.

## Regeln

Die Option *Belagerung* braucht die Option *Hauptstadt* und gilt wie sie ab *Original*. Andere Städte ändern sich nicht.

1. **Mauern.** Solange die Hauptstadt versorgt ist, gewinnt ein Angreifer jede Runde nur mit 25 % statt 50 %. Das gilt gegen die Besatzung und beim Einnehmen der Stadt.
2. **Ring.** Jede feindliche Landeinheit direkt neben der Hauptstadt sperrt ihr Feld und die Nachbarfelder am Stadtrand. Es müssen mindestens drei sein, oder so viele, wie es Landfelder gibt. Eine Einheit des Verteidigers hält ihr eigenes Feld offen.
3. **Hafen.** Meerfelder sperrt niemand. Sie zählen aber nur als offen, wenn dort ein Schiff des Verteidigers liegt. Es versorgt die Stadt, bis es versenkt wird oder wegfährt.
4. **Belagert** ist die Stadt, wenn kein Feld mehr offen ist. Gezählt wird zu Beginn des Zuges ihres Besitzers. Der Bau ruht.
5. **Nach drei Zügen** sind die Vorräte zu Ende. Angreifer gewinnen jede Runde mit 67 %, und ab dem vierten Zug verliert die Stadt jeden Zug eine Truppe.
6. **Befreit** ist die Stadt, sobald ein Feld wieder offen ist. Geprüft wird am Anfang und am Ende des Zuges ihres Besitzers. Ein Belagerer, der beim Sturm fällt, macht die Mauern also nicht sofort wieder stark. Dann beginnt die Zählung von vorn.

Genauer, im Kern festgelegt:

- Festungen und andere Bauwerke sperren nichts und halten nichts offen. U-Boote bringen keinen Nachschub.
- Gesperrt werden kann nur Land, auf dem eine Armee stehen kann, ein Gipfel zählt nicht mit. Eine eigene Stadt direkt daneben ist immer ein offenes Feld.
- Eine Hauptstadt ganz ohne Land ringsum lässt sich nicht belagern und hat deshalb auch keine Mauern.
- Beide Seiten hören, wenn der Ring sich schließt, wenn er bricht und wenn die Vorräte zu Ende sind, andere nur, wenn sie die Stadt sehen.

```
 x A x      A  Einheit des Angreifers
 x H A      x  dadurch gesperrt
 x A x      H  Hauptstadt
```

Fällt hier eine der drei Einheiten, ist der Ring offen, auch wenn die übrigen zwei noch alle Felder abdecken. Mit einer vierten hält er einen Verlust aus.

## Was es kostet

Armeen, die der Angreifer im Mittel verliert, um eine Hauptstadt zu nehmen (gerechnet, *Original*, ohne Wirkungsgrade):

| Armeen in der Stadt | heute | Sturm auf die Mauern | nach drei Zügen Belagerung |
|---:|---:|---:|---:|
| 0 | 2 | 4 | 1,5 |
| 1 | 3 | 7 | 2 |
| 3 | 5 | 13 | 3 |
| 5 | 7 | 19 | 4 |

Wer es eilig hat, kann weiter stürmen, zahlt aber mehr als das Doppelte. Wer Zeit hat, belagert und muss seinen Ring halten.

Panzer als Besatzung halten doppelt so viel aus. Drei Panzer kosten beim Sturm auf die Mauern rund 22 Armeen, nach der Belagerung gut 4. Mit Mauern lohnt sich gegen sie also fast nur die Belagerung (gerechnet, Armeen gegen Panzer mit gleicher Trefferchance).

## Messung

*Schwer* gegen *Schwer*, Karte 44 × 32 mit 35 % Land, das fertige Spiel. Der Angreifer schließt den Ring, wartet drei Züge und stürmt dann; mit zehn Einheiten in der Nähe stürmt er sofort. Der Verteidiger greift den Belagerer an, dessen Verlust den Ring öffnet, stellt sonst eine Truppe auf ein freies Feld oder holt ein Schiff.

| Regeln | Partien | Ende im Median, nur Hauptstadt | mit Belagerung | nach 500 Zügen offen | Belagerungen | davon drei Züge gehalten | davon erobert |
|---|---:|---:|---:|---:|---:|---:|---:|
| Original | 60 | 185 | 221 | 4 | 140 | 60 | 55 |
| Original, 4 Spieler | 40 | 195 | 283 | 6 | 218 | 111 | 108 |
| Erweitert | 53 | 191 | 260 | 7 | 102 | 47 | 46 |
| Experte | 30 | 201 | 280 | 5 | 39 | 26 | 24 |

- Gut die Hälfte aller Ringe bricht vorher. Hält einer drei Züge, fällt die Stadt fast immer.
- **Die Partien werden deutlich länger**, zu zweit in *Original* um etwa 20 %, sonst um 35 bis 45 %. Im Prototyp, in dem sich niemand gezielt wehrte, waren es 7 bis 25 %. Ob der Computer ab 5, 7 oder 10 Einheiten stürmt und wann er ausbricht, ändert daran nichts. Die Option ist deshalb anfangs aus.
- Belagern gegen sofortiges Stürmen: 43 % auf 34 Karten und 50 % auf 34 anderen (je 68 Partien, ± 6). Für den Computer ist beides etwa gleich gut.
- *Leicht* stürmt wie bisher.

Verworfen:

- Mauern mit 33 % und danach nur der gewöhnliche Kampf mit 50 %: Wer stürmte, war eher im Vorteil (Belagerer 47 % ± 5), und ein Drittel der Belagerungen scheiterte.
- Zwei Züge statt drei: kürzere Partien, aber dem Verteidiger bleibt kaum Zeit zu antworten.
- Fünf Züge: keine Vorteile, längere Partien.

## Offen

- **Schiffe, Artillerie und Bomber** wirken wie ohne die Option. Ob Beschuss die Vorräte verkürzen soll, zeigt erst das Spielen.
- **Halbinseln:** Hat die Hauptstadt nur ein oder zwei Landfelder, genügen ein oder zwei Einheiten für den Ring. Dafür liegt sie fast immer am Meer, und ein Schiff hilft.

## Auf dem Bildschirm

- Rotes Kreuz: gesperrt. Grüner Ring: offen. Zu sehen rund um eine fremde Hauptstadt, wenn eine Einheit in der Nähe ausgewählt ist, um jede belagerte und um die zuletzt angetippte (`GameController.rings`).
- Die Zahl an der Stadt sind die Züge, die die Vorräte noch reichen: 3, 2, 1, dann 0.
- Antippen sagt in Worten, was noch fehlt (`siegeInfo`).
- Die Siegchancen vor dem Angriff rechnen die Mauern mit ein.

## Im Code

`siege.dart` im Kern (`SiegeRing`) rechnet den Ring für Spiel, Sicht, Computer und App gleich. `City.encircled` zählt die Züge, `_checkSiege` und `_siegeShift` in `engine.dart` wenden sie an, `PlayerView.sieges` und `ringAround` zeigen, was der Spieler weiß. Protokoll 26, Kartencodes mit der Option haben Version 3.
