import AdjustSdk
import Tapp
import TappNetworking

public typealias Affiliate = TappNetworking.Affiliate
public typealias AffiliateURLConfiguration = TappNetworking.AffiliateURLConfiguration
public typealias DeferredLinkDelegate = TappNetworking.DeferredLinkDelegate
public typealias EventActionMapper = TappNetworking.EventActionMapper
public typealias EventAction = TappNetworking.EventAction
public typealias EventConfig = TappNetworking.EventConfig
public typealias TappError = TappNetworking.TappError
public typealias TappConfiguration = TappNetworking.TappConfiguration
public typealias Environment = TappNetworking.Environment

@objc
public extension Tapp {
    // MARK: - Adjust Specific Features
    enum TappAdjustError: Error {
        case missingService
    }

    @objc
    static func getAdjustAttribution(completion: @escaping (AdjustAttribution?) -> Void) {
        instance.getAdjustAttribution(completion: completion)
    }

    private func getAdjustAttribution(completion: @escaping (AdjustAttribution?) -> Void) {
        guard let adjustService else {
            completion(nil)
            return
        }
        adjustService.getAttribution(completion: completion)
    }

    @objc
    static func adjustGdprForgetMe() {
        instance.adjustGdprForgetMe()
    }

    private func adjustGdprForgetMe() {
        guard let adjustService else { return }
        adjustService.gdprForgetMe()
    }

    @objc
    static func adjustTrackThirdPartySharing(isEnabled: Bool) {
        instance.adjustTrackThirdPartySharing(isEnabled: isEnabled)
    }

    private func adjustTrackThirdPartySharing(isEnabled: Bool) {
        guard let adjustService else { return }
        adjustService.trackThirdPartySharing(isEnabled: isEnabled)
    }

    @objc
    static func adjustTrackAdRevenue(source: String,
                                     revenue: Double,
                                     currency: String) {
        instance.adjustTrackAdRevenue(source: source,
                                    revenue: revenue,
                                    currency: currency)
    }

    private func adjustTrackAdRevenue(source: String,
                                     revenue: Double,
                                     currency: String) {
        guard let adjustService else { return }
        adjustService.trackAdRevenue(source: source,
                                                           revenue: revenue,
                                                           currency: currency)
    }

    @objc
    static func adjustSetPushToken(token: String) {
        instance.adjustSetPushToken(token: token)
    }

    private func adjustSetPushToken(token: String) {
        guard let adjustService else { return }
        adjustService.setPushToken(token)
    }

    @objc
    static func adjustGetAdid(completion: @escaping (String?) -> Void) {
        instance.adjustGetAdid(completion: completion)
    }

    private func adjustGetAdid(completion: @escaping (String?) -> Void) {
        guard let adjustService else {
            completion(nil)
            return
        }
        adjustService.getAdid(completion: completion)
    }

    @objc
    static func adjustGetIdfa(completion: @escaping (String?) -> Void) {
        instance.adjustGetIdfa(completion: completion)
    }

    private func adjustGetIdfa(completion: @escaping (String?) -> Void) {
        guard let adjustService else {
            completion(nil)
            return
        }
        adjustService.getIdfa(completion: completion)
    }

    @objc
    static func adjustGetIdfv(completion: @escaping (String?) -> Void) {
        instance.adjustGetIdfv(completion: completion)
    }

    private func adjustGetIdfv(completion: @escaping (String?) -> Void) {
        guard let adjustService else {
            completion(nil)
            return
        }
        adjustService.getIdfv(completion: completion)
    }

    /// Tracks an Adjust event that carries revenue, parameters or identifiers.
    /// For an event with only a token, `Tapp.handleEvent(config:)` is enough.
    @objc
    static func adjustTrackEvent(_ event: AdjustEvent) {
        instance.adjustTrackEvent(event)
    }

    private func adjustTrackEvent(_ event: AdjustEvent) {
        guard let adjustService else { return }
        adjustService.trackEvent(event)
    }

    @objc
    static func adjustEnable() {
        instance.adjustEnable()
    }

    private func adjustEnable() {
        guard let adjustService else { return }
        adjustService.enable()
    }

    @objc
    static func adjustDisable() {
        instance.adjustDisable()
    }

    private func adjustDisable() {
        guard let adjustService else { return }
        adjustService.disable()
    }

    @objc
    static func adjustIsEnabled(completion: @escaping (NSNumber) -> Void) {
        instance.adjustIsEnabled(completion: completion)
    }

    private func adjustIsEnabled(completion: @escaping (NSNumber) -> Void) {
        guard let adjustService else {
            completion(NSNumber(value: false))
            return
        }
        
        adjustService.isEnabled { result in
            if let result {
                completion(NSNumber(value: result))
            } else {
                completion(NSNumber(value: false))
            }
        }
    }

    @objc
    static func adjustSwitchToOfflineMode() {
        instance.adjustSwitchToOfflineMode()
    }

    private func adjustSwitchToOfflineMode() {
        guard let adjustService else { return }
        adjustService.switchToOfflineMode()
    }

