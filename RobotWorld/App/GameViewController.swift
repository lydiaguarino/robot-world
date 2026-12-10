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
        router = SceneRouter(presenter: skView, buildScene: SceneFactory.make, world: makeWorld())
        #if DEBUG
        skView.showsFPS = true
        skView.showsNodeCount = true
        #endif
    }

    // Present only once the view has its real size.
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard let router, router.current == nil, view.bounds.width > 0 else { return }
        router.go(to: startScene, fadeDuration: 0)
        runDebugTaps()
    }

    /// The game world. In debug builds `-secondsPerStage 2` speeds up plant growth.
    private func makeWorld() -> World {
        #if DEBUG
        if let seconds = DebugArguments(ProcessInfo.processInfo.arguments).secondsPerStage {
            return World(secondsPerStage: seconds)
        }
        #endif
        return World()
    }

    /// Normally the title. In debug builds, `-startScene placeholder` (any `SceneID` name) opens
    /// that scene directly. See `DebugArguments` for all the launch arguments.
    private var startScene: SceneID {
        #if DEBUG
        if let id = DebugArguments(ProcessInfo.processInfo.arguments).startScene { return id }
        #endif
        return .title
    }

    /// In debug builds, `-tap` taps hotspots by name a few seconds after the scene opens, one
    /// every 3.5 seconds, so a screenshot can show what a tap does.
    private func runDebugTaps() {
        #if DEBUG
        guard let skView = view as? SKView else { return }
        let taps = DebugArguments(ProcessInfo.processInfo.arguments).taps
        for (i, tap) in taps.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5 + 3.5 * Double(i)) {
                guard let node = skView.scene?.childNode(withName: "//\(tap.name)") as? HotspotNode else { return }
                node.onTap?()
                if let spot = tap.spot { node.onTapAt?(spot) }
            }
        }
        #endif
    }

    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }
}
