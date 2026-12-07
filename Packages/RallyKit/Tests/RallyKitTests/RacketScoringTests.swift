import XCTest
@testable import RallyKit

final class RacketScoringTests: XCTestCase {
    private func padel(setsToWin: Int = 1, tiebreak: Bool = true) -> Match {
        var r = Ruleset.standard(for: .padel)
        r.setsToWin = setsToWin
        r.tiebreakEnabled = tiebreak
        return Match(ruleset: r)
    }

    private func tennis(setsToWin: Int = 2) -> Match {
        var r = Ruleset.standard(for: .tennis)
        r.setsToWin = setsToWin
        return Match(ruleset: r)
    }

    // MARK: Points

    func testPointLabelsProgress() {
        var m = padel()
        XCTAssertEqual(labels(m), "0-0")
        m.play("a"); XCTAssertEqual(labels(m), "15-0")
        m.play("a"); XCTAssertEqual(labels(m), "30-0")
        m.play("b"); XCTAssertEqual(labels(m), "30-15")
        m.play("a"); XCTAssertEqual(labels(m), "40-15")
    }

    func testFourStraightPointsWinsGame() {
        var m = padel()
        XCTAssertEqual(m.play("aaaa"), .game(.a))
        XCTAssertEqual(m.state.games, Pair(a: 1, b: 0))
        XCTAssertEqual(labels(m), "0-0")
    }

    // MARK: Golden point (padel)

    func testGoldenPointNextPointWinsAtDeuce() {
        var m = padel()
        m.play("aaabbb")
        XCTAssertEqual(labels(m), "40-40")
        XCTAssertTrue(m.state.isGoldenPoint)
        XCTAssertEqual(m.play("b"), .game(.b))
        XCTAssertEqual(m.state.games, Pair(a: 0, b: 1))
    }

    // MARK: Advantage (tennis)

    func testAdvantageAndBackToDeuce() {
        var m = tennis()
        m.play("aaabbb")
        XCTAssertEqual(labels(m), "40-40")
        XCTAssertFalse(m.state.isGoldenPoint)
        m.play("a"); XCTAssertEqual(labels(m), "AD-40")
        m.play("b"); XCTAssertEqual(labels(m), "40-40")
        m.play("b"); XCTAssertEqual(labels(m), "40-AD")
        XCTAssertEqual(m.play("b"), .game(.b))
    }

    func testLongDeuceKeepsNumbersSmall() {
        var m = tennis()
        m.play("aaabbb" + String(repeating: "ab", count: 20))
        XCTAssertEqual(m.state.points, Pair(a: 3, b: 3))
        XCTAssertEqual(labels(m), "40-40")
    }

    // MARK: Sets

    func testSetWonSixFour() {
        var m = padel()
        m.winGames(.b, 4)
        m.winGames(.a, 5)
        XCTAssertFalse(m.isFinished)
        m.winGames(.a, 1)
        XCTAssertTrue(m.isFinished)
        XCTAssertEqual(m.state.winner, .a)
        XCTAssertEqual(m.result.headline, Pair(a: 6, b: 4))
    }

    func testSixFiveIsNotEnough() {
        var m = padel()
        m.winGames(.a, 5)
        m.winGames(.b, 5)
        m.winGames(.a, 1)
        XCTAssertEqual(m.state.games, Pair(a: 6, b: 5))
        XCTAssertFalse(m.isFinished)
        m.winGames(.a, 1)
        XCTAssertTrue(m.isFinished)
        XCTAssertEqual(m.result.headline, Pair(a: 7, b: 5))
    }

    func testTiebreakAtSixAll() {
        var m = padel()
        m.winGames(.a, 5)
        m.winGames(.b, 5)
        m.winGames(.a, 1)
        m.winGames(.b, 1)
        XCTAssertTrue(m.state.isTiebreak)
        m.play("aaaaaa")
        XCTAssertEqual(labels(m), "6-0")
        XCTAssertEqual(m.play("a"), .match(.a))
        XCTAssertEqual(m.result.headline, Pair(a: 7, b: 6))
    }

    func testTiebreakNeedsTwoPointLead() {
        var m = padel()
        m.winGames(.a, 6 - 1); m.winGames(.b, 5); m.winGames(.a, 1); m.winGames(.b, 1)
        m.play("abababababab") // 6–6 in the tiebreak
        XCTAssertEqual(m.play("a"), .point(.a, amount: 1)) // 7–6, not enough
        XCTAssertFalse(m.isFinished)
        XCTAssertEqual(m.play("a"), .match(.a)) // 8–6
    }

    func testNoTiebreakPlaysOnUntilTwoClear() {
        var m = padel(tiebreak: false)
        m.winGames(.a, 5); m.winGames(.b, 5); m.winGames(.a, 1); m.winGames(.b, 1)
        XCTAssertFalse(m.state.isTiebreak)
        m.winGames(.a, 1)
        XCTAssertFalse(m.isFinished) // 7–6
        m.winGames(.a, 1)
        XCTAssertTrue(m.isFinished) // 8–6
    }

    func testBestOfThreeNeedsTwoSets() {
        var m = tennis(setsToWin: 2)
        m.winGames(.a, 6)
        XCTAssertFalse(m.isFinished)
        XCTAssertEqual(m.state.setsWon, Pair(a: 1, b: 0))
        m.winGames(.b, 6)
        XCTAssertEqual(m.state.setsWon, Pair(a: 1, b: 1))
        m.winGames(.a, 6)
        XCTAssertTrue(m.isFinished)
        XCTAssertEqual(m.result.headline, Pair(a: 2, b: 1))
        XCTAssertEqual(m.result.breakdown, [Pair(a: 6, b: 0), Pair(a: 0, b: 6), Pair(a: 6, b: 0)])
    }

    func testNoScoringAfterMatchEnds() {
        var m = padel()
        m.winGames(.a, 6)
        XCTAssertEqual(m.score(.b), .ignored)
        XCTAssertEqual(m.state.points, Pair(a: 0, b: 0))
    }

    func testRacketIgnoresMultiPointAmounts() {
        var m = padel()
        XCTAssertEqual(m.score(.a, amount: 3), .ignored)
    }
}
