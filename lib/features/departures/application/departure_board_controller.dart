import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/favorites/application/favorites_controller.dart';
import 'package:oevi/features/stops/application/stop_providers.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';

/// Abfahrtstafel je Haltestellen-Kennung.
///
/// Zeigt sofort den letzten bekannten Stand (falls vorhanden) und lädt im
/// Hintergrund nach. Fehler werden nie als leere Tafel dargestellt.
final AsyncNotifierProviderFamily<
  DepartureBoardController,
  Result<DepartureBoard>,
  String
>
departureBoardProvider = AsyncNotifierProvider.autoDispose
    .family<DepartureBoardController, Result<DepartureBoard>, String>(
      DepartureBoardController.new,
    );

class DepartureBoardController extends AsyncNotifier<Result<DepartureBoard>> {
  new(this.stopId);

  final String stopId;

  @override
  Future<Result<DepartureBoard>> build() async {
    final result = await ref.watch(departureRepositoryProvider).load(stopId);
    _learnModes(result);
    return result;
  }

  /// Lädt neu, ohne die bisherige Tafel auszublenden.
  Future<void> refresh({bool force = true}) async {
    final result = await ref
        .read(departureRepositoryProvider)
        .load(stopId, force: force);
    if (!ref.mounted) return;
    state = AsyncData(result);
    _learnModes(result);
  }

  /// Die Abfahrten kennen die Verkehrsmittel genauer als die
  /// Haltestellensuche (z. B. Zahnradbahn statt Luftseilbahn): Favoriten
  /// und Suchverlauf übernehmen sie.
  void _learnModes(Result<DepartureBoard> result) {
    if (result case Ok(:final value) when !value.isStale) {
      final seen = [for (final d in value.departures) d.mode];
      if (seen.isEmpty || !ref.mounted) return;
      // Nach dem Aufbau, nicht währenddessen andere Provider ändern.
      unawaited(
        Future.microtask(() async {
          if (!ref.mounted) return;
          await ref.read(favoritesProvider.notifier).learnModes(stopId, seen);
          if (!ref.mounted) return;
          await ref.read(recentStopsProvider.notifier).learnModes(stopId, seen);
        }),
      );
    }
  }
}
