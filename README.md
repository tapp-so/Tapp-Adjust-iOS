# Tapp-Adjust iOS SDK

> Official iOS package for using **Tapp** attribution & referral tracking in apps that use **Adjust** as their MMP.

<p align="center">
  <a href="https://github.com/tapp-so/Tapp-Adjust-iOS/releases"><img alt="GitHub release" src="https://img.shields.io/github/v/tag/tapp-so/Tapp-Adjust-iOS"></a>
  <a href="https://github.com/tapp-so/Tapp-Adjust-iOS/blob/main/LICENSE.md"><img alt="License: MIT" src="https://img.shields.io/badge/License-MIT-green.svg"></a>
</p>

## Overview

**Tapp-Adjust** (`TappAdjust` module) is an add-on to the core [Tapp iOS SDK](https://github.com/tapp-so/Tapp-iOS). It depends on `Tapp`, `TappNetworking` and the Adjust iOS SDK, and adds:

* An Adjust-backed affiliate service that `Tapp` uses when you configure `affiliate: .adjust`
* Initialisation of the Adjust SDK for you, with an Adjust app token fetched from Tapp's backend
* Adjust deferred deep links forwarded to your `TappDelegate`
* Adjust event tracking through `Tapp.handleEvent(config:)`
* `adjust*` pass-through methods on `Tapp` for common Adjust features (attribution, consent, ad revenue, subscriptions, purchase verification, SKAN, ATT)

Everything else (link generation, `TappDelegate`, Tapp events, origin link data) is the core SDK's API and is documented in the [Tapp-iOS README](https://github.com/tapp-so/Tapp-iOS#readme). This README only covers what is different or additional.

### Which package do I need?

| Your app | Install | `affiliate` |
| --- | --- | --- |
| Uses Tapp on its own | [Tapp-iOS](https://github.com/tapp-so/Tapp-iOS) | `.tapp` |
| Uses Adjust as its MMP | **Tapp-Adjust** (this package; brings Tapp-iOS with it) | `.adjust` |

If you set `affiliate: .adjust` with only the core `Tapp` package installed, there is no Adjust service for `Tapp` to use: initialisation fails with "Affiliate service not configured", `Tapp.shouldProcess(url:)` returns `false` and `Tapp.handleEvent(config:)` does nothing.

Do not initialise the Adjust SDK yourself (`Adjust.initSdk`) alongside this package. Tapp-Adjust does it.

## Requirements

* **Platforms**: iOS 15+
* **Xcode**: 16+ (Swift 6 toolchain). The package declares `swift-tools-version: 6.0` and builds in Swift 5 language mode.
* **Dependencies** (resolved automatically):

| Dependency | Swift Package Manager | CocoaPods |
| --- | --- | --- |
| [Tapp-iOS](https://github.com/tapp-so/Tapp-iOS) (`Tapp`) | exactly `1.1.24` | `>= 1.1.24` |
| [Tapp-Networking-iOS](https://github.com/tapp-so/Tapp-Networking-iOS) (`TappNetworking`) | exactly `1.1.7` | `>= 1.1.7` |
| [Adjust iOS SDK](https://github.com/adjust/ios_sdk) (`AdjustSdk`) | exactly `5.0.1` | `Adjust`, exactly `5.0.1` |

Check `Package.swift` and `Tapp-Adjust.podspec` for the authoritative values.

## Installation

Current version: **1.1.28**.

### Swift Package Manager

1. In Xcode, go to **File → Add Packages…**

2. Enter the repository URL:

   ```text
   https://github.com/tapp-so/Tapp-Adjust-iOS.git
   ```

3. Choose the latest version tag.

4. Add the **TappAdjust** product to your app target.

Or in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/tapp-so/Tapp-Adjust-iOS.git", from: "1.1.28")
],
targets: [
    .target(
        name: "YourApp",
        dependencies: [
            .product(name: "TappAdjust", package: "Tapp-Adjust-iOS")
        ]
    )
]
```

Tapp-Adjust pins exact versions of Tapp-iOS, Tapp-Networking-iOS and the Adjust SDK. If your project also declares any of those packages directly, its version requirement must allow the pinned version or package resolution fails.

### CocoaPods

Swift Package Manager is the primary install path; CocoaPods is also supported. CocoaPods releases from 1.1.28 onwards are published only to [tapp-so/Specs](https://github.com/tapp-so/Specs).

Add both source lines at the top of your `Podfile`, in this order, then the pod:

```ruby
source 'https://github.com/tapp-so/Specs.git'   # must come first
source 'https://cdn.cocoapods.org/'

pod 'Tapp-Adjust'
```

Both source lines are required, in this order. Once a Podfile declares any source, CocoaPods stops adding trunk automatically, so the CDN line is needed for other pods (including `Adjust`).

The pod is named `Tapp-Adjust`; the module you import is `TappAdjust`. The `Tapp` and `Tapp-Networking` pods are installed as dependencies.

## Quick Start

1. **Import and configure** in your `AppDelegate`, exactly as with the core SDK but with `affiliate: .adjust`:

```swift
import UIKit
import Tapp
import TappAdjust

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {

        let configuration = TappConfiguration(authToken: "<TAPP_AUTH_TOKEN>",
                                              env: .sandbox,
                                              tappToken: "<TAPP_TOKEN>",
                                              affiliate: .adjust)
        Tapp.start(config: configuration,
                   delegate: self)
        return true
    }
}
```

`Tapp.start(config:delegate:)` and `TappConfiguration` are core SDK API; see the [Tapp-iOS README](https://github.com/tapp-so/Tapp-iOS#quick-start).

### How initialisation works

* **Linking the module is enough.** `TappAdjust` extends `Tapp` to conform to `AffiliateServiceOverrideProtocol`. When the stored configuration's affiliate is `.adjust`, `Tapp` picks up the Adjust service through that conformance. There is no registration call.
* **You do not supply the Adjust app token.** `TappConfiguration` takes only your Tapp `authToken` and `tappToken`. On `Tapp.start`, the SDK requests your app's secrets from Tapp's backend, receives the Adjust app token, stores it with the configuration in the keychain and initialises Adjust with it. The Adjust app token is configured on the Tapp side, not in your app.
* **Initialisation is asynchronous and needs the network.** Adjust is initialised only after the secrets request succeeds. If that request fails, Adjust is not initialised at that point; initialisation is attempted again the next time the SDK needs it (`Tapp.url(config:)`, `Tapp.fetchLinkData(for:)`) or on the next launch. From Tapp-iOS 1.1.25, launches after the first initialise Adjust straight away from the app token cached in the keychain, without waiting for the request.
* **Adjust logging follows the environment.** Adjust's own console logging is verbose in `.sandbox` and suppressed in `.production`.
* **Environment mapping.** `TappConfiguration.env` selects the Adjust environment:

| `TappConfiguration.env` | Adjust environment |
| --- | --- |
| `.sandbox` | `ADJEnvironmentSandbox` |
| `.production` | `ADJEnvironmentProduction` |

  Use `.sandbox` for development builds and `.production` for App Store builds, so test installs do not reach your production Adjust data. Tapp's own console logging is printed only in `.sandbox`.

## Generating links

Unchanged from the core SDK: `Tapp.url(config:)`. See [Tapp-iOS: Generating links](https://github.com/tapp-so/Tapp-iOS#generating-links).

## Deferred Links

Conform to `TappDelegate` as in the core SDK:

```swift
extension AppDelegate: TappDelegate {
    func didOpenApplication(with data: TappDeferredLinkData) {
        // data.tappURL (URL)
        // data.attributedTappURL (URL)
        // data.influencer (String)
        // data.data ([String: String]?)
        // data.isFirstSession (Bool)
    }

    func didFailResolvingURL(url: URL, error: Error) {
        // Handle the error
    }
}
```

What differs under `.adjust` is where the deferred link comes from:

1. The Adjust SDK delivers the deferred deep link to Tapp-Adjust (Adjust's `adjustDeferredDeeplinkReceived` callback).
2. Tapp-Adjust forwards the URL to `Tapp`, which records an impression with Tapp's backend.
3. If a `TappDelegate` is set, `Tapp` reads the `adj_t` query parameter from the URL, fetches the link data for it from Tapp's backend, stores it as the origin link data and calls `didOpenApplication(with:)`. If the lookup fails, `didFailResolvingURL(url:error:)` is called.

Notes:

* `Tapp` holds the delegate weakly. With Tapp-iOS 1.1.24, if no delegate is set (or it has been deallocated) when the deferred link arrives, the link data is neither fetched nor stored, so `Tapp.fetchOriginLinkData` will not return it later. From Tapp-iOS 1.1.25 the link data is fetched and stored whether or not a delegate is set.
* The Adjust callback returns `true`, so the Adjust SDK also attempts to open the deferred deep link itself.

## Deep Links

Forward incoming URLs to Tapp as with the core SDK. For universal links use `userActivity.webpageURL`:

**Scene-based apps:**

```swift
func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
    if let url = userActivity.webpageURL, Tapp.shouldProcess(url: url) {
        Tapp.fetchLinkData(for: url) { result in
            switch result {
            case .success(let linkData):
                break // Process the link data
            case .failure(let error):
                break // Handle error
            }
        }
    }
}

func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    let tappContexts = URLContexts.filter { Tapp.shouldProcess(url: $0.url) }
    tappContexts.forEach { context in
        Tapp.fetchLinkData(for: context.url) { result in
            switch result {
            case .success(let linkData):
                break // Process the link data
            case .failure(let error):
                break // Handle error
            }
        }
    }
}
```

**AppDelegate-based apps:**

```swift
func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
    if Tapp.shouldProcess(url: url) {
        Tapp.fetchLinkData(for: url) { result in
            switch result {
            case .success(let linkData):
                break // Process the link data
            case .failure(let error):
                break // Handle error
            }
        }
    }
    return true
}

