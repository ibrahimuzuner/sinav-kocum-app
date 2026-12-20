import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Uygulama açıkken (ön planda) gelen bildirimlerin iOS'ta görünmesi için
    // bildirim merkezinin temsilcisi FlutterAppDelegate olmalı. Bu satır olmadan
    // "Bildirimi Test Et" gibi anlık bildirimler iOS'ta hiç görünmez.
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
