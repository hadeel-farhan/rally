import SwiftUI
import RallyKit

/// "Edit score": fix a mistake that Undo can't reach. Changes apply only after "Confirm new score".
struct EditScoreSheet: View {
    let session: MatchSession
    @State private var draft: ScoreEdit
    @State private var error: String?

    init(session: MatchSession) {
        self.session = session
        _draft = State(initialValue: ScoreEdit(from: session.state))
    }

    private var ruleset: Ruleset { session.setup.ruleset }
    private var kind: ScoringKind { session.sport.scoringKind }
    private var draftIsTiebreak: Bool {
        kind == .racket && ruleset.tiebreakEnabled
            && draft.games.a == ruleset.gamesPerSet && draft.games.b == ruleset.gamesPerSet
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Edit score").font(.display(26)).foregroundStyle(Theme.text)
                    Text("Fix a mistake. The new score only applies when you confirm, and you can undo it like any other action.")
                        .font(.body(13))
                        .foregroundStyle(Theme.muted)
                }

                ForEach([Side.a, Side.b], id: \.self) { side in
                    sideEditor(side)
                }

                if session.sport.tracksServe {
                    GradientSegmented(
                        title: "Serving next",
                        options: [(Side.a, session.names.a), (Side.b, session.names.b)],
                        selection: Binding(get: { draft.server ?? .a }, set: { draft.server = $0 }),
                        gradient: session.sport.gradient,
                        ink: session.sport.ink
                    )
                }

                if let error {
                    Label(error, systemImage: "exclamationmark.triangle.fill")
                        .font(.body(13, .semibold))
                        .foregroundStyle(Theme.danger)
                }

                Button("Confirm new score") {
                    if let problem = session.applyEdit(draft) {
                        error = problem
                    } else {
                        session.isEditingScore = false
                    }
                }
                .buttonStyle(PillButtonStyle(kind: .filled(session.sport.gradient, ink: session.sport.ink)))

                Button("Cancel") { session.isEditingScore = false }
                    .buttonStyle(PillButtonStyle(kind: .glass))
            }
            .padding(22)
            .readableWidth()
        }
        .onChange(of: draft) { error = nil }
    }

    @ViewBuilder
    private func sideEditor(_ side: Side) -> some View {
        let color = session.colors[side].color
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Circle().fill(color).frame(width: 12, height: 12)
                Text(session.names[side]).font(.display(18)).foregroundStyle(Theme.text)
            }

            if kind == .racket && !draftIsTiebreak {
                GradientSegmented(title: "Points", options: racketPointOptions, selection: $draft.points[side],
                                  gradient: session.sport.gradient, ink: session.sport.ink)
            } else {
                NumberStepper(title: draftIsTiebreak ? "Tiebreak points" : "Points", value: $draft.points[side],
                              range: minimumPoints...999, color: color)
            }

            if kind == .racket {
                NumberStepper(title: "Games this set", value: $draft.games[side],
                              range: 0...(ruleset.gamesPerSet + 1), color: color)
            }
        }
        .padding(16)
        .glassCard(radius: 22)
    }

    private var racketPointOptions: [(value: Int, label: String)] {
        var options: [(value: Int, label: String)] = [(0, "0"), (1, "15"), (2, "30"), (3, "40")]
        if ruleset.deuceRule == .advantage { options.append((4, "AD")) }
        return options
    }

    private var minimumPoints: Int {
        kind == .count && ruleset.allowsNegative ? -999 : 0
    }
}

/// − value + control.
struct NumberStepper: View {
    let title: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    var color: Color = Theme.text

    var body: some View {
        HStack {
            Text(title).font(.body(13, .medium)).foregroundStyle(Theme.muted)
            Spacer()
            stepButton("minus", enabled: value > range.lowerBound) { value -= 1 }
            Text("\(value)")
                .font(.display(28))
                .monospacedDigit()
                .foregroundStyle(color)
                .frame(minWidth: 56)
                .contentTransition(.numericText())
            stepButton("plus", enabled: value < range.upperBound) { value += 1 }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue("\(value)")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: if value < range.upperBound { value += 1 }
            case .decrement: if value > range.lowerBound { value -= 1 }
            @unknown default: break
            }
        }
    }

    private func stepButton(_ symbol: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Theme.text)
                .frame(width: 40, height: 40)
                .background(Color.white.opacity(enabled ? 0.12 : 0.04), in: Circle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
    }
}