func application(_ application: UIApplication, continue userActivity: NSUserActivity,
                 restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
    if let url = userActivity.webpageURL, Tapp.shouldProcess(url: url) {
        Tapp.fetchLinkData(for: url) { result in
            switch result {
            case .success(let linkData):
                break // Process the link data
            case .failure(let error):
                break // Handle error
            }
        }
    }
    return true
}
```

### What is different under `.adjust`

* **`Tapp.shouldProcess(url:)`** returns `true` when the URL has an `adj_t` query parameter. With Tapp-iOS 1.1.24 the host is not checked; from Tapp-iOS 1.1.25 the host must also be `tapp.so` or a subdomain of it. (With `.tapp` only the host is checked.) It returns `false` if `Tapp.start` has never stored a configuration.
* **`Tapp.fetchLinkData(for:)`** looks the link up on Tapp's backend using the value of `adj_t` as the link token (with `.tapp` it uses the `t` parameter). It still requires a `tapp.so` host; see [Known limitations](#known-limitations).
* **Incoming links are not passed to the Adjust SDK.** The package does not call `Adjust.processDeeplink` for links your app is opened with. See [Known limitations](#known-limitations).
* **`Tapp.adjustConvert(universalLink:with:)`** is available to convert an Adjust universal link into a custom-scheme URL (wraps `Adjust.convertUniversalLink(_:withScheme:)`).

Associated Domains / URL scheme setup for Tapp links is described in the [Tapp-iOS README](https://github.com/tapp-so/Tapp-iOS#deep-links). Adjust universal link domains are configured as described in Adjust's own documentation.

## Retrieving origin link data

Unchanged from the core SDK: `Tapp.fetchOriginLinkData`. See [Tapp-iOS: Retrieving origin link data](https://github.com/tapp-so/Tapp-iOS#retrieving-origin-link-data).

## Attribution & Events

There are two separate event APIs. Under `.adjust` you can use both.

| | Adjust events | Tapp events |
| --- | --- | --- |
| Call | `Tapp.handleEvent(config:)` | `Tapp.handleTappEvent(event:)` |
| Argument | `EventConfig(eventToken:)`, an Adjust event token from your Adjust dashboard | `TappEvent(eventAction:metadata:)` |
| Sent to | Adjust (`Adjust.trackEvent`) | Tapp's backend |
| Provided by | Core API, implemented for Adjust by this package | Core SDK, see [Tapp-iOS](https://github.com/tapp-so/Tapp-iOS#attribution--events) |

```swift
// Adjust event: tracked in Adjust under the given event token
Tapp.handleEvent(config: EventConfig(eventToken: "<ADJUST_EVENT_TOKEN>"))

