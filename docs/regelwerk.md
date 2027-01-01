# Regelwerk (Version 2, seit 0.8.0)

Ziel sind die klassischen Regeln. Grundlage ist das *Standard Set* aus dem Handbuch
der *Empire Deluxe Combined Edition* (Stand 25.01.2025). Laut Handbuch entspricht es
weitgehend dem Interstel-Empire der 80er Jahre. Das Interstel-Handbuch (Version 2.05 für DOS)
lag erst nach Version 0.6.0 vor; was davon abweicht, steht unten.

Kennzeichnung:

- **[H]** steht so im Handbuch oder im mitgelieferten Standard-Spiel
- **[E]** steht so auf den Hilfeseiten der verwandten *Enhanced Edition* (<https://killerbeesoftware.com/kbsgames/edee/help/rules/EnhancedUnits.html>). Sie füllen nur Lücken; wo das Handbuch etwas sagt, gilt das Handbuch.
- **[Am]** steht so in der Befehlsbeschreibung der Amiga-Version
- **[O]** steht so im Originalhandbuch von Interstel
- **[A]** eigene Annahme, im Originalspiel zu prüfen oder bewusst festzulegen

## Regelsätze

Dieses Dokument beschreibt den Satz, der in der App **Original** heißt. Daneben gibt es seit 0.25.0 **Basis** nach dem *Basic Set* des Handbuchs [H]: nur Armee, Zerstörer, Transporter, Kreuzer und Schlachtschiff mit denselben Werten, kein schnellerer Folgebau, und vorgegeben ist die Sicht „Alles“. Dass halb zerstörte Schiffe langsamer fahren, gilt auch dort. [A]

**Erweitert** ist seit 0.29.0 fertig. Es gelten die Regeln von *Original*, dazu:

- Gelände: Ebene, Wald, Hügel, Fluss, Sumpf, Wüste, Gebirge und Gipfel. Auf Gipfel kommt keine Landeinheit. [H]
- Flugzeuge treffen Landeinheiten in Wald, Hügeln, Gebirge und auf Gipfeln nur zu 33 statt 50 %, Panzer in Wald, Fluss, Sumpf und Gebirge. [H]
- Städte liegen auf Ebenen, und Gipfel versperren keiner Armee den Weg zu einer Stadt. Verteilung etwa: 3 % Gipfel, 8 % Gebirge, 13 % Hügel, 22 % Wald, 5 % Sumpf, 9 % Wüste, dazu Flüsse. [A]
- **Panzer:** Bauzeit 12, Bewegung 2, Trefferpunkte 2, Schaden 1, Platzbedarf 2. 1 Bewegung auf Ebene, sonst 2; Sumpf, Gebirge und Gipfel gesperrt. Erobert Städte und wird dabei verbraucht; blieb er unbeschädigt, steht danach eine Armee in der Stadt. [H] Gegen eine Stadt wird wie sonst in Runden gekämpft, die Chance beträgt also 75 %. Reicht die Bewegung nicht mehr, wartet er bis zum nächsten Zug. Schiffe beschießen ihn wie eine Armee. [A]
- **Jäger:** Bewegung 6, 3 Züge in der Luft. [H]
- **Bomber:** Bauzeit 12, Bewegung 4, 6 Züge in der Luft, Schaden 2, passt nicht auf Träger, im Nachteil gegen Jäger. [H] Der Nachteil: Er trifft sie zu 33 %, sie ihn zu 67 %. [A] Trifft er eine Stadt und keine Einheit darin, wird die Produktion zurückgeworfen und ihre Effizienz sinkt [H] um ein Zehntel ihres Werts [E, bis 0.34.0 um 10 Punkte], höchstens bis 20 %. [A]
- **Fliegerhorst:** entsteht aus Armee oder Panzer, auf Ebene und Wüste, nicht in Städten. Trägt beliebig viele Jäger und Bomber, die dort tanken, und geht mit ihnen verloren. [H] Der Umbau braucht einen ganzen, ungenutzten Zug. [A]
- **Stadteffizienz:** Die Bauzeit wird durch die Effizienz der Stadt geteilt. Ohne Produktion steigt sie um 1 % pro Zug, ab 103 % langsamer. Bei Eroberung verliert die Stadt ein Zehntel. [H] Startstädte haben 100 %, neutrale 80 bis 110 %, und bei 120 % ist Schluss. [A] Ab 103 % geht es jeden zweiten, ab 115 % jeden dritten Zug weiter. [E, bis 0.34.0 jeden vierten]
- **Ruhen:** Wer eine Stadt bewusst auf Ruhen stellt, wird nicht mehr nach ihr gefragt. Sie meldet sich bei 100 % [H, dort frei wählbar] und bei 120 %. [A]
- **Spezialisierung:** Manche Städte bauen eine Einheit schneller und alle anderen langsamer. [H] Das gilt für etwa jede dritte neutrale Stadt, und Schiffe kommen nur an der Küste vor. [A] Die Bauzeit beträgt 80 und 110 %. [E, bis 0.34.0 75 und 125 %]
- **Produktionsbremse:** 2 Einheiten je bauender und 4 je anderer Stadt sind frei. Darüber dauert der Bau länger. Der Aufschlag gilt beim Baubeginn und sinkt, wenn es später weniger Einheiten sind, steigt aber nicht mehr. [H] Dazu sind 4 Einheiten immer frei, und der Aufschlag entspricht dem Verhältnis: ein Viertel zu viele Einheiten, ein Viertel mehr Bauzeit, höchstens das Dreifache. Alle Einheiten zählen gleich. [A]
- **Beschädigte Einheiten:** Mit höchstens der Hälfte der Trefferpunkte kommen sie nur halb so weit und kämpfen schlechter. [H] Sie kämpfen mit drei Vierteln ihrer Kampfeffizienz. Es zählt der Zustand zu Beginn des Kampfes. [A]
- Effizienz und Spezialisierung fremder Städte sieht man nicht, erst nach der Eroberung. [A]
- Die Infanterie des Handbuchs heißt weiter Armee, denn die Werte sind dieselben. [A]

**Experte** (seit 0.30.0) besteht seit 0.33.0 aus einem Grundgerüst und Optionen, die sich einzeln zuschalten lassen [A]:

- Immer dabei: Fernkampf, Eingraben, Bereitschaft und Erfahrung, Lastwagen, weitere Sicht, Panzerbesatzungen, die zu Fuß weiterziehen.
- *Luftlandung*: Hubschrauber und Lufttransporter.
- *Tiefsee*: tiefes Wasser, Tauchstufen, Patrouillenboote. Ohne sie sind U-Boote wie in *Erweitert* immer getaucht.
- *Bauen*: Pioniere, Seepioniere, Straßen, Minen, Häfen und Forts.
- *Raketen* (seit 0.34.0): Satelliten und Raketen.
- *Atomwaffen* (seit 0.34.0): Atomraketen und Ödland. Braucht *Raketen* und ist anfangs aus.
- *Wirtschaft* (seit 0.35.0): Rohstoffe, Ölfelder, Nachschub und Schrott. Braucht *Bauen*.

Optionen, die keine neuen Einheiten bringen [A], alle seit 0.60.0, nur die *Belagerung* ist neuer:

- *Hauptstadt* (auch in *Original* und *Erweitert*): Wer die Stadt verliert, in der er begonnen hat, scheidet sofort aus. Seine übrigen Städte werden frei. Wo fremde Hauptstädte liegen, weiß man erst, wenn man sie entdeckt hat. Nur hier verteidigt die Besatzung: Armeen, Panzer und Pioniere darin müssen einzeln besiegt werden, die stärkste Einheit zuerst, und der Sieger bleibt draußen. Auch eine Atomrakete auf die Hauptstadt beendet die Partie für ihren Besitzer. Auf eigenen Karten wird sie im Editor gewählt, sonst gilt die beste und dann die sicherste Stadt.
- *Belagerung* (auch in *Original* und *Erweitert*, braucht *Hauptstadt*): Mauern schützen die Hauptstadt, Angreifer gewinnen jede Runde mit 25 %. Wer sie mit mindestens drei Einheiten ringsum einschließt, hungert sie in drei Zügen aus; danach sind es 67 %. Genau in [belagerung.md](belagerung.md).
- *Weitblick*: Landeinheiten sehen von Hügeln und Gebirge ein Feld weiter, nicht aber an Bord.
- *Versteck im Wald*: Landeinheiten im Wald sieht nur, wer direkt daneben ist, Bauwerke ausgenommen. Ohne Wirkung, wenn alles sichtbar ist.

Partien von vor 0.33.0 behalten *Luftlandung*, *Tiefsee* und *Bauen*. Mit allen Optionen gelten die Regeln von *Erweitert*, dazu:

- **Fernkampf:** Beschossen wird ein Feld, nicht eine Einheit, also auch jemand, den man nicht sieht. Niemand schießt zurück. Die Salve geht weiter, solange jeder Schuss trifft. Wer feuert, darf in diesem Zug weder gezogen sein noch gefeuert haben und muss im Freien stehen. [H] Danach ist der Zug der Einheit vorbei. Wer ein leeres Feld beschießt oder jemanden verfehlt, den er nicht sieht, erfährt keinen Unterschied. U-Boote sind sicher. Schiffe beschießen Landeinheiten auch aus der Ferne mit dem Vorteil aus dem Nahkampf. [A]
- **Leichte Artillerie:** Bauzeit 12, Bewegung 1, Trefferpunkte 1, Platzbedarf 2, Reichweite 2, Schaden 1. **Schwere Artillerie:** Bauzeit 24, Bewegung 0, Platzbedarf 2, Reichweite 3, Schaden 2. Beide treffen Land und Schiffe und greifen nicht im Nahkampf an. [H] Die leichte verteidigt sich mit halber Stärke. [E] Die schwere lässt sich einmal pro Zug aus einer Stadt, von einem Schiff oder Lastwagen auf ein Nachbarfeld ziehen und zurück. [A]
- **Flugabwehr:** Bauzeit 18, Bewegung 1, Platzbedarf 2, Reichweite 2, Schaden 1, nur gegen Flugzeuge, auch im Zug des Gegners. [H] Verteidigt sich mit halber Stärke. [E] Dann eine Salve je Gegner und Runde, auf das erste Flugzeug, das sie in Reichweite sieht. Sie sieht 2 Felder weit und schießt nicht aus einer Stadt heraus. [A] Im Zug des Gegners feuert sie nur, wenn sie im eigenen Zug weder gezogen ist noch gefeuert hat. [E, seit 0.35.0]
- **Kreuzer und Schlachtschiffe** feuern 2 Felder weit mit Schaden 1. [H] Sie beschießen auch Städte und werfen dort die Produktion zurück, senken aber die Effizienz nicht. [H] In 0.30.0 fehlten Schiffe als Ziel der leichten Artillerie und Städte als Ziel der Schiffe.
- **Städte:** Artillerie trifft wie ein Bomber: Eine Einheit darin wird zerstört, sonst Produktion zurückgeworfen und Effizienz gesenkt. [H] Je Zug ein Schuss mit 50 %, und neutrale Städte sind tabu. [A]
- **Deckung:** In Wald, Gebirge und auf Gipfeln trifft Artillerie zu 33 statt 50 %. [H]
- **Eingraben:** nur Armeen, nur im Freien. Wer eingegraben ist, zieht nicht und greift nicht an. [H] Gegen sie trifft man zu 33 %, mit Deckung zu 25 %. Ein- und Ausgraben kostet jeweils einen ganzen Zug. [E, bis 0.34.0 den Rest des Zuges] Alle sehen den Graben. [A]
- **Bereitschaft:** sechs Stufen. Der Überlebende eines Kampfes und jeder, der feuert, verliert eine, ein Zug Ruhe bringt eine zurück. Jede Stufe Unterschied verschiebt die Trefferchance um 3 Prozentpunkte. Je Trefferpunkt Schaden gibt es einen Erfahrungspunkt; unerfahren reicht bis „bereit“, erprobt bis „ausgeruht“, kampferfahren bis „frisch“. [H] Erprobt ab 2, kampferfahren ab 5 Punkten. Neue Einheiten sind „bereit“. Gegen Städte zählt Bereitschaft nicht. Wie müde ein Gegner ist, sieht man nicht. [A]

Seit 0.31.0 außerdem:

- **Sicht:** Städte und alle Flugzeuge sehen 2 Felder weit, ein Lastwagen nur sein eigenes Feld. [E] U-Boote bemerkt man weiter nur direkt daneben. Dass Flugzeuge selbst aus 2 Feldern zu sehen sind [E], fehlt noch.
- **Tiefsee:** Meer, das mehr als 2 Felder vom Land entfernt ist. [A, das Handbuch unterscheidet flaches und tiefes Wasser ohne Maß]
- **Lastwagen:** Bauzeit 6, Bewegung 2 wie ein Panzer, Trefferpunkte 1, trägt 2 Punkte, greift nicht an, trägt alle Landeinheiten. [H] Halbe Verteidigung, Platzbedarf 1. [E] Lastwagen tragen keine Lastwagen. [A]
- **Hubschrauber:** Bauzeit 24, trägt eine Armee oder leichte Artillerie, darf auch beladen auf Träger, Gebirge und Gipfel sind gesperrt. [H, Gipfel auch E] Bewegung 2 und 8 Züge Treibstoff. [E; das Handbuch nennt Bewegung 1 und keine Reichweite] Auf Ebene und Wüste steht er am Boden: Dort lädt er und verbraucht nichts, getankt wird aber nur in Stadt, Fliegerhorst und auf Trägern. [H/E] Landen und Starten geschieht von selbst und kostet nichts. [A]
- **Lufttransporter:** Bauzeit 36, Bewegung 2, 12 Züge Treibstoff, trägt 2 Punkte, lädt nur in Stadt und Fliegerhorst. [H] Kämpft in Angriff und Verteidigung mit halber Stärke. [E, bis 0.34.0 griff er nicht an]
- **Absetzen aus der Luft:** Wer abgesetzt wird, ist erst im nächsten Zug wieder dran und kann nicht auf Gegner. [H] Abgesetzt wird auf ein Nachbarfeld, nicht senkrecht nach unten wie im Original, denn so genügt ein Fingertipp und nie stehen zwei Einheiten übereinander. [A]
- **Patrouillenboot:** Bauzeit 18, Bewegung 2, trägt eine Armee, fährt auch auf Flüssen und in Sümpfen, beschießt die Küste, in der Tiefsee langsamer und verwundbarer. [H] Fluss und Sumpf kosten 2 Bewegungen [E], Tiefsee ebenso, und dort verteidigt es sich mit halber Stärke. [A]
- **U-Boote** in drei Formen. Aufgetaucht: Bauzeit 24, Bewegung 3, Trefferpunkte 2, Schaden 1, nur diese Form wird gebaut. Getaucht: wie das bekannte U-Boot. Tiefsee: Bewegung 2, Schaden 3, nur in der Tiefsee. [H] Das tiefe greift mit halber Stärke an und verteidigt sich voll. [E] Niemand sieht es, Flugzeuge und Geschütze erreichen es nicht, ein Schiff stößt nur zufällig darauf. [H] Jede Stufe kostet den ganzen Zug. [E] Unter einem Flugzeug kann es nicht auftauchen. [A]
- **Fliegerhorst:** nimmt auch Landeinheiten auf, alle gehen mit ihm verloren. [H] **Träger:** auch Hubschrauber, deren Ladung mitzählt. [H]

Noch offen aus diesem Block: Lastwagen laden im Stehen auf demselben Feld.

Seit 0.32.0 außerdem:

- **Pionier:** Bauzeit 18, Bewegung 1, Trefferpunkte 1, Schaden 1, Platzbedarf 1. Baut Straßen, Minen, Häfen, Forts und Fliegerhorste, sieht und räumt Minen, kommt über Gipfel und kämpft wie eine Armee. [H] Erobert Städte. [E]
- **Seepionier:** Bauzeit 24, Bewegung 1, Trefferpunkte 1, Schaden 1. Schiff, das auch auf Ebenen, Flüsse und in Sümpfe geht und dort 1 Bewegung zahlt. Greift Einheiten an der Küste an, erobert keine Städte. [H] Er baut alles, was sein Gelände zulässt, außer Fliegerhorsten und Forts im Wasser. [A]
- **Bauen** dauert immer gleich lang, egal wie gut man produziert, und der Erbauer sitzt danach im neuen Bau. [H] Fliegerhorst 9, Hafen und Fort 12 Züge. Straße des Pioniers: Ebene und Wüste 2, Wald und Hügel 3, Fluss und Sumpf 4, Gebirge 6, Gipfel 12. Straße des Seepioniers: Fluss und Sumpf 2, Ebene 3, flaches Meer 8. Mine legen oder räumen: Seepionier 4 [E], Pionier 2. [A] Es zählt jeder Zug, in dem die Einheit weder gezogen ist noch gefeuert hat. Wird die Arbeit unterbrochen, bleibt der Fortschritt, solange sie auf dem Feld steht. [A]
- **Wo:** Fliegerhorst nur auf Ebene und Wüste, Hafen nicht auf Hügeln, Gebirge, Gipfeln und in der Tiefsee, Fort nur an Land, Straße nicht in der Tiefsee, Mine überall im Freien. [H]
- **Straßen:** Jedes Feld kostet Landeinheiten 1. Panzer und Lastwagen kommen damit auch durch gesperrtes Gelände, aber nur von Straße zu Straße, und nur über sie wieder hinaus. [H/E] Eine Stadt gehört immer zum Straßennetz. [A] Landeinheiten können die Straße unter sich für 1 Bewegung zerstören. [H] Wer dann in gesperrtem Gelände steht, darf es trotzdem verlassen. [A] Artillerie auf ein leeres Feld zerstört zu 50 % die Mine dort, sonst die Straße. [H, Wert A] Straßen gehören niemandem.
- **Minen** kämpfen wie eine Armee auf Ebene, zweimal, dann sind sie verbraucht. Sie gehören niemandem und treffen alle am Boden und auf dem Wasser. Man sieht sie nur als Erbauer, nachdem man hineingelaufen ist oder mit Pionieren daneben. [H] Pioniere, Seepioniere, Flugzeuge und U-Boote in der Tiefsee lösen sie nicht aus. [A]
- **Hafen:** Trefferpunkte 1, Schaden 1, Sicht 2, nimmt beliebig viele Schiffe und Landeinheiten auf und geht mit allen verloren. Häfen nebeneinander sind ein Wasserweg. [H] Repariert Schiffe um 1 Punkt je Ruhezug. [E]
- **Fort:** Trefferpunkte 1, Schaden 1, Sicht 2, nimmt beliebig viele Landeinheiten auf. Jeder Angriff trifft eine zufällige davon, das Fort selbst erst, wenn keine mehr übrig ist. [H] Truppen darin verteidigen sich wie eingegraben. [E]
- **Panzer** können zu einer Armee werden. [H] Das kostet den ganzen Zug. [A]

Seit 0.34.0 außerdem:

- **Werte:** Aufklärungssatellit Bauzeit 60, Bewegung 2. Bewaffneter Satellit 78, 2, Reichweite 3, Schaden 1. Kurzstreckenrakete 16, 3, Treibstoff 3. Langstreckenrakete 24, 4, 4. Atomraketen 78, 3, 3 und 120, 4, 4. Alle haben 1 Trefferpunkt. [H] Satelliten sehen 4 Felder weit [E, bis 0.34.0 5; das Handbuch sagt nur „sehr weit“], Raketen nichts. [H]
- **Am Boden** stehen sie in Städten und bewegen sich nicht. Lastwagen, Transporter, Lufttransporter und Fliegerhorste nehmen sie auf. [H] Von selbst steigen sie nirgends ein. [A]
- **Start** aus eigener Stadt oder Fliegerhorst [H], kostet 1 Bewegung und braucht freien Raum darüber. [A]
- **Umlaufbahn:** eine eigene Ebene mit höchstens einer Einheit je Feld. Was darunter ist, zählt nicht. [H] Satelliten bleiben für immer oben, Raketen stürzen ohne Treibstoff ab, der Zug des Starts zählt mit. [H/A] Bemerkt werden sie nur von Städten (4 Felder), Fliegerhorsten (4), Satelliten (4) und Forts (1). [H, Werte E]
- **Bewaffnete Satelliten** beschießen andere in der Umlaufbahn, auch im Zug des Gegners, wenn sie im eigenen stillstanden [E], und Raketen im Wiedereintritt. [E] Nichts am Boden. [H]
- **Rammen:** Wer in der Umlaufbahn auf einen Gegner zieht, kämpft. Eine Rakete ist danach immer verloren. Der Aufklärer kann nicht angreifen. [H]
- **Wiedereintritt** kostet 1 Bewegung und beendet den Zug. Ab jetzt kann Flugabwehr auf die Rakete schießen, auch während sie im nächsten Zug zu ihrem Ziel fliegt. [H] Wer dann nicht einschlägt, verliert sie. [A]
- **Einschlag** innerhalb der eigenen Bewegung. [A] In fremden Städten trifft sie zu 50 % und zerstört eine Einheit, sonst wirft sie die Produktion zurück und senkt die Effizienz um ein Fünftel. Im Freien kämpft sie wie eine Armee bis zum ersten Fehlschlag, gegen den Obersten auf dem Feld. Freie Städte sind tabu. [A]
- **Atomraketen** zünden zu 50 %, gewichtet mit der Kampfeffizienz. Dann ist auf dem Feld alles verloren: Einheiten mit Ladung, Straße, Mine und Stadt, auch eine freie. Zurück bleibt **Ödland**, für Land und See für immer gesperrt, für Flugzeuge und Umlaufbahn nicht. [H] Alle erfahren davon. [A]
- Spezialisierungen für Satelliten und Raketen gibt es nicht. [A] Atomraketen brauchen immer gleich lang, auch in Folge gebaut. [E, seit 0.35.0]

Seit 0.35.0 außerdem, mit der Option *Wirtschaft*:

- **Rohstoffe** liegen auf einzelnen Feldern an Land oder in flachem Wasser. [H] Etwa eines je zwei Städte, ein Viertel davon im Wasser, eines höchstens 6 Schritte von jeder Startstadt. Man sieht sie, sobald das Feld erkundet ist. [A]
- **Ölfeld:** Pioniere und Seepioniere bauen es auf einem Rohstoff. [H] 12 Züge. [E] Trefferpunkte 1, Schaden 1. Es zählt als Einheit, und niemand kann es übernehmen. [A]
- **Was es tut:** Es fördert Nachschub, den ersten nach 12 Zügen, jeden weiteren nach 10, oder es versorgt so viele Einheiten wie eine ruhende Stadt, also 4. [H/E] Es wechselt selbst: versorgen, solange es zu viele Einheiten gibt, sonst fördern. [H] Von Hand umstellen lässt es sich nicht. [A, damit niemand jedes Feld einzeln einstellen muss]
- **Nachschub** können auch Städte bauen, Bauzeit 12, danach 10. Er liegt in der Stadt und senkt dort die Produktionsbremse oder spart Bauzeit. [H/E] Zu Beginn des Zuges hilft er zuerst gegen zu viele Einheiten: jeder für 4 Einheiten und einen Zug, aber nur, wenn es etwas ändert. Der Rest spart der Stadt je einen Zug. Der letzte Zug bleibt immer, und Nachschub beschleunigt keinen Nachschub. [A]
- **Wege:** Nachschub lässt sich in andere Städte schicken. [H] Ölfelder beliefern die nächste eigene Stadt oder eine gewählte, Städte heben ihn auf oder schicken alles weiter. Er schafft 4 Felder pro Zug, niemand kann ihn abfangen, und verloren geht er nur, wenn die Zielstadt gefallen ist. Im Kreis schicken geht nicht. [A]
- **Schrott:** Wer eine Einheit in einer Stadt auflöst, bekommt Schrott, und genug davon wird zu Nachschub. [H] Ein Sechstel der Bauzeit, mindestens 1; aus 6 wird einer. [H, der Anteil an der Bauzeit A]
- **Eroberung:** Vorräte bleiben in der Stadt und gehören dem Eroberer. [A]

Nicht umgesetzt: erschöpfbare Rohstoffe und Straßen, die ein Ölfeld selbst anlegt.

### Abgleich der Annahmen mit der Hilfeseite [E]

Mit 0.35.0 sind alle mit [A] markierten Punkte einzeln verglichen. Bewusst anders geblieben ist:

- **Minen** verlieren bei jedem Kampf eine Ladung, auch wenn sie ihn verlieren. So steht es im Handbuch; die Hilfeseite entfernt sie sofort.
- **Aufklärungssatelliten** rammen niemanden. Laut Handbuch kämpfen sie nicht, laut Hilfeseite schon.
- **Lufttransporter** fliegen 12 Züge wie im Handbuch, nicht 10.
- **Seepioniere** bauen mehr als auf der Hilfeseite, wie im Handbuch.
- **Landen und Starten** kostet nichts statt einer Bewegung, denn es geschieht hier von selbst.

Weggelassen, damit nie zwei Einheiten auf einem Feld stehen: Im Original passen auf ein Straßenfeld zwei Landeinheiten. Nicht umgesetzt sind auch das Reparieren eines Forts von innen, das Anlegen einer Straße unter einer Stadt (nicht nötig, siehe oben) und Straßen auf Gipfeln nur aus Städten.

## Ziel und Ablauf

- 2 bis 4 Spieler, Menschen und KI beliebig gemischt. [A]
- Sieg durch Vernichtung: Es gewinnt, wer als Letzter noch Städte erobern kann. [H]
- Ausgeschieden ist, wer weder eine Stadt noch eine Einheit besitzt, die Städte erobern kann. [H] Seine übrigen Einheiten verschwinden. [H als Option]
- Aufgeben ist jederzeit möglich. Die Städte werden neutral. [A]
- Der letzte Computergegner bietet einmal die Kapitulation an, wenn er nicht mehr gewinnen kann. Der Spieler darf ablehnen. [O] Das gilt, wenn der Mensch mehr als die Hälfte aller Städte, fünfmal so viele Städte und viermal so starke Truppen hat. In 128 Probepartien zwischen Computern hätte danach keiner mehr gewonnen. [A]
- Die Spieler ziehen nacheinander. Kämpfe werden sofort beim Ziehen ausgewertet. [H]
- Zugbeginn: Produktion fortschreiben, Reparaturen, Bewegungspunkte auffüllen. [A]
- Zugende: Treibstoff der Jäger prüfen. [A]
- Leere Züge entfallen, solange ein Spieler keine Einheiten hat, alle seine Städte bauen und ihm nichts gemeldet wird. Je Spiel abschaltbar. [A]

## Karte

- Quadratische Felder, Bewegung in acht Richtungen [O], diagonal kostet gleich viel. [A]
- Klassisches Gelände: Land und Meer, darauf Städte. [A]
- Größe einstellbar, mindestens 20 x 20. [H] Voreinstellung 60 x 40 für das Handy. [A]
- Kein Umlauf an den Kartenrändern. [A, im Handbuch wählbar]
- Zufallskarte aus Seed, Landanteil (10 bis 60 %, Vorgabe 35 %) und Städtezahl (Vorgabe: eine je 80 Felder). [A]
- Alle Meere hängen zusammen, kleine Seen werden zu Land. Der tatsächliche Landanteil liegt daher etwas höher. [A]
- Jeder Spieler beginnt mit einer Stadt, alle anderen sind neutral. [A]
- Startstädte liegen an der Küste und möglichst fair verteilt. [A]

## Sicht

- Die Karte ist anfangs verdeckt und wird durch Bewegung aufgedeckt. [H]
- Fremde Einheiten sieht man nur in Sichtweite eigener Einheiten und Städte. [H]
- Erkundetes Gelände bleibt sichtbar, fremde Einheiten und Stadtbesitzer als letzter bekannter Stand. Jede fremde Einheit steht nur an dem Ort, an dem sie zuletzt gesehen wurde; geht sie vor den eigenen Augen unter, verschwindet sie ganz. [A]
- Sichtweite: alle 1 Feld. [O]
- Den Typ gesichteter Einheiten sieht man sofort, die Besatzung fremder Städte nie. [A]
- Wer eine Stadt verliert, erfährt es immer. [A]
- Ein Jäger direkt neben einer feindlichen Stadt sieht, was sie baut. [Am] Das Wissen bleibt als Stand jenes Zuges erhalten, bis die Stadt den Besitzer wechselt. An Bord eines Trägers klärt er nicht auf. [A]
- U-Boote werden nur von Städten, Zerstörern, Kreuzern und U-Booten gesehen. [H] Getaucht bemerken sie selbst keine Flugzeuge. [O/E, seit 0.42.0]
- Beim Anlegen wählbar, für alle Spieler gleich [A]: **Nebel** (Vorgabe, wie oben), **Karte bekannt** (Land und alle Städte mit Startbesitzer sind von Anfang an bekannt, Einheiten und spätere Eroberungen sieht man nur in Sichtweite) oder **Alles** (auch Einheiten und Stadtbesitzer sind immer zu sehen, nur U-Boote und das Innere fremder Städte bleiben verborgen). Meldungen und das Anhalten von Befehlen gibt es weiter nur für das, was in der Nähe geschieht.

## Einheiten [H]

| Einheit | Bauzeit | Bewegung | Trefferpunkte | Schaden | Besonderheit |
|---|---:|---:|---:|---:|---|
| Armee | 6 | 1 | 1 | 1 | erobert als einzige Städte |
| Jäger | 12 | 5 | 1 | 1 | stürzt nach 4 Zügen ohne Landung ab |
| Zerstörer | 24 | 3 | 3 | 1 | sieht U-Boote |
| U-Boot | 24 | 2 | 2 | 3 | getarnt |
| Transporter | 30 | 2 | 3 | 1 | trägt 6 Armeen, beschädigt weniger |
| Kreuzer | 36 | 2 | 8 | 2 | greift Landeinheiten an der Küste an, sieht U-Boote |
| Träger | 48 | 2 | 8 | 1 | trägt 8 Jäger, beschädigt weniger |
| Schlachtschiff | 60 | 2 | 12 | 3 | greift Landeinheiten an der Küste an |

Bauzeiten gelten in Zügen.

- Kampfstärke: Transporter kämpfen immer mit halber Kampfeffizienz, Träger im Angriff, U-Boote in der Verteidigung und Armeen, die von Kreuzern oder Schlachtschiffen beschossen werden. [O] Gegen Patrouillenboote und Seepioniere wehren sie sich voll. [O/E, seit 0.42.0]
- Schiffe, die mindestens die Hälfte ihrer Trefferpunkte verloren haben, fahren nur 1 Feld pro Zug. [O] Das gilt sofort, auch für den Rest des Zuges. [A]
- Armeen können U-Boote nicht angreifen, andere Schiffe vom Nachbarfeld an Land aus schon. [O] Dasselbe gilt für Flugzeuge über dem Wasser: Wer festen Boden unter den Füßen hat (Ufer, Stadt, Straße über Wasser), greift alles direkt daneben an und bleibt nach dem Sieg stehen. [H, „Movement Combat“: Das Gelände verhindert den Kampf nicht, nur das Nachrücken; seit 0.45.0, von 0.40.2 bis 0.44.1 verboten]

- Schäden verringern den Platz auf Transportern und Trägern im gleichen Verhältnis: 6, 4 oder 2 Armeen bei 3, 2 oder 1 Trefferpunkten, beim Träger 1 Jäger je Trefferpunkt. Wer nicht mehr hineinpasst, geht sofort verloren [E, bei Trägern auch O; Armeen im Original erst, wenn der Transporter weiterfährt], in einer Stadt dagegen an Land. [A]
- Einsteigen auf See kostet einen Bewegungspunkt, Laden und Entladen in einer Stadt nichts. [A]
- Automatisches Be- und Entladen in eigenen Städten, je Spieler abschaltbar [H als Option], Vorgabe ein [A]: Läuft ein Transporter ein, gehen alle Armeen an Land und verlieren ihren Befehl. Läuft er aus, nimmt er Armeen ohne Befehl mit, bis er voll ist; Armeen mit Befehl (auch Wache) bleiben, ebenso solche, die in diesem Zug von Hand ausgeladen wurden. Fährt er mit „Ziel ansteuern“ nur durch, behält er seine Ladung. Auf Patrouille gilt das alles nicht. [A]
- Armeen an Bord fragen nur neben einer fremden Stadt oder einem Gegner an Land nach Befehlen, sonst erst nach „Ausladen“. Das ist reine Bedienung und liegt in der App. [H]
- Truppen an Bord dürfen direkt vom Schiff aus angreifen [H, „Transport Assault“], aber nur um Felder, auf die sie aussteigen könnten: Städte, Truppen und Flugzeuge über der Küste. Schiffe und Flugzeuge auf See erreichen sie nicht; Truppen auf einer Straße über Wasser und Häfen dort schon. [Bewusst enger als das Handbuch, seit 0.40.2: Dort darf eine Einheit auch Gegner auf Feldern angreifen, die sie nicht betreten kann.]
- Jäger tanken in eigenen Städten und auf Trägern. [H]

## Produktion

- Jede eigene Stadt baut genau einen Einheitentyp. [H]
- Schiffe können nur Küstenstädte bauen. [O/H]
- Kreuzer brauchen 36 Züge [H, bis 0.41.1 35 wie im Original].
- Folgebauten desselben Typs dauern rund ein Sechstel kürzer. [H] Also 5, 10, 20, 20, 25, 30, 40 und 50 Züge in der Reihenfolge der Tabelle. [O]
- Ein Wechsel des Typs verwirft den Fortschritt. Wer noch im selben Zug zurückwechselt, behält Fortschritt und Folgebau. [A]
- Neue und eroberte Städte bauen nichts, bis der Besitzer etwas wählt. [A]
- Nicht aktiv: Nachschub (in *Experte* mit *Wirtschaft*). Stadteffizienz, Spezialisierung und Produktionsbremse gibt es nur in *Erweitert*. [H]

## Stapeln

- Auf einem offenen Feld steht am Zugende höchstens eine Einheit. [H]
- Jäger dürfen Bodeneinheiten überfliegen, aber nicht dort enden. [H] Am Zugende weichen sie mit ihrer Restbewegung auf das nächste freie Feld aus; ist keines erreichbar, gehen sie verloren. [A]
- In Städten ist die Zahl der Einheiten unbegrenzt. [H]

## Kampf

- Angriff durch Bewegung auf das Feld des Gegners. Es gibt immer genau einen Überlebenden. [H]
- Jede Runde trifft entweder der Angreifer oder der Verteidiger. Wer trifft, zieht dem anderen seinen Schaden ab. [H]
- Trefferchance des Angreifers: 50 %, verschoben durch Kampfstärke und Effizienz im Verhältnis beider Seiten. Mit halber Kampfstärke auf einer Seite stehen die Chancen 33 zu 67 %. [O] Greift ein Schiff einen Jäger an: 33 %. [H]
- Der Sieger rückt vor, sofern er das Gelände betreten darf. [H]
- Mit einem Träger oder Transporter geht auch die Ladung unter. [H]
- Schäden bleiben bestehen. Reparatur durch Ruhen in einer Stadt, 1 Punkt pro Zug. Wer sich in einem Zug bewegt oder angreift, wird danach nicht repariert. [H] Eine Einheit auf Wache meldet sich, sobald sie voll repariert ist. [A]
- Beide Seiten erfahren, ob der Überlebende getroffen wurde und wie viele Trefferpunkte er noch hat. [A]

### Städte

- Eine angreifende Armee wird immer verbraucht. Gewinnt sie, gehört die Stadt dem Angreifer. [H]
- Bei Eroberung werden alle Einheiten in der Stadt zerstört. [H] Laut Handbuch ist das eine Neuerung der Combined Edition.
- Die Stadt verteidigt sich mit 1 Trefferpunkt, die Chance beträgt also 50 %. [A]
- Jäger können Städte bombardieren: Bei Erfolg wird eine Einheit darin zerstört oder die Produktion zurückgesetzt. [H] Erfolgschance 50 %; sind Einheiten in der Stadt, trifft es zu 50 % eine davon. [A] Neutrale Städte sind kein Ziel. [A]
- Schiffe können Städte nicht angreifen. [A]

## Effizienz

Handicap je Spieler für Produktion und Kampf, vor dem Spiel einstellbar. Vorgabe ist 50 %, dann gelten alle Zahlen dieses Regelwerks unverändert. [O]

- Einstellbar von 25 bis 100 % in Schritten von 5, im Original von 0 bis 100 %. [A] Alle Mitspieler kennen die Werte. [A]
- Produktion: Die Bauzeit ändert sich umgekehrt zum Wert, 100 % halbiert sie, 25 % verdoppelt sie. [O] Gerundet wird auf ganze Züge. [A]
- Kampf: Es zählt das Verhältnis. Wer 75 % gegen 50 % hat, trifft anderthalbmal so oft wie der Gegner, also zu 60 %. [O] Andere Grundchancen, etwa Schiff gegen Jäger, verschieben sich im selben Verhältnis. [A] Der Schaden je Treffer bleibt gleich. [O]
- Städte: Die Chance hängt von der Kampfeffizienz des Angreifers ab. [O] Gerechnet wird gegen 50 %, egal wem die Stadt gehört: bei 100 % sind es 67 %, bei 25 % sind es 33 %. Das gilt auch für Luftangriffe. [A]

## Befehle

Umgesetzt: Bewegen, Ziel ansteuern, Heimkehren, Wache, Patrouille, Erkunden, Laden/Entladen,
Auf Ladung warten, Geleitschutz, Auflösen, Sammelpunkt für neue Einheiten einer Stadt, Flugrouten. Warten und Überspringen sind
reine Bedienung und gehören in die App.

- Heimkehren: Schiffe und Jäger steuern die nächste eigene Stadt an, Jäger auch einen Träger mit Platz, selbst wenn er weiterfährt. Ist nichts in Reichweite, bleibt der Jäger, wo er ist. [Am]
- Auf Ladung warten: Ein Transporter oder Träger bleibt stehen und nimmt passende Einheiten auf, die neben ihm stehen, bis er voll ist; dann meldet er sich. [Am] Das gilt nur für Einheiten ohne Befehl, die nicht in diesem Zug ausgeladen wurden, auch für solche auf demselben Feld. Er lädt sofort, zu Beginn und am Ende jedes Zuges. [A]
- Geleitschutz: Ein Schiff folgt einem anderen eigenen Schiff, bis es einen neuen Befehl bekommt. [O] Es bleibt direkt daneben, im Original bis zu zwei Felder dahinter, und folgt sofort nach jedem Schritt, soweit seine Bewegung reicht. Ketten sind möglich, Kreise nicht. Geht das begleitete Schiff verloren, endet der Befehl. Kommt ein Gegner in Sicht eines der beiden, hält das Geleitschiff an, der Spieler entscheidet. Es greift nie von selbst an. Danach und nach eigenen Schritten geht es am Zugende von selbst zurück ins Geleit, außer es hat einen anderen Befehl bekommen oder liegt in einem Hafen (seit 0.47.0). Ein Transporter im Geleit lädt nicht von selbst. [A]
- Flugroute: Jäger, die in der Stadt gebaut werden oder dort landen, fliegen von selbst zur Zielstadt. Beide Städte gehören dem Spieler und liegen höchstens 20 Felder auseinander. [Am] Gelandete fliegen im nächsten Zug vollgetankt weiter; wer schon in der Stadt stand oder Wache hat, bleibt. Für neue Jäger geht die Flugroute dem Sammelpunkt vor. Geht eine der Städte verloren, endet die Route. [A]
- Dauerbefehle greifen nie an und enden, sobald ein neuer Gegner oder eine bisher unbekannte Stadt in Sichtweite der Einheit kommt. Im Original halten sie neben jeder fremden Stadt. [A]
- Jäger brechen einen Dauerbefehl ab, bevor die sichere Rückkehr unmöglich wird. [A]
- Dauerbefehle laufen zu Beginn des eigenen Zuges und noch einmal beim Beenden. [A]
- Sammelflächen (seit 0.46.0): Quadrate mit 3 bis 9 Feldern Kantenlänge, bis zu 26 je Spieler. Neue Einheiten aller Städte gehen auf dem kürzesten bekannten Weg zur nächsten Fläche mit freiem Platz, füllen sie von der Mitte her und halten dort Wache. Landeinheiten nutzen Land, Schiffe Wasser. Städte in der Fläche zählen nicht als Platz, ebenso wenig unerforschte Felder. Felder, zu denen schon jemand unterwegs ist, gelten als belegt. Flugzeuge, Satelliten, Raketen und schwere Geschütze machen nicht mit. Eine Fläche kann auf Landeinheiten oder Schiffe beschränkt werden (seit 0.48.0). Eine Stadt kann ihre Einheiten behalten, die dann nach einem Befehl fragen, oder einen eigenen Sammelpunkt haben, der vorgeht. Wird eine Fläche verschoben oder entfernt, suchen sich alle, die noch unterwegs sind, die nächste. Eine Meldung ab einer gewählten Zahl zählt Landeinheiten und Schiffe getrennt und hält das Vorspulen an. [A]
- Vorspulen: Der Spieler kann beim Beenden wählen, dass auch seine nächsten Züge nur mit Dauerbefehlen ablaufen. Er ist wieder dran, sobald ihm etwas gemeldet wird, eine Einheit ohne Befehl dasteht, eine Stadt nichts baut oder ein Jäger abzustürzen droht, spätestens nach 20 Zügen. Kann er in diesem Zug nichts mehr ausrichten, beginnt erst der nächste, dann mit voller Bewegung (seit 0.47.0). Das gilt für Ankunft, entdeckte Städte und volle Sammelflächen, wenn die Betroffenen keine Bewegung mehr haben, und für gesichtete Gegner, wenn keine eigene Einheit mit Bewegung sie erreichen könnte oder von ihnen erreicht werden könnte (nach Luftlinie). Neue Einheiten mit Sammelpunkt halten das Vorspulen nicht an. [A]

## Offene Punkte

Das Originalhandbuch bestätigt: Sichtweite 1, die Bauzeiten für Folgebauten, dass Einheiten in Städten nicht bei der Verteidigung helfen und mit der Stadt untergehen, automatisches Laden beim Auslaufen und Ausladen beim Einlaufen. Die genaue Chance gegen eine Stadt nennt es nicht.

Bewusst anders als dort bleiben:

1. **Luftangriffe:** Jäger können Städten im Original nichts anhaben. Die Regel stammt aus der Deluxe-Ausgabe.
2. **Schiffe gegen Jäger:** 33 % statt gleicher Chancen, ebenfalls aus der Deluxe-Ausgabe.

Partien, die mit Version 1 begonnen wurden, laufen seit 0.8.0 nach Version 2 weiter.

## Spätere Erweiterungen

Der Regelkern liest Einheitenwerte und Regelschalter aus einem Regelsatz.

Beschlossene Reihenfolge:

1. *Basis* und *Original* (fertig).
2. Als Nächstes das Advanced Set nach Handbuch, mit Gelände. Dort erobern Panzer Städte (Bauzeit 12, Bewegung 2, Trefferpunkte 2, Schaden 1, Platzbedarf 2); war der Panzer beim Sieg unbeschädigt, bleibt eine Infanterie in der Stadt.

Der Vorschlag mit allen Sätzen und Etappen steht in [erweiterungen.md](erweiterungen.md). Erweiterungen richten sich nach dem Handbuch. Eine eigene Panzer-Option für das Standard Set war geplant und ist gestrichen, weil sie in der Simulation kaum etwas änderte (siehe `balance.md`).

Weitere Kandidaten:

- Schiffsliste mit Namen, Ort und Schaden, Befehle für Gruppen (Amiga-Version)
- weitere Siegbedingungen (Prozentsatz der Städte)
- Geländearten mit Kampf- und Bewegungseffekten
- Bomber, Artillerie
- mehr als 4 Spieler
- gleichzeitige Züge
