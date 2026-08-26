import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  private let appIconChannelName = "app.authenticator/icon"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    if let controller = window?.rootViewController as? FlutterViewController {
      let appIconChannel = FlutterMethodChannel(
        name: appIconChannelName,
        binaryMessenger: controller.binaryMessenger
      )
      appIconChannel.setMethodCallHandler { [weak self] call, result in
        self?.handleAppIconMethodCall(call, result: result)
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func handleAppIconMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "supportsAlternateIcons":
      result(UIApplication.shared.supportsAlternateIcons)
    case "getAlternateIconName":
      result(UIApplication.shared.alternateIconName)
    case "setAlternateIconName":
      let arguments = call.arguments as? [String: Any]
      let rawIconName = arguments?["iconName"]
      let iconName = rawIconName is NSNull ? nil : rawIconName as? String
      setAlternateIconName(iconName, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func setAlternateIconName(_ iconName: String?, result: @escaping FlutterResult) {
    guard UIApplication.shared.supportsAlternateIcons else {
      if iconName == nil {
        result(nil)
        return
      }

      result(
        FlutterError(
          code: "alternate_icons_unavailable",
          message: "Alternate app icons are not configured for this build.",
          details: nil
        )
      )
      return
    }

    UIApplication.shared.setAlternateIconName(iconName) { error in
      if let error {
        result(
          FlutterError(
            code: "alternate_icon_change_failed",
            message: error.localizedDescription,
            details: nil
          )
        )
        return
      }

      result(nil)
    }
  }
}
