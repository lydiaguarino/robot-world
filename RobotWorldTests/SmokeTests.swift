import XCTest
@testable import RobotWorld

final class SmokeTests: XCTestCase {
    func testLogicalSizeIsFixed() {
        XCTAssertEqual(GameViewController.logicalSize, CGSize(width: 1366, height: 1024))
    }
}
