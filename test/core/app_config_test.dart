import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/core/config/app_config.dart';
import 'package:oevi/core/providers.dart';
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
    });
  });

  group('Provider', () {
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
