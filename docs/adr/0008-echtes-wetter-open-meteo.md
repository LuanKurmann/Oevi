# ADR 0008: Echtes Wetter über Open-Meteo

**Status:** angenommen (Phase 2)

## Kontext

Die Övi-Welt kann Sonne, Wolken, Nebel, Regen, Gewitter und Schnee zeigen,
folgte bisher aber nur der Jahreszeit. Das Konzept (§4.2.10) sieht echte
Wetterdaten für die Favoriten-Haltestellen vor, abschaltbar und gecacht.

Geprüfte Quellen:

- **MeteoSchweiz OGD:** offizielle offene Daten, aber als grosse
  Gitter- bzw. CSV-Dateien (ICON-CH über STAC). Für eine App, die ein
  einziges „Wie ist das Wetter dort?“ braucht, viel zu schwer.
- **Open-Meteo:** schlichte JSON-API ohne Key, CC BY 4.0, kostenlos für
  nicht-kommerzielle Nutzung (10 000 Abfragen pro Tag und IP). Für die
  Schweiz rechnet Open-Meteo mit den MeteoSchweiz-Modellen (ICON-CH).

## Entscheid

1. **Quelle Open-Meteo**, Endpunkt `/v1/forecast` mit
   `current=weather_code,temperature_2m`. WMO-Codes werden auf die sechs
   Övi-Wetter abgebildet (`conditionFromWmo`).
2. **Ort:** die erste Lieblingshaltestelle mit Position, auf 2
   Nachkommastellen (≈ 1 km) gerundet. Nie der Gerätestandort, keine
   Haltestellen-ID. Ohne Favoriten gibt es keine Abfrage.
3. **Häufigkeit:** höchstens stündlich pro Ort (`weatherMaxAge`). Die
   Kopfszene schaut alle 15 Minuten nach, solange sie sichtbar ist und die
   App im Vordergrund läuft; der Cache beantwortet das meist selbst. Ohne
   Netz gilt ein Bericht bis 6 Stunden (`weatherStaleLimit`), danach folgt
   das Wetter wieder der Jahreszeit.
4. **Abschaltbar:** Schalter „Echtes Wetter“ unter Darstellung
   (`settings.liveWeather`, Standard an). Aus → keine einzige Abfrage.
5. **Vorrang:** Vorschau aus der Darstellung > echtes Wetter > Jahreszeit.
6. **Anzeige:** Szene im passenden Wetter und eine kleine Plakette
   („☁ 4°“) mit Screenreader-Text inkl. Haltestellenname. Wetter bleibt
   Stimmung, keine Vorhersage.
7. **Quellenangabe** (CC BY 4.0) unter „Über Övi“; Datenschutztext
   ergänzt.

## Folgen

- Neue direkte Abhängigkeit `http` (war schon über `ojp_client` da).
- Tests fragen nie das Netz: `pumpOeviApp` setzt immer eine
  `FakeWeatherSource` ein.
- In der Cloud-Entwicklungsumgebung meldete Open-Meteo „Daily API request
  limit exceeded“, weil sich dort viele Nutzer eine IP teilen. Die
  Erfolgs-Fixture ist darum nach dem dokumentierten Format erstellt (siehe
  `test/features/weather/fixtures/README.md`). Auf Geräten mit eigener IP
  ist das Limit (24 Abfragen pro Tag) kein Thema.
- Nur die erste Lieblingshaltestelle bestimmt das Wetter. Mehrere Orte
  (z. B. Zuhause und Büro) wären später möglich.
