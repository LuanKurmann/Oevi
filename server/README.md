# Övi-Server

Kleiner Proxy zwischen der Övi-App und den Datenquellen:

- `POST /ojp` → opentransportdata.swiss (OJP 2.0), **nur** Abfahrten
  (`OJPStopEventRequest`), Haltestellensuche
  (`OJPLocationInformationRequest`) und Verbindungen (`OJPTripRequest`)
- `GET /weather?latitude=…&longitude=…` → Open-Meteo (Koordinaten auf rund
  1 km gerundet)
- `GET /healthz` → `{"status":"ok"}` für Docker und Dokploy
- `GET /datenschutz`, `GET /impressum` → Datenschutzerklärung und Impressum als HTML (DE/FR/IT/EN, `?lang=` oder `Accept-Language`); die App verlinkt darauf, und die URL taugt für die Store-Einträge
- `GET /disruptions?line=IC1&stop=ch:1:sloid:7000&lang=de` → Störungen
  schweizweit aus dem SIRI-SX-Feed (sonst `{"available": false}`).
  Der Server holt die Feeds selbst alle 5 Minuten;
  Anfragen der App gehen nie an die API.
- `GET /stats` (JSON) und `GET /metrics` (Prometheus) → nur mit
  `STATS_TOKEN`

Warum: Der API-Schlüssel steckt nicht mehr in der App, gleiche Anfragen
vieler Geräte werden zusammengefasst, und das Kontingent (50/min,
20 000/Tag) wird geschont. Details: [ADR 0012](../docs/adr/0012-server-proxy.md).

## Was der Server tut

| | |
|---|---|
| Zwischenspeicher | Abfahrten 20 s, Suche 1 h, Wetter 15 min. Gleichzeitige gleiche Anfragen → eine Anfrage an die Quelle |
| Notreserve | Ist ein Limit erreicht oder die Quelle gestört, gibt es bis 10 min alte Antworten (Header `X-Oevi-Cache: stale`), sonst `503` mit `Retry-After` |
| Limits | 45 Anfragen/min und 19 000/Tag an opentransportdata.swiss, 60 Anfragen/min je Gerät |
| Datenschutz | Kein Zugriffsprotokoll. IP-Adressen nur flüchtig im Speicher für das Limit je Gerät (höchstens 1 min), nie geschrieben. Keine Haltestellen oder Koordinaten im Log |
| Warnungen | Webhook bei 80 % des Tageskontingents (eigene Zählung **und** laut opentransportdata.swiss), Minutenlimit erreicht, 429 der Quelle, Schlüssel abgelehnt, 5 Fehler in Folge |

## Einrichten in Dokploy

Voraussetzung: Dokploy läuft auf dem VPS, und der DNS-Eintrag
`oevi.kurmann.dev` (Typ `A`, bei IPv6 zusätzlich `AAAA`) zeigt auf die
IP-Adresse des VPS.

1. **GitHub verbinden** (einmalig): In Dokploy unter *Settings → Git* die
   GitHub-App installieren und das Repository `luankurmann/oevi` freigeben.
2. **Projekt und Dienst:** *Projects → Create Project* („Övi“) →
   *Create Service → Application* („oevi-server“).
3. **Quelle** (Reiter *General*, Provider *GitHub*):
   - Repository: `luankurmann/oevi`, Branch: `main`
   - Build Path: `/server`
   - *Watch Paths* (falls angeboten): `server/**` – dann baut Dokploy nur
     neu, wenn sich der Server ändert.
4. **Build Type:** *Dockerfile*, Docker File: `Dockerfile`, Docker Context
   Path: `.` (relativ zum Build Path).
5. **Umgebung** (Reiter *Environment*):

   ```env
   OJP_API_KEY=<dein Schlüssel von opentransportdata.swiss>
   STATS_TOKEN=<lange Zufallszeichenkette, z. B. aus: openssl rand -hex 24>
   # optional: Warnungen
   ALERT_WEBHOOK_URL=<Webhook von Discord, Slack, Mattermost oder Google Chat>
   ```

6. **Domain** (Reiter *Domains* → *Add Domain*): Host `oevi.kurmann.dev`,
   Path `/`, Container Port `8080`, HTTPS an, Zertifikat *Let's Encrypt*.
7. **Deploy** klicken. Unter *Deployments* läuft der Build (rund 1–2 min);
   unter *Logs* erscheint
   `Övi-Server läuft auf Port 8080 (… Monitoring an …)`.
