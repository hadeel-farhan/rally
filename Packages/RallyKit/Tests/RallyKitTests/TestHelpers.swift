import XCTest
@testable import RallyKit

extension Match {
    /// Plays a sequence like "aaab" (one point per character) and returns the last outcome.
    @discardableResult
    mutating func play(_ sequence: String) -> ScoreOutcome {
        var last: ScoreOutcome = .ignored
        for ch in sequence {
            switch ch {
            case "a": last = score(.a)
            case "b": last = score(.b)
            default: continue
            }
        }
        return last
    }

    /// Wins `count` straight games for `side` (4 points each, outside tiebreaks).
    mutating func winGames(_ side: Side, _ count: Int) {
        for _ in 0..<count { play(String(repeating: side == .a ? "a" : "b", count: 4)) }
    }
}

func labels(_ m: Match) -> String {
    "\(m.state.pointLabel(for: .a))-\(m.state.pointLabel(for: .b))"
}
