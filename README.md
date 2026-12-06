# PremiumKit

`PremiumKit` は、iOS アプリのプレミアム機能（課金ガード・バッジ表示・ペイウォール遷移）を SwiftUI の標準コンポーネントと同じ感覚で実装できるライブラリです。  
`EnvironmentValues` と `UITraitCollection` を `UITraitBridgedEnvironmentKey` でブリッジしているため、SwiftUI と UIKit が混在するアプリでも課金状態を一貫して伝播できます。

## Requirements

- iOS 17.0+
- Swift 6.0+

## Installation

Swift Package Manager で追加してください。

```swift
dependencies: [
    .package(url: "https://github.com/noppefoxwolf/PremiumKit.git", from: "0.1.0")
]
```

---

## どの機能にどの API を使うか（Use Case Guide）

### 1. 非プレミアム時の振る舞いを選ぶ（`PremiumBehavior`）

| やりたいこと | 使う API | 非プレミアム時の見た目・挙動 |
| --- | --- | --- |
| **課金前は使わせず、タップでペイウォールを出したい**（例: データ書き出し、限定設定の ON/OFF） | `.premiumBehavior(.locked)`（デフォルト） | 鍵アイコン（`lock.fill`）を表示。タップすると `storeView` をシート表示。 |
| **課金前でもプレビューや遷移先を見せつつ、有料機能であることを伝えたい**（例: アプリアイコン一覧の閲覧、カスタムテーマのプレビュー） | `.premiumBehavior(.badge)` | `PREMIUM` バッジを表示。操作自体はそのまま実行される。 |

### 2. UI の種類に応じてコンポーネントを選ぶ

| 機能の UI | 使うコンポーネント | 用途の例 |
| --- | --- | --- |
| 単発アクション | `PremiumButton` | 画像の高画質保存、CSV エクスポート、限定モーダル表示 |
| 画面遷移 | `PremiumNavigationLink` | 詳細設定画面、限定コンテンツ一覧への遷移 |
| ON / OFF 設定 | `PremiumToggle` | 広告非表示、自動バックアップ、高度な機能の有効化 |
| 選択肢の切り替え | `PremiumPicker` | アプリアイコン、テーマカラー、並び替え条件の選択 |
| 数値の調整 | `PremiumSlider` | フォントサイズ、画質、再生速度の調整 |

### 3. 状態を伝える・訴求を出し分ける（Modifiers）

| やりたいこと | 使う API |
| --- | --- |
| アプリ全体や特定画面に課金状態を渡す | `.premium(_ isPremium: Bool)` |
| 機能ごとにペイウォールの訴求内容を変える | `.premiumFeatureIdentifier(_ identifier: String?)` |
| バッジの見た目を独自デザインに変える | `.premiumBadgeStyle(_ style: some PremiumBadgeStyle)` |
| UIKit 側と課金状態や振る舞いを共有する | `UITraitCollection.isPremium` / `premiumBehavior` / `premiumFeatureIdentifier` |

---

## Quick Start

### 1. ルート View で課金状態を注入する

```swift
import SwiftUI
import PremiumKit

struct ContentView: View {
    @State var isPremium = false
    @State var isAutoBackupEnabled = false

    var body: some View {
        NavigationStack {
            List {
                // デフォルト（.locked）: 非プレミアム時は鍵アイコンが表示され、タップでペイウォールが開く
                PremiumToggle(isOn: $isAutoBackupEnabled) {
                    Text("Auto Backup")
                } storeView: { featureID in
                    PaywallView(featureID: featureID)
                }
                .premiumFeatureIdentifier("auto_backup")

                // .badge: 非プレミアム時でも遷移でき、Premium バッジが表示される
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
    }
}
```

### 2. 推奨パターン: アプリ共通の `storeView` をデフォルト化する

毎回 `storeView:` を書く代わりに、アプリ側で `extension` を定義しておくと、標準の `Button` や `Toggle` とほぼ同じ書き味になります。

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

これにより、利用側はシンプルに書けます：

```swift
PremiumButton {
    exportData()
} label: {
    Text("Export CSV")
}
.premiumFeatureIdentifier("csv_export")
```

---

## バッジのカスタマイズ

`PremiumBadgeStyle` を実装し、`.premiumBadgeStyle(_:)` でバッジの文言やデザインを差し替えられます。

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

## UIKit との連携

`isPremium`、`premiumBehavior`、`premiumFeatureIdentifier` はすべて `UITraitDefinition` として定義され、`UITraitBridgedEnvironmentKey` でブリッジされています。

```swift
// UIKit 側から値を設定すると、配下の UIHostingController (SwiftUI) にも自動で反映されます
viewController.traitOverrides.isPremium = true
viewController.traitOverrides.premiumBehavior = .locked
viewController.traitOverrides.premiumFeatureIdentifier = "custom_theme"

// UIKit 側から現在値を読み取る
if traitCollection.isPremium {
    // プレミアムユーザー向け処理
}
```

---

## License

PremiumKit is available under the MIT license. See the [LICENSE](LICENSE) file for more info.
