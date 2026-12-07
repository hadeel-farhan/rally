import Foundation

/// A snapshot of a match. Value type, so undo is just "go back to the previous snapshot".
public struct MatchState: Codable, Equatable, Sendable {
    public var ruleset: Ruleset

    /// Points in the current game (racket/rally) or the running score (count sports).
    public var points: Pair<Int>
    /// Racket: games in the current set. Rally: games won so far.
    public var games: Pair<Int>
    /// Racket only: sets won.
    public var setsWon: Pair<Int>
    /// Racket: game score of each finished set. Rally: point score of each finished game.
    public var completedSets: [Pair<Int>]

    /// Who serves the next point. `nil` for sports without a serve.
    public var server: Side?
    public var isTiebreak: Bool
    /// Who served the first point of the current tiebreak.
    public var tiebreakFirstServer: Side?

    /// Current period (1-based) for count sports.
    public var period: Int
    public var isFinished: Bool
    /// `nil` while playing, or when the match ended level.
    public var winner: Side?
    /// Number of scoring actions so far.
    public var actionsPlayed: Int

    public init(ruleset: Ruleset) {
        self.ruleset = ruleset
        self.points = Pair(repeating: 0)
        self.games = Pair(repeating: 0)
        self.setsWon = Pair(repeating: 0)
        self.completedSets = []
        self.server = ruleset.sport.tracksServe ? ruleset.firstServer : nil
        self.isTiebreak = false
        self.tiebreakFirstServer = nil
        self.period = 1
        self.isFinished = false
        self.winner = nil
        self.actionsPlayed = 0
    }

    /// What to show as the big number for a side: "0/15/30/40/AD" in racket games, otherwise the number.
    public func pointLabel(for side: Side) -> String {
        let p = points[side]
        guard ruleset.sport.scoringKind == .racket, !isTiebreak else { return "\(p)" }
        let o = points[side.other]
        if p >= 3 && o >= 3 {
            if p == o { return "40" }
            return p > o ? "AD" : "40"
        }
        return ["0", "15", "30", "40"][min(p, 3)]
    }

    /// True at 40–40 in a racket game (deuce, or golden point).
    public var isDeuce: Bool {
        ruleset.sport.scoringKind == .racket && !isTiebreak && points.a >= 3 && points.a == points.b
    }

    /// True when the next point decides the game under the golden-point rule.
    public var isGoldenPoint: Bool { isDeuce && ruleset.deuceRule == .goldenPoint }

    /// The side currently ahead, comparing the most significant unit first. `nil` if level.
    public var leader: Side? {
        let order: [Pair<Int>]
        switch ruleset.sport.scoringKind {
        case .racket: order = [setsWon, games, points]
        case .rally: order = [games, points]
        case .count: order = [points]
        }
        for pair in order where pair.a != pair.b {
            return pair.a > pair.b ? .a : .b
        }
        return nil
    }
}
