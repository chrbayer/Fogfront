# Belagerung einer Hauptstadt

Entwurf für eine Option, noch nicht eingebaut. Die Zahlen stammen aus einem Prototyp, Computer gegen Computer.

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
6. **Befreit** ist die Stadt, sobald ein Feld wieder offen ist. Dann ist sie sofort wieder versorgt, und die Zählung beginnt von vorn.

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

## Messung

*Schwer* gegen *Schwer*, Karte 44 × 32 mit 35 % Land. Der Computer schließt im Prototyp den Ring, wartet drei Züge und stürmt dann. Mit zehn Einheiten in der Nähe stürmt er sofort.

Ende der Partie im Median:

| Regeln | Partien je Spalte | nur Hauptstadt | mit Belagerung | Belagerungen ab 3 Zügen | davon gelungen |
|---|---:|---:|---:|---:|---:|
| Original | 60 | 185 | 201 | 72 | 82 % |
| Original, 60 × 40 | 30 | 227 | 242 | 27 | 96 % |
| Original, 4 Spieler | 40 | 195 | 242 | 140 | 82 % |
| Erweitert | 60 | 191 | 219 | 73 | 78 % |
| Experte | 30 | 201 | 246 | 36 | 78 % |

- Zu Belagerungen kommt es von selbst, etwa einmal je Partie, zu viert öfter.
- Die Partien werden länger: zu zweit in *Original* um 7 bis 9 %, in *Erweitert* um 15 %, in *Experte* und zu viert um gut 20 %. Bei 30 bis 60 Partien sind das grobe Werte.
- Gemessen wurde die Tabelle ohne die Mindestzahl von drei Einheiten. Mit ihr ändert sich nichts Wesentliches (*Original*, 60 Partien: Ende im Median Zug 201, 82 % gelungen), auch nicht mit vier.
- Belagern gegen sofortiges Stürmen, beide nach den neuen Regeln: 52 % ± 3 (215 Partien), mit der Mindestzahl 51 % ± 5 (120 Partien). Der Computer hat also noch keinen klaren Vorteil davon.

Verworfen:

- Mauern mit 33 % und danach nur der gewöhnliche Kampf mit 50 %: Wer stürmte, war eher im Vorteil (Belagerer 47 % ± 5), und ein Drittel der Belagerungen scheiterte.
- Zwei Züge statt drei: kürzere Partien, aber dem Verteidiger bleibt kaum Zeit zu antworten.
- Fünf Züge: keine Vorteile, längere Partien.

## Offen

- **Der Verteidiger am Computer** greift den Ring nur an, wenn es sich gerade ergibt. Er sollte ihn gezielt an der schwächsten Stelle aufbrechen und ein Schiff in den Hafen schicken. Dann gelingen weniger Belagerungen, und die Partien werden eher noch länger.
- **Schiffe, Artillerie und Bomber** wirken wie heute. Ob Beschuss die Vorräte verkürzen soll, zeigt erst das Spielen.
- **Panzer** als Besatzung sind mit Mauern sehr stark. Das ist noch nicht einzeln gemessen.
- **Halbinseln:** Hat die Hauptstadt nur ein oder zwei Landfelder, genügen ein oder zwei Einheiten für den Ring. Alle Hauptstädte lagen im Versuch an der Küste, deshalb ist das wichtig.
- ***Leicht*** sollte nicht belagern, sondern stürmen wie bisher.

## Auf dem Bildschirm

- Tippt man eine Hauptstadt an oder steht eine Einheit daneben, zeigen die Felder ringsum, was gesperrt und was offen ist.
- Eine belagerte Hauptstadt trägt ein Zeichen mit den Zügen, die noch bleiben: 3, 2, 1, dann „ausgehungert“.
- Beide Seiten bekommen eine Meldung, wenn der Ring sich schließt, wenn er bricht und wenn die Vorräte zu Ende sind.
- Die Siegchancen vor dem Angriff rechnen die Mauern schon mit ein.
- Eine Übung in der Grundausbildung zeigt beides: eine Hauptstadt einschließen und die eigene befreien.

## Umsetzung in Schritten

1. Regel, gespeicherter Stand, Siegchancen und Tests im Kern; neue Protokollversion
2. Computer: Ring schließen, Ring aufbrechen, danach noch einmal messen
3. Anzeige, Meldungen, Anleitung auf Deutsch und Englisch
4. Übung, Änderungstexte
