import SwiftUI
import UIKit
import Testing
@testable import PremiumKit

@Suite
struct PremiumKitTests {
    @Test
    func defaultEnvironmentValues() {
        let env = EnvironmentValues()
        #expect(env.isPremium == false)
        #expect(env.premiumBehavior == .locked)
        #expect(env.premiumFeatureIdentifier == nil)
        #expect(env.presentPremiumStore == nil)
    }

    @Test
    @MainActor
    func presentPremiumStoreAction() {
        @MainActor
        final class Recorder {
            var featureIdentifiers: [String?] = []
        }

        let recorder = Recorder()
        let action = PresentPremiumStoreAction { featureIdentifier in
            recorder.featureIdentifiers.append(featureIdentifier)
        }

        action("appIcon")
        action()

        #expect(recorder.featureIdentifiers == ["appIcon", nil])
    }

    @Test
    func defaultTraitValues() {
        let traits = UITraitCollection()
        #expect(traits.isPremium == false)
        #expect(traits.premiumBehavior == .locked)
        #expect(traits.premiumFeatureIdentifier == nil)
    }

    @Test
    func traitCollectionMutation() {
        let traits = UITraitCollection(mutations: { mutableTraits in
            mutableTraits.isPremium = true
            mutableTraits.premiumBehavior = .badge
            mutableTraits.premiumFeatureIdentifier = "appIcon"
        })
        #expect(traits.isPremium == true)
        #expect(traits.premiumBehavior == .badge)
        #expect(traits.premiumFeatureIdentifier == "appIcon")
    }
}
