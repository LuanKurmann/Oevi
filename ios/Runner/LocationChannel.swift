import CoreLocation
import Flutter
import UIKit

/// Standort für „In der Nähe“: nur auf Anfrage und nur „beim Verwenden der
/// App“ (When In Use). Genauigkeit bewusst nur ~100 m, nichts wird
/// gespeichert und nichts im Hintergrund abgefragt.
///
/// Protokoll siehe `lib/features/nearby/data/platform_location_source.dart`.
final class LocationChannel: NSObject, CLLocationManagerDelegate {
  static let name = "ch.oevi/location"

  private let channel: FlutterMethodChannel
  private let manager = CLLocationManager()
  private var permissionResults: [FlutterResult] = []
  private var positionResults: [FlutterResult] = []
  private var timeout: DispatchWorkItem?

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: LocationChannel.name, binaryMessenger: messenger)
    super.init()
    manager.delegate = self
    manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "permissionStatus":
      result(status())
    case "requestPermission":
      if manager.authorizationStatus == .notDetermined {
        permissionResults.append(result)
        if permissionResults.count == 1 { manager.requestWhenInUseAuthorization() }
      } else {
        result(status())
      }
    case "isServiceEnabled":
      // Nicht auf dem Hauptthread abfragen (blockiert sonst die Oberfläche).
      DispatchQueue.global(qos: .userInitiated).async {
        let enabled = CLLocationManager.locationServicesEnabled()
        DispatchQueue.main.async { result(enabled) }
      }
    case "currentPosition":
      currentPosition(result)
    case "openAppSettings", "openLocationSettings":
      // iOS erlaubt nur den Sprung zu den Einstellungen der App.
      guard let url = URL(string: UIApplication.openSettingsURLString) else {
        result(false)
        return
      }
      UIApplication.shared.open(url)
      result(true)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func status() -> String {
    switch manager.authorizationStatus {
    case .authorizedAlways, .authorizedWhenInUse:
      return manager.accuracyAuthorization == .reducedAccuracy ? "approximate" : "granted"
    case .denied, .restricted:
      // iOS fragt kein zweites Mal: nur noch über die Einstellungen.
      return "deniedForever"
    case .notDetermined:
      return "notDetermined"
    @unknown default:
      return "notDetermined"
    }
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    guard manager.authorizationStatus != .notDetermined, !permissionResults.isEmpty else { return }
    let value = status()
    let waiting = permissionResults
    permissionResults.removeAll()
    waiting.forEach { $0(value) }
  }

  private func currentPosition(_ result: @escaping FlutterResult) {
    switch manager.authorizationStatus {
    case .authorizedAlways, .authorizedWhenInUse:
      break
    default:
      result(FlutterError(code: "permission", message: "Keine Standort-Erlaubnis", details: nil))
      return
    }
    // Eine frische Position (höchstens 2 Minuten alt) genügt.
    if let last = manager.location, -last.timestamp.timeIntervalSinceNow < 120 {
      result(map(last))
      return
    }
    positionResults.append(result)
    guard positionResults.count == 1 else { return }
    manager.requestLocation()
    let work = DispatchWorkItem { [weak self] in
      self?.finish(FlutterError(code: "timeout", message: "Kein Standort", details: nil))
    }
    timeout = work
    DispatchQueue.main.asyncAfter(deadline: .now() + 15, execute: work)
  }

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    guard let location = locations.last else { return }
    finish(map(location))
  }

  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    let code: String
    switch (error as? CLError)?.code {
    case .denied?: code = "permission"
    case .locationUnknown?: return  // iOS versucht es weiter, Zeitlimit greift.
    default: code = "unavailable"
    }
    finish(FlutterError(code: code, message: "Kein Standort", details: nil))
  }

  private func finish(_ value: Any) {
    timeout?.cancel()
    timeout = nil
    let waiting = positionResults
    positionResults.removeAll()
    waiting.forEach { $0(value) }
  }

  private func map(_ location: CLLocation) -> [String: Double] {
    [
      "latitude": location.coordinate.latitude,
      "longitude": location.coordinate.longitude,
      "accuracy": location.horizontalAccuracy,
    ]
  }
}
