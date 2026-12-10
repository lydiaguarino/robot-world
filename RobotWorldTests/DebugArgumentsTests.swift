import XCTest
@testable import RobotWorld

final class DebugArgumentsTests: XCTestCase {
    func testNoArguments() {
        let args = DebugArguments(["RobotWorld"])
        XCTAssertNil(args.startScene)
        XCTAssertTrue(args.taps.isEmpty)
    }

    func testStartSceneByRawValue() {
        XCTAssertEqual(DebugArguments(["-startScene", "placeholder"]).startScene, .placeholder)
    }

    func testUnknownOrMissingSceneIsIgnored() {
        XCTAssertNil(DebugArguments(["-startScene", "nope"]).startScene)
        XCTAssertNil(DebugArguments(["-startScene"]).startScene)
    }

    func testTapsAreSplitOnSemicolons() {
        let args = DebugArguments(["-tap", "start;Ellipse"])
        XCTAssertEqual(args.taps, [.init(name: "start", spot: nil), .init(name: "Ellipse", spot: nil)])
    }

    func testTapAtASpotKeepsItsComma() {
        let args = DebugArguments(["-tap", "ground@900,150;door"])
        XCTAssertEqual(args.taps, [.init(name: "ground", spot: CGPoint(x: 900, y: 150)), .init(name: "door", spot: nil)])
    }

    func testSecondsPerStage() {
        XCTAssertEqual(DebugArguments(["-secondsPerStage", "2.5"]).secondsPerStage, 2.5)
        XCTAssertNil(DebugArguments(["-secondsPerStage", "0"]).secondsPerStage)
        XCTAssertNil(DebugArguments(["-secondsPerStage", "fast"]).secondsPerStage)
        XCTAssertNil(DebugArguments([]).secondsPerStage)
    }

    func testMalformedTapsAreDropped() {
        XCTAssertTrue(DebugArguments(["-tap", "@1,2;ground@oops"]).taps.isEmpty)
    }
}
