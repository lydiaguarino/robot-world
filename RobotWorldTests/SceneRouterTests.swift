import SpriteKit
import XCTest
@testable import RobotWorld

/// Pretends to be the screen. Transitions only finish when the test says so.
private final class FakePresenter: ScenePresenting {
    private(set) var presentCount = 0
    private var pendingCompletion: (() -> Void)?

    func present(_ scene: SKScene, fadeDuration: TimeInterval, completion: @escaping () -> Void) {
        presentCount += 1
        pendingCompletion = completion
    }

    func finishTransition() {
        pendingCompletion?()
        pendingCompletion = nil
    }
}

final class SceneRouterTests: XCTestCase {
    private var presenter: FakePresenter!
    private var built: [SceneID] = []
    private var router: SceneRouter!

    override func setUp() {
        presenter = FakePresenter()
        built = []
        router = SceneRouter(presenter: presenter) { [unowned self] id, _ in
            self.built.append(id)
            return SKScene()
        }
    }

    func testStartsWithNoCurrentScene() {
        XCTAssertNil(router.current)
        XCTAssertFalse(router.isTransitioning)
    }

    func testRemembersWhereThePlayerCameFrom() {
        XCTAssertNil(router.previous)
        router.go(to: .title)
        XCTAssertNil(router.previous, "nothing before the first scene")
        presenter.finishTransition()
        router.go(to: .placeholder)
        XCTAssertEqual(router.previous, .title)
        presenter.finishTransition()
        router.go(to: .title)
        XCTAssertEqual(router.previous, .placeholder)
    }

    func testGoToTracksCurrentScene() {
        XCTAssertTrue(router.go(to: .title))
        XCTAssertEqual(router.current, .title)
        XCTAssertEqual(presenter.presentCount, 1)
    }

    func testRejectsNavigationWhileTransitioning() {
        router.go(to: .title)
        XCTAssertTrue(router.isTransitioning)

        XCTAssertFalse(router.go(to: .placeholder))
        XCTAssertEqual(router.current, .title)
        XCTAssertEqual(presenter.presentCount, 1)
        XCTAssertEqual(built, [.title], "A rejected request must not even build a scene")
    }

    func testAllowsNavigationAfterTransitionFinishes() {
        router.go(to: .title)
        presenter.finishTransition()
        XCTAssertFalse(router.isTransitioning)

        XCTAssertTrue(router.go(to: .placeholder))
        XCTAssertEqual(router.current, .placeholder)
        XCTAssertEqual(built, [.title, .placeholder])
    }

    func testRejectsGoingToTheSceneYouAreAlreadyIn() {
        router.go(to: .title)
        presenter.finishTransition()

        XCTAssertFalse(router.go(to: .title))
        XCTAssertEqual(presenter.presentCount, 1)
    }

    func testEverySceneIDHasAScene() {
        for id in SceneID.allCases {
            let scene = SceneFactory.make(id, router: router)
            XCTAssertEqual(scene.size, GameViewController.logicalSize, "\(id) has the wrong size")
        }
    }
}
