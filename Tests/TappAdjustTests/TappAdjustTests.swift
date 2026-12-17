import Foundation
import Testing
import Tapp
import TappNetworking
@testable import TappAdjust

private func makeService(appToken: String? = "adjustAppToken") -> (AdjustAffiliateService, AdjustInterfaceMock) {
    let keychainHelper = KeychainHelperMock()
    let config = TappConfiguration(authToken: "authToken123",
                                   env: .sandbox,
                                   tappToken: "tappToken123",
                                   affiliate: .adjust,
                                   bundleID: "bundleID123")
    if let appToken {
        config.set(appToken: appToken)
    }
    keychainHelper.configObject = config

    let interface = AdjustInterfaceMock()
    return (AdjustAffiliateService(keychainHelper: keychainHelper, adjustInterface: interface), interface)
}

@Test func initializeUsesTheStoredAppToken() {
    let (service, interface) = makeService()

    var succeeded = false
    service.initialize(environment: .production, brandedURL: nil) { result in
        if case .success = result { succeeded = true }
    }

    #expect(succeeded)
    #expect(service.isInitialized)
    #expect(interface.initializeAppToken == "adjustAppToken")
    #expect(interface.initializeEnvironment == .production)
}

@Test func initializeFailsWithoutAnAppToken() {
    let (service, interface) = makeService(appToken: nil)

    var failed = false
    service.initialize(environment: .sandbox, brandedURL: nil) { result in
        if case .failure = result { failed = true }
    }

    #expect(failed)
    #expect(!service.isInitialized)
    #expect(interface.calls.isEmpty)
}

@Test func initializeRunsOnlyOnce() {
    let (service, interface) = makeService()

    service.initialize(environment: .sandbox, brandedURL: nil, completion: nil)
    service.initialize(environment: .sandbox, brandedURL: nil, completion: nil)

    #expect(interface.calls == ["initialize"])
}

@Test func eventsTrackedBeforeInitializationAreSentAfterIt() {
    let (service, interface) = makeService()

    service.handleEvent(eventId: "first", authToken: nil)
    service.trackEvent(AdjustEvent(eventToken: "second"))
    #expect(interface.calls.isEmpty)

    service.initialize(environment: .sandbox, brandedURL: nil, completion: nil)

    #expect(interface.calls == ["initialize", "trackEvent:first", "trackAdjustEvent:second"])
}

@Test func eventsTrackedAfterInitializationAreSentImmediately() {
    let (service, interface) = makeService()
    service.initialize(environment: .sandbox, brandedURL: nil, completion: nil)

    service.handleEvent(eventId: "token", authToken: nil)
    service.trackEvent(AdjustEvent(eventToken: "rich"))

    #expect(interface.calls == ["initialize", "trackEvent:token", "trackAdjustEvent:rich"])
}

@Test func emptyEventTokensAreIgnored() {
    let (service, interface) = makeService()
    service.initialize(environment: .sandbox, brandedURL: nil, completion: nil)

    service.handleEvent(eventId: "", authToken: nil)

    #expect(interface.calls == ["initialize"])
}

@Test func pendingEventsAreCappedAndTheOldestDropped() {
    let (service, interface) = makeService()
    let total = AdjustAffiliateService.maxPendingEvents + 5

    for index in 0..<total {
        service.handleEvent(eventId: "event\(index)", authToken: nil)
    }
    service.initialize(environment: .sandbox, brandedURL: nil, completion: nil)

    #expect(interface.calls.count == AdjustAffiliateService.maxPendingEvents + 1)
    #expect(interface.calls[1] == "trackEvent:event5")
    #expect(interface.calls.last == "trackEvent:event\(total - 1)")
}

@Test func shouldProcessRequiresTheAdjustToken() {
    let (service, _) = makeService()

    #expect(service.shouldProcess(url: URL(string: "https://app.tapp.so/partner?adj_t=abc123")!))
    #expect(!service.shouldProcess(url: URL(string: "https://app.tapp.so/partner?t=abc123")!))
    #expect(!service.shouldProcess(url: URL(string: "https://app.tapp.so/partner")!))
}

@Test func theOverrideServiceIsTheSharedService() {
    let service = Tapp.instance.overrideService

    #expect(service === AdjustAffiliateService.shared)
    #expect(Tapp.instance.overrideService === service)
}

@Test func adjustEventCanBeBuiltByHostApps() {
    let event = AdjustEvent(eventToken: "abc123")
    event.set(revenue: 9.99, currency: "GBP")
    event.setTransactionId("transaction123")

    #expect(event.eventToken == "abc123")
    #expect(event.isValid)
    #expect(event.currency == "GBP")
    #expect(event.transactionId == "transaction123")
}

@Test func subscriptionSettersReachTheAdjustObject() throws {
    let subscription = try #require(AdjustAppStoreSubscription(price: 4.99, currency: "GBP", transactionId: "transaction123"))
    let date = Date(timeIntervalSince1970: 1_700_000_000)

    subscription.setTransactionDate(date)
    subscription.setSalesRegion("GB")
    subscription.addCallbackParameter(key: "callback", value: "one")
    subscription.addPartnerParameter(key: "partner", value: "two")

    #expect(subscription.transactionDate == date)
    #expect(subscription.salesRegion == "GB")
    #expect(subscription.callbackParameters["callback"] as? String == "one")
    #expect(subscription.partnerParameters["partner"] as? String == "two")
}
