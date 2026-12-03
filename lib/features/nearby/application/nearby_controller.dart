import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/nearby/data/platform_location_source.dart';
import 'package:oevi/features/nearby/domain/location.dart';
import 'package:oevi/features/nearby/domain/nearby_state.dart';
import 'package:oevi/features/nearby/domain/nearby_stop.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';

/// Gerätestandort (in Tests austauschbar).
final locationSourceProvider = Provider<LocationSource>(
  (ref) => const PlatformLocationSource(),
);

/// Zustand von „In der Nähe“. Lebt nur, solange die Ansicht offen ist –
/// danach ist auch der Standort aus dem Arbeitsspeicher verschwunden.
final NotifierProvider<NearbyController, NearbyState> nearbyProvider =
    NotifierProvider.autoDispose<NearbyController, NearbyState>(
      NearbyController.new,
    );

/// Ablauf: Erlaubnis prüfen → (Einwilligung) → Standort → Haltestellen.
class NearbyController extends Notifier<NearbyState> {
  /// Erster Umkreis, in der Stadt meist genug.
  static const int radius = 1000;

  /// Zweiter Versuch auf dem Land.
  static const int wideRadius = 5000;

  /// Höchstens so viele Treffer.
  static const int maxStops = 12;

  LocationSource get _location => ref.read(locationSourceProvider);

  @override
  NearbyState build() {
    unawaited(Future.microtask(check));
    return const NearbyChecking();
  }

  /// Fragt nichts: Besteht die Erlaubnis schon, geht es direkt los, sonst
  /// erklärt Övi zuerst, wozu der Standort dient.
  Future<void> check() async {
    if (!ref.mounted) return;
    final permission = await _location.permission();
    if (!ref.mounted) return;
    if (permission.isGranted) return await _locate(permission);
    _set(
      permission == LocationPermission.deniedForever
          ? const NearbyLocationProblem(LocationProblem.permissionDeniedForever)
          : const NearbyIntro(),
    );
  }

  /// Einwilligung: zeigt den Systemdialog und sucht dann.
  Future<void> enable() async {
    if (!ref.mounted) return;
    final permission = await _location.requestPermission();
    if (!ref.mounted) return;
    if (permission.isGranted) return await _locate(permission);
    _set(
      NearbyLocationProblem(
        permission == LocationPermission.deniedForever
            ? LocationProblem.permissionDeniedForever
            : LocationProblem.permissionDenied,
      ),
    );
  }

  /// Sucht erneut (Standort und Haltestellen).
  Future<void> refresh() => check();

  /// Öffnet die Einstellungen, die zu [problem] passen.
  Future<void> openSettings(LocationProblem problem) =>
      _location.openSettings(problem);

  Future<void> _locate(LocationPermission permission) async {
    _set(const NearbyLocating());
    final GeoPoint here;
    try {
      here = await _location.currentPosition();
    } on LocationException catch (e) {
      return _set(NearbyLocationProblem(e.problem));
    }
    if (!ref.mounted) return;

    final search = ref.read(transitGatewayProvider);
    var radiusMeters = radius;
    var result = await search.stopsNear(here, radiusMeters: radiusMeters);
    if (result case Ok(value: []) when ref.mounted) {
      radiusMeters = wideRadius;
      result = await search.stopsNear(here, radiusMeters: radiusMeters);
    }
    _set(switch (result) {
      Ok(:final value) => NearbyLoaded(
        stops: rankNearby(here, value, max: maxStops),
        radiusMeters: radiusMeters,
        approximate: permission == LocationPermission.approximate,
      ),
      Err(:final failure) => NearbyFailed(failure),
    });
  }

  void _set(NearbyState next) {
    if (ref.mounted) state = next;
  }
}
