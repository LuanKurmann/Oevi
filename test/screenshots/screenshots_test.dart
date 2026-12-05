@Tags(['screenshot'])
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/app/router.dart';
import 'package:oevi/app/routes.dart';
import 'package:oevi/features/departures/domain/departure_filter.dart';
import 'package:oevi/features/disruptions/application/disruption_providers.dart';
import 'package:oevi/features/disruptions/presentation/disruption_card.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/journeys/application/journey_providers.dart';
import 'package:oevi/features/journeys/data/ojp_journey_planner.dart';
import 'package:oevi/features/journeys/domain/journey.dart';
import 'package:oevi/features/nearby/application/nearby_controller.dart';
import 'package:oevi/features/nearby/domain/location.dart';
import 'package:oevi/features/nearby/presentation/nearby_entry.dart';
import 'package:oevi/features/oevi_world/domain/weather.dart';
import 'package:oevi/features/onboarding/application/onboarding_controller.dart';
import 'package:oevi/features/routines/domain/routine.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';
import 'package:oevi/features/transit/data/demo_transit_gateway.dart';
import 'package:oevi/features/transit/data/ojp_transit_gateway.dart';
import 'package:oevi/features/transit/data/shared_prefs_stores.dart';
import 'package:ojp_client/ojp_client.dart';

import '../app/appearance_test.dart' show openAppearance;
import '../features/disruptions/swiss_disruptions_test.dart'
    show SwissFeed, realSwiss;
import '../helpers/fake_location.dart';
import '../helpers/fake_weather.dart';
import '../helpers/pump_app.dart';

/// Liefert echte, aufgezeichnete Antworten von opentransportdata.swiss
/// (`test/screenshots/real_data/`, 3. Dezember 2026, ca. 11:52 Uhr).
class _RecordedTransport implements OjpTransport {
  @override
  Future<String> send(String requestXml) async {
    final name = switch (requestXml) {
      final r when r.contains('OJPTripRequest') =>
        'trip_fischermaetteli_zuerich',
      final r when r.contains('GeoRestriction') => 'lir_geo_bellevue',
      final r when r.contains('OJPLocationInformationRequest') => 'lir_zuerich',
      final r when r.contains('ch:1:sloid:76193') => 'ser_zuerich_bellevue',
      final r when r.contains('ch:1:sloid:8464') => 'ser_vitznau',
      final r when r.contains('ch:1:sloid:91603') => 'ser_lugano_centro_it',
      final r when r.contains('ch:1:sloid:4300') => 'ser_biel_fr',
      final r when r.contains('ch:1:sloid:90014') => 'ser_bern_fischermaetteli',
      _ => 'ser_zuerich_hb',
    };
    return File('test/screenshots/real_data/$name.xml').readAsStringSync();
  }
}

