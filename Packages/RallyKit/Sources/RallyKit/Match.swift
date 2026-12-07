import Foundation

/// A match in progress: current state plus a multi-step undo history.
/// Deterministic: the same sequence of actions always produces the same state.
public struct Match: Codable, Equatable, Sendable {
    public private(set) var state: MatchState
    private var history: [MatchState] = []

    /// Undo history depth (more than enough for any real game).
    public static let maxUndo = 1000

    public init(ruleset: Ruleset) {
        self.state = MatchState(ruleset: ruleset)
    }

    public var ruleset: Ruleset { state.ruleset }
    public var canUndo: Bool { !history.isEmpty }
    public var isFinished: Bool { state.isFinished }

    /// Score for a side. Racket and rally sports always score 1; count sports use `amount` (e.g. +3, −1).
    @discardableResult
    public mutating func score(_ side: Side, amount: Int = 1) -> ScoreOutcome {
        guard !state.isFinished else { return .ignored }
        var next = state
        let outcome: ScoreOutcome
        switch state.ruleset.sport.scoringKind {
        case .racket:
            guard amount == 1 else { return .ignored }
            outcome = RacketEngine.score(side, in: &next)
        case .rally:
            guard amount == 1 else { return .ignored }
            outcome = RallyEngine.score(side, in: &next)
        case .count:
            guard let result = CountEngine.score(side, amount: amount, in: &next) else { return .ignored }
            outcome = result
        }
        // Score limit: refuse the action instead of passing it.
        let limit = next.ruleset.limit
        if [next.points.a, next.points.b, next.games.a, next.games.b].contains(where: { abs($0) > limit }) {
            return .limitReached(side)
        }
        next.actionsPlayed += 1
        commit(next)
        return outcome
    }

    /// Sets who serves next (e.g. the user corrects the serve mid-game). Undoable.
    public mutating func setServer(_ side: Side) {
        guard state.ruleset.sport.tracksServe, state.server != side else { return }
        var next = state
        next.server = side
        if next.isTiebreak { next.tiebreakFirstServer = side }
        commit(next)
    }

    /// Moves to the next quarter/half for count sports. Undoable.
    public mutating func nextPeriod() {
        guard !state.isFinished, !state.ruleset.unlimited, state.period < state.ruleset.periods else { return }
        var next = state
        next.period += 1
        commit(next)
    }

    /// Steps back one action. Returns false if there is nothing to undo.
    @discardableResult
    public mutating func undo() -> Bool {
        guard let previous = history.popLast() else { return false }
        state = previous
        return true
    }

    /// Ends the match now (the "End" button). Whoever is ahead wins; level = draw. Undoable.
    @discardableResult
    public mutating func endEarly() -> MatchResult {
        if !state.isFinished {
            var next = state
            next.isFinished = true
            next.winner = state.leader
            commit(next)
        }
        return result
    }

    /// The result to show on Full time and save to history.
    public var result: MatchResult {
        let s = state
        switch s.ruleset.sport.scoringKind {
        case .racket where s.ruleset.unlimited:
            return MatchResult(winner: s.winner, headline: s.games, breakdown: [])
        case .rally where s.ruleset.unlimited:
            return MatchResult(winner: s.winner, headline: s.points, breakdown: [])
        case .racket:
            var breakdown = s.completedSets
            if s.games != Pair(repeating: 0) { breakdown.append(s.games) }
            let headline: Pair<Int>
            if s.ruleset.setsToWin == 1 {
                headline = s.completedSets.first ?? s.games
            } else {
                headline = s.setsWon
            }
            return MatchResult(winner: s.winner, headline: headline, breakdown: breakdown)
        case .rally:
            var breakdown = s.completedSets
            if s.points != Pair(repeating: 0) { breakdown.append(s.points) }
            let headline = s.ruleset.gamesToWin == 1 ? (s.completedSets.first ?? s.points) : s.games
            return MatchResult(winner: s.winner, headline: headline, breakdown: breakdown)
        case .count:
            return MatchResult(winner: s.winner, headline: s.points, breakdown: [])
        }
    }

    /// Used by `edit(_:)` (in ScoreEdit.swift) to record an edit as an undoable step.
    mutating func commitEdit(_ next: MatchState) {
        var edited = next
        edited.actionsPlayed += 1
        commit(edited)
    }

    private mutating func commit(_ next: MatchState) {
        history.append(state)
        if history.count > Self.maxUndo { history.removeFirst(history.count - Self.maxUndo) }
        state = next
    }
}