    @objc
    static func adjustSwitchBackToOnlineMode() {
        instance.adjustSwitchBackToOnlineMode()
    }

    private func adjustSwitchBackToOnlineMode() {
        guard let adjustService else { return }
        adjustService.switchBackToOnlineMode()
    }

    @objc
    static func adjustSdkVersion(completion: @escaping (String?) -> Void) {
        instance.adjustSdkVersion(completion: completion)
    }

    private func adjustSdkVersion(completion: @escaping (String?) -> Void) {
        guard let adjustService else {
            completion(nil)
            return
        }
        adjustService.sdkVersion(completion: completion)
    }

    @objc
    static func adjustConvert(universalLink: URL, with scheme: String) -> URL? {
        instance.adjustConvert(universalLink: universalLink, with: scheme)
    }

    private func adjustConvert(universalLink: URL, with scheme: String) -> URL? {
        guard let adjustService else { return nil }
        return adjustService.convert(universalLink: universalLink, with: scheme)
    }

    @objc
    static func adjustAddGlobalCallbackParameter(_ parameter: String, key: String) {
        instance.adjustAddGlobalCallbackParameter(parameter, key: key)
    }

    private func adjustAddGlobalCallbackParameter(_ parameter: String, key: String) {
        guard let adjustService else { return }
        adjustService.addGlobalCallbackParameter(parameter, key: key)
    }

    @objc
    static func adjustRemoveGlobalCallbackParameter(for key: String) {
        instance.adjustRemoveGlobalCallbackParameter(for: key)
    }
    
    private func adjustRemoveGlobalCallbackParameter(for key: String) {
        guard let adjustService else { return }
        adjustService.removeGlobalCallbackParameter(for: key)
    }

    @objc
    static func adjustRemoveGlobalCallbackParameters() {
        instance.adjustRemoveGlobalCallbackParameters()
    }

    private func adjustRemoveGlobalCallbackParameters() {
        guard let adjustService else { return }
        adjustService.removeGlobalCallbackParameters()
    }

    @objc
    static func adjustAddGlobalPartnerParameter(_ parameter: String, key: String) {
        instance.adjustAddGlobalPartnerParameter(parameter, key: key)
    }

    private func adjustAddGlobalPartnerParameter(_ parameter: String, key: String) {
        guard let adjustService else { return }
        adjustService.addGlobalPartnerParameter(parameter, key: key)
    }

    @objc
    static func adjustRemoveGlobalPartnerParameter(for key: String) {
        instance.adjustRemoveGlobalPartnerParameter(for: key)
    }

    private func adjustRemoveGlobalPartnerParameter(for key: String) {
        guard let adjustService else { return }
        adjustService.removeGlobalPartnerParameter(for: key)
    }

    @objc
    static func adjustRemoveGlobalPartnerParameters() {
        instance.adjustRemoveGlobalPartnerParameters()
    }

    private func adjustRemoveGlobalPartnerParameters() {
        guard let adjustService else { return }
        adjustService.removeGlobalPartnerParameters()
    }

    @objc
    static func adjustTrackMeasurementConsent(_ consent: Bool) {
        instance.adjustTrackMeasurementConsent(consent)
    }

    private func adjustTrackMeasurementConsent(_ consent: Bool) {
        guard let adjustService else { return }
        adjustService.trackMeasurementConsent(consent)
    }

    @objc
    static func adjustTrackAppStoreSubscription(_ subscription: AdjustAppStoreSubscription) {
        instance.adjustTrackAppStoreSubscription(subscription)
    }

    private func adjustTrackAppStoreSubscription(_ subscription: AdjustAppStoreSubscription) {
        guard let adjustService else { return }
        adjustService.trackAppStoreSubscription(subscription)
    }

    @objc
    static func adjustRequestAppTrackingAuthorization(completionHandler: @escaping (NSNumber?) -> Void) {
        instance.adjustRequestAppTrackingAuthorization(completionHandler: completionHandler)
    }

    private func adjustRequestAppTrackingAuthorization(completionHandler: @escaping (NSNumber?) -> Void) {
        guard let adjustService else {
            completionHandler(nil)
            return
        }
        adjustService.requestAppTrackingAuthorization { value in
            if let value {
                completionHandler(NSNumber(value: value))
            } else {
                completionHandler(nil)
            }
        }
    }

    @objc
    static func adjustAppTrackingAuthorizationStatus() -> Int32 {
        instance.adjustAppTrackingAuthorizationStatus()
    }

    private func adjustAppTrackingAuthorizationStatus() -> Int32 {
        return adjustService?.appTrackingAuthorizationStatus() ?? 0
    }

    @objc
    static func adjustUpdateSkanConversionValue(_ value: Int, coarseValue: String?, lockWindow: NSNumber?, completion: @escaping (Error?) -> Void) {
        instance.adjustUpdateSkanConversionValue(value,
                                               coarseValue: coarseValue,
                                               lockWindow: lockWindow,
                                               completion: completion)
    }
    private func adjustUpdateSkanConversionValue(_ value: Int, coarseValue: String?, lockWindow: NSNumber?, completion: @escaping (Error?) -> Void) {
        guard let adjustService else {
            completion(TappAdjustError.missingService)
            return
        }
        adjustService.updateSkanConversionValue(value,
                                                coarseValue: coarseValue,
                                                lockWindow: lockWindow,
                                                completion: completion)
    }

