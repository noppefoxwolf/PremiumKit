import SwiftUI

public struct PresentPremiumStoreAction: Sendable {
    private let handler: @MainActor @Sendable (String?) -> Void

    public init(handler: @escaping @MainActor @Sendable (String?) -> Void) {
        self.handler = handler
    }

    @MainActor
    public func callAsFunction(_ featureIdentifier: String? = nil) {
        handler(featureIdentifier)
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

private struct PremiumStorePresentation: Identifiable, Sendable {
    let id = UUID()
    let featureIdentifier: String?
}

@MainActor
@Observable
private final class PremiumStoreSheetController {
    var presentation: PremiumStorePresentation?
}

private struct PremiumStoreSheetModifier<StoreView: View>: ViewModifier {
    @State
    private var controller = PremiumStoreSheetController()

    let onDismiss: (() -> Void)?

    @ViewBuilder
    let storeContent: (String?) -> StoreView

    func body(content: Content) -> some View {
        @Bindable var controller = controller
        let storeController = self.controller
        content
            .environment(
                \.presentPremiumStore,
                PresentPremiumStoreAction { featureIdentifier in
                    storeController.presentation = PremiumStorePresentation(
                        featureIdentifier: featureIdentifier
                    )
                }
            )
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
    /// Apply this modifier outside `List` or `Form` to avoid cell-level sheet dismissal issues.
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