/// Erzeugt Screenshots in Telefon-Auflösung (1080 × 2400) nach
/// `docs/screenshots/`. Läuft nicht mit den normalen Tests.
///
/// `flutter test --tags screenshot --run-skipped --update-goldens`
void main() {
  const size = Size(360, 800);
  const dpr = 3.0;

  Future<void> shot(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('../../docs/screenshots/$name.png'),
  );

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await settle(tester);
  }

  testWidgets('01 Heute', (tester) async {
    await pumpOeviApp(tester, size: size, devicePixelRatio: dpr);
    await shot('01_heute');
  });

  testWidgets('02 Heute Nacht dunkel', (tester) async {
    await pumpOeviApp(
      tester,
      size: size,
      devicePixelRatio: dpr,
      prefs: {'settings.themeMode': 'dark'},
      now: DateTime(2026, 12, 3, 23),
    );
    await shot('02_heute_nacht_dunkel');
  });

  testWidgets('03 Heute Winter', (tester) async {
    await pumpOeviApp(
      tester,
      size: size,
      devicePixelRatio: dpr,
      prefs: {'settings.accent': 'alpenglow'},
      now: DateTime(2026, 1, 20, 9),
    );
    await shot('03_heute_winter');
  });

  testWidgets('04 Suchen', (tester) async {
    await pumpOeviApp(tester, size: size, devicePixelRatio: dpr);
    await openTab(tester, 'Suchen');
    await shot('04_suchen');
  });

  testWidgets('05 Störungen', (tester) async {
    await pumpOeviApp(tester, size: size, devicePixelRatio: dpr);
    await openTab(tester, 'Störungen');
    await shot('05_stoerungen');
  });

  testWidgets('06 Mehr', (tester) async {
    await pumpOeviApp(tester, size: size, devicePixelRatio: dpr);
    await openTab(tester, 'Mehr');
    await shot('06_mehr');
  });

  testWidgets('50 Datenschutz', (tester) async {
    await pumpOeviApp(tester, size: size, devicePixelRatio: dpr);
    await openTab(tester, 'Mehr');
    await tester.tap(find.text('Datenschutz'));
    await settle(tester);
    await tester.drag(find.byType(ListView).last, const Offset(0, -2000));
    await settle(tester);
    await shot('50_datenschutz');
  });

  testWidgets('54 Verbindung: Start und Ziel wählen', (tester) async {
    await pumpOeviApp(tester, size: size, devicePixelRatio: dpr);
    await openTab(tester, 'Suchen');
    await tester.tap(find.text('Verbindung'));
    await settle(tester);
    await shot('54_verbindung_leer');
  });

  testWidgets('57 Verbindung: Ort wählen', (tester) async {
    await pumpOeviApp(
      tester,
      size: size,
      devicePixelRatio: dpr,
      prefs: favoritePrefs([
        Favorite(stop: demoStop('Bern'), label: 'Arbeit', emoji: '💼'),
        Favorite(stop: demoStop('Zürich HB')),
      ]),
    );
    await openTab(tester, 'Suchen');
    await tester.tap(find.text('Verbindung'));
    await settle(tester);
    await tester.tap(find.text('Start wählen'));
    await settle(tester);
    await shot('57_verbindung_ort_waehlen');
  });

  testWidgets('58 Verbindung: Zeit wählen (Demo)', (tester) async {
    final c = await pumpOeviApp(tester, size: size, devicePixelRatio: dpr);
    await openTab(tester, 'Suchen');
    await tester.tap(find.text('Verbindung'));
    await settle(tester);
    c.read(journeyFormProvider.notifier)
      ..setFrom(JourneyStopPlace(demoStop('Zürich HB')))
      ..setTo(JourneyStopPlace(demoStop('Bern')));
    await settle(tester);
    await tester.tap(find.text('Jetzt'));
    await settle(tester);
    await tester.tap(find.text('Ankunft'));
    await settle(tester);
    await shot('58_verbindung_zeit');
  });

  Future<void> pumpSwiss(WidgetTester tester) => pumpOeviApp(
    tester,
    size: size,
    devicePixelRatio: dpr,
    // Aufgezeichnet am 5.12.2026, ca. 20 Uhr.
    now: DateTime.utc(2026, 12, 5, 19, 10),
    overrides: [
      isDemoModeProvider.overrideWithValue(false),
      disruptionFeedProvider.overrideWithValue(SwissFeed(realSwiss)),
      transitGatewayProvider.overrideWithValue(
        DemoTransitGateway(clock: () => fixedNow, latency: Duration.zero),
      ),
    ],
  );

  testWidgets('59 Störungen mit Eintrag Ganze Schweiz', (tester) async {
    await pumpSwiss(tester);
    await openTab(tester, 'Störungen');
    await shot('59_stoerungen_ganze_schweiz_eintrag');
  });

  testWidgets('60 Ganze Schweiz (echt)', (tester) async {
    await pumpSwiss(tester);
    await openTab(tester, 'Störungen');
    await tester.tap(find.text('Ganze Schweiz'));
    await settle(tester);
    await shot('60_echt_ganze_schweiz');
  });

  testWidgets('07 Darstellung', (tester) async {
    await pumpOeviApp(tester, size: size, devicePixelRatio: dpr);
    await openAppearance(tester);
    await shot('07_darstellung');
  });

  testWidgets('08 Darstellung dunkel', (tester) async {
    await pumpOeviApp(
      tester,
      size: size,
      devicePixelRatio: dpr,
      prefs: {'settings.themeMode': 'dark', 'settings.accent': 'lavendel'},
    );
    await openAppearance(tester);
    await shot('08_darstellung_dunkel');
  });

  testWidgets('09 Wetter-Vorschau, dann Heute bei Gewitter', (tester) async {
    await pumpOeviApp(tester, size: size, devicePixelRatio: dpr);
    await openAppearance(tester);
    final storm = find.widgetWithText(ChoiceChip, 'Gewitter');
    await tester.scrollUntilVisible(
      storm,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(storm);
    await settle(tester);
    await shot('09_wetter_vorschau');

    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await openTab(tester, 'Heute');
    await shot('10_heute_gewitter');
  });

  testWidgets('11 Heute mit Favoriten', (tester) async {
    await pumpOeviApp(
      tester,
      size: size,
      devicePixelRatio: dpr,
      now: DateTime(2026, 12, 3, 7, 42),
      prefs: favoritePrefs([
        Favorite(
          stop: demoStop('Bern, Zytglogge'),
          label: 'Zuhause',
          emoji: '🏠',
        ),
        Favorite(stop: demoStop('Zürich HB'), label: 'Büro', emoji: '💼'),
        Favorite(stop: demoStop('Luzern, Bahnhofquai')),
      ]),
    );
    await shot('11_heute_favoriten');
  });

  testWidgets('12 Suche mit Treffern', (tester) async {
    await pumpOeviApp(tester, size: size, devicePixelRatio: dpr);
    await openTab(tester, 'Suchen');
    await tester.enterText(find.byType(TextField), 'zür');
    await tester.pump(const Duration(milliseconds: 400));
    await settle(tester);
    await shot('12_suche');
  });

  testWidgets('13 Abfahrtstafel', (tester) async {
    await pumpOeviApp(
      tester,
      size: size,
      devicePixelRatio: dpr,
      now: DateTime(2026, 12, 3, 7, 42),
    );
    await openTab(tester, 'Suchen');
    await tester.enterText(find.byType(TextField), 'Zürich HB');
    await tester.pump(const Duration(milliseconds: 400));
    await settle(tester);
    await tester.tap(find.widgetWithText(ListTile, 'Zürich HB'));
    await settle(tester);
    await shot('13_abfahrtstafel');
  });

  group('Pendel-Routinen', () {
    // Donnerstag, 3.12.2026, 07:22: „Zur Arbeit“ läuft (07:15–07:45).
    final now = DateTime(2026, 12, 3, 7, 22);
    final zytglogge = demoStop('Bern, Zytglogge');
    final routines = {
      SharedPrefsRoutinesRepository.key: jsonEncode([
        Routine(
          id: 'arbeit',
          stop: zytglogge,
          name: 'Zur Arbeit',
          emoji: '💼',
          startMinute: 7 * 60 + 15,
          endMinute: 7 * 60 + 45,
          filter: const DepartureFilter(directions: {'6|R', '12|H'}),
        ).toJson(),
        Routine(
          id: 'heim',
          stop: demoStop('Zürich HB'),
          name: 'Nach Hause',
          emoji: '🏠',
          startMinute: 17 * 60 + 30,
          endMinute: 18 * 60 + 15,
          filter: const DepartureFilter(modes: {TransitMode.sbahn}),
          delayThreshold: 5,
        ).toJson(),
      ]),
    };

    testWidgets('38 Heute mit laufender Routine', (tester) async {
      await pumpOeviApp(
        tester,
        size: size,
        devicePixelRatio: dpr,
        now: now,
        prefs: {
          ...routines,
          ...favoritePrefs([
            Favorite(stop: zytglogge, label: 'Zuhause', emoji: '🏠'),
          ]),
        },
      );
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -260));
      await settle(tester);
      await shot('38_heute_routine');
    });

    testWidgets('39 Routinen', (tester) async {
      // Echte Schatten statt des schwarzen Test-Rands am Knopf.
      debugDisableShadows = false;
      final c = await pumpOeviApp(
        tester,
        size: size,
        devicePixelRatio: dpr,
        now: now,
        prefs: routines,
      );
      c.read(routerProvider).go(Routes.routines);
      await settle(tester);
      await shot('39_routinen');
      debugDisableShadows = true;
    });

    testWidgets('40 Routine bearbeiten', (tester) async {
      final c = await pumpOeviApp(
        tester,
        size: size,
        devicePixelRatio: dpr,
        now: now,
        prefs: routines,
      );
      c.read(routerProvider).go(Routes.routines);
      await settle(tester);
      await tester.tap(find.text('Zur Arbeit'));
      await settle(tester);
      await shot('40_routine_bearbeiten');
    });
  });

  group('Onboarding', () {
    Future<void> start(WidgetTester tester) => pumpOeviApp(
      tester,
      size: size,
      devicePixelRatio: dpr,
      prefs: {OnboardingController.key: false},
      now: DateTime(2026, 12, 3, 9),
    );

    testWidgets('43 Willkommen', (tester) async {
      await start(tester);
      await shot('43_onboarding_willkommen');
    });

    testWidgets('44 Erste Haltestelle', (tester) async {
      await start(tester);
      await tester.tap(find.text('Weiter'));
      await settle(tester);
      await shot('44_onboarding_haltestelle');
    });

    testWidgets('45 Routinen', (tester) async {
      await start(tester);
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.text('Weiter'));
        await settle(tester);
      }
      await shot('45_onboarding_routinen');
    });
  });

  Future<void> openNearby(WidgetTester tester) async {
    await openTab(tester, 'Suchen');
    await tester.tap(find.byType(NearbyEntry));
    await settle(tester);
  }

  testWidgets('14 In der Nähe: Einwilligung', (tester) async {
    await pumpOeviApp(
      tester,
      size: size,
      devicePixelRatio: dpr,
      overrides: [
        locationSourceProvider.overrideWithValue(FakeLocationSource()),
        transitGatewayProvider.overrideWithValue(
          DemoTransitGateway(clock: () => fixedNow, latency: Duration.zero),
        ),
      ],
    );
    await openNearby(tester);
    await shot('14_in_der_naehe_einwilligung');
  });

  testWidgets('15 In der Nähe: Demo-Treffer', (tester) async {
    await pumpOeviApp(
      tester,
      size: size,
      devicePixelRatio: dpr,
      overrides: [
        locationSourceProvider.overrideWithValue(
          FakeLocationSource(
            status: LocationPermission.granted,
            position: const GeoPoint(47.3725, 8.5428),
          ),
        ),
        transitGatewayProvider.overrideWithValue(
          DemoTransitGateway(clock: () => fixedNow, latency: Duration.zero),
        ),
      ],
    );
    await openNearby(tester);
    await shot('15_in_der_naehe_demo');
  });

  group('Echtdaten (aufgezeichnet)', () {
    // Die Antworten stammen vom 3.12.2026, 11:51 Uhr (10:51 UTC). Für
    // Schweizer Zeiten im Bild mit `TZ=Europe/Zurich` erzeugen.
    final recordedNow = DateTime.utc(2026, 12, 3, 10, 51);

    Future<ProviderContainer> pumpReal(
      WidgetTester tester, {
      Map<String, Object> prefs = const {},
      DateTime? now,
    }) => pumpOeviApp(
      tester,
      size: size,
      devicePixelRatio: dpr,
      now: now ?? recordedNow,
      prefs: prefs,
      overrides: [
        isDemoModeProvider.overrideWithValue(false),
        transitGatewayProvider.overrideWithValue(
          OjpTransitGateway(OjpClient(transport: _RecordedTransport())),
        ),
        journeyPlannerProvider.overrideWithValue(
          OjpJourneyPlanner(
            OjpClient(transport: _RecordedTransport()),
            clock: () => now ?? recordedNow,
          ),
        ),
        locationSourceProvider.overrideWithValue(
          FakeLocationSource(
            status: LocationPermission.granted,
            position: const GeoPoint(47.36695, 8.54455),
          ),
        ),
      ],
    );

    Future<void> openBoard(
      WidgetTester tester,
      ProviderContainer container,
      Stop stop,
    ) async {
      await openTab(tester, 'Suchen');
      unawaited(
        container
            .read(routerProvider)
            .push(Routes.searchStop(stop), extra: stop),
      );
      await settle(tester);
    }

    group('Verbindung Fischermätteli → Zürich HB', () {
      // Aufgezeichnet am 5.12.2026, 18:45 Uhr (17:45 UTC).
      final tripNow = DateTime.utc(2026, 12, 5, 17, 45);

      Future<void> search(WidgetTester tester, ProviderContainer c) async {
        await openTab(tester, 'Suchen');
        await tester.tap(find.text('Verbindung'));
        await settle(tester);
        c.read(journeyFormProvider.notifier)
          ..setFrom(
            const JourneyStopPlace(
              Stop(
                id: 'ch:1:sloid:90014',
                name: 'Bern, Fischermätteli',
                modes: [TransitMode.tram, TransitMode.bus],
              ),
            ),
          )
          ..setTo(
            const JourneyStopPlace(
              Stop(
                id: 'ch:1:sloid:3000',
                name: 'Zürich HB',
                modes: [TransitMode.train],
              ),
            ),
          );
        await settle(tester);
      }

      testWidgets('55 Verbindungen', (tester) async {
        final c = await pumpReal(tester, now: tripNow);
        await search(tester, c);
        await shot('55_echt_verbindungen');
      });

      testWidgets('56 Verbindung im Detail', (tester) async {
        final c = await pumpReal(tester, now: tripNow);
        await search(tester, c);
        await tester.tap(find.byType(Card).at(2));
        await settle(tester);
        await shot('56_echt_verbindung_detail');
      });
    });

    group('Bern, Fischermätteli: nur Richtung Bern', () {
      // Aufgezeichnet am 5.12.2026, 11:22 Uhr (10:22 UTC).
      final fischNow = DateTime.utc(2026, 12, 5, 10, 22);
      const fisch = Stop(
        id: 'ch:1:sloid:90014',
        name: 'Bern, Fischermätteli',
        modes: [TransitMode.tram, TransitMode.bus],
      );

      Future<void> chooseBern(WidgetTester tester) async {
        await tester.tap(find.widgetWithText(FilterChip, 'Richtung'));
        await settle(tester);
        await tester.tap(find.text('Richtung Worb Dorf'));
        await settle(tester);
        await tester.tap(find.text('Richtung Bern Bahnhof'));
        await settle(tester);
      }

      testWidgets('36 Auswahl der Richtungen', (tester) async {
        final c = await pumpReal(tester, now: fischNow);
        await openBoard(tester, c, fisch);
        await chooseBern(tester);
        await shot('36_echt_fischermaetteli_richtung_waehlen');
      });

      testWidgets('42 Favorit bearbeiten mit Richtungen', (tester) async {
        await pumpReal(
          tester,
          now: fischNow,
          prefs: favoritePrefs([
            const Favorite(
              stop: fisch,
              label: 'Zuhause',
              emoji: '🏠',
              filter: DepartureFilter(directions: {'17|H', '6|H'}),
            ),
          ]),
        );
        await tester.tap(find.byTooltip('Optionen für Zuhause'));
        await settle(tester);
        await tester.tap(find.text('Bearbeiten'));
        await settle(tester);
        await shot('42_favorit_richtungen');
      });

      testWidgets('37 Tafel nur Richtung Bern', (tester) async {
        final c = await pumpReal(tester, now: fischNow);
        await openBoard(tester, c, fisch);
        await chooseBern(tester);
        await tester.tap(find.text('Fertig'));
        await settle(tester);
        await shot('37_echt_fischermaetteli_nur_richtung_bern');
      });
    });

    testWidgets('16 In der Nähe Bellevue', (tester) async {
      await pumpReal(tester);
      await openNearby(tester);
      await shot('16_echt_in_der_naehe_bellevue');
    });

    testWidgets('17 Tafel Zürich HB', (tester) async {
      final c = await pumpReal(tester);
      await openBoard(
        tester,
        c,
        const Stop(
          id: 'ch:1:sloid:3000',
          name: 'Zürich HB',
          modes: [TransitMode.train],
        ),
      );
      await shot('17_echt_tafel_zuerich_hb');
    });

    testWidgets('18 Tafel Zürich, Bellevue (dunkel)', (tester) async {
      final c = await pumpReal(tester, prefs: {'settings.themeMode': 'dark'});
      await openBoard(
        tester,
        c,
        const Stop(
          id: 'ch:1:sloid:76193',
          name: 'Zürich, Bellevue',
          modes: [TransitMode.tram, TransitMode.bus],
        ),
      );
      await shot('18_echt_tafel_bellevue_dunkel');
    });

    testWidgets('19 Tafel Vitznau (Schiff und Zahnradbahn)', (tester) async {
      final c = await pumpReal(tester);
      await openBoard(
        tester,
        c,
        const Stop(
          id: 'ch:1:sloid:8464',
          name: 'Vitznau',
          modes: [TransitMode.cogwheel, TransitMode.ship],
        ),
      );
      await shot('19_echt_tafel_vitznau');
    });
  });

  testWidgets('20 Heute mit echtem Wetter (Regen)', (tester) async {
    await pumpOeviApp(
      tester,
      size: size,
      devicePixelRatio: dpr,
      now: DateTime(2026, 12, 3, 7, 42),
      prefs: favoritePrefs([
        Favorite(
          stop: demoStop('Bern, Zytglogge'),
          label: 'Zuhause',
          emoji: '🏠',
        ),
        Favorite(stop: demoStop('Zürich HB'), label: 'Büro', emoji: '💼'),
      ]),
      weather: FakeWeatherSource(
        weather: (condition: WeatherCondition.rain, temperature: 6.6),
      ),
    );
    await shot('20_heute_echtes_wetter_regen');
  });

  testWidgets('21 Darstellung: Schalter echtes Wetter', (tester) async {
    await pumpOeviApp(tester, size: size, devicePixelRatio: dpr);
    await openAppearance(tester);
    final toggle = find.widgetWithText(SwitchListTile, 'Echtes Wetter');
    await tester.scrollUntilVisible(
      toggle,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -120));
    await settle(tester);
    await shot('21_darstellung_echtes_wetter');
  });

  group('Störungen', () {
    Map<String, Object> favorites() => favoritePrefs([
      Favorite(
        stop: demoStop('Bern, Zytglogge'),
        label: 'Zuhause',
        emoji: '🏠',
      ),
      Favorite(stop: demoStop('Zürich HB'), label: 'Büro', emoji: '💼'),
      Favorite(stop: demoStop('Luzern, Bahnhofquai')),
    ]);

    testWidgets('22 Störungen (Demo)', (tester) async {
      await pumpOeviApp(
        tester,
        size: size,
        devicePixelRatio: dpr,
        now: DateTime(2026, 12, 3, 7, 42),
        prefs: favorites(),
      );
      await openTab(tester, 'Störungen');
      await shot('22_stoerungen');
    });

    testWidgets('23 Störung im Detail (Demo)', (tester) async {
      await pumpOeviApp(
        tester,
        size: size,
        devicePixelRatio: dpr,
        now: DateTime(2026, 12, 3, 7, 42),
        prefs: favorites(),
      );
      await openTab(tester, 'Störungen');
      await tester.tap(find.byType(DisruptionCard).first);
      await settle(tester);
      await shot('23_stoerung_detail');
    });

    testWidgets('24 Abfahrtstafel mit Störung (Demo, dunkel)', (tester) async {
      final c = await pumpOeviApp(
        tester,
        size: size,
        devicePixelRatio: dpr,
        now: DateTime(2026, 12, 3, 7, 42),
        prefs: {'settings.themeMode': 'dark'},
      );
      await openTab(tester, 'Suchen');
      final stop = demoStop('Bern, Zytglogge');
      unawaited(
        c.read(routerProvider).push(Routes.searchStop(stop), extra: stop),
      );
      await settle(tester);
      await shot('24_tafel_stoerung_dunkel');
    });
  });

  group('Störungen mit Echtdaten (aufgezeichnet)', () {
    // Aufgezeichnet am 3.12.2026 um 16:17 Uhr (15:17 UTC).
    final recordedNow = DateTime.utc(2026, 12, 3, 15, 17);

    Future<void> board(
      WidgetTester tester,
      Stop stop,
      String language, {
      required String name,
      bool openDetail = false,
    }) async {
      final c = await pumpOeviApp(
        tester,
        size: size,
        devicePixelRatio: dpr,
        now: recordedNow,
        locale: Locale(language),
        prefs: {'settings.language': language},
        overrides: [
          isDemoModeProvider.overrideWithValue(false),
          transitGatewayProvider.overrideWithValue(
            OjpTransitGateway(
              OjpClient(transport: _RecordedTransport(), language: language),
              clock: () => recordedNow,
            ),
          ),
        ],
      );
      await tester.tap(find.byIcon(Icons.search_rounded).last);
      await settle(tester);
      unawaited(
        c.read(routerProvider).push(Routes.searchStop(stop), extra: stop),
      );
      await settle(tester);
      if (openDetail) {
        await tester.tap(find.byType(DisruptionCard).first);
        await settle(tester);
      }
      await shot(name);
    }

    const lugano = Stop(
      id: 'ch:1:sloid:91603',
      name: 'Lugano, Centro',
      modes: [TransitMode.bus],
    );
    const biel = Stop(
      id: 'ch:1:sloid:4300',
      name: 'Biel/Bienne',
      modes: [TransitMode.train],
    );

    testWidgets('25 Lugano, Centro (italienisch)', (tester) async {
      await board(tester, lugano, 'it', name: '25_echt_lugano_stoerungen_it');
    });

    testWidgets('26 Lugano, Centro: Detail (italienisch)', (tester) async {
      await board(
        tester,
        lugano,
        'it',
        openDetail: true,
        name: '26_echt_lugano_detail_it',
      );
    });

    testWidgets('27 Biel/Bienne: geplante Bauarbeiten (französisch)', (
      tester,
    ) async {
      await board(tester, biel, 'fr', name: '27_echt_biel_bauarbeiten_fr');
    });
  });

  testWidgets('28 Störung behoben', (tester) async {
    final bern = demoStop('Bern');
    await pumpOeviApp(
      tester,
      size: size,
      devicePixelRatio: dpr,
      now: DateTime(2026, 12, 4, 7, 42),
      prefs: {
        ...favoritePrefs([
          Favorite(stop: bern, label: 'Zuhause', emoji: '🏠'),
          Favorite(stop: demoStop('Zürich HB'), label: 'Büro', emoji: '💼'),
        ]),
        SharedPrefsDisruptionMemoryStore.key: jsonEncode({
          'seen': [
            {
              'disruption': {
                'id': 'demo:weiche',
                'title': 'Weichenstörung in Bern: S-Bahnen fallen aus.',
                'cause': 'technical',
              },
              'at': DateTime(2026, 12, 4, 7).toUtc().toIso8601String(),
              'favorites': [bern.id],
            },
          ],
          'resolved': const <Object>[],
        }),
      },
    );
    await openTab(tester, 'Störungen');
    await shot('28_stoerung_behoben');
  });
}
