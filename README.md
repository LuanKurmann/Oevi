# Övi 🚋

Övi ist eine schlanke, verspielte und datenschutzfreundliche ÖV-Begleiter-App für die Schweiz (iOS + Android).

- ⏱️ Echtzeit-Abfahrten und Favoriten
- 📱 Homescreen- und Sperrbildschirm-Widgets
- ⚠️ Störungsmeldungen für deine Linien
- 🔔 Lokale Hinweise für deine Pendel-Routinen
- 🔒 Kein Konto, kein Tracking, keine Werbung

> Status: MVP komplett (Phasen 0–4): Abfahrten mit Richtungsfilter, Övi-Welt mit echtem Wetter, In der Nähe, Störungen, Pendel-Routinen mit Benachrichtigungen, drei Startbildschirm-Widgets, Onboarding, eigener Server, Verbindungssuche A → B, App-Icon sowie Datenschutzerklärung und Impressum (oevi.kurmann.dev/datenschutz). Als Nächstes: Release-Vorbereitung. Details stehen in [docs/KONZEPT.md](docs/KONZEPT.md), das Design in [design/](design/README.md) (animierte Vorschau: `design/preview.html`).

Datenquelle: [opentransportdata.swiss](https://opentransportdata.swiss), Wetter von [Open-Meteo](https://open-meteo.com). Beide laufen über den kleinen [Övi-Server](server/README.md) (Docker, Dokploy), damit kein Schlüssel in der App steckt.
Övi ist keine offizielle App eines Transportunternehmens.

## Screenshots

![Övi fährt durch die Övi-Welt](docs/screenshots/oevi_welt_sommer.gif)

<p>
  <img src="docs/screenshots/oevi_welt_regen.gif" width="290" alt="Övi-Welt bei Regen">
  <img src="docs/screenshots/oevi_welt_gewitter.gif" width="290" alt="Övi-Welt bei Gewitter">
  <img src="docs/screenshots/oevi_welt_nebel.gif" width="290" alt="Övi-Welt bei Nebel">
  <img src="docs/screenshots/oevi_welt_winter.gif" width="290" alt="Övi-Welt im Winter mit Schnee">
</p>

<p>
  <img src="docs/screenshots/29_widget_mittel.png" width="300" alt="Startbildschirm-Widget mit Abfahrten, Störung und Countdown">
  <img src="docs/screenshots/30_widget_mittel_dunkel.png" width="300" alt="Startbildschirm-Widget im Dunkelmodus">
  <img src="docs/screenshots/32_widget_klein.png" width="160" alt="Kleines Widget">
  <img src="docs/screenshots/46_widget_pendeln.png" width="160" alt="Pendel-Widget mit Ampel und Countdown">
  <img src="docs/screenshots/48_widget_stoerungen.png" width="220" alt="Störungs-Widget">
</p>

<p>
  <img src="docs/screenshots/11_heute_favoriten.png" width="200" alt="Heute mit Favoriten">
  <img src="docs/screenshots/12_suche.png" width="200" alt="Haltestellensuche">
  <img src="docs/screenshots/13_abfahrtstafel.png" width="200" alt="Abfahrtstafel">
  <img src="docs/screenshots/16_echt_in_der_naehe_bellevue.png" width="200" alt="In der Nähe mit Radar (echte Daten)">
  <img src="docs/screenshots/17_echt_tafel_zuerich_hb.png" width="200" alt="Abfahrtstafel Zürich HB (echte Daten)">
  <img src="docs/screenshots/19_echt_tafel_vitznau.png" width="200" alt="Schiff und Zahnradbahn in Vitznau (echte Daten)">
  <img src="docs/screenshots/20_heute_echtes_wetter_regen.png" width="200" alt="Heute mit echtem Wetter (Regen)">
  <img src="docs/screenshots/22_stoerungen.png" width="200" alt="Störungen der Lieblingshaltestellen">
  <img src="docs/screenshots/25_echt_lugano_stoerungen_it.png" width="200" alt="Abfahrtstafel Lugano mit echten Störungsmeldungen (italienisch)">
  <img src="docs/screenshots/28_stoerung_behoben.png" width="200" alt="Störung behoben">
  <img src="docs/screenshots/36_echt_fischermaetteli_richtung_waehlen.png" width="200" alt="Richtung wählen: Bus 17 und Tram 6 Richtung Bern (echte Daten)">
  <img src="docs/screenshots/37_echt_fischermaetteli_nur_richtung_bern.png" width="200" alt="Tafel Fischermätteli nur Richtung Bern (echte Daten)">
  <img src="docs/screenshots/43_onboarding_willkommen.png" width="200" alt="Onboarding: Hoi, ich bin Övi">
  <img src="docs/screenshots/38_heute_routine.png" width="200" alt="Heute mit laufender Pendel-Routine und Ampel">
  <img src="docs/screenshots/39_routinen.png" width="200" alt="Pendel-Routinen">
  <img src="docs/screenshots/40_routine_bearbeiten.png" width="200" alt="Routine bearbeiten: Tage, Zeitfenster, Richtungen, Benachrichtigungen">
  <img src="docs/screenshots/02_heute_nacht_dunkel.png" width="200" alt="Heute, Nacht, dunkel">
  <img src="docs/screenshots/07_darstellung.png" width="200" alt="Darstellung">
</p>

## Entwicklung

Siehe [docs/ENTWICKLUNG.md](docs/ENTWICKLUNG.md).

```bash
flutter pub get
flutter test
flutter run --dart-define-from-file=config/dev.local.json
```

## Lizenz

[GPL-3.0](LICENSE)
