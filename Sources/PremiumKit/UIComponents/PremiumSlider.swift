import SwiftUI

public struct PremiumSlider<Value: BinaryFloatingPoint, ValueLabel: View, Label: View, StoreView: View>: View where Value.Stride: BinaryFloatingPoint {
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
    var value: Value
    
    let bounds: ClosedRange<Value>
    
    let step: Value.Stride
    
    @ViewBuilder
    let label: () -> Label
    
    @ViewBuilder
    let minimumValueLabel: () -> ValueLabel
    
    @ViewBuilder
    let maximumValueLabel: () -> ValueLabel
    
    @ViewBuilder
    let storeView: (String?) -> StoreView
    
    public init(
        value: Binding<Value>,
        in bounds: ClosedRange<Value>,
        step: Value.Stride = 1,
        @ViewBuilder label: @escaping () -> Label,
        @ViewBuilder minimumValueLabel: @escaping () -> ValueLabel,
        @ViewBuilder maximumValueLabel: @escaping () -> ValueLabel,
        @ViewBuilder storeView: @escaping (String?) -> StoreView
    ) {
        self._value = value
        self.bounds = bounds
        self.step = step
        self.label = label
        self.minimumValueLabel = minimumValueLabel
        self.maximumValueLabel = maximumValueLabel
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
                Slider(
                    value: _value,
                    in: bounds,
                    step: step,
                    label: {
                        PremiumLabel(label: label)
                    },
                    minimumValueLabel: minimumValueLabel,
                    maximumValueLabel: maximumValueLabel
                )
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
