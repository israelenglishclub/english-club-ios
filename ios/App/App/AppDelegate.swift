import UIKit
import Capacitor
import FacebookCore
import AppTrackingTransparency
import Foundation

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        print("🚀 APPDELEGATE LOADED")

        // 1. הגדרות בסיסיות של Meta (Facebook)
        Settings.shared.isAdvertiserIDCollectionEnabled = true
        Settings.shared.isAutoLogAppEventsEnabled = true

        // 2. אתחול ה-SDK של פייסבוק
        ApplicationDelegate.shared.application(
            application,
            didFinishLaunchingWithOptions: launchOptions
        )

        // 3. רישום פלאגין עמיד (Persistent Registration)
        // אנחנו מחכים 1.5 שניות כדי לוודא שדף הלוגין או ה-Redirect לא ידרסו את הרישום
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            if let window = self.window ?? UIApplication.shared.windows.first,
               let vc = window.rootViewController as? CAPBridgeViewController,
               let bridge = vc.bridge {
                
                // יצירת מופע ידני של הפלאגין וחיבורו לגשר
                let metaPlugin = MetaBridgeV3()
                metaPlugin.bridge = bridge
                
                // רישום המופע הספציפי - הדרך הכי בטוחה לשרוד ניתובים
                bridge.registerPluginInstance(metaPlugin)
                
                print("⚡️ PERSISTENT BRIDGE READY: MetaBridgeV3 is anchored!")
            } else {
                print("❌ ERROR: Bridge not found for manual registration")
            }
        }

        print("Meta advertiserID enabled: \(Settings.shared.isAdvertiserIDCollectionEnabled)")
        print("Meta autoLog enabled: \(Settings.shared.isAutoLogAppEventsEnabled)")

        // 4. הפעלת האפליקציה ב-Meta
        AppEvents.shared.activateApp()

        // 5. בקשת הרשאת מעקב (ATT)
        if #available(iOS 14, *) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
                ATTrackingManager.requestTrackingAuthorization { status in
                    print("ATT status: \(status.rawValue)")
                }
            }
        }

        return true
    }

    // טיפול בלינקים חיצוניים - קריטי לפייסבוק ול-Capacitor
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        if ApplicationDelegate.shared.application(app, open: url, options: options) {
            return true
        }
        return CAPBridge.handleOpenUrl(url, options)
    }

    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
        return CAPBridge.handleContinueActivity(userActivity, restorationHandler)
    }
}