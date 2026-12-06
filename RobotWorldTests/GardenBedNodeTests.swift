import SpriteKit
import XCTest
@testable import RobotWorld

final class GardenBedNodeTests: XCTestCase {
    private func plant(of node: GardenBedNode) -> SKSpriteNode {
        node.children.compactMap { $0 as? SKSpriteNode }.last!
    }

    func testRipeCropsFitTheirBedAndGrowBiggerStageByStage() {
        for crop in Crop.allCases {
            let node = GardenBedNode(bed: GardenBed(id: 0, crop: crop, position: .zero, secondsPerStage: 1, plantedAt: nil), width: 130)
            node.show(stage: 0, animated: false)
            let seeds = plant(of: node).size.width
            node.show(stage: Crop.ripeStage, animated: false)
            let ripe = plant(of: node).size.width
            XCTAssertGreaterThan(ripe, seeds, "\(crop) should be bigger when ripe")
            XCTAssertLessThanOrEqual(ripe, 130, "\(crop) should not be wider than its bed")
            XCTAssertGreaterThan(ripe, 130 * 0.5, "\(crop) should fill most of its bed")
        }
    }

    func testShowingTheSameStageTwiceDoesNothing() {
        let node = GardenBedNode(bed: GardenBed(id: 1, crop: .corn, position: .zero, secondsPerStage: 1, plantedAt: nil), width: 130)
        node.show(stage: 3, animated: true)
        let texture = plant(of: node).texture
        node.show(stage: 3, animated: true)
        XCTAssertTrue(plant(of: node).texture === texture)
    }
}
