import Flutter
import Foundation
import WidgetKit

/// Nimmt den Widget-Snapshot der App entgegen (Kanal `ch.oevi/widgets`, siehe
/// `lib/features/home_widgets/data/platform_widget_bridge.dart`), legt ihn in
/// der App Group ab und lässt die Widgets neu zeichnen.
///
/// Die Widget-Erweiterung liest nur diese Datei und fragt nie selbst die API.
final class WidgetChannel {
  static let name = "ch.oevi/widgets"
  static let appGroup = "group.ch.oevi.oevi"
  static let key = "snapshot"

  private let channel: FlutterMethodChannel

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: WidgetChannel.name, binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "update" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let json = call.arguments as? String else {
        result(FlutterError(code: "bad_args", message: "Snapshot fehlt", details: nil))
        return
      }
      // Ohne eingerichtete App Group (siehe ios/OeviWidgets/README.md) gibt
      // es keine Widgets: still ignorieren.
      UserDefaults(suiteName: WidgetChannel.appGroup)?.set(json, forKey: WidgetChannel.key)
      WidgetCenter.shared.reloadAllTimelines()
      result(nil)
    }
  }
}
