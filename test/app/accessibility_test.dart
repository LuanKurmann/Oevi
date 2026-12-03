import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';

import 'package:oevi/features/nearby/application/nearby_controller.dart';
import 'package:oevi/features/nearby/domain/location.dart';
import 'package:oevi/features/nearby/presentation/nearby_entry.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';
import 'package:oevi/features/transit/data/demo_transit_gateway.dart';

import '../helpers/fake_location.dart';
import '../helpers/fake_weather.dart';
import '../helpers/pump_app.dart';
import 'appearance_test.dart' show openAppearance;

/// Automatische Prüfungen nach Flutter-Richtlinien (WCAG 2.2 AA als Ziel).
void main() {
  Future<void> expectGuidelines(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  }

  testWidgets('Heute erfüllt die Richtlinien', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpOeviApp(tester);
    await expectGuidelines(tester);
    handle.dispose();
  });

  testWidgets('Heute erfüllt die Richtlinien im Dunkelmodus', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpOeviApp(tester, prefs: {'settings.themeMode': 'dark'});
    await expectGuidelines(tester);
    handle.dispose();
  });

  testWidgets('Heute mit echtem Wetter erfüllt die Richtlinien', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpOeviApp(
      tester,
      prefs: favoritePrefs([Favorite(stop: demoStop('Bern'))]),
      weather: FakeWeatherSource(weather: cloudy4),
    );
    await expectGuidelines(tester);
    handle.dispose();
  });

  for (final dark in [false, true]) {
    testWidgets(
      'Störungen und Detailblatt erfüllen die Richtlinien${dark ? ' (dunkel)' : ''}',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pumpOeviApp(
          tester,
          prefs: {
            ...favoritePrefs([
              Favorite(stop: demoStop('Bern, Zytglogge')),
              Favorite(stop: demoStop('Zürich HB')),
            ]),
            if (dark) 'settings.themeMode': 'dark',
          },
        );
        // Heute mit Störungshinweis auf der Karte.
        await expectGuidelines(tester);
        await tester.tap(find.text('Störungen').last);
        await settle(tester);
        await expectGuidelines(tester);
        await tester.tap(find.bySemanticsLabel(RegExp('^Veranstaltung')));
        await settle(tester);
        await expectGuidelines(tester);
        handle.dispose();
      },
    );
  }

  testWidgets('Darstellung erfüllt die Richtlinien', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpOeviApp(tester);
    await openAppearance(tester);
    await expectGuidelines(tester);
    handle.dispose();
  });

  Future<void> openNearby(
    WidgetTester tester, {
    LocationPermission status = LocationPermission.notDetermined,
    double textScale = 1,
    Map<String, Object> prefs = const {},
  }) async {
    await pumpOeviApp(
      tester,
      textScale: textScale,
      prefs: prefs,
      overrides: [
        locationSourceProvider.overrideWithValue(
          FakeLocationSource(status: status),
        ),
        transitGatewayProvider.overrideWithValue(
          DemoTransitGateway(clock: () => fixedNow, latency: Duration.zero),
        ),
      ],
    );
    await tester.tap(find.text('Suchen'));
    await settle(tester);
    await tester.tap(find.byType(NearbyEntry));
    await settle(tester);
  }

  testWidgets('In der Nähe erfüllt die Richtlinien (Einwilligung)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await openNearby(tester);
    await expectGuidelines(tester);
    handle.dispose();
  });

  testWidgets('In der Nähe erfüllt die Richtlinien (Treffer, dunkel)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await openNearby(
      tester,
      status: LocationPermission.granted,
      prefs: {'settings.themeMode': 'dark'},
    );
    await expectGuidelines(tester);
    expect(
      find.bySemanticsLabel(RegExp('^Zürich HB, 90 m entfernt')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Radar: 1 Haltestelle in der Nähe'),
      findsOneWidget,
    );
    handle.dispose();
  });

  for (final scale in [1.5, 2.0]) {
    testWidgets('In der Nähe ohne Überlauf bei ${scale * 100}%', (
      tester,
    ) async {
      await openNearby(tester, textScale: scale);
      expect(tester.takeException(), isNull);
    });
  }

  for (final scale in [1.5, 2.0]) {
    testWidgets('kein Überlauf bei Textgrösse ${scale * 100}%', (tester) async {
      await pumpOeviApp(tester, textScale: scale, size: const Size(360, 740));
      expect(tester.takeException(), isNull);
      await openAppearance(tester);
      expect(tester.takeException(), isNull);
    });
  }
}
