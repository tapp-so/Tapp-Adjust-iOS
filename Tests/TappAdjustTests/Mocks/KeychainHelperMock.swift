import Foundation
import TappNetworking

final class KeychainHelperMock: KeychainHelperProtocol {
    var currentEnvironment: TappNetworking.Environment = .sandbox
    var configObject: TappConfiguration?

    func save(configuration: TappConfiguration) {
        configObject = configuration
    }

    func set(bundleID: String?) {}
    func set(environment: TappNetworking.Environment) {}

    var config: TappConfiguration? {
        return configObject
    }

    var hasConfig: Bool {
        return config != nil
    }

    func clearKeychainData() {
        configObject = nil
    }
}
