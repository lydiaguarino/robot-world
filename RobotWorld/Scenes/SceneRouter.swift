import SpriteKit

/// Something that can show a scene with a fade. `SKView` is the real one;
/// tests use a fake so the router's rules can be checked without a screen.
protocol ScenePresenting: AnyObject {
    /// Shows `scene`, fading over `fadeDuration` seconds (0 means instantly),
    /// then calls `completion` once the transition is finished.
    func present(_ scene: SKScene, fadeDuration: TimeInterval, completion: @escaping () -> Void)
}

extension SKView: ScenePresenting {
    func present(_ scene: SKScene, fadeDuration: TimeInterval, completion: @escaping () -> Void) {
        if fadeDuration > 0 {
            presentScene(scene, transition: .fade(withDuration: fadeDuration))
            DispatchQueue.main.asyncAfter(deadline: .now() + fadeDuration, execute: completion)
        } else {
            presentScene(scene)
            completion()
        }
    }
}

/// Moves between scenes. Ignores requests that arrive mid-transition, so a
/// double tap can never open two screens.
final class SceneRouter {
    /// Builds the scene for an id. The router is passed in so scenes can navigate.
    typealias SceneBuilder = (SceneID, SceneRouter) -> SKScene

    static let defaultFade: TimeInterval = 0.4

    private(set) var current: SceneID?
    /// The scene the player was in before `current` (nil at the start).
    private(set) var previous: SceneID?
    private(set) var isTransitioning = false

    /// Everything that changes while playing (litter, and later gardens): shared by all scenes
    /// and kept here so it survives moving between scenes.
    let world: World

    // Weak: the view already owns the scene, which owns the router.
    private weak var presenter: ScenePresenting?
    private let buildScene: SceneBuilder

    init(presenter: ScenePresenting, buildScene: @escaping SceneBuilder, world: World = World()) {
        self.world = world
        self.presenter = presenter
        self.buildScene = buildScene
    }

    /// Goes to a scene. Returns false, and does nothing, if a transition is
    /// already running or the player is already there.
    @discardableResult
    func go(to id: SceneID, fadeDuration: TimeInterval = SceneRouter.defaultFade) -> Bool {
        guard !isTransitioning, id != current, let presenter else { return false }

        previous = current
        current = id
        isTransitioning = true
        presenter.present(buildScene(id, self), fadeDuration: fadeDuration) { [weak self] in
            self?.isTransitioning = false
        }
        return true
    }
}
