import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/features/departures/data/cached_departure_repository.dart';
import 'package:oevi/features/departures/domain/departure_repository.dart';
import 'package:oevi/features/settings/application/settings_controller.dart';
import 'package:oevi/features/transit/data/demo_transit_gateway.dart';
import 'package:oevi/features/transit/data/ojp_transit_gateway.dart';
import 'package:oevi/features/transit/data/shared_prefs_stores.dart';
import 'package:oevi/features/transit/domain/transit_gateway.dart';

/// Ohne Fahrplan-Zugang (kein API-Key im Build) zeigt Övi Demo-Daten.
final isDemoModeProvider = Provider<bool>(
  (ref) => !ref.watch(appConfigProvider).hasOjpAccess,
);

/// Quelle der Fahrplandaten: echte API oder Demo.
final transitGatewayProvider = Provider<TransitGateway>((ref) {
  if (ref.watch(isDemoModeProvider)) {
    return DemoTransitGateway(
      clock: ref.watch(clockProvider),
      language: ref.watch(contentLanguageProvider),
    );
  }
  return OjpTransitGateway(
    ref.watch(ojpClientProvider(ref.watch(contentLanguageProvider))),
    clock: ref.watch(clockProvider),
  );
});

/// Offline-Speicher der zuletzt geladenen Tafeln.
final departureCacheProvider = Provider<DepartureCache>(
  (ref) => SharedPrefsDepartureCache(ref.watch(sharedPreferencesProvider)),
);

/// Schonender Abfahrten-Zugang (Cache, Deduplizierung, Offline-Stand).
final departureRepositoryProvider = Provider<CachedDepartureRepository>(
  (ref) => CachedDepartureRepository(
    source: ref.watch(transitGatewayProvider),
    cache: ref.watch(departureCacheProvider),
    clock: ref.watch(clockProvider),
  ),
);
