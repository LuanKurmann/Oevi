import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/oevi_world/application/scene_provider.dart';
import 'package:oevi/features/oevi_world/domain/weather.dart';
import 'package:oevi/features/oevi_world/presentation/scene_header.dart';
import 'package:oevi/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';

import '../../app/appearance_test.dart' show openAppearance;
import '../../helpers/fake_weather.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeWeatherSource weather;
  setUp(() => weather = FakeWeatherSource(weather: cloudy4));

  Map<String, Object> withFavorite([Map<String, Object> extra = const {}]) => {
    ...favoritePrefs([Favorite(stop: demoStop('Bern, Zytglogge'))]),
    ...extra,
  };

  testWidgets('echtes Wetter der ersten Lieblingshaltestelle in der Szene', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final container = await pumpOeviApp(
      tester,
      prefs: withFavorite(),
      weather: weather,
    );
    // Bern, Zytglogge (46.948, 7.448) auf ≈ 1 km gerundet.
    expect(weather.requests, [const GeoPoint(46.95, 7.45)]);
    expect(container.read(sceneProvider).weather, WeatherCondition.cloudy);
    expect(find.byType(WeatherBadge), findsOneWidget);
    expect(find.text('4°'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Wetter bei Bern, Zytglogge: Bewölkt, 4 Grad'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(RegExp(r'Bewölkt$')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('ohne Temperatur nur das Symbol', (tester) async {
    final handle = tester.ensureSemantics();
    weather.weather = (condition: WeatherCondition.snow, temperature: null);
    await pumpOeviApp(tester, prefs: withFavorite(), weather: weather);
    expect(find.byIcon(Icons.ac_unit_rounded), findsOneWidget);
    expect(find.textContaining('°'), findsNothing);
    expect(
      find.bySemanticsLabel('Wetter bei Bern, Zytglogge: Schnee'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('ohne Favoriten keine Abfrage, Wetter nach Jahreszeit', (
    tester,
  ) async {
    final container = await pumpOeviApp(tester, weather: weather);
    expect(weather.requests, isEmpty);
    expect(find.byType(WeatherBadge), findsNothing);
    expect(container.read(sceneProvider).weather, WeatherCondition.clear);
  });

  testWidgets('ausgeschaltet: keine einzige Abfrage', (tester) async {
    await pumpOeviApp(
      tester,
      prefs: withFavorite({
        SharedPrefsSettingsRepository.liveWeatherKey: false,
      }),
      weather: weather,
    );
    expect(weather.requests, isEmpty);
    expect(find.byType(WeatherBadge), findsNothing);
  });

  testWidgets('ohne Netz: Jahreszeit statt Plakette', (tester) async {
    weather.weather = null;
    final container = await pumpOeviApp(
      tester,
      prefs: withFavorite(),
      weather: weather,
      now: DateTime(2026, 12, 3, 11),
    );
    expect(weather.requests, hasLength(1));
    expect(find.byType(WeatherBadge), findsNothing);
    expect(container.read(sceneProvider).weather, WeatherCondition.snow);
  });

  testWidgets('Schalter in der Darstellung, Vorschau hat Vorrang', (
    tester,
  ) async {
    final container = await pumpOeviApp(
      tester,
      prefs: withFavorite(),
      weather: weather,
    );
    await openAppearance(tester);
    final toggle = find.widgetWithText(SwitchListTile, 'Echtes Wetter');
    await tester.scrollUntilVisible(
      toggle,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);

    container
        .read(weatherPreviewProvider.notifier)
        .select(WeatherCondition.fog);
    await settle(tester);
    expect(container.read(sceneProvider).weather, WeatherCondition.fog);
    container.read(weatherPreviewProvider.notifier).select(null);

    await tester.tap(toggle);
    await settle(tester);
    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
    expect(container.read(sceneProvider).weather, WeatherCondition.clear);
    expect(
      container
          .read(sharedPreferencesProvider)
          .getBool(SharedPrefsSettingsRepository.liveWeatherKey),
      isFalse,
    );
  });

  testWidgets('Kopfszene schaut alle 15 Minuten nach (Cache spart)', (
    tester,
  ) async {
    await pumpOeviApp(tester, prefs: withFavorite(), weather: weather);
    expect(weather.requests, hasLength(1));
    await tester.pump(SceneHeader.weatherCheck);
    await settle(tester);
    // Bericht ist jünger als eine Stunde → keine neue Abfrage.
    expect(weather.requests, hasLength(1));
    expect(find.byType(WeatherBadge), findsOneWidget);
  });

  testWidgets('Über Övi nennt die Wetterquelle', (tester) async {
    await pumpOeviApp(tester);
    await tester.tap(find.text('Mehr'));
    await settle(tester);
    await tester.tap(find.text('Über Övi'));
    await settle(tester);
    expect(find.textContaining('Open-Meteo.com (CC BY 4.0)'), findsOneWidget);
  });
}
