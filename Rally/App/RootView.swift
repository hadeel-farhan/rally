import SwiftUI
import RallyKit

/// Milestone 1 entry point. Auth, Home and the tab bar replace this in M3–M4.
struct RootView: View {
    var body: some View {
        NavigationStack {
            SelectSportView()
                .navigationDestination(for: Sport.self) { sport in
                    SetupPlaceholderView(sport: sport)
                }
        }
    }
}

#Preview { RootView() }
