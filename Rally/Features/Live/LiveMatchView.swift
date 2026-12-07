import SwiftUI
import RallyKit

/// Full-screen live match. Switches to Full time when the match ends.
struct LiveMatchView: View {
    let session: MatchSession

    var body: some View {
        ZStack {
            GlowBackground(start: session.sport.startColor, end: session.sport.endColor)

            if session.phase == .fullTime {
                FullTimeView(session: session)
                    .transition(.opacity)
            } else {
                VStack(spacing: 12) {
                    LiveTopBar(session: session)
                    board
                    LiveBottomBar(session: session)
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 8)
            }

            if session.phase == .confirmingEnd {
                EndMatchDialog(sport: session.sport,
                               onEnd: { withAnimation { session.confirmEnd() } },
                               onCancel: { withAnimation { session.cancelEnd() } })
                    .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.2), value: session.phase)
        .sensoryFeedback(.impact(weight: .medium), trigger: session.state.actionsPlayed)
        .sensoryFeedback(.success, trigger: session.phase == .fullTime)
        .statusBarHidden(false)
    }

    @ViewBuilder private var board: some View {
        switch session.sport {
        case .padel, .tennis: RacketBoard(session: session)
        case .badminton: RallyBoard(session: session)
        case .basketball: ButtonsBoard(session: session)
        case .football: GoalBoard(session: session)
        case .other: CustomBoard(session: session)
        }
    }
}

/// "Are you sure you want to end the match?"
struct EndMatchDialog: View {
    let sport: Sport
    let onEnd: () -> Void
    let onCancel: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .onTapGesture(perform: onCancel)

            VStack(spacing: 10) {
                Image(systemName: "exclamationmark")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(sport.ink)
                    .frame(width: 52, height: 52)
                    .background(sport.gradient, in: Circle())
                Text("Are you sure you want to end the match?")
                    .font(.display(22))
                    .foregroundStyle(Theme.text)
                    .multilineTextAlignment(.center)
                Text("The current score becomes the final result. You can save or discard it next.")
                    .font(.body(14))
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 6)
                Button("End match", action: onEnd)
                    .buttonStyle(PillButtonStyle(kind: .filled(sport.gradient, ink: sport.ink), height: 52))
                Button("Keep playing", action: onCancel)
                    .buttonStyle(PillButtonStyle(kind: .glass, height: 52))
            }
            .padding(.horizontal, 22)
            .padding(.top, 26)
            .padding(.bottom, 22)
            .background(Theme.panel, in: RoundedRectangle(cornerRadius: 32, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 32, style: .continuous).stroke(Theme.glassStroke, lineWidth: 1))
            .padding(.horizontal, 24)
        }
        .accessibilityAddTraits(.isModal)
    }
}
