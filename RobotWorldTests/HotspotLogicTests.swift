import XCTest
@testable import RobotWorld

final class HotspotGeometryTests: XCTestCase {
    func testSmallHotspotGetsMinimumTapArea() {
        let g = HotspotGeometry(visualSize: CGSize(width: 20, height: 30), shape: .rectangle)
        XCTAssertEqual(g.hitSize, CGSize(width: 72, height: 72))
        XCTAssertTrue(g.contains(CGPoint(x: 35, y: -35)), "inside the minimum area, outside the visual")
        XCTAssertFalse(g.contains(CGPoint(x: 37, y: 0)))
    }

    func testBigHotspotKeepsItsSize() {
        let g = HotspotGeometry(visualSize: CGSize(width: 300, height: 160), shape: .rectangle)
        XCTAssertEqual(g.hitSize, CGSize(width: 300, height: 160))
        XCTAssertTrue(g.contains(CGPoint(x: 149, y: 79)))
        XCTAssertFalse(g.contains(CGPoint(x: 151, y: 0)))
    }

    func testOnlyOneDimensionIsRaised() {
        let g = HotspotGeometry(visualSize: CGSize(width: 400, height: 10), shape: .rectangle)
        XCTAssertEqual(g.hitSize, CGSize(width: 400, height: 72))
    }

    func testEllipseExcludesCorners() {
        let g = HotspotGeometry(visualSize: CGSize(width: 200, height: 100), shape: .ellipse)
        XCTAssertTrue(g.contains(.zero))
        XCTAssertTrue(g.contains(CGPoint(x: 99, y: 0)))
        XCTAssertFalse(g.contains(CGPoint(x: 99, y: 49)), "corner of the bounding box is outside an ellipse")
    }
}

final class TapTrackerTests: XCTestCase {
    func testTapInsideFiresOnce() {
        var t = TapTracker()
        t.begin(inside: true)
        XCTAssertTrue(t.isPressed)
        XCTAssertTrue(t.end(inside: true))
        XCTAssertFalse(t.isPressed)
        XCTAssertFalse(t.end(inside: true), "a second end without a new touch must not fire")
    }

    func testDraggingOffCancelsTheTap() {
        var t = TapTracker()
        t.begin(inside: true)
        t.move(inside: false)
        XCTAssertFalse(t.isPressed)
        XCTAssertFalse(t.end(inside: false))
    }

    func testDraggingOffAndBackStillTaps() {
        var t = TapTracker()
        t.begin(inside: true)
        t.move(inside: false)
        t.move(inside: true)
        XCTAssertTrue(t.isPressed)
        XCTAssertTrue(t.end(inside: true))
    }

    func testTouchThatStartsOutsideNeverFires() {
        var t = TapTracker()
        t.begin(inside: false)
        t.move(inside: true)
        XCTAssertFalse(t.isPressed)
        XCTAssertFalse(t.end(inside: true), "sliding onto a hotspot is not a tap")
    }

    func testCancelClearsThePress() {
        var t = TapTracker()
        t.begin(inside: true)
        t.cancel()
        XCTAssertFalse(t.isPressed)
        XCTAssertFalse(t.end(inside: true))
    }
}
