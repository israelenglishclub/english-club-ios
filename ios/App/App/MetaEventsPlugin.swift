import Foundation
import Capacitor
import FBSDKCoreKit

@objc(MetaBridgeV3)
public class MetaBridgeV3: CAPPlugin {

    @objc public func logEvent(_ call: CAPPluginCall) {
        
        guard let name = call.getString("name") else {
            call.reject("Missing event name")
            return
        }

        let value = call.getDouble("value")
        let currency = call.getString("currency") ?? "ILS"

        DispatchQueue.main.async {

            if name == "Purchase" || name == "fb_mobile_purchase" {

                let amount = value ?? 0

                AppEvents.shared.logPurchase(
                    amount: amount,
                    currency: currency
                )

                print("🔥 EVENT SENT TO META: Purchase | value: \(amount) | currency: \(currency)")

            } else {

                if let value = value {
                    AppEvents.shared.logEvent(
                        AppEvents.Name(name),
                        valueToSum: value,
                        parameters: [.currency: currency]
                    )
                } else {
                    AppEvents.shared.logEvent(
                        AppEvents.Name(name),
                        parameters: [.currency: currency]
                    )
                }

                print("📊 EVENT SENT TO META: \(name)")
            }

            AppEvents.shared.flush()
        }

        NSLog("✅ META SENT FROM SWIFT: \(name)")
        call.resolve(["ok": true])
    }
}