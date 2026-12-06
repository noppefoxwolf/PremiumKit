import SwiftUI

public struct PremiumNavigationLink<Destination: View, StoreView: View, Label: View>: View {
    @Environment(\.isPremium)
    var isPremium
    
    @Environment(\.premiumBehavior)
    var premiumBehavior
    
    @Environment(\.premiumFeatureIdentifier)
    var featureIdentifier
    
    @State
    var isPresented: Bool = false
    
    @ViewBuilder
    let destination: () -> Destination
    
    @ViewBuilder
    let storeView: (String?) -> StoreView
    
    @ViewBuilder
    let label: () -> Label
    
    public init(
        @ViewBuilder destination: @escaping () -> Destination,
        @ViewBuilder label: @escaping () -> Label,
        @ViewBuilder storeView: @escaping (String?) -> StoreView
    ) {
        self.destination = destination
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
                NavigationLink(
                    destination: destination,
                    label: {
                        PremiumLabel(label: label)
                    }
                )
            }
        }
        .sheet(isPresented: $isPresented) {
            storeView(featureIdentifier)
        }
    }
}
