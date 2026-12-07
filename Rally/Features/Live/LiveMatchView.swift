import SwiftUI
import UIKit
import RallyKit

/// Full-screen live match. Switches to Full time when the match ends.
struct LiveMatchView: View {
    @Bindable var session: MatchSession
    @Environment(AppRouter.self) private var router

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
                ConfirmDialog(
                    sport: session.sport,
                    symbol: "exclamationmark",
                    title: "Are you sure you want to end the match?",
                    message: nil,
                    confirmTitle: "End match",
                    cancelTitle: "Keep playing",
                    onConfirm: { withAnimation { session.confirmEnd() } },
                    onCancel: { withAnimation { session.cancelEnd() } }
                )
                .transition(.opacity)
            }

            if session.isConfirmingDiscard {
                ConfirmDialog(
                    sport: session.sport,
                    symbol: "trash",
                    title: "Are you sure you want to discard?",
                    message: nil,
                    confirmTitle: "Discard",
                    cancelTitle: "Cancel",
                    onConfirm: { session.isConfirmingDiscard = false; router.finishMatch(saved: false) },
                    onCancel: { withAnimation { session.isConfirmingDiscard = false } }
                )
                .transition(.opacity)
            }

            if session.isConfirmingUndo {
                ConfirmDialog(
                    sport: session.sport,
                    symbol: "arrow.uturn.backward",
                    title: "Undo last action?",
                    message: nil,
                    confirmTitle: "Undo",
                    cancelTitle: "Cancel",
                    onConfirm: { withAnimation { session.confirmUndo() } },
                    onCancel: { withAnimation { session.isConfirmingUndo = false } }
                )
                .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.2), value: session.phase)
        .animation(.easeOut(duration: 0.2), value: session.isConfirmingUndo)
        .animation(.easeOut(duration: 0.2), value: session.isConfirmingDiscard)
        .sensoryFeedback(.impact(weight: .medium), trigger: session.state.actionsPlayed)
        .sensoryFeedback(.success, trigger: session.phase == .fullTime)
        .sensoryFeedback(.warning, trigger: session.errorCount)
        // Very large text sizes would crowd out the score, so the live screen caps Dynamic Type.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .sheet(isPresented: $session.isEditingScore) {
            EditScoreSheet(session: session)
                .presentationDetents([.medium, .large])
                .presentationBackground(Theme.panel)
                .presentationCornerRadius(32)
        }
        // Keep the screen awake while scoring.
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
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

/// Centred confirmation card over a dimmed background ("End match?", "Undo?", …).
struct ConfirmDialog: View {
    let sport: Sport
    let symbol: String
    let title: String
    let message: String?
    let confirmTitle: String
    let cancelTitle: String
    let onConfirm: () -> Void
    let onCancel: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .onTapGesture(perform: onCancel)

            VStack(spacing: 10) {
                Image(systemName: symbol)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(sport.ink)
                    .frame(width: 52, height: 52)
                    .background(sport.gradient, in: Circle())
                Text(title)
                    .font(.display(22))
                    .foregroundStyle(Theme.text)
                    .multilineTextAlignment(.center)
                if let message {
                    Text(message)
                        .font(.body(14))
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.center)
                }
                Color.clear.frame(height: 6)
                Button(confirmTitle, action: onConfirm)
                    .buttonStyle(PillButtonStyle(kind: .filled(sport.gradient, ink: sport.ink), height: 52))
                Button(cancelTitle, action: onCancel)
                    .buttonStyle(PillButtonStyle(kind: .glass, height: 52))
            }
            .padding(.horizontal, 22)
            .padding(.top, 26)
            .padding(.bottom, 22)
            .background(Theme.panel, in: RoundedRectangle(cornerRadius: 32, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 32, style: .continuous).stroke(Theme.glassStroke, lineWidth: 1))
            .frame(maxWidth: 420)
            .padding(.horizontal, 24)
        }
        .accessibilityAddTraits(.isModal)
    }
}
