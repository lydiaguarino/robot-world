import SpriteKit
import UIKit

/// Hosts the SpriteKit view. All game screens are `SKScene`s.
final class GameViewController: UIViewController {
    /// Fixed logical size every scene is laid out in. Scenes scale to fit the real screen.
    static let logicalSize = CGSize(width: 1366, height: 1024)

    private var router: SceneRouter?

    override func loadView() {
        view = SKView()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        guard let skView = view as? SKView else { return }
        skView.ignoresSiblingOrder = true
        router = SceneRouter(presenter: skView, buildScene: SceneFactory.make)
        #if DEBUG
        skView.showsFPS = true
        skView.showsNodeCount = true
        #endif
    }

    // Present only once the view has its real size.
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard let router, router.current == nil, view.bounds.width > 0 else { return }
        router.go(to: .title, fadeDuration: 0)
    }

    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }
}
