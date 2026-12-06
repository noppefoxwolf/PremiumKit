import SwiftUI

public struct PremiumToggle<Label: View, StoreView: View>: View {
    @Environment(\.isPremium)
    var isPremium
    
    @Environment(\.premiumBehavior)
    var premiumBehavior
    
    @Environment(\.premiumFeatureIdentifier)
    var featureIdentifier
    
    @State
    var isPresented: Bool = false
    
    @Binding
    var isOn: Bool
    
    @ViewBuilder
    let storeView: (String?) -> StoreView
    
    @ViewBuilder
    let label: () -> Label
    
    public init(
        isOn: Binding<Bool>,
        @ViewBuilder label: @escaping () -> Label,
        @ViewBuilder storeView: @escaping (String?) -> StoreView
    ) {
        self._isOn = isOn
        self.label = label
        self.storeView = storeView
    }
    
    public var body: some View {
        Group {
            switch (premiumBehavior, isPremium) {
            case (.locked, false):
                Button(action: {
                    isPresented = true
                }, label: {
                    LockedLabel(label: label)
                })
            default:
                Toggle(isOn: _isOn) {
                    PremiumLabel(label: label)
                }
            }
        }
        .sheet(isPresented: $isPresented) {
            storeView(featureIdentifier)
        }
    }
}
