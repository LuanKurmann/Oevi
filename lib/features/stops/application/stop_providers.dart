import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/stops/domain/recent_stops.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/stops/domain/stop_repository.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';
import 'package:oevi/features/transit/data/shared_prefs_stores.dart';

/// Treffer der Haltestellensuche je Suchbegriff.
final FutureProviderFamily<Result<List<Stop>>, String> stopSearchProvider =
    FutureProvider.autoDispose.family<Result<List<Stop>>, String>(
      (ref, query) => ref.watch(transitGatewayProvider).searchStops(query),
    );

final recentStopsRepositoryProvider = Provider<RecentStopsRepository>(
  (ref) =>
      SharedPrefsRecentStopsRepository(ref.watch(sharedPreferencesProvider)),
);

/// Zuletzt geöffnete Haltestellen (neueste zuerst).
final recentStopsProvider = NotifierProvider<RecentStops, List<Stop>>(
  RecentStops.new,
);

class RecentStops extends Notifier<List<Stop>> {
  @override
  List<Stop> build() => ref.watch(recentStopsRepositoryProvider).load();

  Future<void> add(Stop stop) => _set(pushRecent(state, stop));

  Future<void> clear() => _set(const []);

  Future<void> _set(List<Stop> stops) {
    state = stops;
    return ref.read(recentStopsRepositoryProvider).save(stops);
  }
}
