import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Lets flutter_local_notifications receive reminder taps and show reminders in the foreground.
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    excludeRecitationsFromBackup()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Recitations can be downloaded again, so Apple's data-storage guidelines want them out of iCloud
  /// backups. The folder must match `AudioStorage` in lib/features/audio/data/recitation_source.dart.
  private func excludeRecitationsFromBackup() {
    let files = FileManager.default
    guard let documents = files.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
    var folder = documents.appendingPathComponent("recitations", isDirectory: true)
    try? files.createDirectory(at: folder, withIntermediateDirectories: true)
    var values = URLResourceValues()
    values.isExcludedFromBackup = true
    try? folder.setResourceValues(values)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
