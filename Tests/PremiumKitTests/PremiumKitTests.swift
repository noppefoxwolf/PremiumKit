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
    func presentPremiumStoreEnvironmentRoundTrip() {
        var env = EnvironmentValues()
        let action = PresentPremiumStoreAction { _ in }
        env.presentPremiumStore = action
        #expect(env.presentPremiumStore == action)
        env.presentPremiumStore = nil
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
    @MainActor
    func storeSheetControllerPreventsDuplicatePresentationAndAllowsRepresent() {
        let controller = PremiumStoreSheetController()
        #expect(controller.presentation == nil)
        #expect(controller.presentAction == controller.presentAction)

        controller.presentAction("appIcon")
        let firstPresentation = controller.presentation
        #expect(firstPresentation?.featureIdentifier == "appIcon")

        // Subsequent triggers while already presented should be ignored.
        controller.presentAction("animal")
        #expect(controller.presentation?.id == firstPresentation?.id)
        #expect(controller.presentation?.featureIdentifier == "appIcon")

        // Dismissing allows presenting a new sheet.
        controller.presentation = nil
        controller.presentAction("animal")
        let secondPresentation = controller.presentation
        #expect(secondPresentation?.featureIdentifier == "animal")
        #expect(secondPresentation?.id != firstPresentation?.id)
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