// Tapp event: sent to Tapp
Tapp.handleTappEvent(event: TappEvent(eventAction: .completeRegistration))
```

Notes on `Tapp.handleEvent(config:)`:

* It carries only the event token. To attach revenue, currency, callback/partner parameters or a deduplication ID, build an `AdjustEvent` and call `Tapp.adjustTrackEvent(_:)`:

  ```swift
  let event = AdjustEvent(eventToken: "<ADJUST_EVENT_TOKEN>")
  event.set(revenue: 9.99, currency: "GBP")
  event.setDeduplicationId("<ORDER_ID>")
  Tapp.adjustTrackEvent(event)
  ```

* It has no completion handler and reports no errors. It does nothing if `Tapp.start` has not stored a configuration, or if the token is an empty string.
* Events tracked before the Adjust SDK has been initialised are held in memory (the most recent 100) and sent as soon as it is, so an event sent immediately after `Tapp.start` is not lost. This applies to `Tapp.adjustTrackEvent(_:)` too. Held events are not persisted: if Adjust is never initialised during that launch, they are dropped.
* With `affiliate: .tapp` this method does not track anything; use `handleTappEvent`.

## Adjust API reference

All methods below are `static` methods on `Tapp`, added by `import TappAdjust`. Each forwards to the corresponding static method of the Adjust SDK. They do not check the configured affiliate or whether Adjust has been initialised; before initialisation the Adjust SDK ignores most of them (it keeps a few, such as the push token and global parameters, for launch).

The completion-handler forms are also exposed to Objective-C. The `async` forms are Swift-only and do not throw, except `adjustUpdateSkanConversionValue`.

### Events

```swift
static func adjustTrackEvent(_ event: AdjustEvent)
```

Sends an `AdjustEvent` with its revenue, parameters and identifiers. See [Attribution & Events](#attribution--events).

### Attribution

```swift
static func getAdjustAttribution(completion: @escaping (AdjustAttribution?) -> Void)
static func getAdjustAttribution() async -> AdjustAttribution?
```

Note the name: `getAdjustAttribution`, not `adjustGetAttribution`.

### Device identifiers and SDK info

```swift
static func adjustGetAdid(completion: @escaping (String?) -> Void)
static func adjustGetAdid() async -> String?

