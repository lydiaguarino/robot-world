import UIKit
import XCTest
@testable import RobotWorld

final class ArtLayoutTests: XCTestCase {
    private let scene = CGSize(width: 1366, height: 1024)

    func testWideArtIsScaledToTheSceneWidthWithBarsAboveAndBelow() {
        let size = ArtLayout.fittedSize(image: CGSize(width: 1672, height: 941), scene: scene)
        XCTAssertEqual(size.width, 1366)
        XCTAssertEqual(size.height, 768.8, accuracy: 0.5)
        XCTAssertLessThan(size.height, scene.height, "letterboxed, not cropped")
    }

    func testSmallArtIsScaledUpToo() {
        XCTAssertEqual(ArtLayout.fittedSize(image: CGSize(width: 683, height: 384), scene: scene).width, 1366)
    }

    func testBrokenImageFallsBackToTheScene() {
        XCTAssertEqual(ArtLayout.fittedSize(image: .zero, scene: scene), scene)
    }

    func testBackgroundsAreTheSameShape() {
        // All five arrived at 16:9, so they all letterbox the same way.
        for art in BackgroundArt.allCases {
            let image = UIImage(named: art.rawValue, in: Bundle(for: GameViewController.self), compatibleWith: nil)
            XCTAssertEqual((image?.size.width ?? 0) / (image?.size.height ?? 1), 16.0 / 9.0, accuracy: 0.01, "\(art.rawValue)")
        }
    }
}
