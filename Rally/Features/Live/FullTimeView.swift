import SwiftUI
import SwiftData
import RallyKit

/// Result after a match ends: winner, score, and only two choices — Save match or Discard.
struct FullTimeView: View {
    let session: MatchSession
    @Environment(AppRouter.self) private var router
    @Environment(\.modelContext) private var modelContext
    @State private var confirmDiscard = false

    var body: some View {
        let result = session.result
        ScrollView {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 8) {
                Text("FULL TIME")
                    .font(.body(11, .bold))
                    .foregroundStyle(session.sport.ink)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(session.sport.gradient, in: Capsule())
                Text(session.setup.title).font(.body(13, .semibold)).foregroundStyle(Theme.muted)
            }

            Text(session.winnerHeadline)
                .font(.display(36))
                .foregroundStyle(Theme.text)

            VStack(spacing: 0) {
                scoreRow(.a, value: result.headline.a, isWinner: result.winner == .a)
                Divider().overlay(Color.white.opacity(0.08))
                scoreRow(.b, value: result.headline.b, isWinner: result.winner == .b)
            }
            .glassCard(radius: 26)

            if !result.breakdown.isEmpty && session.sport.scoringKind != .count {
                breakdown(result.breakdown)
            }

            Text(Date.now.formatted(date: .abbreviated, time: .shortened))
                .font(.body(14, .medium))
                .foregroundStyle(Theme.muted)

            if session.isEmpty {
                Label("Nothing was scored in this match.", systemImage: "info.circle")
                    .font(.body(13, .medium))
                    .foregroundStyle(Theme.muted)
            }

        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .readableWidth()
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
        VStack(spacing: 12) {
            if session.canUndo {
                Button {
                    session.requestUndo()
                } label: {
                    Label("Undo last action and keep playing", systemImage: "arrow.uturn.backward")
                        .font(.body(13, .semibold))
                        .foregroundStyle(Theme.muted)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }

            Button("Save match") {
                modelContext.insert(session.makeSavedMatch())
                try? modelContext.save()
                router.finishMatch(saved: true)
            }
            .buttonStyle(PillButtonStyle(kind: .filled(session.sport.gradient, ink: session.sport.ink)))

            Button("Discard") { confirmDiscard = true }
                .buttonStyle(PillButtonStyle(kind: .glass))
                .confirmationDialog("Discard this match?", isPresented: $confirmDiscard, titleVisibility: .visible) {
                    Button("Discard match", role: .destructive) { router.finishMatch(saved: false) }
                } message: {
                    Text("It won't be saved to your history.")
                }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .readableWidth()
        }
    }

    private func scoreRow(_ side: Side, value: Int, isWinner: Bool) -> some View {
        let color = session.colors[side].color
        return HStack(spacing: 12) {
            Circle().fill(color).frame(width: 12, height: 12)
            Text(session.names[side]).font(.display(18, .medium)).foregroundStyle(Theme.text)
            if isWinner {
                Image(systemName: "trophy.fill").font(.system(size: 14)).foregroundStyle(color)
            }
            Spacer()
            Text("\(value)").font(.display(48)).monospacedDigit().foregroundStyle(color)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .accessibilityElement(children: .combine)
    }

    private func breakdown(_ sets: [Pair<Int>]) -> some View {
        let label = session.sport == .badminton ? "Games" : "Sets"
        return HStack(spacing: 14) {
            SectionLabel(text: label)
            ForEach(sets.indices, id: \.self) { index in
                Text("\(sets[index].a)–\(sets[index].b)")
                    .font(.display(16, .medium))
                    .foregroundStyle(Theme.text)
            }
            Spacer()
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .glassCard(radius: 20)
    }
}