static func adjustGetIdfa(completion: @escaping (String?) -> Void)
static func adjustGetIdfa() async -> String?

static func adjustGetIdfv(completion: @escaping (String?) -> Void)
static func adjustGetIdfv() async -> String?

static func adjustSdkVersion(completion: @escaping (String?) -> Void)
static func adjustSdkVersion() async -> String?
```

### SDK state

```swift
static func adjustEnable()
static func adjustDisable()

static func adjustIsEnabled(completion: @escaping (NSNumber) -> Void)
static func adjustIsEnabled() async -> NSNumber

static func adjustSwitchToOfflineMode()
static func adjustSwitchBackToOnlineMode()
```

`adjustIsEnabled` delivers a Boolean wrapped in `NSNumber` (use `.boolValue`).

### Privacy and consent

```swift
static func adjustGdprForgetMe()
static func adjustTrackThirdPartySharing(isEnabled: Bool)
static func adjustTrackMeasurementConsent(_ consent: Bool)
```

`adjustTrackThirdPartySharing(isEnabled:)` only sets the enabled flag; granular options and partner sharing settings are not exposed.

### App Tracking Transparency

```swift
static func adjustRequestAppTrackingAuthorization(completionHandler: @escaping (NSNumber?) -> Void)
static func adjustRequestAppTrackingAuthorization() async -> NSNumber?