8. **Automatisch neu deployen:** Unter *Deployments* „Autodeploy“ aktivieren
   (Push auf `main` → neuer Build).

### Prüfen

```sh
curl https://oevi.kurmann.dev/healthz
# {"status":"ok"}

curl -H "Authorization: Bearer $STATS_TOKEN" https://oevi.kurmann.dev/stats
```

`/stats` zeigt u. a. `upstreamQuotaHeaders.x-quota-remaining` (Restkontingent
laut opentransportdata.swiss), die Trefferquote des Zwischenspeichers
(`requests.ojp.hit` gegenüber `requests.ojp.miss`) und die letzten Warnungen.

### Monitoring

- **Dokploy:** Reiter *Monitoring* zeigt CPU, Speicher und Netz des
  Containers. Docker meldet den Zustand über die eingebaute
  Gesundheitsprüfung (`healthy`).
- **Warnungen:** `ALERT_WEBHOOK_URL` setzen. Der Server schickt
  `{"text": "…", "content": "…"}`; das verstehen Slack, Mattermost,
  Google Chat (`text`) und Discord (`content`). Dieselbe Warnung kommt
  höchstens einmal pro Stunde bzw. pro Tag.
- **Erreichbarkeit (optional):** Uptime Kuma (in Dokploy als Vorlage
  verfügbar) auf `https://oevi.kurmann.dev/healthz` prüfen lassen.
- **Prometheus/Grafana (optional):** `/metrics` mit
  `Authorization: Bearer <STATS_TOKEN>` abfragen.

## Alle Einstellungen

| Variable | Standard | Bedeutung |
|---|---|---|
| `OJP_API_KEY` | – (Pflicht) | Schlüssel für opentransportdata.swiss |
| `PORT` | `8080` | Port im Container |
| `STATS_TOKEN` | leer | Schützt `/stats` und `/metrics`; leer = beide aus |
| `ALERT_WEBHOOK_URL` | leer | Webhook für Warnungen |
| `ALERT_DAILY_PERCENT` | `80` | Warnschwelle für das Tageskontingent |
| `UPSTREAM_PER_MINUTE` | `45` | Höchstens so viele Anfragen/min an die Fahrplan-API |
| `UPSTREAM_PER_DAY` | `19000` | … und pro Tag (UTC) |
| `CLIENT_PER_MINUTE` | `60` | Anfragen/min je Gerät |
| `CACHE_DEPARTURES_SECONDS` | `20` | Abfahrten frisch halten |
| `CACHE_LOCATIONS_SECONDS` | `3600` | Haltestellensuche |
| `SIRI_SX_UNPLANNED_API_KEY` | leer (aus) | Token des Produkts SIRI-SX-UNPLANNED (eigener Token im API-Manager) |
| `SIRI_SX_PLANNED_API_KEY` | leer (aus) | Token des Produkts für geplante Ereignisse |
| `SIRI_SX_UNPLANNED_URL`, `SIRI_SX_PLANNED_URL` | `…/la/siri-sx-unplanned`, `…/la/siri-sx-planned` | Nur ändern, wenn der API-Manager eine andere URL zeigt (Kontingent je Feed: 2/min, 3000/Tag) |
| `SIRI_SX_INTERVAL_SECONDS` | `300` | Wie oft der Feed geholt wird |
| `CACHE_TRIPS_SECONDS` | `60` | Verbindungen (Zeit auf die Minute genau im Schlüssel) |
| `CACHE_WEATHER_SECONDS` | `900` | Wetter |
| `CACHE_STALE_SECONDS` | `600` | Notreserve |
| `CACHE_MAX_ENTRIES` | `5000` | Grösse des Zwischenspeichers |
| `MAX_BODY_BYTES` | `16384` | Grösste erlaubte Anfrage |
| `TRUST_PROXY` | `true` | Client-Adresse aus `X-Forwarded-For` (Traefik in Dokploy) |
| `OJP_ENDPOINT`, `WEATHER_ENDPOINT` | offizielle Adressen | nur für Tests |

## Entwickeln

```sh
cd server
dart pub get
dart test                                   # ohne echtes Netz
OJP_API_KEY=… STATS_TOKEN=x dart run bin/server.dart
docker build -t oevi-server .               # Image (~18 MB)
docker compose up --build                   # mit docker-compose.yml
```

Die App nutzt den Server, wenn sie mit
`--dart-define=OEVI_SERVER=https://oevi.kurmann.dev` gebaut wird (dann ohne
`OJP_API_KEY`).
