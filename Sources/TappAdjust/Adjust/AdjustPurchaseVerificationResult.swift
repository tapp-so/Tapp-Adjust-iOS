import Foundation

@objc
public final class AdjustPurchaseVerificationResult: NSObject {
    @objc public var message: String
    @objc public var code: Int32
    @objc public var verificationStatus: String

    @objc
    public init(message: String, code: Int32, verificationStatus: String) {
        self.message = message
        self.code = code
        self.verificationStatus = verificationStatus
    }
}
