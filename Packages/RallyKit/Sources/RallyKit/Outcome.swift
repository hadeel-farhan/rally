import Foundation

/// What a single scoring action caused.
public enum ScoreOutcome: Equatable, Sendable {
    case point(Side, amount: Int)
    case game(Side)
    case set(Side)
    case match(Side)
    /// Nothing changed because the score would pass the limit (see `Ruleset.scoreLimit`).
    case limitReached(Side)
    /// Nothing changed (match already finished, or the action isn't allowed).
    case ignored
}

/// Final result shown on Full time and saved to history.
public struct MatchResult: Codable, Equatable, Sendable {
    /// `nil` = draw.
    public var winner: Side?
    /// The headline score: sets (or the set's games for one-set matches), games for badminton, points otherwise.
    public var headline: Pair<Int>
    /// Set/game breakdown for racket and rally sports, including an unfinished one if the match was ended early.
    public var breakdown: [Pair<Int>]

    public init(winner: Side?, headline: Pair<Int>, breakdown: [Pair<Int>]) {
        self.winner = winner
        self.headline = headline
        self.breakdown = breakdown
    }
}

/// Builds the short message shown after each tap ("1 point for Omar & Lina").
public enum Announcer {
    public static func message(for outcome: ScoreOutcome, sport: Sport, names: Pair<String>) -> String {
        switch outcome {
        case .point(let side, let amount):
            let name = names[side]
            if sport == .football && amount == 1 { return "Goal for \(name)" }
            if amount < 0 { return "\(amount) point\(abs(amount) == 1 ? "" : "s") for \(name)" }
            return "\(amount) point\(amount == 1 ? "" : "s") for \(name)"
        case .game(let side):
            return "Game for \(names[side])"
        case .set(let side):
            return sport == .badminton ? "Game for \(names[side])" : "Set for \(names[side])"
        case .match(let side):
            return "\(names[side]) win the match"
        case .limitReached:
            return "Limit reached"
        case .ignored:
            return ""
        }
    }
}
