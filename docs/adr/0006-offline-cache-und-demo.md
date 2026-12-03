# ADR 0006: Offline-Speicher in SharedPreferences, Demo-Fahrplan ohne Key

**Status:** angenommen (Phase 1)

**Kontext:** Phase 1 braucht Favoriten, einen Suchverlauf und den letzten
bekannten Stand jeder Abfahrtstafel für unterwegs ohne Netz. Das Konzept sah
dafür Drift (SQLite) vor. Ausserdem fehlt Builds ohne API-Key jeder Zugang
zum Fahrplan, die App wäre dann nicht vorführbar.

**Entscheid:**

1. Favoriten, Suchverlauf und Tafeln liegen als versioniertes JSON in den
   SharedPreferences (`favorites.v1`, `search.recent.v1`,
   `departures.cache.v1.<id>`). Es bleiben höchstens 20 Tafeln erhalten.
   Kaputte Einträge werden übersprungen statt die App abstürzen zu lassen.
2. `CachedDepartureRepository` schont die API: Tafeln, die jünger als 30 s
   sind, kommen aus dem Arbeitsspeicher, und gleichzeitige Anfragen teilen
   sich eine Abfrage. Schlägt eine Abfrage fehl, zeigt die App den letzten
   Stand mit Zeitstempel und Hinweis und blendet bereits abgefahrene Kurse
   aus. Fehler werden nie als leere Tafel gezeigt.
3. Ohne Fahrplan-Zugang (`AppConfig.hasOjpAccess == false`) liefert
   `DemoTransitGateway` deterministische Demo-Daten für 15 Haltestellen.
   Sie ist für alle Verkehrsmittel und Sonderfälle ausgelegt, und ein
   Hinweis macht sie sichtbar.
4. Die Fachschicht hat eigene Modelle (`Stop`, `Departure`). `ojp_client`
   wird nur in `data/` übersetzt, damit `domain/` reines Dart bleibt.

**Folgen:**

- Keine Codegenerierung und keine native SQLite-Abhängigkeit.
- Bei grösseren Datenmengen (Routinen, Störungen, Widget-Snapshots in
  Phase 3/4) wird neu entschieden. Dank der Schnittstellen `DepartureCache`
  und `FavoritesRepository` lässt sich der Speicher tauschen, ohne die
  Oberfläche anzupassen.
- Demo-Haltestellen mit Präfix `demo:` funktionieren mit echtem Key nicht.
  Solche Favoriten zeigen dann einen Fehler und lassen sich entfernen.
