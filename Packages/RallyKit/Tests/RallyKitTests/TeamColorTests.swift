import XCTest
@testable import RallyKit

final class TeamColorTests: XCTestCase {
    func testDefaultsAreDifferent() {
        let colors = SideColors()
        XCTAssertNotEqual(colors.a, colors.b)
    }

    func testCannotPickOtherSidesColour() {
        var colors = SideColors(a: .sky, b: .coral)
        XCTAssertFalse(colors.pick(.coral, for: .a))
        XCTAssertEqual(colors.a, .sky)
        XCTAssertTrue(colors.pick(.lime, for: .a))
        XCTAssertEqual(colors.a, .lime)
    }

    func testEverySportHasMetadata() {
        for sport in Sport.allCases {
            XCTAssertFalse(sport.displayName.isEmpty)
            XCTAssertTrue(sport.gradientHex.start.hasPrefix("#"))
        }
        XCTAssertTrue(Sport.padel.tracksServe)
        XCTAssertFalse(Sport.basketball.tracksServe)
    }
}
