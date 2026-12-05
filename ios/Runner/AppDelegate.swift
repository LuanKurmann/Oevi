import Flutter
import UIKit
import UserNotifications
import workmanager_apple

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  /// Standort für „In der Nähe“ (eigener Kanal, ohne Plugin).
  private var location: LocationChannel?
  /// Snapshot für die Startbildschirm-Widgets.
  private var widgets: WidgetChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Pendel-Routinen: Benachrichtigungen auch im Vordergrund zeigen.
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    // Hintergrundprüfung (BGAppRefreshTask, siehe Info.plist). Die Dart-
    // Instanz im Hintergrund braucht die Plugins (Speicher, Mitteilungen).
    WorkmanagerPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    WorkmanagerPlugin.registerPeriodicTask(
      withIdentifier: "ch.oevi.routineCheck",
      earliestBeginInSeconds: 900
    )
    // UIScene-App: Handler müssen hier registriert sein, bevor iOS die
    // App für eine Aufgabe startet.
    WorkmanagerPlugin.registerLaunchHandlers()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "OeviLocationChannel") {
      location = LocationChannel(messenger: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "OeviWidgetChannel") {
      widgets = WidgetChannel(messenger: registrar.messenger())
    }
  }
}
