import Foundation
import Observation
import RallyKit

/// A match being played on the phone: wraps the RallyKit engine and drives the live UI.
@Observable
final class MatchSession: Identifiable {
    enum Phase: Equatable {
        case playing
        case confirmingEnd
        case fullTime
    }

    let id = UUID()
    let setup: MatchSetup
    let startedAt = Date()
    private(set) var endedAt: Date?
    private(set) var match: Match
    private(set) var message = "Tap a side to score"
    var phase: Phase = .playing

    init(setup: MatchSetup) {
        self.setup = setup
        self.match = Match(ruleset: setup.ruleset)
    }

    var sport: Sport { setup.sport }
    var names: Pair<String> { setup.names }
    var colors: SideColors { setup.colors }
    var state: MatchState { match.state }
    var result: MatchResult { match.result }
    var canUndo: Bool { match.canUndo }

    func score(_ side: Side, amount: Int = 1) {
        guard phase == .playing else { return }
        let outcome = match.score(side, amount: amount)
        guard outcome != .ignored else { return }
        message = Announcer.message(for: outcome, sport: sport, names: names)
        if case .match = outcome {
            endedAt = Date()
            phase = .fullTime
        }
    }

    func undo() {
        guard match.undo() else { return }
        message = "Last action undone"
        if !match.isFinished {
            endedAt = nil
            phase = .playing
        }
    }

    func switchServer() {
        guard let server = state.server else { return }
        match.setServer(server.other)
        message = "\(names[server.other]) to serve"
    }

    func nextPeriod() {
        match.nextPeriod()
        message = "\(setup.ruleset.periodName) \(state.period)"
    }

    func requestEnd() { phase = .confirmingEnd }
    func cancelEnd() { phase = .playing }

    func confirmEnd() {
        match.endEarly()
        endedAt = Date()
        phase = .fullTime
    }

    /// Headline for Full time: "Ali & Sara win" or "It's a draw".
    var winnerHeadline: String {
        guard let winner = result.winner else { return "It's a draw" }
        return "\(names[winner]) win"
    }

    func makeSavedMatch() -> SavedMatch {
        SavedMatch(sport: sport, startedAt: startedAt, endedAt: endedAt ?? Date(), names: names, colors: colors,
                   result: result, ruleset: setup.ruleset)
    }
}
