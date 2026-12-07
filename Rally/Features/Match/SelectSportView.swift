import SwiftUI
import RallyKit

/// "SELECT SPORT": gradient tiles with the sport icon and name, centred. Adapts from 2 columns (phone) to more (iPad).
struct SelectSportView: View {
    private let columns = [GridItem(.adaptive(minimum: 150, maximum: 260), spacing: 12)]

    var body: some View {
        ZStack {
            GlowBackground()
            ScrollView {
                VStack(spacing: 20) {
                    Text("SELECT SPORT")
                        .font(.display(32, .semibold, relativeTo: .largeTitle))
                        .foregroundStyle(Theme.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 28)
                        .padding(.bottom, 16)
                        .accessibilityAddTraits(.isHeader)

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
                .readableWidth(820)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

private struct SportTile: View {
    let sport: Sport
    @ScaledMetric(relativeTo: .title2) private var iconSize: CGFloat = 28

    var body: some View {
        VStack(spacing: 12) {
            SportGlyph(sport: sport, size: iconSize)
                .foregroundStyle(sport.ink)
                .frame(width: iconSize * 2, height: iconSize * 2)
                .background(Color.white.opacity(0.28), in: Circle())
            Text(sport.displayName)
                .font(.display(20, .semibold, relativeTo: .title3))
                .foregroundStyle(sport.ink)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .frame(minHeight: 150)
        .background(sport.gradient, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: 26))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(sport.displayName)
    }
}

#Preview { NavigationStack { SelectSportView() }.environment(AppRouter()) }
