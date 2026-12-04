import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/stops/domain/mode_refinement.dart';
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

  /// Ergänzt die Verkehrsmittel einer gemerkten Haltestelle mit denen aus
  /// ihren Abfahrten (siehe `refineModes`).
  Future<void> learnModes(String stopId, Iterable<TransitMode> seen) async {
    final index = state.indexWhere((s) => s.id == stopId);
    if (index < 0) return;
    final stop = state[index];
    final modes = refineModes(stop.modes, seen);
    if (listEquals(modes, stop.modes)) return;
    await _set([...state]..[index] = withModes(stop, modes));
  }

  Future<void> _set(List<Stop> stops) {
    state = stops;
    return ref.read(recentStopsRepositoryProvider).save(stops);
  }
}
