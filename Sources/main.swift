import SwiftUI

@main
struct LegoBuilderGameApp: App {
    var body: some Scene {
        WindowGroup {
            LegoBuilderGameView()
                .frame(minWidth: 600, minHeight: 400)
        }
    }
}