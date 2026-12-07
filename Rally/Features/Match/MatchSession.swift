import Foundation
import Observation
import RallyKit

/// A match being played on the phone: wraps the RallyKit engine and drives the live UI.
/// The engine supports multi-step undo, but the app deliberately allows one confirmed undo per action.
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
    var phase: Phase = .playing

    /// True after an action that can be undone; false right after an undo (one undo only).
    private(set) var undoAvailable = false
    /// What Undo will reverse, shown in the confirmation ("1 point for Omar & Lina").
    private(set) var lastActionDescription: String?
    var isConfirmingUndo = false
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
        self.undoAvailable = snapshot.undoAvailable && snapshot.match.canUndo
        self.lastActionDescription = snapshot.lastActionDescription
        self.phase = snapshot.match.isFinished ? .fullTime : .playing
        self.endedAt = snapshot.match.isFinished ? Date() : nil
    }

    var sport: Sport { setup.sport }
    var names: Pair<String> { setup.names }
    var colors: SideColors { setup.colors }
    var state: MatchState { match.state }
    var result: MatchResult { match.result }
    var canUndo: Bool { undoAvailable && match.canUndo }
    /// Nothing scored yet (used to warn before saving an empty match).
    var isEmpty: Bool { state.actionsPlayed == 0 }

    // MARK: Actions

    func score(_ side: Side, amount: Int = 1) {
        guard phase == .playing else { return }
        let outcome = match.score(side, amount: amount)
        guard outcome != .ignored else { return }
        message = Announcer.message(for: outcome, sport: sport, names: names)
        recordUndoable(message)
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
        recordUndoable("Switching the server")
        persist()
    }

    func nextPeriod() {
        let before = state.period
        match.nextPeriod()
        guard state.period != before else { return }
        message = "\(setup.ruleset.periodName) \(state.period)"
        recordUndoable("Moving to \(setup.ruleset.periodName.lowercased()) \(state.period)")
        persist()
    }

    /// Applies a manual score correction. Returns an error message if the score isn't possible.
    func applyEdit(_ edit: ScoreEdit) -> String? {
        switch match.edit(edit) {
        case .success:
            message = "Score edited"
            recordUndoable("Your score edit")
            isEditingScore = false
            persist()
            return nil
        case .failure(let error):
            return error == .noChange ? nil : error.message
        }
    }

    // MARK: Undo (one step, confirmed)

    func requestUndo() {
        guard canUndo else { return }
        isConfirmingUndo = true
    }

    func confirmUndo() {
        isConfirmingUndo = false
        guard canUndo, match.undo() else { return }
        message = "Undone: \(lastActionDescription ?? "last action")"
        undoAvailable = false
        lastActionDescription = nil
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
        recordUndoable("Ending the match")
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

    private func recordUndoable(_ description: String) {
        undoAvailable = true
        lastActionDescription = description
    }

    private func persist() {
        LiveMatchStore.save(LiveMatchSnapshot(setup: setup, startedAt: startedAt, match: match, message: message,
                                              undoAvailable: undoAvailable, lastActionDescription: lastActionDescription))
    }
}

/// What gets written to disk after every action, so a match survives the app being closed or crashing.
struct LiveMatchSnapshot: Codable {
    var setup: MatchSetup
    var startedAt: Date
    var match: Match
    var message: String
    var undoAvailable: Bool
    var lastActionDescription: String?
}

enum LiveMatchStore {
    private static let key = "rally.liveMatch.v1"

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
