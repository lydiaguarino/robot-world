import UIKit
import XCTest
@testable import RobotWorld

final class SpritesTests: XCTestCase {
    private func image(_ name: String) -> UIImage? {
        UIImage(named: name, in: Bundle(for: GameViewController.self), compatibleWith: nil)
    }

    func testEveryLitterSpriteLoads() {
        XCTAssertEqual(LitterKind.all.count, 37)
        for kind in LitterKind.all { XCTAssertNotNil(image(kind.name), "\(kind.name) is missing") }
    }

    func testEveryCropStageLoads() {
        for crop in Crop.allCases {
            for stage in 0..<Crop.stageCount {
                XCTAssertNotNil(image(crop.spriteName(stage: stage)), "\(crop) stage \(stage) is missing")
            }
        }
    }

    func testCropStageIsClamped() {
        XCTAssertEqual(Crop.corn.spriteName(stage: -3), "crop_5_1")
        XCTAssertEqual(Crop.corn.spriteName(stage: 99), "crop_5_7")
    }

    func testFarmBedLoads() {
        XCTAssertNotNil(image(FarmSprites.bed))
    }
}
