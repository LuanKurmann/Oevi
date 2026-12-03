# ojp_client

Schlanker, reiner Dart-Client für **OJP 2.0** (Open Journey Planner) von
[opentransportdata.swiss](https://opentransportdata.swiss). Teil von Övi.

## Funktionen

| Methode | OJP-Anfrage |
|---|---|
| `searchStops(query)` | `OJPLocationInformationRequest` (Name) |
| `stopsNear(position)` | `OJPLocationInformationRequest` (Umkreis, Koordinaten werden auf ~100 m gerundet) |
| `departures(stopPlaceRef)` | `OJPStopEventRequest` (Abfahrten mit Echtzeit) |

## Beispiel

```dart
final client = OjpClient(
  transport: HttpOjpTransport(apiKey: const String.fromEnvironment('OJP_API_KEY')),
);
final stops = await client.searchStops('Bern');
final departures = await client.departures(stops.first.id);
```

## Aufbau

- `OjpTransport` – austauschbar: direkt (`HttpOjpTransport`) oder später über einen eigenen Proxy
- `OjpRequestBuilder` – erzeugt OJP-2.0-XML (escaped, UTC-Zeitstempel)
- `parseLocationResponse` / `parseStopEventResponse` – tolerante, namespace-unabhängige Parser
  (OJP-2.0- und ältere 1.0-Feldnamen, unvollständige/doppelte Einträge werden übersprungen)
- Fehler als `sealed class OjpException` (Netzwerk, Auth, Rate-Limit, HTTP, Parse, Dienst)

## Datenschutz

- Kein Logging von Anfragen, Antworten oder API-Key
- `RequestorRef` und `User-Agent` enthalten keine personenbezogenen Daten
- Koordinaten werden vor dem Senden gerundet (`coordinateDecimals`, Standard 3)

## Tests

```bash
dart test                      # alle Tests
dart test --coverage=coverage  # mit Abdeckung
```

Die Fixtures in `test/fixtures/` sind synthetisch, siehe dortige README.
