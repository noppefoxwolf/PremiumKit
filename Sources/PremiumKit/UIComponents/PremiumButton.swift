import SwiftUI

public struct PremiumButton<Label: View, StoreView: View>: View {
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
    
    let action: () -> Void
    
    @ViewBuilder
    let storeView: (String?) -> StoreView
    
    @ViewBuilder
    let label: () -> Label
    
    public init(
        action: @escaping () -> Void,
        @ViewBuilder label: @escaping () -> Label,
        @ViewBuilder storeView: @escaping (String?) -> StoreView
    ) {
        self.action = action
        self.label = label
        self.storeView = storeView
    }
    
    public var body: some View {
        Button(action: buttonAction, label: {
            PremiumLabel(label: label)
        })
        .premiumStoreFallbackSheet(
            isPresented: $isPresented,
            featureIdentifier: featureIdentifier,
            storeView: storeView
        )
    }
    
    func buttonAction() {
        switch (premiumBehavior, isPremium) {
        case (.locked, false):
            presentStore()
        default:
            action()
        }
    }
    
    private func presentStore() {
        if let presentPremiumStore {
            presentPremiumStore(featureIdentifier)
        } else {
            isPresented = true
        }
    }
}
