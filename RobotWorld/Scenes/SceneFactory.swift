import SpriteKit

/// The one place that knows which scene class belongs to each `SceneID`.
enum SceneFactory {
    static func make(_ id: SceneID, router: SceneRouter) -> SKScene {
        let size = GameViewController.logicalSize
        switch id {
        case .title:
            return TitleScene(size: size, router: router)
        case .forestClearing:
            return ForestClearingScene(id: id, size: size, router: router)
        case .villageCrossroads, .forestRecyclingStation, .forestFarmyard, .harborDock:
            return EnvironmentScene(id: id, size: size, router: router)
        case .placeholder, .cave, .stream:
            return PlaceholderScene(id: id, size: size, router: router)
        }
    }
}
