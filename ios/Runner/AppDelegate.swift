import UIKit
import FirebaseMessaging
import FirebaseCore
import Flutter

@main
@objc class AppDelegate: FlutterAppDelegate, MessagingDelegate, FlutterImplicitEngineDelegate {

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        let result = super.application(application, didFinishLaunchingWithOptions: launchOptions)

        // ---------------------------
        // PUSH NOTIFICATIONS SETUP
        // ---------------------------
        UNUserNotificationCenter.current().delegate = self

        let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
        UNUserNotificationCenter.current().requestAuthorization(
            options: authOptions,
            completionHandler: { _, _ in }
        )

        application.registerForRemoteNotifications()

        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }
        Messaging.messaging().delegate = self

        return result
    }

    // ---------------------------
    // IMPLICIT ENGINE & CHANNELS SETUP
    // ---------------------------
    func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
        GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

        let channel = FlutterMethodChannel(
            name: "env_channel",
            binaryMessenger: engineBridge.applicationRegistrar.messenger()
        )

        channel.setMethodCallHandler { [weak self] (call, result) in
            guard let self = self else { return }
            if call.method == "isTestFlight" {
                result(self.isTestFlightBuild())
            } else {
                result(FlutterMethodNotImplemented)
            }
        }
    }


    // ---------------------------
    // DETECT TESTFLIGHT
    // ---------------------------
    func isTestFlightBuild() -> Bool {
        #if targetEnvironment(simulator)
        return false
        #endif

        guard let url = Bundle.main.appStoreReceiptURL else {
            return false
        }

        return url.lastPathComponent == "sandboxReceipt"
    }


    // ---------------------------
    // YOUR ORIGINAL METHODS
    // ---------------------------
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        print("Firebase registration token: \(String(describing: fcmToken))")

        let dataDict: [String: String] = ["token": fcmToken ?? ""]
        NotificationCenter.default.post(
            name: Notification.Name("FCMToken"),
            object: nil,
            userInfo: dataDict
        )
    }

    override func application(_ application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        Messaging.messaging().apnsToken = deviceToken
        print("Firebase registration token: \(deviceToken)")
        super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
    }
}