    @objc
    static func adjustVerifyAppStorePurchase(transactionId: String,
                                             productId: String,
                                             completion: @escaping (AdjustPurchaseVerificationResult?) -> Void) {
        instance.adjustVerifyAppStorePurchase(transactionId: transactionId,
                                            productId: productId,
                                            completion: completion)
    }

    @objc
    static func adjustVerifyAppStorePurchase(_ purchase: AdjustAppStorePurchase,
                                             completion: @escaping (AdjustPurchaseVerificationResult?) -> Void) {
        adjustVerifyAppStorePurchase(transactionId: purchase.transactionId as String,
                                     productId: purchase.productId as String,
                                     completion: completion)
    }

    private func adjustVerifyAppStorePurchase(transactionId: String,
                                              productId: String,
                                              completion: @escaping (AdjustPurchaseVerificationResult?) -> Void) {
        guard let adjustService else {
            completion(nil)
            return
        }
        adjustService.verifyAppStorePurchase(transactionId: transactionId,
                                                      productId: productId,
                                                      completion: completion)
    }

    @objc
    static func adjustVerifyAndTrackAppStorePurchase(with event: AdjustEvent, completion: @escaping (AdjustPurchaseVerificationResult?) -> Void) {
        instance.adjustVerifyAndTrackAppStorePurchase(with: event, completion: completion)
    }

    private func adjustVerifyAndTrackAppStorePurchase(with event: AdjustEvent, completion: @escaping (AdjustPurchaseVerificationResult?) -> Void) {
        guard let adjustService else {
            completion(nil)
            return
        }
        adjustService.verifyAndTrackAppStorePurchase(with: event, completion: completion)
    }
}

// MARK: - Async variants
// None of these can fail, so they do not throw. The exception is
// `adjustUpdateSkanConversionValue`, which throws the error reported by StoreKit.
public extension Tapp {
    static func getAdjustAttribution() async -> AdjustAttribution? {
        await withCheckedContinuation { continuation in
            getAdjustAttribution { attribution in
                continuation.resume(returning: attribution)
            }
        }
    }

    static func adjustVerifyAndTrackAppStorePurchase(with event: AdjustEvent) async -> AdjustPurchaseVerificationResult? {
        await withCheckedContinuation { continuation in
            adjustVerifyAndTrackAppStorePurchase(with: event) { result in
                continuation.resume(returning: result)
            }
        }
    }

    static func adjustGetIdfa() async -> String? {
        await withCheckedContinuation { continuation in
            adjustGetIdfa { idfa in
                continuation.resume(returning: idfa)
            }
        }
    }

    static func adjustGetIdfv() async -> String? {
        await withCheckedContinuation { continuation in
            adjustGetIdfv { idfv in
                continuation.resume(returning: idfv)
            }
        }
    }

    static func adjustGetAdid() async -> String? {
        await withCheckedContinuation { continuation in
            adjustGetAdid { adid in
                continuation.resume(returning: adid)
            }
        }
    }

    static func adjustSdkVersion() async -> String? {
        await withCheckedContinuation { continuation in
            adjustSdkVersion { version in
                continuation.resume(returning: version)
            }
        }
    }

    static func adjustRequestAppTrackingAuthorization() async -> NSNumber? {
        await withCheckedContinuation { continuation in
            adjustRequestAppTrackingAuthorization { value in
                continuation.resume(returning: value)
            }
        }
    }

    static func adjustUpdateSkanConversionValue(_ value: Int, coarseValue: String?, lockWindow: NSNumber?) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            adjustUpdateSkanConversionValue(value, coarseValue: coarseValue, lockWindow: lockWindow) { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
    }

    static func adjustVerifyAppStorePurchase(transactionId: String,
                                             productId: String) async -> AdjustPurchaseVerificationResult? {
        await withCheckedContinuation { continuation in
            adjustVerifyAppStorePurchase(transactionId: transactionId, productId: productId) { result in
                continuation.resume(returning: result)
            }
        }
    }

    static func adjustVerifyAppStorePurchase(_ purchase: AdjustAppStorePurchase) async -> AdjustPurchaseVerificationResult? {
        await withCheckedContinuation { continuation in
            adjustVerifyAppStorePurchase(purchase) { result in
                continuation.resume(returning: result)
            }
        }
    }

    static func adjustIsEnabled() async -> NSNumber {
        await withCheckedContinuation { continuation in
            adjustIsEnabled { enabled in
                continuation.resume(returning: enabled)
            }
        }
    }
}

private extension Tapp {
    private var adjustService: AdjustServiceProtocol? {
        return AdjustAffiliateService.shared
    }
}

extension Tapp: @retroactive AffiliateServiceOverrideProtocol {
    public var overrideService: AffiliateServiceProtocol {
        let service = AdjustAffiliateService.shared

        service.set(deferredLinkDelegate: self)

        return service
    }
}
