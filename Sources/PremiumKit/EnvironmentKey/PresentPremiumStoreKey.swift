import Foundation
import Observation
import SwiftUI

public struct PresentPremiumStoreAction: Sendable, Equatable {
    private let id: UUID
    private let handler: @MainActor @Sendable (String?) -> Void

    public init(handler: @escaping @MainActor @Sendable (String?) -> Void) {
        self.id = UUID()
        self.handler = handler
    }

    @MainActor
    public func callAsFunction(_ featureIdentifier: String? = nil) {
        handler(featureIdentifier)
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.id == rhs.id
    }
}

private struct PresentPremiumStoreKey: EnvironmentKey {
    static let defaultValue: PresentPremiumStoreAction? = nil
}

extension EnvironmentValues {
    public var presentPremiumStore: PresentPremiumStoreAction? {
        get { self[PresentPremiumStoreKey.self] }
        set { self[PresentPremiumStoreKey.self] = newValue }
    }
}

struct PremiumStorePresentation: Identifiable, Sendable {
    let id = UUID()
    let featureIdentifier: String?
}

@MainActor
@Observable
final class PremiumStoreSheetController {
    var presentation: PremiumStorePresentation?

    @ObservationIgnored
    lazy var presentAction: PresentPremiumStoreAction = PresentPremiumStoreAction { [weak self] featureIdentifier in
        guard let self, self.presentation == nil else { return }
        self.presentation = PremiumStorePresentation(
            featureIdentifier: featureIdentifier
        )
    }
}

private struct PremiumStoreSheetModifier<StoreView: View>: ViewModifier {
    @State
    private var controller = PremiumStoreSheetController()

    let onDismiss: (() -> Void)?

    @ViewBuilder
    let storeContent: (String?) -> StoreView

    func body(content: Content) -> some View {
        @Bindable var controller = controller
        content
            .environment(\.presentPremiumStore, controller.presentAction)
            .sheet(item: $controller.presentation, onDismiss: onDismiss) { presentation in
                storeContent(presentation.featureIdentifier)
            }
    }
}

private struct PremiumStoreFallbackSheetModifier<StoreView: View>: ViewModifier {
    @Environment(\.presentPremiumStore)
    private var presentPremiumStore

    @Binding
    var isPresented: Bool

    let featureIdentifier: String?

    @ViewBuilder
    let storeView: (String?) -> StoreView

    func body(content: Content) -> some View {
        if presentPremiumStore != nil {
            content
        } else {
            content.sheet(isPresented: $isPresented) {
                storeView(featureIdentifier)
            }
        }
    }
}

extension View {
    /// Presents the store view from a single container-level sheet whenever a descendant
    /// premium control triggers paywall presentation.
    ///
    /// Apply this modifier once at the root of a navigation container (outside `List` or `Form`)
    /// to avoid cell-level sheet dismissal issues. While this modifier is active, descendant
    /// `PremiumKit` controls invoke this sheet and ignore their per-control `storeView` fallback.
    ///
    /// - Important:
    ///   - Avoid conditionally attaching or removing this modifier at runtime, as switching
    ///     between container-level presentation and fallback sheets changes descendant view identity.
    ///   - Modal sheets (`.sheet` / `.fullScreenCover`) inherit `presentPremiumStore` from their
    ///     presenting view. If a presented modal contains `PremiumKit` controls, apply
    ///     `.premiumStoreSheet` again at the modal's root (or clear it with
    ///     `.environment(\.presentPremiumStore, nil)`).
    ///   - Unlike `isPremium`, `presentPremiumStore` is SwiftUI-only and does not bridge across
    ///     `UITraitCollection` / `UIHostingController` boundaries.
    public func premiumStoreSheet<StoreView: View>(
        onDismiss: (() -> Void)? = nil,
        @ViewBuilder content: @escaping (String?) -> StoreView
    ) -> some View {
        modifier(
            PremiumStoreSheetModifier(
                onDismiss: onDismiss,
                storeContent: content
            )
        )
    }

    func premiumStoreFallbackSheet<StoreView: View>(
        isPresented: Binding<Bool>,
        featureIdentifier: String?,
        @ViewBuilder storeView: @escaping (String?) -> StoreView
    ) -> some View {
        modifier(
            PremiumStoreFallbackSheetModifier(
                isPresented: isPresented,
                featureIdentifier: featureIdentifier,
                storeView: storeView
            )
        )
    }
}
