import 'package:flutter/services.dart';
import 'package:oevi/features/nearby/domain/location.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';

/// Standort über einen eigenen, schlanken Plattformkanal
/// (Android: `LocationManager`, iOS: `CLLocationManager`).
///
/// Bewusst ohne Plugin: `geolocator` & Co. binden auf Android die
/// proprietären Google Play Services ein (siehe ADR 0007).
class PlatformLocationSource implements LocationSource {
  const new([this._channel = channel]);

  /// Name und Protokoll müssen zu `LocationChannel.kt` bzw.
  /// `LocationChannel.swift` passen.
  static const MethodChannel channel = MethodChannel('ch.oevi/location');

  final MethodChannel _channel;

  @override
  Future<LocationPermission> permission() => _permission('permissionStatus');

  @override
  Future<LocationPermission> requestPermission() =>
      _permission('requestPermission');

  Future<LocationPermission> _permission(String method) async {
    try {
      return LocationPermission.fromName(
        await _channel.invokeMethod<String>(method),
      );
    } on MissingPluginException {
      // Plattform ohne Standort (Tests, Desktop) → wie „noch nie gefragt“.
      return LocationPermission.notDetermined;
    } on PlatformException {
      return LocationPermission.notDetermined;
    }
  }

  @override
  Future<GeoPoint> currentPosition() async {
    try {
      final enabled = await _channel.invokeMethod<bool>('isServiceEnabled');
      if (enabled != true) {
        throw const LocationException(LocationProblem.serviceDisabled);
      }
      final map = await _channel.invokeMapMethod<String, Object?>(
        'currentPosition',
      );
      final lat = map?['latitude'];
      final lon = map?['longitude'];
      if (lat is! num || lon is! num) {
        throw const LocationException(LocationProblem.unavailable);
      }
      return GeoPoint(lat.toDouble(), lon.toDouble());
    } on MissingPluginException {
      throw const LocationException(LocationProblem.unavailable);
    } on PlatformException catch (e) {
      throw LocationException(switch (e.code) {
        'permission' => LocationProblem.permissionDenied,
        'service' => LocationProblem.serviceDisabled,
        'timeout' => LocationProblem.timeout,
        _ => LocationProblem.unavailable,
      });
    }
  }

  @override
  Future<void> openSettings(LocationProblem problem) async {
    try {
      await _channel.invokeMethod<bool>(
        problem == LocationProblem.serviceDisabled
            ? 'openLocationSettings'
            : 'openAppSettings',
      );
    } on MissingPluginException {
      // Nichts zu öffnen.
    } on PlatformException {
      // Nichts zu öffnen.
    }
  }
}