static func adjustAppTrackingAuthorizationStatus() -> Int32
```

`adjustRequestAppTrackingAuthorization` wraps Adjust's wrapper around `ATTrackingManager.requestTrackingAuthorization`, and shows the system ATT prompt. Your app's `Info.plist` **must** contain `NSUserTrackingUsageDescription`; iOS terminates an app that requests tracking authorization without it. The delivered `NSNumber` holds the authorization status as an unsigned integer (the `ATTrackingManager.AuthorizationStatus` raw value).

### Push token

```swift
static func adjustSetPushToken(token: String)
```

Takes the token as a `String` (wraps `Adjust.setPushTokenAs`). There is no `Data` overload.

### Global callback and partner parameters

```swift
static func adjustAddGlobalCallbackParameter(_ parameter: String, key: String)
static func adjustRemoveGlobalCallbackParameter(for key: String)
static func adjustRemoveGlobalCallbackParameters()

static func adjustAddGlobalPartnerParameter(_ parameter: String, key: String)
static func adjustRemoveGlobalPartnerParameter(for key: String)
static func adjustRemoveGlobalPartnerParameters()
```

In the `add` methods the first, unlabelled argument is the **value** and `key:` is the key:

```swift
Tapp.adjustAddGlobalCallbackParameter("premium", key: "user_tier")
```

### Ad revenue

```swift
static func adjustTrackAdRevenue(source: String,
                                 revenue: Double,
                                 currency: String)
```

`source` is an Adjust ad revenue source string as defined by Adjust. Only source, revenue and currency can be set.

### App Store subscriptions

```swift
static func adjustTrackAppStoreSubscription(_ subscription: AdjustAppStoreSubscription)
```

### Purchase verification

```swift
static func adjustVerifyAppStorePurchase(transactionId: String,
                                         productId: String,
                                         completion: @escaping (AdjustPurchaseVerificationResult?) -> Void)
static func adjustVerifyAppStorePurchase(transactionId: String,
                                         productId: String) async -> AdjustPurchaseVerificationResult?

static func adjustVerifyAppStorePurchase(_ purchase: AdjustAppStorePurchase,
                                         completion: @escaping (AdjustPurchaseVerificationResult?) -> Void)
static func adjustVerifyAppStorePurchase(_ purchase: AdjustAppStorePurchase) async -> AdjustPurchaseVerificationResult?

static func adjustVerifyAndTrackAppStorePurchase(with event: AdjustEvent,
                                                 completion: @escaping (AdjustPurchaseVerificationResult?) -> Void)
static func adjustVerifyAndTrackAppStorePurchase(with event: AdjustEvent) async -> AdjustPurchaseVerificationResult?
```

For `adjustVerifyAndTrackAppStorePurchase(with:)`, set the transaction and product IDs on the `AdjustEvent` with `setTransactionId(_:)` and `setProductId(_:)`.

### SKAdNetwork

```swift
static func adjustUpdateSkanConversionValue(_ value: Int,
                                            coarseValue: String?,
                                            lockWindow: NSNumber?,
                                            completion: @escaping (Error?) -> Void)
static func adjustUpdateSkanConversionValue(_ value: Int,
                                            coarseValue: String?,
                                            lockWindow: NSNumber?) async throws
```

The `async` form throws the error reported by StoreKit.

### Deep link utility

```swift
static func adjustConvert(universalLink: URL, with scheme: String) -> URL?
```

### Wrapper types

These are `public final class` types (all `NSObject` subclasses) defined by `TappAdjust`, so you do not need to import `AdjustSdk`.

**`AdjustAttribution`**

```swift
public var trackerToken: String?
public var trackerName: String?
public var network: String?
public var campaign: String?
public var adGroup: String?
public var creative: String?
public var clickLabel: String?
public var costType: String?
public var costAmount: NSNumber?
public var costCurrency: String?
public var dictionary: [AnyHashable: Any]? { get }

