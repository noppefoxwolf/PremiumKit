import SwiftUI

public struct PremiumPicker<SelectionValue: Hashable, Content: View, Label: View, StoreView: View>: View {
    @Environment(\.isPremium)
    var isPremium
    
    @Environment(\.premiumBehavior)
    var premiumBehavior
    
    @Environment(\.premiumFeatureIdentifier)
    var featureIdentifier
    
    @Environment(\.presentPremiumStore)
    var presentPremiumStore
    
    @State
    var isPresented: Bool = false
    
    @Binding
    var selection: SelectionValue
    
    @ViewBuilder
    let storeView: (String?) -> StoreView
    
    @ViewBuilder
    let label: () -> Label
    
    @ViewBuilder
    let content: () -> Content
    
    public init(
        selection: Binding<SelectionValue>,
        @ViewBuilder content: @escaping () -> Content,
        @ViewBuilder label: @escaping () -> Label,
        @ViewBuilder storeView: @escaping (String?) -> StoreView
    ) {
        self._selection = selection
        self.content = content
        self.label = label
        self.storeView = storeView
    }
    
    public var body: some View {
        Group {
            switch (premiumBehavior, isPremium) {
            case (.locked, false):
                Button(action: presentStore, label: {
                    LockedLabel(label: label)
                })
            default:
                Picker(selection: _selection, content: content) {
                    PremiumLabel(label: label)
                }
            }
        }
        .premiumStoreFallbackSheet(
            isPresented: $isPresented,
            featureIdentifier: featureIdentifier,
            storeView: storeView
        )
    }
    
    private func presentStore() {
        if let presentPremiumStore {
            presentPremiumStore(featureIdentifier)
        } else {
            isPresented = true
        }
    }
}
