# Wetter-Fixtures (Open-Meteo)

- `open_meteo_limit_exceeded.json`: **echte** Antwort von
  `api.open-meteo.com` (3. Dezember 2026). Die gemeinsame IP der
  Cloud-Entwicklungsumgebung hatte das Tageslimit erreicht; auf Geräten mit
  eigener IP tritt das praktisch nicht auf.
- `open_meteo_current.json`: nach dem dokumentierten Format
  (https://open-meteo.com/en/docs, `current=weather_code,temperature_2m`)
  erstellt, weil wegen des Limits keine Erfolgsantwort aufgezeichnet werden
  konnte. Sobald möglich durch eine echte Antwort ersetzen.

Tests fragen nie das echte Netz.
