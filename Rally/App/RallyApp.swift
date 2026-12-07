import SwiftUI
import SwiftData

@main
struct RallyApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.dark)
                .tint(Theme.brandStart)
        }
        .modelContainer(for: SavedMatch.self)
    }
}
