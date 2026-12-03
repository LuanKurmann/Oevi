import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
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
  Future<Result<DepartureBoard>> build() =>
      ref.watch(departureRepositoryProvider).load(stopId);

  /// Lädt neu, ohne die bisherige Tafel auszublenden.
  Future<void> refresh({bool force = true}) async {
    final result = await ref
        .read(departureRepositoryProvider)
        .load(stopId, force: force);
    if (ref.mounted) state = AsyncData(result);
  }
}
