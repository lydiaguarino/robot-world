import SpriteKit

/// The one place that knows which scene class belongs to each `SceneID`.
enum SceneFactory {
    static func make(_ id: SceneID, router: SceneRouter) -> SKScene {
        let size = GameViewController.logicalSize
        switch id {
        case .title:
            return TitleScene(size: size, router: router)
        case .placeholder:
            return PlaceholderScene(id: id, size: size, router: router)
        }
    }
}
