import SwiftUI
import RallyKit

@main
struct RallyWatchApp: App {
    var body: some Scene {
        WindowGroup {
            WatchStartView()
        }
    }
}

/// Milestone 1 watch start list. Live scoring arrives in M5.
struct WatchStartView: View {
    var body: some View {
        NavigationStack {
            List(Sport.allCases) { sport in
                HStack(spacing: 10) {
                    Image(systemName: sport.symbolName)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(sport.ink)
                        .frame(width: 30, height: 30)
                        .background(Color.white.opacity(0.3), in: Circle())
                    VStack(alignment: .leading, spacing: 0) {
                        Text(sport.displayName).font(.display(15, .semibold))
                        Text(sport.ruleSummary).font(.body(11, .medium)).opacity(0.75)
                    }
                    .foregroundStyle(sport.ink)
                }
                .listRowBackground(RoundedRectangle(cornerRadius: 18).fill(sport.gradient))
            }
            .navigationTitle("Rally")
        }
    }
}

#Preview { WatchStartView() }
