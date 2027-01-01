# Server betreiben

Ein Image enthält den Spielserver und die Web-Version. Es braucht nur ein Datenverzeichnis.

## Bauen

```bash
server/build_docker.sh            # baut chrbayer/fogfront-server:latest
server/build_docker.sh --push     # lädt es zusätzlich hoch
```

## Lokal

```bash
docker run -d --name fogfront --restart unless-stopped \
  -v fogfront-data:/data -p 8080:8080 chrbayer/fogfront-server:latest
```

- Im Browser: `http://localhost:8080/`
- In der App als Server die Adresse des Rechners im WLAN eintragen, z. B. `192.168.1.10:8080`. Die Firewall muss den Port freigeben.

Ohne Verschlüsselung nur im eigenen Netz verwenden: Tickets wären sonst mitlesbar.

## Im Internet

Hinter einem Webserver, der die Verschlüsselung übernimmt:

```bash
docker run -d --name fogfront --restart unless-stopped \
  --read-only --tmpfs /tmp --cap-drop=ALL --security-opt no-new-privileges --pids-limit 256 \
  -v fogfront-data:/data -p 127.0.0.1:8080:8080 \
  --memory 1g --cpus 2 \
  -e FOGFRONT_BEHIND_PROXY=true -e FOGFRONT_MAX_GAMES=1000 \
  -e FOGFRONT_OPERATOR='Vorname Nachname; Straße 1; 12345 Ort' \
  -e FOGFRONT_EMAIL='info@example.org' -e FOGFRONT_LOG_DAYS=14 \
  chrbayer/fogfront-server:latest
```

Beispiel für Apache mit eigener Subdomain (ab 2.4.47, Module `proxy`, `proxy_http`, `ssl`):

```apache
<VirtualHost *:443>
  ServerName fogfront.example.org
  # SSL-Einstellungen wie gewohnt
  ProxyPass        /api/play http://127.0.0.1:8080/api/play upgrade=websocket
  ProxyPass        /         http://127.0.0.1:8080/
  ProxyPassReverse /         http://127.0.0.1:8080/
</VirtualHost>
```

Die Web-Version erwartet, im Wurzelverzeichnis ihrer Adresse zu liegen.

Ohne weitere Angaben darf jeder Partien erstellen. Wer das nicht möchte, setzt mit `-e FOGFRONT_PASSWORD='...'` ein Passwort.

Die App schlägt `https://fogfront.criby.de/` vor (`OnlineStore.publicServer`), die Web-Version den Server, von dem sie stammt. Beides lässt sich beim Erstellen und Beitreten ändern.

## Einstellungen

| Variable | Vorgabe | Bedeutung |
|---|---|---|
| `FOGFRONT_PASSWORD` | leer | Nötig zum Erstellen von Partien und von Links zu eigenen Karten. Zum Beitreten reicht der Code. |
| `FOGFRONT_MAX_GAMES` | 200 | Höchstzahl wartender und laufender Partien |
| `FOGFRONT_MAX_WORKS` | 1000 | Höchstzahl der Karten, Szenarien und Kampagnen, die per Link weitergegeben werden |
| `FOGFRONT_BEHIND_PROXY` | false | `true` nur hinter einem eigenen Webserver: Er meldet dann die Adressen der Spieler, die für die Sperre nach Fehlversuchen gebraucht werden. |
| `FOGFRONT_TLS_CERT`, `FOGFRONT_TLS_KEY` | leer | Eigenes Zertifikat statt eines Webservers davor. Nach einer Erneuerung neu starten. |
| `FOGFRONT_LOCAL_PUSH` | false | `true` erlaubt Benachrichtigungen über einen Push-Dienst (z. B. ntfy) im eigenen Netz, auch unverschlüsselt. Sonst sind nur öffentliche Adressen mit https erlaubt. |
| `FOGFRONT_OPERATOR`, `FOGFRONT_EMAIL` | leer | Name und Anschrift (Zeilen mit `;` getrennt) und E-Mail des Betreibers. Damit gibt es Impressum und Datenschutzerklärung unter `/impressum` und `/datenschutz` und in der App. |
| `FOGFRONT_LOG_DAYS` | leer | Nach wie vielen Tagen der Webserver davor sein Protokoll löscht. Steht so in der Datenschutzerklärung. |
| `FOGFRONT_PORT` | 8080 | Port im Container |

## Benachrichtigungen

Die Android-App meldet sich, wenn man am Zug ist, wenn jemand der eigenen Partie beitritt und wenn eine Partie beginnt. Ohne weiteres Zutun fragt sie etwa alle 15 Minuten nach. Sofort geht es, wenn auf dem Handy eine UnifiedPush-App wie [ntfy](https://f-droid.org/packages/io.heckel.ntfy/) installiert ist; danach einmal Fogfront öffnen. Der Server braucht dafür nur ausgehende Verbindungen ins Internet.

## Karten per Link

Spieler können eigene Karten, Szenarien und Kampagnen per Link weitergeben. Sie liegen dann auf dem Server. Eine Liste davon bekommt niemand außer dem Betreiber:

```bash
docker exec fogfront /app/bin/server --works               # alle, gemeldete zuerst
docker exec fogfront /app/bin/server --show-work CODE      # alle Texte darin
docker exec fogfront /app/bin/server --allow-work CODE     # wieder freigeben
docker exec fogfront /app/bin/server --delete-work CODE    # löschen
```

- Wird ein Werk gemeldet, ist es sofort für alle gesperrt, und im Protokoll (`docker logs fogfront`) steht eine Zeile mit `was reported`. Dort oder mit `--works` ab und zu nachsehen.
- Nach `--allow-work` sperren weitere Meldungen nicht mehr, bis jemand eine neue Fassung hochlädt.
- Der Code ist der letzte Teil des Links.

## Impressum und Datenschutz

Die Texte stehen in `server/lib/src/legal.dart` und beschreiben, was der Server wirklich speichert. Wer daran etwas ändert, muss auch die Texte ändern. Sie ersetzen keine Rechtsberatung. Damit Browser nichts bei Google laden, holt die Web-Version auch Ersatzschriften nur vom eigenen Server (`app/web/flutter_bootstrap.js`); seltene Zeichen in Namen erscheinen dort als Kästchen.

## Daten

- Alles liegt in `/data/fogfront.db`. Ein Verzeichnis des Rechners statt eines Volumes muss `10001:10001` gehören.
- Sicherung: Container anhalten und das Verzeichnis kopieren.
- Automatisch gelöscht werden unberührte Partien: wartende nach 7, beendete nach 30, laufende nach 90 Tagen.
- Karten per Link werden gelöscht, wenn sie 365 Tage lang niemand öffnet.
- Je Adresse sind höchstens 20 neue Partien pro Stunde, 50 pro Tag und 100 gleichzeitige Verbindungen erlaubt, dazu 30 hochgeladene Karten pro Stunde, 100 pro Tag und 10 Meldungen pro Tag. Bei IPv6 zählt das ganze Netz (/64). Die Adressen stehen nur im Arbeitsspeicher.
- Partien mit einem Platz für alle stehen bis zum Start in einer Liste, die jeder abrufen kann, ohne Namen und Code. Aus ihr kann eine Adresse höchstens 20 Partien pro Stunde beitreten.
- Seit 0.57.0 hat die Datenbank die Version 5. Beim ersten Start wird sie umgestellt, und ältere Server öffnen sie dann nicht mehr. Deshalb vorher sichern. App und Server müssen zusammen aktualisiert werden.
- Nach 10 Fehlversuchen in 10 Minuten (Code, Ticket, Passwort) ist eine Adresse vorübergehend gesperrt.