public init(trackerToken: String? = nil, trackerName: String? = nil, network: String? = nil,
            campaign: String? = nil, adGroup: String? = nil, creative: String? = nil,
            clickLabel: String? = nil, costType: String? = nil, costAmount: NSNumber? = nil,
            costCurrency: String? = nil)
```

**`AdjustPurchaseVerificationResult`**

```swift
public var message: String
public var code: Int32
public var verificationStatus: String

public init(message: String, code: Int32, verificationStatus: String)
```

**`AdjustAppStoreSubscription`**

```swift
public init?(price: NSDecimalNumber, currency: String, transactionId: String)

public var price: NSDecimalNumber { get }
public var currency: NSString { get }
public var transactionId: NSString { get }
public var transactionDate: Date? { get }
public var salesRegion: NSString { get }
public var callbackParameters: NSDictionary { get }
public var partnerParameters: NSDictionary { get }
```

```swift
public func setTransactionDate(_ transactionDate: Date)
public func setSalesRegion(_ salesRegion: String)
public func addCallbackParameter(key: String, value: String)
public func addPartnerParameter(key: String, value: String)
```

**`AdjustEvent`**

```swift
public init(eventToken: String)

public let eventToken: String
public var revenue: NSNumber { get }
public var currency: String { get }
public var deduplicationId: String { get }
public var callbackId: String { get }
public var transactionId: String { get }
public var productId: String { get }
public var partnerParameters: NSDictionary { get }
public var callbackParameters: NSDictionary { get }
public var isValid: Bool { get }

public func set(revenue: Double, currency: String)
public func addCallbackParameter(key: String, value: String)
public func addPartnerParameter(key: String, value: String)
public func setDeduplicationId(_ id: String)
public func setCallbackId(_ id: String)
public func setTransactionId(_ id: String)
public func setProductId(_ id: String)
```

Pass it to `Tapp.adjustTrackEvent(_:)` or `Tapp.adjustVerifyAndTrackAppStorePurchase(with:)`.

**`AdjustAppStorePurchase`**

```swift
public init?(transactionId: String, productId: String)
public var transactionId: NSString { get }
public var productId: NSString { get }
```

Pass it to `Tapp.adjustVerifyAppStorePurchase(_:)`, or use the overload that takes the transaction and product IDs directly.

**Re-exported names.** `TappAdjust` declares the same public typealiases as `Tapp` for the `TappNetworking` types: `Affiliate`, `AffiliateURLConfiguration`, `DeferredLinkDelegate`, `EventActionMapper`, `EventAction`, `EventConfig`, `TappError`, `TappConfiguration`, `Environment`.

## Known limitations

These were verified against the source of Tapp-Adjust 1.1.28 and Tapp-iOS 1.1.24.

* **`Tapp.shouldProcess(url:)` and `Tapp.fetchLinkData(for:)` apply different checks with Tapp-iOS 1.1.24.** `shouldProcess` accepts any URL with an `adj_t` parameter, but `fetchLinkData` also requires the host to be `tapp.so` or a subdomain of it, and fails with `TappServiceError.unprocessableEntity` otherwise. Tapp links for Adjust-integrated apps satisfy both. From Tapp-iOS 1.1.25 both calls use the same check: a `tapp.so` host and an `adj_t` parameter.
* **Incoming deep links are not passed to the Adjust SDK.** The package does not call `Adjust.processDeeplink` or `ADJLinkResolution` for links your app is opened with.
* **No Adjust configuration hooks.** Apart from the app token and environment, the `ADJConfig` is not customisable (for example external device ID, default tracker, attribution-changed or session callbacks, ATT waiting interval).

## Versioning

We follow semantic versioning. See the repository [tags](https://github.com/tapp-so/Tapp-Adjust-iOS/tags) for available versions.

## License

MIT © Tapp — see [LICENSE.md](LICENSE.md).
