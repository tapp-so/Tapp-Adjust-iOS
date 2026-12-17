import Foundation
import Tapp
import TappNetworking
@testable import TappAdjust

final class AdjustInterfaceMock: AdjustInterfaceProtocol {
    /// Every call that reaches the Adjust SDK, in order.
    var calls: [String] = []

    weak var deferredLinkDelegate: DeferredLinkDelegate?
    func set(deferredLinkDelegate: DeferredLinkDelegate) {
        self.deferredLinkDelegate = deferredLinkDelegate
    }

    var initializeAppToken: String?
    var initializeEnvironment: TappNetworking.Environment?
    func initialize(appToken: String, environment: TappNetworking.Environment) {
        initializeAppToken = appToken
        initializeEnvironment = environment
        calls.append("initialize")
    }

    func processDeepLink(url: URL, completion: ResolvedURLCompletion?) {}

    func trackEvent(eventID: String) -> Bool {
        calls.append("trackEvent:\(eventID)")
        return true
    }

    func trackEvent(_ event: AdjustEvent) -> Bool {
        calls.append("trackAdjustEvent:\(event.eventToken)")
        return true
    }

    func getAttribution(completion: @escaping (AdjustAttribution?) -> Void) { completion(nil) }
    func gdprForgetMe() {}
    func trackThirdPartySharing(isEnabled: Bool) {}
    func trackAdRevenue(source: String, revenue: Double, currency: String) {}
    func setPushToken(_ token: String) {}
    func getAdid(completion: @escaping (String?) -> Void) { completion(nil) }
    func getIdfa(completion: @escaping (String?) -> Void) { completion(nil) }
    func getIdfv(completion: @escaping (String?) -> Void) { completion("idfv123") }
    func enable() {}
    func disable() {}
    func isEnabled(completion: @escaping (Bool?) -> Void) { completion(nil) }
    func switchToOfflineMode() {}
    func switchBackToOnlineMode() {}
    func sdkVersion(completion: @escaping (String?) -> Void) { completion(nil) }
    func convert(universalLink: URL, with scheme: String) -> URL? { nil }
    func addGlobalCallbackParameter(_ parameter: String, key: String) {}
    func removeGlobalCallbackParameter(for key: String) {}
    func removeGlobalCallbackParameters() {}
    func addGlobalPartnerParameter(_ parameter: String, key: String) {}
    func removeGlobalPartnerParameter(for key: String) {}
    func removeGlobalPartnerParameters() {}
    func trackMeasurementConsent(_ consent: Bool) {}
    func trackAppStoreSubscription(_ subscription: AdjustAppStoreSubscription) {}
    func requestAppTrackingAuthorization(completionHandler: @escaping (UInt?) -> Void) { completionHandler(nil) }
    func appTrackingAuthorizationStatus() -> Int32 { 0 }
    func updateSkanConversionValue(_ value: Int, coarseValue: String?, lockWindow: NSNumber?, completion: @escaping (Error?) -> Void) { completion(nil) }
    func verifyAppStorePurchase(transactionId: String, productId: String, completion: @escaping (AdjustPurchaseVerificationResult?) -> Void) { completion(nil) }
    func verifyAndTrackAppStorePurchase(with event: AdjustEvent, completion: @escaping (AdjustPurchaseVerificationResult?) -> Void) { completion(nil) }
}
