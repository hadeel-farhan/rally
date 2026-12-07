import SwiftUI
import RallyKit

/// "SELECT SPORT": 2-column grid of gradient tiles, one per sport.
struct SelectSportView: View {
    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ZStack {
            GlowBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("SELECT\nSPORT")
                        .font(.display(34, .semibold, relativeTo: .largeTitle))
                        .foregroundStyle(Theme.text)
                        .lineSpacing(-4)
                        .padding(.top, 8)

                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(Sport.allCases) { sport in
                            NavigationLink(value: sport) {
                                SportTile(sport: sport)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

private struct SportTile: View {
    let sport: Sport

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: sport.symbolName)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(sport.ink)
                .frame(width: 44, height: 44)
                .background(Color.white.opacity(0.28), in: Circle())
            Spacer(minLength: 26)
            Text(sport.displayName)
                .font(.display(20, .semibold))
                .foregroundStyle(sport.ink)
            Text(sport.ruleSummary)
                .font(.body(13, .medium))
                .foregroundStyle(sport.ink.opacity(0.75))
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 150, alignment: .leading)
        .background(sport.gradient, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(sport.displayName), \(sport.ruleSummary)")
    }
}

/// Temporary destination until the Setup screen lands in M3.
struct SetupPlaceholderView: View {
    let sport: Sport

    var body: some View {
        ZStack {
            GlowBackground(start: sport.startColor, end: sport.endColor)
            VStack(spacing: 16) {
                SportBadge(sport: sport, size: 72)
                Text("\(sport.displayName) setup")
                    .font(.display(28))
                    .foregroundStyle(Theme.text)
                Text("Coming in Milestone 3")
                    .font(.body(15))
                    .foregroundStyle(Theme.muted)
            }
        }
    }
}

#Preview { NavigationStack { SelectSportView() } }
