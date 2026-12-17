import Foundation
import AdjustSdk
import TappNetworking
import Tapp

final class AdjustAffiliateService: AdjustServiceProtocol {
    var delegate: AnyObject?

    // The Adjust SDK drops events tracked before it is initialised, and it is only initialised
    // once Tapp has an app token. Events are held here until then.
    static let maxPendingEvents = 100

    private let lock = NSLock()
    private var initialized = false
    private var pendingEvents: [() -> Void] = []

    var isInitialized: Bool {
        lock.lock()
        defer { lock.unlock() }
        return initialized
    }

    static let shared = AdjustAffiliateService(keychainHelper: KeychainHelper.shared)

    let keychainHelper: KeychainHelperProtocol
    let adjustInterface: AdjustInterfaceProtocol

    // Initialize with appToken
    init(keychainHelper: KeychainHelperProtocol,
         adjustInterface: AdjustInterfaceProtocol = AdjustInterface()) {
        self.keychainHelper = keychainHelper
        self.adjustInterface = adjustInterface
    }

    func set(deferredLinkDelegate: DeferredLinkDelegate) {
        adjustInterface.set(deferredLinkDelegate: deferredLinkDelegate)
    }

    func initialize(environment: Environment, brandedURL: URL?, completion: VoidCompletion?) {
        let context = "Initialization (Adjust)"
        guard !isInitialized else {
            completion?(.success(()))
            return
        }

        guard let token = keychainHelper.config?.appToken else {
            let error = AffiliateServiceError.missingToken
            completion?(Result.failure(error))
            TappLog.logError(error, environment: environment, context: context)
            return
        }

        adjustInterface.initialize(appToken: token,
                                   environment: environment)

        lock.lock()
        initialized = true
        let events = pendingEvents
        pendingEvents.removeAll()
        lock.unlock()

        TappLog.logInfo(message: "Adjust SDK initialized", environment: environment, context: context)

        if !events.isEmpty {
            TappLog.logInfo(message: "Will track \(events.count) event(s) received before initialization",
                            environment: environment,
                            context: context)
            events.forEach { $0() }
        }

        completion?(.success(()))
    }

    func shouldProcess(url: URL) -> Bool {
        let value = url.param(for: AdjustURLParamKey.token.rawValue) != nil

        TappLog.logInfo(message: "Should process URL(\(url)): \(value)",
                        environment: keychainHelper.currentEnvironment,
                        context: "Should Process URL")

        return value
    }

    func handleCallback(with url: String, completion: ResolvedURLCompletion?) {
        guard let incomingURL = URL(string: url) else {
            return
        }

        adjustInterface.processDeepLink(url: incomingURL, completion: completion)
    }

    func handleEvent(eventId: String, authToken: String?) {
        guard !eventId.isEmpty else {
            return
        }

        performWhenInitialized { [adjustInterface] in
            _ = adjustInterface.trackEvent(eventID: eventId)
        }
    }

    func trackEvent(_ event: AdjustEvent) {
        performWhenInitialized { [adjustInterface] in
            _ = adjustInterface.trackEvent(event)
        }
    }

    private func performWhenInitialized(_ event: @escaping () -> Void) {
        lock.lock()
        if initialized {
            lock.unlock()
            event()
            return
        }

        if pendingEvents.count >= Self.maxPendingEvents {
            pendingEvents.removeFirst()
        }
        pendingEvents.append(event)
        lock.unlock()
    }
}

extension AdjustAffiliateService {
    // MARK: - Attribution
    func getAttribution(completion: @escaping (AdjustAttribution?) -> Void)
    {
        adjustInterface.getAttribution(completion: completion)
    }

    // MARK: - Privacy Compliance
    func gdprForgetMe() {
        adjustInterface.gdprForgetMe()
    }

    func trackThirdPartySharing(isEnabled: Bool) {
        adjustInterface.trackThirdPartySharing(isEnabled: isEnabled)
    }

    // MARK: - Monetization
    func trackAdRevenue(source: String,
                        revenue: Double,
                        currency: String) {
        adjustInterface.trackAdRevenue(source: source,
                                       revenue: revenue,
                                       currency: currency)
    }

    // MARK: - Push Token
    func setPushToken(_ token: String) {
        adjustInterface.setPushToken(token)
    }

    // MARK: - Device IDs
    func getAdid(completion: @escaping (String?) -> Void) {
        adjustInterface.getAdid(completion: completion)
    }

    func getIdfa(completion: @escaping (String?) -> Void) {
        adjustInterface.getIdfa(completion: completion)
    }

    func getIdfv(completion: @escaping (String?) -> Void) {
        adjustInterface.getIdfv(completion: completion)
    }

    func enable() {
        adjustInterface.enable()
    }
    func disable() {
        adjustInterface.disable()
    }

    func isEnabled(completion: @escaping (Bool?) -> Void) {
        adjustInterface.isEnabled(completion: completion)
    }

    func switchToOfflineMode() {
        adjustInterface.switchToOfflineMode()
    }

    func switchBackToOnlineMode() {
        adjustInterface.switchBackToOnlineMode()
    }

    func sdkVersion(completion: @escaping (String?) -> Void) {
        adjustInterface.sdkVersion(completion: completion)
    }

    func convert(universalLink: URL, with scheme: String) -> URL? {
        adjustInterface.convert(universalLink: universalLink, with: scheme)
    }

    func addGlobalCallbackParameter(_ parameter: String, key: String) {
        adjustInterface.addGlobalCallbackParameter(parameter, key: key)
    }

    func removeGlobalCallbackParameter(for key: String) {
        adjustInterface.removeGlobalCallbackParameter(for: key)
    }

    func removeGlobalCallbackParameters() {
        adjustInterface.removeGlobalCallbackParameters()
    }

    func addGlobalPartnerParameter(_ parameter: String, key: String) {
        adjustInterface.addGlobalPartnerParameter(parameter, key: key)
    }

    func removeGlobalPartnerParameter(for key: String) {
        adjustInterface.removeGlobalPartnerParameter(for: key)
    }

    func removeGlobalPartnerParameters() {
        adjustInterface.removeGlobalPartnerParameters()
    }

    func trackMeasurementConsent(_ consent: Bool) {
        adjustInterface.trackMeasurementConsent(consent)
    }
    
    func trackAppStoreSubscription(_ subscription: AdjustAppStoreSubscription) {
        adjustInterface.trackAppStoreSubscription(subscription)
    }

    func requestAppTrackingAuthorization(completionHandler: @escaping (UInt?) -> Void) {
        adjustInterface.requestAppTrackingAuthorization(completionHandler: completionHandler)
    }

    func appTrackingAuthorizationStatus() -> Int32 {
        adjustInterface.appTrackingAuthorizationStatus()
    }

    func updateSkanConversionValue(_ value: Int, coarseValue: String?, lockWindow: NSNumber?, completion: @escaping (Error?) -> Void) {
        adjustInterface.updateSkanConversionValue(value, coarseValue: coarseValue, lockWindow: lockWindow, completion: completion)
    }

    func verifyAppStorePurchase(transactionId: String,
                                productId: String,
                                completion: @escaping (AdjustPurchaseVerificationResult?) -> Void) {
        adjustInterface.verifyAppStorePurchase(transactionId: transactionId,
                                               productId: productId,
                                               completion: completion)
    }

    func verifyAndTrackAppStorePurchase(with event: AdjustEvent, completion: @escaping (AdjustPurchaseVerificationResult?) -> Void) {
        adjustInterface.verifyAndTrackAppStorePurchase(with: event, completion: completion)
    }
}
