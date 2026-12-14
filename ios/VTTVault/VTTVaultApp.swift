import SwiftUI

@main
struct VTTVaultApp: App {
    @State private var store = CharacterStore()
    @State private var dice = DiceRoller()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
                .environment(dice)
                .tint(R20.red)
                .preferredColorScheme(.dark)
        }
    }
}
