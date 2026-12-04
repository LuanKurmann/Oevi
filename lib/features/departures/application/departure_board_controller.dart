import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/favorites/application/favorites_controller.dart';
import 'package:oevi/features/home_widgets/application/widget_sync.dart';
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

  /// Nach einer frisch geladenen Tafel: Favoriten und Suchverlauf
  /// übernehmen die genaueren Verkehrsmittel der Abfahrten (z. B.
  /// Zahnradbahn statt Luftseilbahn), und die Homescreen-Widgets bekommen
  /// die neuen Zeiten (gedrosselt).
  void _learnModes(Result<DepartureBoard> result) {
    if (result case Ok(:final value) when !value.isStale) {
      final seen = [for (final d in value.departures) d.mode];
      // Nach dem Aufbau, nicht währenddessen andere Provider ändern.
      unawaited(
        Future.microtask(() async {
          if (!ref.mounted) return;
          if (seen.isNotEmpty) {
            await ref.read(favoritesProvider.notifier).learnModes(stopId, seen);
            if (!ref.mounted) return;
            await ref
                .read(recentStopsProvider.notifier)
                .learnModes(stopId, seen);
            if (!ref.mounted) return;
          }
          await ref.read(widgetSyncProvider.notifier).schedule();
        }),
      );
    }
  }
}
