import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:oevi/core/config/app_config.dart';
import 'package:ojp_client/ojp_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lokaler Schlüssel-Wert-Speicher. Wird in `main` überschrieben.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'sharedPreferencesProvider muss in main() überschrieben werden',
  ),
);

/// Aktuelle Zeit – in Tests austauschbar.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Build-Konfiguration.
final appConfigProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);

/// Transport zur Fahrplan-API (direkt oder später über einen Proxy).
final ojpTransportProvider = Provider<OjpTransport>((ref) {
  final config = ref.watch(appConfigProvider);
  final transport = HttpOjpTransport(
    apiKey: config.ojpApiKey,
    endpoint: config.ojpEndpoint,
  );
  ref.onDispose(transport.close);
  return transport;
});

/// OJP-Client für Haltestellen und Abfahrten, je Sprache der Texte (vor
/// allem der Störungsmeldungen, z. B. `fr`).
final ProviderFamily<OjpClient, String> ojpClientProvider =
    Provider.family<OjpClient, String>(
      (ref, language) => OjpClient(
        transport: ref.watch(ojpTransportProvider),
        requestBuilder: OjpRequestBuilder(clock: ref.watch(clockProvider)),
        language: language,
      ),
    );
