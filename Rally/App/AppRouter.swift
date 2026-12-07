import SwiftUI
import RallyKit

enum AppTab: Hashable {
    case play, history
}

enum PlayRoute: Hashable {
    case setup(Sport)
}

/// App-wide navigation state: selected tab, the Play stack, and the live match (shown full screen).
@Observable
final class AppRouter {
    var tab: AppTab = .play
    var playPath: [PlayRoute] = []
    var liveSession: MatchSession?

    func openSetup(for sport: Sport) {
        tab = .play
        playPath = [.setup(sport)]
    }

    func startMatch(_ setup: MatchSetup) {
        liveSession = MatchSession(setup: setup)
    }

    /// A match that was in progress when the app last closed, if any.
    var pendingResume: LiveMatchSnapshot?

    func checkForUnfinishedMatch() {
        guard liveSession == nil, pendingResume == nil else { return }
        pendingResume = LiveMatchStore.load()
    }

    func resumePending() {
        guard let snapshot = pendingResume else { return }
        pendingResume = nil
        liveSession = MatchSession(snapshot: snapshot)
    }

    func discardPending() {
        pendingResume = nil
        LiveMatchStore.clear()
    }

    /// Called from Full time. Saved matches jump to History; discarded ones go back to the start.
    func finishMatch(saved: Bool) {
        LiveMatchStore.clear()
        liveSession = nil
        playPath = []
        tab = saved ? .history : .play
    }
}
