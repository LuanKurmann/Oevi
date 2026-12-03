import 'package:oevi/features/nearby/domain/location.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';

/// Position nahe Zürich HB (Bahnhofplatz).
const zurichHb = GeoPoint(47.3772, 8.5402);

/// Steuerbarer Standort für Tests.
class FakeLocationSource implements LocationSource {
  new({
    this.status = LocationPermission.notDetermined,
    this.afterRequest = LocationPermission.granted,
    this.position = zurichHb,
    this.problem,
  });

  LocationPermission status;

  /// Ergebnis des Systemdialogs.
  LocationPermission afterRequest;

  GeoPoint position;

  /// Ist gesetzt, scheitert `currentPosition` damit.
  LocationProblem? problem;

  int requests = 0;
  int positions = 0;
  final List<LocationProblem> openedSettings = [];

  @override
  Future<LocationPermission> permission() async => status;

  @override
  Future<LocationPermission> requestPermission() async {
    requests++;
    return status = afterRequest;
  }

  @override
  Future<GeoPoint> currentPosition() async {
    positions++;
    if (problem case final p?) throw LocationException(p);
    return position;
  }

  @override
  Future<void> openSettings(LocationProblem problem) async =>
      openedSettings.add(problem);
}
