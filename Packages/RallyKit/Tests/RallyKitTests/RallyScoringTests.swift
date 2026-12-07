import XCTest
@testable import RallyKit

final class RallyScoringTests: XCTestCase {
    private func badminton(gamesToWin: Int = 1) -> Match {
        var r = Ruleset.standard(for: .badminton)
        r.gamesToWin = gamesToWin
        return Match(ruleset: r)
    }

    func testEveryRallyIsAPoint() {
        var m = badminton()
        m.play("aab")
        XCTAssertEqual(labels(m), "2-1")
    }

    func testTwentyOneNineteenWins() {
        var m = badminton()
        m.play(String(repeating: "ab", count: 19)) // 19–19
        m.play("a")                                // 20–19
        XCTAssertFalse(m.isFinished)
        XCTAssertEqual(m.play("a"), .match(.a))    // 21–19
        XCTAssertEqual(m.result.headline, Pair(a: 21, b: 19))
    }

    func testTwentyAllNeedsTwoClear() {
        var m = badminton()
        m.play(String(repeating: "ab", count: 20)) // 20–20
        m.play("a")                                // 21–20
        XCTAssertFalse(m.isFinished)
        m.play("b")                                // 21–21
        m.play("a")                                // 22–21
        XCTAssertFalse(m.isFinished)
        XCTAssertEqual(m.play("a"), .match(.a))    // 23–21
    }

    func testCapAtThirty() {
        var m = badminton()
        m.play(String(repeating: "ab", count: 29)) // 29–29
        XCTAssertEqual(m.play("b"), .match(.b))    // 29–30, cap reached
        XCTAssertEqual(m.result.headline, Pair(a: 29, b: 30))
    }

    func testBestOfThreeGames() {
        var m = badminton(gamesToWin: 2)
        XCTAssertEqual(m.play(String(repeating: "a", count: 21)), .game(.a))
        XCTAssertEqual(m.state.games, Pair(a: 1, b: 0))
        XCTAssertEqual(m.state.points, Pair(a: 0, b: 0))
        m.play(String(repeating: "b", count: 21))
        XCTAssertEqual(m.state.games, Pair(a: 1, b: 1))
        XCTAssertEqual(m.play(String(repeating: "a", count: 21)), .match(.a))
        XCTAssertEqual(m.result.headline, Pair(a: 2, b: 1))
        XCTAssertEqual(m.result.breakdown.count, 3)
    }
}
