import Foundation
import Observation
import RallyKit

/// A match being played on the phone: wraps the RallyKit engine and drives the live UI.
/// Undo is unlimited (back to the start), but every undo is confirmed first.
@Observable
final class MatchSession: Identifiable {
    enum Phase: Equatable {
        case playing
        case confirmingEnd
        case fullTime
    }

    let id = UUID()
    let setup: MatchSetup
    let startedAt: Date
    private(set) var endedAt: Date?
    private(set) var match: Match
    private(set) var message = "Tap a side to score"
    /// True when the last message is an error (e.g. "Limit reached"); shown in red.
    private(set) var messageIsError = false
    /// Increments on each refused action, to trigger a warning haptic.
    private(set) var errorCount = 0
    var phase: Phase = .playing

    var isConfirmingUndo = false
    var isConfirmingDiscard = false
    var isEditingScore = false

    init(setup: MatchSetup) {
        self.setup = setup
        self.startedAt = Date()
        self.match = Match(ruleset: setup.ruleset)
        persist()
    }

    /// Restores a match that was in progress when the app closed.
    init(snapshot: LiveMatchSnapshot) {
        self.setup = snapshot.setup
        self.startedAt = snapshot.startedAt
        self.match = snapshot.match
        self.message = snapshot.message
        self.phase = snapshot.match.isFinished ? .fullTime : .playing
        self.endedAt = snapshot.match.isFinished ? Date() : nil
    }

    var sport: Sport { setup.sport }
    var names: Pair<String> { setup.names }
    var colors: SideColors { setup.colors }
    var state: MatchState { match.state }
    var result: MatchResult { match.result }
    var canUndo: Bool { match.canUndo }
    /// Nothing scored yet (used to warn before saving an empty match).
    var isEmpty: Bool { state.actionsPlayed == 0 }

    // MARK: Actions

    func score(_ side: Side, amount: Int = 1) {
        guard phase == .playing else { return }
        let outcome = match.score(side, amount: amount)
        guard outcome != .ignored else { return }
        if case .limitReached = outcome {
            message = "Limit reached: scores stop at \(setup.ruleset.scoreLimit)"
            messageIsError = true
            errorCount += 1
            return
        }
        messageIsError = false
        message = Announcer.message(for: outcome, sport: sport, names: names)
        if case .match = outcome {
            endedAt = Date()
            phase = .fullTime
        }
        persist()
    }

    func switchServer() {
        guard let server = state.server else { return }
        match.setServer(server.other)
        message = "\(names[server.other]) to serve"
        persist()
    }

    func nextPeriod() {
        let before = state.period
        match.nextPeriod()
        guard state.period != before else { return }
        message = "\(setup.ruleset.periodName) \(state.period)"
        persist()
    }

    /// Applies a manual score correction. Returns an error message if the score isn't possible.
    func applyEdit(_ edit: ScoreEdit) -> String? {
        switch match.edit(edit) {
        case .success:
            message = "Score edited"
            isEditingScore = false
            persist()
            return nil
        case .failure(let error):
            return error == .noChange ? nil : error.message
        }
    }

    // MARK: Undo (unlimited, each one confirmed)

    func requestUndo() {
        // Once the match has ended there's no going back: save or discard.
        guard canUndo, phase != .fullTime else { return }
        isConfirmingUndo = true
    }

    func confirmUndo() {
        isConfirmingUndo = false
        guard match.undo() else { return }
        message = "Last action undone"
        messageIsError = false
        if !match.isFinished {
            endedAt = nil
            phase = .playing
        }
        persist()
    }

    // MARK: Ending

    func requestEnd() { phase = .confirmingEnd }
    func cancelEnd() { phase = .playing }

    func confirmEnd() {
        match.endEarly()
        endedAt = Date()
        phase = .fullTime
        persist()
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

    // MARK: Private

    private func persist() {
        LiveMatchStore.save(LiveMatchSnapshot(setup: setup, startedAt: startedAt, match: match, message: message))
    }
}

/// What gets written to disk after every action, so a match survives the app being closed or crashing.
struct LiveMatchSnapshot: Codable {
    var setup: MatchSetup
    var startedAt: Date
    var match: Match
    var message: String
}

enum LiveMatchStore {
    private static let key = "rally.liveMatch.v2"

    static func save(_ snapshot: LiveMatchSnapshot) {
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    static func load() -> LiveMatchSnapshot? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(LiveMatchSnapshot.self, from: data)
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}
