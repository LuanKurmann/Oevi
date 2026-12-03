# Övi 🚋

Övi ist eine schlanke, verspielte und datenschutzfreundliche ÖV-Begleiter-App für die Schweiz (iOS + Android).

- ⏱️ Echtzeit-Abfahrten und Favoriten
- 📱 Homescreen- und Sperrbildschirm-Widgets
- ⚠️ Störungsmeldungen für deine Linien
- 🔔 Lokale Hinweise für deine Pendel-Routinen
- 🔒 Kein Konto, kein Tracking, keine Werbung

> Status: Phase 0 (Fundament) abgeschlossen: App-Gerüst mit Theme, Einstellungen und Övi-Welt, OJP-Client, CI. Details stehen in [docs/KONZEPT.md](docs/KONZEPT.md), das Design in [design/](design/README.md) (animierte Vorschau: `design/preview.html`).

Datenquelle: [opentransportdata.swiss](https://opentransportdata.swiss).
Övi ist keine offizielle App eines Transportunternehmens.

## Entwicklung

Siehe [docs/ENTWICKLUNG.md](docs/ENTWICKLUNG.md).

```bash
flutter pub get
flutter test
flutter run --dart-define-from-file=config/dev.local.json
```

## Lizenz

[GPL-3.0](LICENSE)
