import Flutter
import UIKit

@objc class SceneDelegate: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?
  private var didRegisterPlugins = false

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let windowScene = scene as? UIWindowScene else { return }

    if window == nil {
      let newWindow = UIWindow(windowScene: windowScene)
      newWindow.rootViewController = FlutterViewController(project: nil, nibName: nil, bundle: nil)
      window = newWindow
    } else {
      window?.windowScene = windowScene
    }

    if let appDelegate = UIApplication.shared.delegate as? FlutterAppDelegate,
       let existingWindow = window {
      appDelegate.window = existingWindow
    }

    if !didRegisterPlugins,
       let flutterVC = window?.rootViewController as? FlutterViewController {
      GeneratedPluginRegistrant.register(with: flutterVC)
      didRegisterPlugins = true
    }

    window?.makeKeyAndVisible()
  }
}
