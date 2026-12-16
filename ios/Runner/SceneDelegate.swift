import Flutter
import UIKit

@objc class SceneDelegate: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let windowScene = scene as? UIWindowScene else { return }
    if let appDelegate = UIApplication.shared.delegate as? FlutterAppDelegate,
       let existingWindow = window {
      appDelegate.window = existingWindow
    }
    window?.windowScene = windowScene
  }
}
