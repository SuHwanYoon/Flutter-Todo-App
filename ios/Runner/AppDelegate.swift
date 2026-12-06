import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterPluginRegistrant {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // UISceneDelegate 전환에 맞춰 FlutterViewController 생성 시 플러그인과 채널을 등록합니다.
    self.pluginRegistrant = self

    // 알림 센터에 표시 허용
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func register(with registry: FlutterPluginRegistry) {
    GeneratedPluginRegistrant.register(with: registry)

    if let registrar = registry.registrar(forPlugin: "BadgeChannel") {
      let badgeChannel = FlutterMethodChannel(
        name: "com.flutter_todo_app/badge",
        binaryMessenger: registrar.messenger()
      )
      badgeChannel.setMethodCallHandler { call, result in
        let center = UNUserNotificationCenter.current()
        switch call.method {
        case "syncBadgeWithDeliveredNotifications":
          center.getDeliveredNotifications { notifications in
            let count = notifications.count
            DispatchQueue.main.async {
              Self.setAppBadgeCount(count, center: center)
              result(count)
            }
          }
        case "clearAllDeliveredAndResetBadge":
          center.removeAllDeliveredNotifications()
          DispatchQueue.main.async {
            Self.setAppBadgeCount(0, center: center)
            result(nil)
          }
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }

  private static func setAppBadgeCount(_ count: Int, center: UNUserNotificationCenter) {
    if #available(iOS 16.0, *) {
      center.setBadgeCount(count) { _ in }
    } else {
      UIApplication.shared.applicationIconBadgeNumber = count
    }
  }
}
