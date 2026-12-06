import StoreKit
import SwiftUI
import PremiumKit

extension PremiumButton where StoreView == DefaultStoreView {
    public init(
        action: @escaping () -> Void,
        @ViewBuilder label: @escaping () -> Label
    ) {
        self.init(
            action: action,
            label: label,
            storeView: { featureIdentifier in
                DefaultStoreView(featureIdentifier: featureIdentifier)
            }
        )
    }
}

extension PremiumPicker where StoreView == DefaultStoreView {
    public init(
        selection: Binding<SelectionValue>,
        @ViewBuilder content: @escaping () -> Content,
        @ViewBuilder label: @escaping () -> Label
    ) {
        self.init(
            selection: selection,
            content: content,
            label: label,
            storeView: { featureIdentifier in
                DefaultStoreView(featureIdentifier: featureIdentifier)
            }
        )
    }
}

extension PremiumNavigationLink where StoreView == DefaultStoreView {
    public init(
        @ViewBuilder destination: @escaping () -> Destination,
        @ViewBuilder label: @escaping () -> Label
    ) {
        self.init(
            destination: destination,
            label: label,
            storeView: { featureIdentifier in
                DefaultStoreView(featureIdentifier: featureIdentifier)
            }
        )
    }
}

extension PremiumToggle where StoreView == DefaultStoreView {
    public init(
        isOn: Binding<Bool>,
        @ViewBuilder label: @escaping () -> Label
    ) {
        self.init(
            isOn: isOn,
            label: label,
            storeView: { featureIdentifier in
                DefaultStoreView(featureIdentifier: featureIdentifier)
            }
        )
    }
}

extension PremiumSlider where StoreView == DefaultStoreView {
    public init(
        value: Binding<Value>,
        in bounds: ClosedRange<Value>,
        step: Value.Stride = 1,
        @ViewBuilder label: @escaping () -> Label,
        @ViewBuilder minimumValueLabel: @escaping () -> ValueLabel,
        @ViewBuilder maximumValueLabel: @escaping () -> ValueLabel
    ) {
        self.init(
            value: value,
            in: bounds,
            step: step,
            label: label,
            minimumValueLabel: minimumValueLabel,
            maximumValueLabel: maximumValueLabel,
            storeView: { featureIdentifier in
                DefaultStoreView(featureIdentifier: featureIdentifier)
            }
        )
    }
}

public struct DefaultStoreView: View {
    let featureIdentifier: String?
    
    public var body: some View {
        if let featureIdentifier, let feature = ExampleFeature(rawValue: featureIdentifier) {
            StoreKit.SubscriptionStoreView(
                productIDs: ["dev.noppe.example.monthly", "dev.noppe.example.annually"],
                marketingContent: {
                    Text(feature.rawValue)
                }
            )
        } else {
            StoreKit.SubscriptionStoreView(
                productIDs: ["dev.noppe.example.monthly", "dev.noppe.example.annually"]
            )
        }
    }
}

enum ExampleFeature: String {
    case appIcon
    case animal
}
