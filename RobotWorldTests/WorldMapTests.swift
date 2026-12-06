import SpriteKit
import XCTest
@testable import RobotWorld

final class WorldMapTests: XCTestCase {
    private let environments: [SceneID] = [.villageCrossroads, .forestClearing, .forestRecyclingStation, .forestFarmyard, .harborDock]

    func testEveryEnvironmentHasBackgroundAndExits() {
        for id in environments {
            XCTAssertNotNil(WorldMap.background(for: id), "\(id) has no background")
            XCTAssertFalse(WorldMap.exits(for: id).isEmpty, "\(id) is a dead end")
        }
    }

    func testEveryEnvironmentIsReachableFromTheCrossroads() {
        let reachable = WorldMap.reachable(from: .villageCrossroads)
        for id in environments { XCTAssertTrue(reachable.contains(id), "\(id) cannot be reached") }
    }

    func testEveryEnvironmentLeadsBackToTheCrossroads() {
        for id in environments where id != .villageCrossroads {
            XCTAssertTrue(WorldMap.reachable(from: id).contains(.villageCrossroads), "\(id) has no way back")
        }
    }

    func testExitsStayOnThePictureAndPointSomewhereReal() {
        for id in environments {
            for exit in WorldMap.exits(for: id) {
                XCTAssertTrue((0...1).contains(exit.u) && (0...1).contains(exit.v), "\(id).\(exit.id) is off the picture")
                XCTAssertGreaterThanOrEqual(exit.u - exit.width / 2, 0, "\(id).\(exit.id) sticks out of the picture")
                XCTAssertLessThanOrEqual(exit.u + exit.width / 2, 1, "\(id).\(exit.id) sticks out of the picture")
                XCTAssertGreaterThanOrEqual(exit.v - exit.height / 2, 0, "\(id).\(exit.id) sticks out of the picture")
                XCTAssertLessThanOrEqual(exit.v + exit.height / 2, 1, "\(id).\(exit.id) sticks out of the picture")
                XCTAssertNotEqual(exit.target, id, "\(id).\(exit.id) leads to itself")
            }
            XCTAssertEqual(Set(WorldMap.exits(for: id).map(\.id)).count, WorldMap.exits(for: id).count, "\(id) has duplicate exit ids")
        }
    }

    func testEveryEnvironmentBuildsAScene() {
        let router = SceneRouter(presenter: NoPresenter()) { _, _ in SKScene() }
        for id in environments {
            XCTAssertEqual(SceneFactory.make(id, router: router).size, GameViewController.logicalSize)
        }
    }
}

private final class NoPresenter: ScenePresenting {
    func present(_ scene: SKScene, fadeDuration: TimeInterval, completion: @escaping () -> Void) {}
}
