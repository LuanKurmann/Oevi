# Wetter-Fixtures (Open-Meteo)

- `open_meteo_limit_exceeded.json`: **echte** Antwort von
  `api.open-meteo.com` (3. Dezember 2026). Die gemeinsame IP der
  Cloud-Entwicklungsumgebung hatte das Tageslimit erreicht; auf Geräten mit
  eigener IP tritt das praktisch nicht auf.
- `open_meteo_current.json`: **echte** Antwort für Bern (46.95, 7.45) vom
  4. Dezember 2026, 07:00 Uhr: Nebel (WMO 45) bei −0,2 °C. Open-Meteo
  liefert die Koordinaten des Modell-Gitterpunkts zurück, nicht die
  gesendeten.

Tests fragen nie das echte Netz.
