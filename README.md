# PremiumKit

`PremiumKit` is a SwiftUI library for gating premium features with familiar drop-in wrappers around standard SwiftUI controls.  
Because its environment values are bridged to `UITraitCollection` via `UITraitBridgedEnvironmentKey`, premium state propagates seamlessly across SwiftUI and UIKit boundaries.

## Requirements

- iOS 17.0+
- Swift 6.0+

## Installation

Add `PremiumKit` via Swift Package Manager:

```swift
dependencies: [
    .package(url: "https://github.com/noppefoxwolf/PremiumKit.git", from: "0.1.0")
]
```

---

## Use Case Guide

### 1. Choose the Non-Premium Behavior (`PremiumBehavior`)

| Goal | API | Non-Premium Appearance & Behavior |
| --- | --- | --- |
| **Lock the feature and present a paywall on interaction** (e.g., data export, pro settings) | `.premiumBehavior(.locked)` *(default)* | Displays a lock icon (`lock.fill`). Interacting presents `storeView` as a sheet. |
| **Allow interaction/preview while indicating it is a premium feature** (e.g., browsing app icons, previewing themes) | `.premiumBehavior(.badge)` | Displays a `PREMIUM` badge. Interaction proceeds normally. |

### 2. Choose the Right Component for Your UI

| UI Pattern | Component | Example Use Cases |
| --- | --- | --- |
| Action | `PremiumButton` | High-res export, CSV export, presenting a pro modal |
| Navigation | `PremiumNavigationLink` | Navigating to advanced settings or premium content |
| On / Off Setting | `PremiumToggle` | Ad-free mode, auto backup, advanced toggles |
| Selection | `PremiumPicker` | App icon, theme color, sort order |
| Numeric Adjustment | `PremiumSlider` | Font size, image quality, playback speed |

### 3. Modifiers & State Propagation

| Goal | API |
| --- | --- |
| Provide premium entitlement state | `.premium(_ isPremium: Bool)` |
| Present the paywall from a single container-level sheet | `.premiumStoreSheet(onDismiss:content:)` |
| Pass a feature ID to customize paywall marketing content | `.premiumFeatureIdentifier(_ identifier: String?)` |
| Customize the badge appearance and label | `.premiumBadgeStyle(_ style: some PremiumBadgeStyle)` |
| Share state with UIKit | `UITraitCollection.isPremium` / `premiumBehavior` / `premiumFeatureIdentifier` |

---

## Quick Start

### 1. Inject Premium State and Store Sheet at the Root

When using `PremiumKit` controls inside `List` or `Form`, apply `.premiumStoreSheet` once at the container root (outside `List` or `Form`) so all descendant controls present from a single container-level `.sheet` instead of per-cell sheets. While `.premiumStoreSheet` is active, its `content` takes precedence and each control's `storeView` acts as a fallback.

```swift
import SwiftUI
import PremiumKit

struct ContentView: View {
    @State var isPremium = false
    @State var isAutoBackupEnabled = false

    var body: some View {
        NavigationStack {
            List {
                // Default (.locked): shows a lock icon and opens the paywall when tapped
                PremiumToggle(isOn: $isAutoBackupEnabled) {
                    Text("Auto Backup")
                } storeView: { featureID in
                    PaywallView(featureID: featureID)
                }
                .premiumFeatureIdentifier("auto_backup")

                // .badge: allows navigation while displaying a Premium badge
                PremiumNavigationLink {
                    AppIconPreviewView()
                } label: {
                    Text("App Icon")
                } storeView: { featureID in
                    PaywallView(featureID: featureID)
                }
                .premiumBehavior(.badge)
            }
        }
        .premium(isPremium)
        .premiumStoreSheet { featureID in
            PaywallView(featureID: featureID)
        }
    }
}
```

> **Note on nested modals & containers:** Apply `.premiumStoreSheet` once per navigation container rather than nesting it in child views. Because SwiftUI sheets inherit environment values from their presenting view, if you present a `.sheet` or `.fullScreenCover` containing `PremiumKit` controls from inside a `.premiumStoreSheet` hierarchy, re-apply `.premiumStoreSheet` at the modal's root (or clear it with `.environment(\.presentPremiumStore, nil)`).

### 2. Recommended Pattern: Define a Default `storeView`

To avoid passing `storeView:` at every call site, extend the components in your app with your shared paywall view:

```swift
import StoreKit
import SwiftUI
import PremiumKit

struct AppStoreView: View {
    let featureIdentifier: String?

    var body: some View {
        SubscriptionStoreView(
            productIDs: ["com.example.monthly", "com.example.yearly"]
        ) {
            if let featureIdentifier {
                Text("Unlock \(featureIdentifier)")
            } else {
                Text("Upgrade to Premium")
            }
        }
    }
}

extension PremiumButton where StoreView == AppStoreView {
    init(
        action: @escaping () -> Void,
        @ViewBuilder label: @escaping () -> Label
    ) {
        self.init(
            action: action,
            label: label,
            storeView: { AppStoreView(featureIdentifier: $0) }
        )
    }
}
```

Call sites then look just like standard SwiftUI controls:

```swift
PremiumButton {
    exportData()
} label: {
    Text("Export CSV")
}
.premiumFeatureIdentifier("csv_export")
```

---

## Customizing the Badge

Conform to `PremiumBadgeStyle` and apply `.premiumBadgeStyle(_:)` to customize the badge's text and appearance:

```swift
struct CapsulePremiumBadgeStyle: PremiumBadgeStyle {
    func makeBody(configuration: Configuration) -> some View {
        Label("Pro", systemImage: "crown.fill")
            .font(.caption.bold())
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(.tint, in: Capsule())
    }
}

ContentView()
    .premiumBadgeStyle(CapsulePremiumBadgeStyle())
```

---

## UIKit Interoperability

`isPremium`, `premiumBehavior`, and `premiumFeatureIdentifier` are defined as `UITraitDefinition` and bridged via `UITraitBridgedEnvironmentKey`:

```swift
// Values set in UIKit automatically propagate to child UIHostingControllers
viewController.traitOverrides.isPremium = true
viewController.traitOverrides.premiumBehavior = .locked
viewController.traitOverrides.premiumFeatureIdentifier = "custom_theme"

// Read the current value from UIKit
if traitCollection.isPremium {
    // Premium-only behavior
}
```

`presentPremiumStore` is SwiftUI-only and does not bridge across `UITraitCollection` / `UIHostingController` boundaries; `PremiumKit` controls hosted across a UIKit boundary automatically fall back to their local `.sheet` presentation unless `.premiumStoreSheet` is applied inside that hosting controller.

---

## License

PremiumKit is available under the MIT license. See the [LICENSE](LICENSE) file for more info.
