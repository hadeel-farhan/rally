import SwiftUI
import SwiftData
import RallyKit

/// One saved match: score, set/game breakdown, the rules it was played under, Rematch and Delete.
struct MatchDetailView: View {
    let match: SavedMatch
    @Environment(AppRouter.self) private var router
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var confirmDelete = false

    var body: some View {
        ZStack {
            GlowBackground(start: match.sport.startColor, end: match.sport.endColor)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    CircleIconButton(systemName: "chevron.left") { dismiss() }

                    HStack(spacing: 14) {
                        SportBadge(sport: match.sport, size: 52)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(match.title).font(.display(22)).foregroundStyle(Theme.text)
                            Text("\(match.sportTitle) · \(match.endedAt.formatted(date: .abbreviated, time: .shortened))")
                                .font(.body(13, .medium))
                                .foregroundStyle(Theme.muted)
                        }
                    }

                    VStack(spacing: 4) {
                        HStack(spacing: 12) {
                            Text("\(match.headlineA)").foregroundStyle(match.colors.a.color)
                            Text("–").foregroundStyle(Theme.muted).font(.display(32))
                            Text("\(match.headlineB)").foregroundStyle(match.colors.b.color)
                        }
                        .font(.display(60))
                        .monospacedDigit()
                        Text(resultLine).font(.body(14, .medium)).foregroundStyle(Theme.muted)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .glassCard(radius: 26)

                    if !match.breakdown.isEmpty { breakdownTable }
                    rulesCard

                    Button("Rematch") {
                        router.startMatch(MatchSetup(saved: match))
                    }
                    .buttonStyle(PillButtonStyle(kind: .filled(match.sport.gradient, ink: match.sport.ink)))
                    .padding(.top, 8)

                    Button("Delete match", role: .destructive) { confirmDelete = true }
                        .font(.display(15, .medium))
                        .foregroundStyle(Theme.danger)
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, 100)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .readableWidth()
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .confirmationDialog("Delete this match?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                modelContext.delete(match)
                try? modelContext.save()
                dismiss()
            }
        }
    }

    private var resultLine: String {
        guard let winner = match.winner else { return "Draw" }
        let minutes = Int(match.duration / 60)
        return "\(match.names[winner]) won" + (minutes > 0 ? " · \(minutes) min" : "")
    }

    private var breakdownTable: some View {
        let sets = match.breakdown
        let unit = match.sport == .badminton ? "Game" : "Set"
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                SectionLabel(text: "Side")
                Spacer()
                ForEach(sets.indices, id: \.self) { i in
                    SectionLabel(text: "\(unit.prefix(1))\(i + 1)").frame(width: 34)
                }
            }
            ForEach([Side.a, Side.b], id: \.self) { side in
                HStack {
                    Circle().fill(match.colors[side].color).frame(width: 10, height: 10)
                    Text(match.names[side]).font(.display(16, .medium)).foregroundStyle(Theme.text)
                    Spacer()
                    ForEach(sets.indices, id: \.self) { i in
                        Text("\(sets[i][side])")
                            .font(.display(18))
                            .foregroundStyle(sets[i][side] > sets[i][side.other] ? match.colors[side].color : Theme.text)
                            .frame(width: 34)
                    }
                }
            }
        }
        .padding(18)
        .glassCard(radius: 24)
    }

    private var rulesCard: some View {
        let setup = MatchSetup(saved: match)
        return VStack(alignment: .leading, spacing: 8) {
            SectionLabel(text: "Rules (locked for this match)")
            Text(setup.ruleLine).font(.display(16, .medium)).foregroundStyle(Theme.text)
            Text("Duration \(Duration.seconds(match.duration).formatted(.time(pattern: .hourMinuteSecond)))")
                .font(.body(13))
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .glassCard(radius: 24)
    }
}
