import XCTest
@testable import RallyKit

final class ServeTests: XCTestCase {
    func testFirstServerFromRuleset() {
        let m = Match(ruleset: .standard(for: .padel, firstServer: .b))
        XCTAssertEqual(m.state.server, .b)
    }

    func testServeSwapsAfterEveryGameNotEveryPoint() {
        var m = Match(ruleset: .standard(for: .padel, firstServer: .a))
        m.play("ab")
        XCTAssertEqual(m.state.server, .a) // points don't change the server
        m.play("aaa")                      // game for A
        XCTAssertEqual(m.state.server, .b)
        m.winGames(.a, 1)
        XCTAssertEqual(m.state.server, .a)
    }

    func testServeSwapsAcrossSets() {
        var r = Ruleset.standard(for: .tennis, firstServer: .a)
        r.setsToWin = 2
        var m = Match(ruleset: r)
        m.winGames(.a, 6) // 6 games = 6 swaps, so A serves the first game of set 2
        XCTAssertEqual(m.state.server, .a)
        m.winGames(.b, 1)
        XCTAssertEqual(m.state.server, .b)
    }

    func testTiebreakServeRotation() {
        var r = Ruleset.standard(for: .padel, firstServer: .a)
        r.setsToWin = 2
        var m = Match(ruleset: r)
        m.winGames(.a, 5); m.winGames(.b, 5); m.winGames(.a, 1); m.winGames(.b, 1) // 12 games → A serves
        XCTAssertTrue(m.state.isTiebreak)
        XCTAssertEqual(m.state.server, .a)
        // A serves 1 point, then B 2, A 2, B 2…
        let expected: [Side] = [.b, .b, .a, .a, .b, .b]
        for server in expected {
            m.play("a")
            if m.state.isTiebreak { XCTAssertEqual(m.state.server, server) }
        }
    }

    func testAfterTiebreakReceiverServesNextSet() {
        var r = Ruleset.standard(for: .padel, firstServer: .a)
        r.setsToWin = 2
        var m = Match(ruleset: r)
        m.winGames(.a, 5); m.winGames(.b, 5); m.winGames(.a, 1); m.winGames(.b, 1)
        m.play("aaaaaaa") // A wins the tiebreak 7–0 (A served first in it)
        XCTAssertEqual(m.state.setsWon, Pair(a: 1, b: 0))
        XCTAssertEqual(m.state.server, .b)
    }

    func testBadmintonRallyWinnerServes() {
        var m = Match(ruleset: .standard(for: .badminton, firstServer: .a))
        XCTAssertEqual(m.state.server, .a)
        m.play("b")
        XCTAssertEqual(m.state.server, .b)
        m.play("b")
        XCTAssertEqual(m.state.server, .b)
        m.play("a")
        XCTAssertEqual(m.state.server, .a)
    }

    func testManualServerCorrectionIsUndoable() {
        var m = Match(ruleset: .standard(for: .padel, firstServer: .a))
        m.setServer(.b)
        XCTAssertEqual(m.state.server, .b)
        m.undo()
        XCTAssertEqual(m.state.server, .a)
    }
}

final class UndoTests: XCTestCase {
    func testUndoSteppingBackMultipleTimes() {
        var m = Match(ruleset: .standard(for: .padel))
        m.play("aab")
        XCTAssertEqual(labels(m), "30-15")
        m.undo(); XCTAssertEqual(labels(m), "30-0")
        m.undo(); XCTAssertEqual(labels(m), "15-0")
        m.undo(); XCTAssertEqual(labels(m), "0-0")
        XCTAssertFalse(m.undo())
    }

    func testUndoRestoresGamesAndServe() {
        var m = Match(ruleset: .standard(for: .padel, firstServer: .a))
        m.play("aaa")
        m.play("a") // game → server swaps to B
        XCTAssertEqual(m.state.games.a, 1)
        XCTAssertEqual(m.state.server, .b)
        m.undo()
        XCTAssertEqual(m.state.games.a, 0)
        XCTAssertEqual(labels(m), "40-0")
        XCTAssertEqual(m.state.server, .a)
    }

    func testUndoReopensAFinishedMatch() {
        var m = Match(ruleset: .standard(for: .badminton, firstServer: .a))
        var r = m.ruleset; r.gamesToWin = 1; m = Match(ruleset: r)
        m.play(String(repeating: "a", count: 21))
        XCTAssertTrue(m.isFinished)
        m.undo()
        XCTAssertFalse(m.isFinished)
        XCTAssertEqual(m.state.points, Pair(a: 20, b: 0))
    }

    func testUndoEndEarly() {
        var m = Match(ruleset: .standard(for: .football))
        m.score(.a)
        m.endEarly()
        XCTAssertTrue(m.isFinished)
        m.undo()
        XCTAssertFalse(m.isFinished)
        XCTAssertEqual(m.state.points.a, 1)
    }

    func testDeterministicReplay() {
        let sequence = "aabbabababbbaaaabbbbab"
        var first = Match(ruleset: .standard(for: .tennis))
        var second = Match(ruleset: .standard(for: .tennis))
        first.play(sequence)
        second.play(sequence)
        XCTAssertEqual(first.state, second.state)
    }

    func testMatchIsCodable() throws {
        var m = Match(ruleset: .standard(for: .padel))
        m.play("aabab")
        let data = try JSONEncoder().encode(m)
        let decoded = try JSONDecoder().decode(Match.self, from: data)
        XCTAssertEqual(decoded, m)
        XCTAssertTrue(decoded.canUndo)
    }
}

final class AnnouncerTests: XCTestCase {
    let names = Pair(a: "Ali & Sara", b: "Omar & Lina")

    func testMessages() {
        XCTAssertEqual(Announcer.message(for: .point(.b, amount: 1), sport: .padel, names: names), "1 point for Omar & Lina")
        XCTAssertEqual(Announcer.message(for: .point(.a, amount: 3), sport: .basketball, names: names), "3 points for Ali & Sara")
        XCTAssertEqual(Announcer.message(for: .point(.a, amount: 1), sport: .football, names: names), "Goal for Ali & Sara")
        XCTAssertEqual(Announcer.message(for: .point(.a, amount: -1), sport: .other, names: names), "-1 point for Ali & Sara")
        XCTAssertEqual(Announcer.message(for: .game(.a), sport: .padel, names: names), "Game for Ali & Sara")
        XCTAssertEqual(Announcer.message(for: .match(.b), sport: .tennis, names: names), "Omar & Lina win the match")
    }
}
