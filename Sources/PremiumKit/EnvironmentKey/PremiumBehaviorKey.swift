import SwiftUI
import UIKit

public enum PremiumBehavior: Sendable, Hashable {
    /// Locks the control when the user is not premium and presents the store view on interaction.
    case locked
    /// Allows interaction when the user is not premium while displaying a "Premium" badge.
    case badge
}

private struct PremiumBehaviorKey: EnvironmentKey {
    static let defaultValue: PremiumBehavior = .locked
}

public struct PremiumBehaviorTrait: UITraitDefinition {
    public static let defaultValue: PremiumBehavior = .locked
}

extension PremiumBehaviorKey: UITraitBridgedEnvironmentKey {
    public static func read(from traitCollection: UITraitCollection) -> PremiumBehavior {
        traitCollection.premiumBehavior
    }
    
    public static func write(to mutableTraits: inout any UIMutableTraits, value: PremiumBehavior) {
        mutableTraits.premiumBehavior = value
    }
}

extension EnvironmentValues {
    public var premiumBehavior: PremiumBehavior {
        get { self[PremiumBehaviorKey.self] }
        set { self[PremiumBehaviorKey.self] = newValue }
    }
}

extension UITraitCollection {
    public var premiumBehavior: PremiumBehavior {
        get { self[PremiumBehaviorTrait.self] }
    }
}

extension UIMutableTraits {
    public var premiumBehavior: PremiumBehavior {
        get { self[PremiumBehaviorTrait.self] }
        set { self[PremiumBehaviorTrait.self] = newValue }
    }
}

extension View {
    public func premiumBehavior(_ behavior: PremiumBehavior) -> some View {
        environment(\.premiumBehavior, behavior)
    }
}
