import SwiftUI
import PremiumKit

struct ContentView: View {
    @State
    var isPremium: Bool = true
    
    @State
    var isPresented: Bool = false
    
    @State
    var isOn: Bool = false
    
    enum SelectionValue: String, CaseIterable {
        case dog
        case cat
        case fox
        case duck
    }
    
    @State
    var selection: SelectionValue = .fox
    
    @State
    var value: Double = 100
    
    @State
    var isManageSubscriptionsSheetPresented: Bool = false
    
    var body: some View {
        NavigationStack {
            List {
                Section(content: {
                    components
                }, header: {
                    Text("Behavior = .locked")
                })
                .premiumBehavior(.locked)
                
                Section(content: {
                    components
                }, header: {
                    Text("Behavior = .badge")
                })
                .premiumBehavior(.badge)
                
                Section(content: {
                    components
                }, header: {
                    Text("Premium = true")
                })
                .premium(true)
            }
            .toolbar(content: {
                ToolbarItem(placement: .topBarTrailing) {
                    Toggle(isOn: $isPremium) {
                        Text("isPremium")
                    }.toggleStyle(.switch)
                }
                
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        isManageSubscriptionsSheetPresented = true
                    } label: {
                        Image(systemName: "crown")
                    }
                }
            })
        }
        .sheet(isPresented: $isPresented, content: {
            ChildView()
        })
        .manageSubscriptionsSheet(isPresented: $isManageSubscriptionsSheetPresented)
        .premium(isPremium)
        .premiumStoreSheet { featureIdentifier in
            DefaultStoreView(featureIdentifier: featureIdentifier)
        }
    }
    
    @ViewBuilder
    var components: some View {
        PremiumNavigationLink {
            Text("Hello, World!")
        } label: {
            Text("Hello, World!")
        }
        
        PremiumButton(
            action: {
                isPresented = true
            },
            label: {
                Text("App Icon")
            }
        )
        .premiumFeatureIdentifier(ExampleFeature.appIcon.rawValue)
        
        PremiumToggle(
            isOn: $isOn,
            label: {
                Text("Show User Info")
            }
        )
        
        PremiumPicker(
            selection: $selection,
            content: {
                ForEach(SelectionValue.allCases, id: \.self) { value in
                    Text(value.rawValue).tag(value)
                }
            },
            label: {
                Text("Who is favourite animal?")
            }
        )
        .premiumFeatureIdentifier(ExampleFeature.animal.rawValue)
        
        PremiumSlider(
            value: $value,
            in: 0...100,
            step: 10,
            label: {
                Text("Font")
            },
            minimumValueLabel: {
                Image(systemName: "textformat.size.smaller")
            },
            maximumValueLabel: {
                Image(systemName: "textformat.size.larger")
            }
        )
    }
}

struct ChildView: View {
    @State
    var isPremium: Bool = true
    
    var body: some View {
        VStack {
            PremiumButton(
                action: {
                    print("changed!")
                },
                label: {
                    Text("App Icon")
                }
            )
            Toggle(isOn: $isPremium) {
                Text("isPremium")
            }
        }
        .premium(isPremium)
        // Re-apply at the modal root so paywalls present from this sheet rather than its parent.
        .premiumStoreSheet { featureIdentifier in
            DefaultStoreView(featureIdentifier: featureIdentifier)
        }
    }
}
