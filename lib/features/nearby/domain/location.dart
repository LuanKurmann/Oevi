import 'package:oevi/features/stops/domain/geo_point.dart';

/// Stand der Standort-Erlaubnis.
enum LocationPermission {
  /// Noch nie gefragt (oder wieder fragbar).
  notDetermined,

  /// Abgelehnt, erneutes Fragen möglich (Android).
  denied,

  /// Dauerhaft abgelehnt oder eingeschränkt → nur in den Einstellungen
  /// änderbar.
  deniedForever,

  /// Erlaubt, aber nur ungefähr (Android „ungefähr“, iOS „Genauer Standort“
  /// aus).
  approximate,

  /// Erlaubt (genau).
  granted;

  /// Darf Övi den Standort abfragen?
  bool get isGranted => this == granted || this == approximate;

  /// Liest den Wert des Plattformkanals, unbekannt → [notDetermined].
  static LocationPermission fromName(String? name) =>
      values.firstWhere((p) => p.name == name, orElse: () => notDetermined);
}

/// Warum kein Standort ermittelt werden konnte.
enum LocationProblem {
  /// Erlaubnis fehlt.
  permissionDenied,

  /// Erlaubnis dauerhaft verweigert.
  permissionDeniedForever,

  /// Standortdienste des Geräts sind ausgeschaltet.
  serviceDisabled,

  /// Keine Position innert nützlicher Frist.
  timeout,

  /// Sonst nicht verfügbar (z. B. keine Ortungsquelle).
  unavailable,
}

/// Fehler beim Ermitteln des Standorts.
final class LocationException implements Exception {
  const new(this.problem);

  final LocationProblem problem;

  @override
  String toString() => 'LocationException(${problem.name})';
}

/// Zugriff auf den Gerätestandort – nur auf ausdrücklichen Wunsch und nur,
/// solange Övi im Vordergrund ist („while in use“). Nichts wird gespeichert.
abstract interface class LocationSource {
  /// Aktueller Stand der Erlaubnis, ohne zu fragen.
  Future<LocationPermission> permission();

  /// Fragt nach der Erlaubnis (Systemdialog), falls das noch möglich ist.
  Future<LocationPermission> requestPermission();

  /// Aktuelle Position. Wirft [LocationException].
  Future<GeoPoint> currentPosition();

  /// Öffnet die passenden Einstellungen (App oder Standortdienste).
  Future<void> openSettings(LocationProblem problem);
}
