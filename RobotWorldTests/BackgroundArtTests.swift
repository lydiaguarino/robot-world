import UIKit
import XCTest
@testable import RobotWorld

final class BackgroundArtTests: XCTestCase {
    func testEveryBackgroundLoadsFromTheAssetCatalog() {
        let bundle = Bundle(for: GameViewController.self)
        for art in BackgroundArt.allCases {
            let image = UIImage(named: art.rawValue, in: bundle, compatibleWith: nil)
            XCTAssertNotNil(image, "\(art.rawValue) is missing from Art.xcassets")
            if let image {
                XCTAssertGreaterThan(image.size.width, image.size.height, "\(art.rawValue) should be landscape")
            }
        }
    }
}
