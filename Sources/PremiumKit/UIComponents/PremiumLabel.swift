import SwiftUI

struct PremiumLabel<Label: View>: View {
    @Environment(\.isPremium)
    var isPremium
    
    @Environment(\.premiumBehavior)
    var premiumBehavior
    
    let label: () -> Label
    
    var body: some View {
        switch (premiumBehavior, isPremium) {
        case (.locked, false):
            LockedLabel(label: label)
        case (.badge, false):
            LabeledContent(
                content: {
                    PremiumBadge()
                },
                label: {
                    label()
                }
            )
        default:
            label()
        }
    }
}
