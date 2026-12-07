import Foundation

/// A manual correction to the current score ("Edit score"). Sets and finished games are not editable.
public struct ScoreEdit: Equatable, Sendable {
    /// Racket: 0…3 = 0/15/30/40, 4 = AD (advantage rule only). Tiebreak/rally/count: the plain number.
    public var points: Pair<Int>
    /// Racket only: games in the current set.
    public var games: Pair<Int>
    /// Who serves next (sports that track serve).
    public var server: Side?

    public init(points: Pair<Int>, games: Pair<Int>, server: Side?) {
        self.points = points
        self.games = games
        self.server = server
    }

    /// Starts the editor from the current state.
    public init(from state: MatchState) {
        self.points = state.points
        self.games = state.games
        self.server = state.server
    }
}

public enum ScoreEditError: Error, Equatable, Sendable {
    case matchFinished
    case noChange
    /// The score isn't possible under the rules (e.g. AD–15, or it would already have ended the game).
    case invalid(String)

    public var message: String {
        switch self {
        case .matchFinished: "The match has already ended."
        case .noChange: "Nothing changed."
        case .invalid(let reason): reason
        }
    }
}

extension MatchState {
    /// Returns the state after applying `edit`, or why it isn't allowed. Pure: doesn't change `self`.
    func applying(_ edit: ScoreEdit) -> Result<MatchState, ScoreEditError> {
        guard !isFinished else { return .failure(.matchFinished) }
        var next = self
        let r = ruleset
        let p = edit.points
        if [p.a, p.b, edit.games.a, edit.games.b].contains(where: { abs($0) > r.scoreLimit }) {
            return .failure(.invalid("Limit reached: the maximum is \(r.scoreLimit)."))
        }

        switch r.sport.scoringKind {
        case .racket:
            let n = r.gamesPerSet
            let g = edit.games
            if r.unlimited {
                guard g.a >= 0, g.b >= 0 else { return .failure(.invalid("Games can't be negative.")) }
                let bothNormal = (0...3).contains(p.a) && (0...3).contains(p.b)
                let advantage = r.deuceRule == .advantage && ((p.a == 4 && p.b == 3) || (p.a == 3 && p.b == 4))
                guard bothNormal || advantage else {
                    return .failure(.invalid(r.deuceRule == .advantage
                        ? "AD is only possible against 40."
                        : "Golden point has no advantage: use 0, 15, 30 or 40."))
                }
                next.games = g
                next.points = p
                break
            }
            guard g.a >= 0, g.b >= 0, g.a <= n + 1, g.b <= n + 1 else {
                return .failure(.invalid("Games must be between 0 and \(n + 1)."))
            }
            // A set that is already won can't be entered here.
            if (g.a >= n && g.a - g.b >= 2) || (g.b >= n && g.b - g.a >= 2) {
                return .failure(.invalid("That games score would already have won the set."))
            }
            let tiebreak = r.tiebreakEnabled && g.a == n && g.b == n
            if r.tiebreakEnabled && (g.a > n || g.b > n) {
                return .failure(.invalid("With a tiebreak, games can't go past \(n)–\(n)."))
            }
            if tiebreak {
                guard p.a >= 0, p.b >= 0 else { return .failure(.invalid("Points can't be negative.")) }
                let t = r.tiebreakPoints
                if (p.a >= t && p.a - p.b >= 2) || (p.b >= t && p.b - p.a >= 2) {
                    return .failure(.invalid("That tiebreak score would already have won the set."))
                }
            } else {
                let bothNormal = (0...3).contains(p.a) && (0...3).contains(p.b)
                let advantage = r.deuceRule == .advantage && ((p.a == 4 && p.b == 3) || (p.a == 3 && p.b == 4))
                guard bothNormal || advantage else {
                    return .failure(.invalid(r.deuceRule == .advantage
                        ? "AD is only possible against 40."
                        : "Golden point has no advantage: use 0, 15, 30 or 40."))
                }
            }
            next.games = g
            next.points = p
            next.isTiebreak = tiebreak
            next.tiebreakFirstServer = tiebreak ? (self.isTiebreak ? self.tiebreakFirstServer : edit.server ?? server) : nil

        case .rally:
            guard p.a >= 0, p.b >= 0 else { return .failure(.invalid("Points can't be negative.")) }
            let wins: (Int, Int) -> Bool = { x, y in (x >= r.pointsPerGame && x - y >= 2) || x >= r.pointCap }
            if !r.unlimited && (wins(p.a, p.b) || wins(p.b, p.a)) {
                return .failure(.invalid("That score would already have won the game."))
            }
            next.points = p

        case .count:
            if !r.allowsNegative && (p.a < 0 || p.b < 0) {
                return .failure(.invalid("Scores can't go below zero in this sport."))
            }
            if !r.unlimited, let target = r.target {
                let wins: (Int, Int) -> Bool = { x, y in x >= target && (!r.winByTwo || x - y >= 2) }
                if wins(p.a, p.b) || wins(p.b, p.a) {
                    return .failure(.invalid("That score reaches the target. Use End to finish the match."))
                }
            }
            next.points = p
        }

        if r.sport.tracksServe, let server = edit.server {
            next.server = server
        }
        guard next != self else { return .failure(.noChange) }
        return .success(next)
    }
}

extension Match {
    /// Applies a manual score correction. Undoable like any other action.
    @discardableResult
    public mutating func edit(_ edit: ScoreEdit) -> Result<Void, ScoreEditError> {
        switch state.applying(edit) {
        case .success(let next):
            commitEdit(next)
            return .success(())
        case .failure(let error):
            return .failure(error)
        }
    }
}
