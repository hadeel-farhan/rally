import XCTest
@testable import RallyKit

final class CountScoringTests: XCTestCase {
    func testBasketballButtonsAddUp() {
        var m = Match(ruleset: .standard(for: .basketball))
        m.score(.a, amount: 3)
        m.score(.a, amount: 2)
        m.score(.a, amount: 1)
        m.score(.b, amount: 2)
        XCTAssertEqual(m.state.points, Pair(a: 6, b: 2))
        XCTAssertFalse(m.isFinished) // no target: ends manually
        let result = m.endEarly()
        XCTAssertEqual(result.winner, .a)
        XCTAssertEqual(result.headline, Pair(a: 6, b: 2))
    }

    func testFootballDrawWhenLevel() {
        var m = Match(ruleset: .standard(for: .football))
        m.score(.a)
        m.score(.b)
        let result = m.endEarly()
        XCTAssertTrue(m.isFinished)
        XCTAssertNil(result.winner)
    }

    func testNegativeBlockedWhenNotAllowed() {
        var m = Match(ruleset: .standard(for: .basketball))
        XCTAssertEqual(m.score(.a, amount: -1), .ignored) // would go below zero
        m.score(.a, amount: 3)
        XCTAssertEqual(m.score(.a, amount: -1), .point(.a, amount: -1)) // correction is fine
        XCTAssertEqual(m.state.points.a, 2)
    }

    func testMinusStopsAtZeroWithoutNegatives() {
        var m = Match(ruleset: .standard(for: .other)) // negative scores off by default
        XCTAssertEqual(m.score(.a, amount: -1), .ignored) // already 0
        m.score(.a, amount: 1)
        XCTAssertEqual(m.score(.a, amount: -3), .point(.a, amount: -1)) // 1 − 3 stops at 0
        XCTAssertEqual(m.state.points.a, 0)
    }

    func testCustomGameAllowsNegativeScoresWhenOn() {
        var r = Ruleset.standard(for: .other)
        r.allowsNegative = true
        var m = Match(ruleset: r)
        XCTAssertEqual(m.score(.b, amount: -1), .point(.b, amount: -1))
        XCTAssertEqual(m.state.points.b, -1)
    }

    func testCustomTargetWinByTwo() {
        var r = Ruleset.standard(for: .other)
        r.target = 21
        r.winByTwo = true
        var m = Match(ruleset: r)
        m.score(.b, amount: 20)
        m.score(.a, amount: 20)
        m.score(.a, amount: 1) // 21–20: not two clear
        XCTAssertFalse(m.isFinished)
        XCTAssertEqual(m.score(.a, amount: 1), .match(.a)) // 22–20
    }

    func testCustomTargetWithoutWinByTwo() {
        var r = Ruleset.standard(for: .other)
        r.target = 11
        r.winByTwo = false
        var m = Match(ruleset: r)
        m.score(.b, amount: 10)
        m.score(.a, amount: 10)
        XCTAssertEqual(m.score(.a, amount: 1), .match(.a)) // 11–10 is enough
    }

    func testZeroAmountIgnored() {
        var m = Match(ruleset: .standard(for: .other))
        XCTAssertEqual(m.score(.a, amount: 0), .ignored)
        XCTAssertFalse(m.canUndo)
    }

    func testPeriodsAdvanceAndStopAtLast() {
        var m = Match(ruleset: .standard(for: .basketball))
        XCTAssertEqual(m.state.period, 1)
        m.nextPeriod(); m.nextPeriod(); m.nextPeriod(); m.nextPeriod()
        XCTAssertEqual(m.state.period, 4)
    }

    func testCountSportsHaveNoServer() {
        XCTAssertNil(Match(ruleset: .standard(for: .football)).state.server)
    }
}

final class ScoreLimitTests: XCTestCase {
    func testBasketballStopsAtHundred() {
        var m = Match(ruleset: .standard(for: .basketball))
        m.score(.a, amount: 99)
        XCTAssertEqual(m.score(.a, amount: 2), .limitReached(.a))
        XCTAssertEqual(m.state.points.a, 99)
        XCTAssertEqual(m.score(.a, amount: 1), .point(.a, amount: 1)) // exactly 100 is fine
        XCTAssertEqual(m.score(.a, amount: 1), .limitReached(.a))
    }

    func testCustomGameLimitIsThousand() {
        var r = Ruleset.standard(for: .other)
        r.unlimited = true
        r.allowsNegative = true
        var m = Match(ruleset: r)
        m.score(.a, amount: 1000)
        XCTAssertEqual(m.score(.a, amount: 1), .limitReached(.a))
        m.score(.b, amount: -1000)
        XCTAssertEqual(m.score(.b, amount: -1), .limitReached(.b))
    }

    func testUnlimitedBadmintonStopsAtHundred() {
        var r = Ruleset.standard(for: .badminton)
        r.unlimited = true
        var m = Match(ruleset: r)
        m.play(String(repeating: "a", count: 100))
        XCTAssertEqual(m.score(.a), .limitReached(.a))
        XCTAssertEqual(m.state.points.a, 100)
    }

    func testEditCannotPassLimit() {
        var m = Match(ruleset: .standard(for: .football))
        if case .success = m.edit(ScoreEdit(points: Pair(a: 101, b: 0), games: Pair(repeating: 0), server: nil)) {
            XCTFail("101 is over the limit")
        }
    }

    func testLimitMessage() {
        XCTAssertEqual(Announcer.message(for: .limitReached(.a), sport: .football, names: Pair(a: "A", b: "B")), "Limit reached")
    }
}
