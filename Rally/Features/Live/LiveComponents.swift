import SwiftUI
import RallyKit

/// Small "● SERVING" tag in the side's colour.
struct ServingPill: View {
    let color: Color

    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 7, height: 7)
            Text("SERVING").font(.body(10, .bold)).tracking(0.6)
        }
        .foregroundStyle(color)
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(color.opacity(0.22), in: Capsule())
        .accessibilityLabel("Serving")
    }
}

/// One side's big tappable area: name, serving tag, and the score.
struct SideScoreZone<Footer: View>: View {
    let side: Side
    let name: String
    let value: String
    let color: Color
    var isServing = false
    var tappable = true
    var numberSize: CGFloat = 140
    var action: () -> Void = {}
    @ViewBuilder var footer: Footer

    var body: some View {
        let content = VStack(spacing: 0) {
            HStack(spacing: 8) {
                Text(side == .a ? "A" : "B")
                    .font(.body(11, .bold))
                    .foregroundStyle(color)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(color.opacity(0.2), in: Capsule())
                Text(name)
                    .font(.display(22, .semibold, relativeTo: .title3))
                    .foregroundStyle(Theme.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                if isServing { ServingPill(color: color) }
                Spacer(minLength: 4)
                if tappable {
                    Text("Tap to score").font(.body(12, .medium)).foregroundStyle(color.opacity(0.8))
                }
            }
            // Size the score to the space available, so it fits an iPhone SE as well as an iPad.
            GeometryReader { geo in
                Text(value)
                    .font(.score(min(numberSize, geo.size.height * 0.9, geo.size.width * 0.42)))
                    .monospacedDigit()
                    .foregroundStyle(color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .contentTransition(.numericText())
            }
            .frame(minHeight: 60)
            footer
        }
        .padding(.horizontal, 20)
        .padding(.top, 18)
        .padding(.bottom, 14)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(color.opacity(0.08), in: RoundedRectangle(cornerRadius: 30, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 30, style: .continuous).stroke(color.opacity(0.85), lineWidth: 1.5))

        if tappable {
            Button(action: action) { content.contentShape(RoundedRectangle(cornerRadius: 30)) }
                .buttonStyle(ScorePressStyle())
                .accessibilityLabel("\(name), \(value)")
                .accessibilityHint("Double tap to score a point")
        } else {
            content
        }
    }
}

extension SideScoreZone where Footer == EmptyView {
    init(side: Side, name: String, value: String, color: Color, isServing: Bool = false, numberSize: CGFloat = 140,
         action: @escaping () -> Void) {
        self.init(side: side, name: name, value: value, color: color, isServing: isServing, tappable: true,
                  numberSize: numberSize, action: action, footer: { EmptyView() })
    }
}

/// Subtle press feedback for score areas and buttons.
struct ScorePressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// "+1 / +2 / +3 / −1 / Goal" button in a side's colour.
struct PointButton: View {
    let label: String
    let color: Color
    var fontSize: CGFloat = 40
    var filled = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.score(fontSize))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(filled ? Theme.ink : color)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(filled ? color : color.opacity(0.08), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(color.opacity(filled ? 0 : 0.85), lineWidth: 1.5))
                .contentShape(RoundedRectangle(cornerRadius: 24))
        }
        .buttonStyle(ScorePressStyle())
    }
}

/// Header: End button, sport title in the sport colour, rule line, and a menu.
struct LiveTopBar: View {
    let session: MatchSession

    var body: some View {
        HStack(spacing: 10) {
            Button("End") { session.requestEnd() }
                .font(.display(15, .medium))
                .foregroundStyle(Theme.text)
                .frame(width: 88, height: 40)
                .glassCard(radius: 20, opacity: 0.08)
                .buttonStyle(.plain)

            Text(session.setup.title)
                .font(.display(20))
                .foregroundStyle(session.sport.startColor)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity)

            HStack(spacing: 8) {
                Button {
                    session.isEditingScore = true
                } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Theme.text)
                        .frame(width: 40, height: 40)
                        .glassCard(radius: 20, opacity: 0.08)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Edit score")

            Menu {
                if session.state.server != nil {
                    Button("Switch server", systemImage: "arrow.left.arrow.right") { session.switchServer() }
                }
                Button("Edit score", systemImage: "pencil") { session.isEditingScore = true }
                Button("End match", systemImage: "flag.checkered", role: .destructive) { session.requestEnd() }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.text)
                    .frame(width: 40, height: 40)
                    .glassCard(radius: 20, opacity: 0.08)
            }
            .accessibilityLabel("More")
            }
        }
    }

}

/// Footer: last-action message and Undo.
struct LiveBottomBar: View {
    let session: MatchSession

    var body: some View {
        HStack(spacing: 10) {
            Label {
                Text(session.message)
            } icon: {
                if session.messageIsError { Image(systemName: "exclamationmark.triangle.fill") }
            }
                .font(.body(14, session.messageIsError ? .semibold : .medium))
                .foregroundStyle(session.messageIsError ? Theme.danger : Theme.text)
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 18)
                .frame(height: 54)
                .glassCard(radius: 27, opacity: 0.07)
                .accessibilityAddTraits(.updatesFrequently)
            Button {
                session.requestUndo()
            } label: {
                Label("Undo", systemImage: "arrow.uturn.backward")
                    .font(.display(15))
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, 20)
                    .frame(height: 54)
                    .background(Color.white.opacity(session.canUndo ? 1 : 0.4), in: Capsule())
            }
            .buttonStyle(.plain)
            .disabled(!session.canUndo)
        }
    }
}

/// Quarter / half indicator with an on-screen button to move to the next one (basketball, football).
struct PeriodBar: View {
    let session: MatchSession

    private var ruleset: Ruleset { session.setup.ruleset }
    private var isLast: Bool { session.state.period >= ruleset.periods }

    var body: some View {
        HStack(spacing: 12) {
            Text("\(ruleset.periodName) \(session.state.period) of \(ruleset.periods)")
                .font(.display(16, .medium))
                .foregroundStyle(Theme.text)
            Spacer(minLength: 8)
            Button {
                session.nextPeriod()
            } label: {
                Label(isLast ? "Final \(ruleset.periodName.lowercased())" : "Next \(ruleset.periodName.lowercased())",
                      systemImage: "forward.end.fill")
                    .font(.display(14))
                    .foregroundStyle(isLast ? Theme.muted : session.sport.ink)
                    .padding(.horizontal, 14)
                    .frame(height: 36)
                    .background {
                        if isLast { Capsule().fill(Color.white.opacity(0.06)) } else { Capsule().fill(session.sport.gradient) }
                    }
            }
            .buttonStyle(.plain)
            .disabled(isLast)
        }
        .padding(.leading, 16)
        .padding(.trailing, 6)
        .padding(.vertical, 6)
        .glassCard(radius: 24)
    }
}
