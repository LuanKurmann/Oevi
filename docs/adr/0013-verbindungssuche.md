# ADR 0013: Verbindungssuche A → B

**Status:** angenommen

## Kontext

Bisher zeigte Övi nur Abfahrten einzelner Haltestellen. Gewünscht ist die
Suche von A nach B mit Umstiegen, Gleisen, Verspätungen, Fusswegen und
Störungen, inklusive „Mein Standort“ und Ankunftszeit.

## Entscheid

1. **OJP 2.0 `OJPTripRequest`** über den Övi-Server (ADR 0012). Der Server
   lässt die Anfrage zusätzlich durch; Frische 60 s
   (`CACHE_TRIPS_SECONDS`). Anders als bei Abfahrten zählt die Zeit im
   Schlüssel, aber nur auf die Minute genau: gleiche Suchen fallen zusammen,
   spätere nicht.
2. **`ojp_client`** baut die Anfrage (Haltestelle als `StopPlaceRef` oder
   Position, Abfahrt oder Ankunft, ohne Zwischenhalte und Strecken) und
   liest `TimedLeg`, `TransferLeg` und `ContinuousLeg`. Positionen werden
   wie bei „In der Nähe“ auf rund 100 m gerundet. Echte, gekürzte
   Antworten liegen als Fixtures bei (`real_trip_*.xml`).
3. **Eigenes Feature `journeys`** in der App: Domäne (`Journey`,
   `RideLeg`, `WalkLeg`), OJP- und Demo-Planer, Formular als Riverpod-
   Notifier (nur im Arbeitsspeicher), Ergebnisse je Anfrage als
   `FutureProvider.family`. „Mein Standort“ wird erst beim Suchen
   ermittelt, mit Erlaubnis und nur im Vordergrund.
4. **Oberfläche im Tab „Suchen“** mit Umschalter Haltestelle | Verbindung,
   Ortswahl (Suche, Standort, Favoriten, Verlauf), Zeitwahl (Abfahrt oder
   Ankunft, heute oder morgen), Karten und Detailansicht. „Spätere
   Verbindungen“ sucht ab der letzten Abfahrt neu.
5. **Als Routine speichern:** Haltestelle der ersten Fahrt (Kennung ohne
   Kante, `ch:1:sloid:90014:0:4` → `ch:1:sloid:90014`), Richtungsfilter
   aus Linie und `DirectionRef` wie bei den Abfahrten, Zeitfenster von
   10 Minuten vor bis 20 Minuten nach der Abfahrt.

## Folgen

- Verbindungen kosten Kontingent wie Abfahrten; der Server bündelt und
  begrenzt sie mit denselben Limits.
- Zwischenhalte und Karte fehlen bewusst (kleinere Antworten). Frühere
  Verbindungen und Tage nach morgen sind noch nicht wählbar.
- Ohne Server und Schlüssel liefert der Demo-Planer erfundene, aber
  plausible Verbindungen zwischen den Demo-Haltestellen.
