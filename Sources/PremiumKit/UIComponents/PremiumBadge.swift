import SwiftUI

public struct PremiumBadgeStyleConfiguration: Sendable {}

public protocol PremiumBadgeStyle: Sendable {
    associatedtype Body: View
    typealias Configuration = PremiumBadgeStyleConfiguration

    @MainActor @ViewBuilder
    func makeBody(configuration: Configuration) -> Body
}

public struct DefaultPremiumBadgeStyle: PremiumBadgeStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        Text("Premium")
            .font(.caption)
            .textCase(.uppercase)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background {
                RoundedRectangle(cornerRadius: 6)
                    .stroke()
            }
    }
}

extension PremiumBadgeStyle where Self == DefaultPremiumBadgeStyle {
    public static var automatic: DefaultPremiumBadgeStyle {
        DefaultPremiumBadgeStyle()
    }
}

private struct PremiumBadgeStyleKey: EnvironmentKey {
    static let defaultValue: any PremiumBadgeStyle = DefaultPremiumBadgeStyle()
}

extension EnvironmentValues {
    var premiumBadgeStyle: any PremiumBadgeStyle {
        get { self[PremiumBadgeStyleKey.self] }
        set { self[PremiumBadgeStyleKey.self] = newValue }
    }
}

extension View {
    public func premiumBadgeStyle<S: PremiumBadgeStyle>(_ style: S) -> some View {
        environment(\.premiumBadgeStyle, style)
    }
}

public struct PremiumBadge: View {
    @Environment(\.premiumBadgeStyle)
    var style

    public init() {}

    public var body: some View {
        AnyView(
            style.makeBody(configuration: PremiumBadgeStyleConfiguration())
        )
    }
}
