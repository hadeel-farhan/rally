import Foundation

// MARK: - Racket (padel, tennis)

enum RacketEngine {
    static func score(_ side: Side, in s: inout MatchState) -> ScoreOutcome {
        s.points[side] += 1
        let p = s.points[side]
        let o = s.points[side.other]

        if s.isTiebreak {
            if p >= s.ruleset.tiebreakPoints && p - o >= 2 {
                return winGame(side, in: &s, wasTiebreak: true)
            }
            if let first = s.tiebreakFirstServer {
                s.server = tiebreakServer(first: first, pointsPlayed: s.points.a + s.points.b)
            }
            return .point(side, amount: 1)
        }

        let winsGame: Bool
        switch s.ruleset.deuceRule {
        case .goldenPoint:
            // From 40–40 (3–3) the next point wins.
            winsGame = p >= 4 && (p - o >= 2 || o >= 3)
        case .advantage:
            winsGame = p >= 4 && p - o >= 2
        }
        if winsGame { return winGame(side, in: &s, wasTiebreak: false) }

        // Advantage lost: back to deuce. Keep the numbers small (3–3) so labels stay simple.
        if p >= 4 && p == o { s.points = Pair(a: 3, b: 3) }
        return .point(side, amount: 1)
    }

    /// In a tiebreak the first server serves one point, then players alternate every two points.
    static func tiebreakServer(first: Side, pointsPlayed n: Int) -> Side {
        guard n > 0 else { return first }
        return ((n - 1) / 2) % 2 == 0 ? first.other : first
    }

    private static func winGame(_ side: Side, in s: inout MatchState, wasTiebreak: Bool) -> ScoreOutcome {
        s.points = Pair(repeating: 0)
        s.games[side] += 1

        // No limit: games just keep counting, no sets or tiebreaks.
        if s.ruleset.unlimited {
            s.server = s.server?.other
            return .game(side)
        }

        let g = s.games[side]
        let h = s.games[side.other]
        let n = s.ruleset.gamesPerSet

        if wasTiebreak {
            // The side that received first in the tiebreak serves first in the next set.
            s.server = (s.tiebreakFirstServer ?? s.server ?? side).other
            s.isTiebreak = false
            s.tiebreakFirstServer = nil
        } else {
            // Serve changes sides after every game.
            s.server = s.server?.other
        }

        let setWon = wasTiebreak || (g >= n && g - h >= 2)
        if setWon {
            s.completedSets.append(s.games)
            s.setsWon[side] += 1
            s.games = Pair(repeating: 0)
            if s.setsWon[side] >= s.ruleset.setsToWin {
                s.isFinished = true
                s.winner = side
                return .match(side)
            }
            return .set(side)
        }

        if s.ruleset.tiebreakEnabled && g == n && h == n {
            s.isTiebreak = true
            s.tiebreakFirstServer = s.server
        }
        return .game(side)
    }
}

// MARK: - Rally (badminton)

enum RallyEngine {
    static func score(_ side: Side, in s: inout MatchState) -> ScoreOutcome {
        s.points[side] += 1
        // Rally scoring: whoever wins the rally serves next.
        s.server = side
        let p = s.points[side]
        let o = s.points[side.other]
        let r = s.ruleset

        guard !r.unlimited, (p >= r.pointsPerGame && p - o >= 2) || p >= r.pointCap else {
            return .point(side, amount: 1)
        }
        s.completedSets.append(s.points)
        s.points = Pair(repeating: 0)
        s.games[side] += 1
        if s.games[side] >= r.gamesToWin {
            s.isFinished = true
            s.winner = side
            return .match(side)
        }
        return .game(side)
    }
}

// MARK: - Count (basketball, football, other)

enum CountEngine {
    /// Returns `nil` if nothing changes (zero, or already at 0 when negative scores are off).
    /// Without negative scores, minus buttons stop at 0: 1 − 3 = 0.
    static func score(_ side: Side, amount: Int, in s: inout MatchState) -> ScoreOutcome? {
        guard amount != 0 else { return nil }
        var amount = amount
        if amount < 0 && !s.ruleset.allowsNegative {
            let floored = max(0, s.points[side] + amount)
            amount = floored - s.points[side]
            guard amount != 0 else { return nil }
        }

        s.points[side] += amount
        if amount > 0, !s.ruleset.unlimited, let target = s.ruleset.target {
            let p = s.points[side]
            let o = s.points[side.other]
            if p >= target && (!s.ruleset.winByTwo || p - o >= 2) {
                s.isFinished = true
                s.winner = side
                return .match(side)
            }
        }
        return .point(side, amount: amount)
    }
}
