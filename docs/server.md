# Server betreiben

Ein Image enthält den Spielserver und die Web-Version. Es braucht nur ein Datenverzeichnis.

## Bauen

```bash
server/build_docker.sh            # baut chrbayer/empire-server:latest
server/build_docker.sh --push     # lädt es zusätzlich hoch
```

## Lokal

```bash
docker run -d --name empire --restart unless-stopped \
  -v empire-data:/data -p 8080:8080 chrbayer/empire-server:latest
```

- Im Browser: `http://localhost:8080/`
- In der App als Server die Adresse des Rechners im WLAN eintragen, z. B. `192.168.1.10:8080`. Die Firewall muss den Port freigeben.

Ohne Verschlüsselung nur im eigenen Netz verwenden: Tickets wären sonst mitlesbar.

## Im Internet

Hinter einem Webserver, der die Verschlüsselung übernimmt:

```bash
docker run -d --name empire --restart unless-stopped \
  --read-only --tmpfs /tmp --cap-drop=ALL --security-opt no-new-privileges --pids-limit 256 \
  -v empire-data:/data -p 127.0.0.1:8080:8080 \
  -e EMPIRE_BEHIND_PROXY=true -e EMPIRE_PASSWORD='...' \
  chrbayer/empire-server:latest
```

Beispiel für Apache mit eigener Subdomain (Module `proxy`, `proxy_http`, `proxy_wstunnel`, `ssl`):

```apache
<VirtualHost *:443>
  ServerName empire.example.org
  # SSL-Einstellungen wie gewohnt
  ProxyPass        /api/play ws://127.0.0.1:8080/api/play
  ProxyPass        /         http://127.0.0.1:8080/
  ProxyPassReverse /         http://127.0.0.1:8080/
</VirtualHost>
```

Die Web-Version erwartet, im Wurzelverzeichnis ihrer Adresse zu liegen.

## Einstellungen

| Variable | Vorgabe | Bedeutung |
|---|---|---|
| `EMPIRE_PASSWORD` | leer | Nötig zum Erstellen von Partien. Zum Beitreten reicht der Code. |
| `EMPIRE_MAX_GAMES` | 200 | Höchstzahl wartender und laufender Partien |
| `EMPIRE_BEHIND_PROXY` | false | `true` nur hinter einem eigenen Webserver: Er meldet dann die Adressen der Spieler, die für die Sperre nach Fehlversuchen gebraucht werden. |
| `EMPIRE_TLS_CERT`, `EMPIRE_TLS_KEY` | leer | Eigenes Zertifikat statt eines Webservers davor. Nach einer Erneuerung neu starten. |
| `EMPIRE_LOCAL_PUSH` | false | `true` erlaubt Benachrichtigungen über einen Push-Dienst (z. B. ntfy) im eigenen Netz, auch unverschlüsselt. Sonst sind nur öffentliche Adressen mit https erlaubt. |
| `EMPIRE_PORT` | 8080 | Port im Container |

## Benachrichtigungen

Die Android-App meldet sich, wenn man am Zug ist. Ohne weiteres Zutun fragt sie etwa alle 15 Minuten nach. Sofort geht es, wenn auf dem Handy eine UnifiedPush-App wie [ntfy](https://f-droid.org/packages/io.heckel.ntfy/) installiert ist; danach einmal Empire öffnen. Der Server braucht dafür nur ausgehende Verbindungen ins Internet.

## Daten

- Alles liegt in `/data/empire.db`. Ein Verzeichnis des Rechners statt eines Volumes muss `10001:10001` gehören.
- Sicherung: Container anhalten und das Verzeichnis kopieren.
- Automatisch gelöscht werden unberührte Partien: wartende nach 7, beendete nach 30, laufende nach 90 Tagen.
- Nach 10 Fehlversuchen in 10 Minuten (Code, Ticket, Passwort) ist eine Adresse vorübergehend gesperrt.
