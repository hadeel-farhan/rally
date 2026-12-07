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
                            NavigationLink(value: PlayRoute.setup(sport)) {
                                SportTile(sport: sport)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 110)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

private struct SportTile: View {
    let sport: Sport

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: sport.symbolName)
                .font(.system(size: 26, weight: .semibold))
                .foregroundStyle(sport.ink)
                .frame(width: 56, height: 56)
                .background(Color.white.opacity(0.28), in: Circle())
            Text(sport.displayName)
                .font(.display(20, .semibold))
                .foregroundStyle(sport.ink)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 150)
        .padding(16)
        .background(sport.gradient, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(sport.displayName)
    }
}

#Preview { NavigationStack { SelectSportView() }.environment(AppRouter()) }
