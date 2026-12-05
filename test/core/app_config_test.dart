import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/core/config/app_config.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/features/weather/application/weather_providers.dart';
import 'package:oevi/features/weather/data/open_meteo_weather_source.dart';
import 'package:ojp_client/ojp_client.dart';

void main() {
  group('AppConfig', () {
    test('ohne Key und Endpunkt kein Zugang', () {
      expect(const AppConfig(ojpApiKey: '').hasOjpAccess, isFalse);
    });

    test('mit Key oder eigenem Endpunkt (Proxy) Zugang', () {
      expect(const AppConfig(ojpApiKey: 'k').hasOjpAccess, isTrue);
      expect(
        AppConfig(
          ojpApiKey: '',
          ojpEndpoint: Uri.parse('https://proxy.example'),
        ).hasOjpAccess,
        isTrue,
      );
    });

    test('fromEnvironment ist im Test leer (kein Key im Repository)', () {
      final config = AppConfig.fromEnvironment();
      expect(config.ojpApiKey, isEmpty);
      expect(config.ojpEndpoint, isNull);
      expect(config.weatherEndpoint, isNull);
    });

    test('Övi-Server: Fahrplan und Wetter darüber, ohne Key', () {
      final config = AppConfig.fromValues(
        ojpApiKey: '',
        ojpEndpoint: '',
        server: ' https://oevi.kurmann.dev/ ',
      );
      expect(config.ojpApiKey, isEmpty);
      expect(config.hasOjpAccess, isTrue);
      expect(config.ojpEndpoint, Uri.parse('https://oevi.kurmann.dev/ojp'));
      expect(
        config.weatherEndpoint,
        Uri.parse('https://oevi.kurmann.dev/weather'),
      );
      expect(
        config.disruptionsEndpoint,
        Uri.parse('https://oevi.kurmann.dev/disruptions'),
      );
      final sub = AppConfig.fromValues(
        ojpApiKey: '',
        ojpEndpoint: '',
        server: 'https://example.ch/oevi',
      );
      expect(sub.ojpEndpoint, Uri.parse('https://example.ch/oevi/ojp'));
      // Ein ausdrücklicher Endpunkt hat Vorrang.
      final explicit = AppConfig.fromValues(
        ojpApiKey: '',
        server: 'https://oevi.kurmann.dev',
        ojpEndpoint: 'https://other.example/ojp20',
      );
      expect(explicit.ojpEndpoint, Uri.parse('https://other.example/ojp20'));
      expect(
        AppConfig.fromValues(
          ojpApiKey: 'k',
          ojpEndpoint: '',
          server: '',
        ).weatherEndpoint,
        isNull,
      );
    });
  });

  group('Provider', () {
    test('Wetter über den Övi-Server, falls konfiguriert', () {
      final container = ProviderContainer(
        overrides: [
          appConfigProvider.overrideWithValue(
            AppConfig.fromValues(
              ojpApiKey: '',
              ojpEndpoint: '',
              server: 'https://oevi.kurmann.dev',
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      final source =
          container.read(weatherSourceProvider) as OpenMeteoWeatherSource;
      expect(source.endpoint, Uri.parse('https://oevi.kurmann.dev/weather'));
      final direct = ProviderContainer();
      addTearDown(direct.dispose);
      expect(
        (direct.read(weatherSourceProvider) as OpenMeteoWeatherSource).endpoint,
        OpenMeteoWeatherSource.defaultEndpoint,
      );
    });

    test('sharedPreferencesProvider muss überschrieben werden', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(
        () => container.read(sharedPreferencesProvider),
        throwsA(anything),
      );
    });

    test('OJP-Client wird aus der Konfiguration gebaut', () {
      final container = ProviderContainer(
        overrides: [
          appConfigProvider.overrideWithValue(
            const AppConfig(ojpApiKey: 'test'),
          ),
        ],
      );
      addTearDown(container.dispose);
      expect(container.read(ojpTransportProvider), isA<HttpOjpTransport>());
      expect(container.read(ojpClientProvider('fr')).language, 'fr');
      expect(container.read(clockProvider)(), isA<DateTime>());
    });
  });
}
