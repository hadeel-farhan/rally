import XCTest
@testable import RallyKit

/// `Result<Void, _>` isn't Equatable, so compare the error instead.
private func errorOf(_ result: Result<Void, ScoreEditError>) -> ScoreEditError? {
    if case .failure(let error) = result { return error }
    return nil
}

final class ScoreEditTests: XCTestCase {
    func testEditRacketPointsAndGames() {
        var m = Match(ruleset: .standard(for: .padel))
        let result = m.edit(ScoreEdit(points: Pair(a: 2, b: 1), games: Pair(a: 3, b: 2), server: .b))
        XCTAssertNoThrow(try result.get())
        XCTAssertEqual(labels(m), "30-15")
        XCTAssertEqual(m.state.games, Pair(a: 3, b: 2))
        XCTAssertEqual(m.state.server, .b)
    }

    func testEditIsUndoable() {
        var m = Match(ruleset: .standard(for: .padel))
        m.play("a")
        m.edit(ScoreEdit(points: Pair(a: 3, b: 0), games: Pair(a: 0, b: 0), server: .a))
        XCTAssertEqual(labels(m), "40-0")
        m.undo()
        XCTAssertEqual(labels(m), "15-0")
    }

    func testAdvantageOnlyAgainstForty() {
        var tennis = Match(ruleset: .standard(for: .tennis))
        XCTAssertEqual(errorOf(tennis.edit(ScoreEdit(points: Pair(a: 4, b: 1), games: Pair(repeating: 0), server: .a))),
                       .invalid("AD is only possible against 40."))
        XCTAssertNoThrow(try tennis.edit(ScoreEdit(points: Pair(a: 4, b: 3), games: Pair(repeating: 0), server: .a)).get())
        XCTAssertEqual(labels(tennis), "AD-40")
    }

    func testGoldenPointHasNoAdvantage() {
        var padel = Match(ruleset: .standard(for: .padel))
        if case .success = padel.edit(ScoreEdit(points: Pair(a: 4, b: 3), games: Pair(repeating: 0), server: .a)) {
            XCTFail("AD should be rejected under golden point")
        }
    }

    func testCannotEnterAWonSet() {
        var m = Match(ruleset: .standard(for: .padel))
        if case .success = m.edit(ScoreEdit(points: Pair(repeating: 0), games: Pair(a: 6, b: 3), server: .a)) {
            XCTFail("6–3 is a finished set")
        }
    }

    func testEditToSixAllStartsTiebreak() {
        var m = Match(ruleset: .standard(for: .padel))
        XCTAssertNoThrow(try m.edit(ScoreEdit(points: Pair(a: 5, b: 4), games: Pair(a: 6, b: 6), server: .a)).get())
        XCTAssertTrue(m.state.isTiebreak)
        XCTAssertEqual(labels(m), "5-4")
        m.play("aa") // 7–4 wins the tiebreak
        XCTAssertEqual(m.state.setsWon.a, 1)
    }

    func testBadmintonEditCannotWinTheGame() {
        var m = Match(ruleset: .standard(for: .badminton))
        if case .success = m.edit(ScoreEdit(points: Pair(a: 21, b: 10), games: Pair(repeating: 0), server: .a)) {
            XCTFail("21–10 has already won")
        }
        XCTAssertNoThrow(try m.edit(ScoreEdit(points: Pair(a: 20, b: 19), games: Pair(repeating: 0), server: .b)).get())
        XCTAssertEqual(m.state.server, .b)
    }

    func testCountEditRespectsNegativesAndTarget() {
        var basketball = Match(ruleset: .standard(for: .basketball))
        if case .success = basketball.edit(ScoreEdit(points: Pair(a: -2, b: 0), games: Pair(repeating: 0), server: nil)) {
            XCTFail("Basketball can't go negative")
        }
        XCTAssertNoThrow(try basketball.edit(ScoreEdit(points: Pair(a: 54, b: 61), games: Pair(repeating: 0), server: nil)).get())

        var customRules = Ruleset.standard(for: .other) // first to 21
        customRules.allowsNegative = true
        var custom = Match(ruleset: customRules)
        XCTAssertNoThrow(try custom.edit(ScoreEdit(points: Pair(a: -3, b: 20), games: Pair(repeating: 0), server: nil)).get())
        if case .success = custom.edit(ScoreEdit(points: Pair(a: 21, b: 20), games: Pair(repeating: 0), server: nil)) {
            XCTFail("23–20 reaches the target")
        }
    }

    func testNoChangeAndFinishedMatch() {
        var m = Match(ruleset: .standard(for: .football))
        XCTAssertEqual(errorOf(m.edit(ScoreEdit(from: m.state))), .noChange)
        m.endEarly()
        XCTAssertEqual(errorOf(m.edit(ScoreEdit(points: Pair(a: 1, b: 0), games: Pair(repeating: 0), server: nil))), .matchFinished)
    }
}

final class UnlimitedTests: XCTestCase {
    func testPadelUnlimitedNeverEndsASet() {
        var r = Ruleset.standard(for: .padel)
        r.unlimited = true
        var m = Match(ruleset: r)
        m.winGames(.a, 9)
        m.winGames(.b, 9)
        XCTAssertFalse(m.isFinished)
        XCTAssertFalse(m.state.isTiebreak)
        XCTAssertEqual(m.state.games, Pair(a: 9, b: 9))
        XCTAssertEqual(m.state.server, .a) // still swaps every game
        let result = m.endEarly()
        XCTAssertNil(result.winner)
        XCTAssertEqual(result.headline, Pair(a: 9, b: 9))
    }

    func testBadmintonUnlimitedKeepsCounting() {
        var r = Ruleset.standard(for: .badminton)
        r.unlimited = true
        var m = Match(ruleset: r)
        m.play(String(repeating: "a", count: 40))
        XCTAssertFalse(m.isFinished)
        XCTAssertEqual(m.state.points.a, 40)
        XCTAssertEqual(m.endEarly().winner, .a)
    }

    func testCustomUnlimitedIgnoresTarget() {
        var r = Ruleset.standard(for: .other)
        r.unlimited = true
        var m = Match(ruleset: r)
        m.score(.a, amount: 30)
        XCTAssertFalse(m.isFinished)
    }

    func testOldRulesetJSONStillDecodes() throws {
        var json = try JSONSerialization.jsonObject(with: JSONEncoder().encode(Ruleset.standard(for: .tennis))) as! [String: Any]
        json.removeValue(forKey: "unlimited")
        let data = try JSONSerialization.data(withJSONObject: json)
        let decoded = try JSONDecoder().decode(Ruleset.self, from: data)
        XCTAssertFalse(decoded.unlimited)
        XCTAssertEqual(decoded, .standard(for: .tennis))
    }
}
