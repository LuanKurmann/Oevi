import 'package:flutter/services.dart';

/// Übergibt den Widget-Snapshot an die Plattform (Android:
/// SharedPreferences + AppWidgetManager, iOS: App Group + WidgetCenter).
abstract interface class WidgetBridge {
  Future<void> publish(String snapshotJson);
}

/// Eigener Methodenkanal `ch.oevi/widgets` (passend zu `WidgetChannel.kt`
/// bzw. `WidgetChannel.swift`).
class PlatformWidgetBridge implements WidgetBridge {
  const new([this._channel = channel]);

  static const MethodChannel channel = MethodChannel('ch.oevi/widgets');

  final MethodChannel _channel;

  @override
  Future<void> publish(String snapshotJson) async {
    try {
      await _channel.invokeMethod<void>('update', snapshotJson);
    } on MissingPluginException {
      // Plattform ohne Widgets (Tests, Desktop): nichts zu tun.
    } on PlatformException {
      // Widgets sind Zusatz: ein Fehler darf die App nicht stören.
    }
  }
}
