import SwiftUI
import UIKit

private struct PremiumFeatureIdentifierKey: EnvironmentKey {
    static let defaultValue: String? = nil
}

public struct PremiumFeatureIdentifierTrait: UITraitDefinition {
    public static let defaultValue: String? = nil
}

extension PremiumFeatureIdentifierKey: UITraitBridgedEnvironmentKey {
    public static func read(from traitCollection: UITraitCollection) -> String? {
        traitCollection.premiumFeatureIdentifier
    }
    
    public static func write(to mutableTraits: inout any UIMutableTraits, value: String?) {
        mutableTraits.premiumFeatureIdentifier = value
    }
}

extension EnvironmentValues {
    public var premiumFeatureIdentifier: String? {
        get { self[PremiumFeatureIdentifierKey.self] }
        set { self[PremiumFeatureIdentifierKey.self] = newValue }
    }
}

extension UITraitCollection {
    public var premiumFeatureIdentifier: String? {
        get { self[PremiumFeatureIdentifierTrait.self] }
    }
}

extension UIMutableTraits {
    public var premiumFeatureIdentifier: String? {
        get { self[PremiumFeatureIdentifierTrait.self] }
        set { self[PremiumFeatureIdentifierTrait.self] = newValue }
    }
}

extension View {
    public func premiumFeatureIdentifier(_ identifier: String?) -> some View {
        environment(\.premiumFeatureIdentifier, identifier)
    }
}
