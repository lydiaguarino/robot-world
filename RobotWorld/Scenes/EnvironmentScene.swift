import SpriteKit

/// A scene that is a background picture with exits to other environments, described by
/// `WorldMap`. Scenes with more to do (like `ForestClearingScene`) subclass this.
class EnvironmentScene: BaseScene {
    let id: SceneID
    private(set) var art: SKSpriteNode?

    init(id: SceneID, size: CGSize, router: SceneRouter) {
        self.id = id
        super.init(size: size, router: router)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("EnvironmentScene is created in code only")
    }

    override func didMove(to view: SKView) {
        guard let background = WorldMap.background(for: id) else { return }
        let art = setBackgroundArt(background.rawValue)
        self.art = art
        for exit in WorldMap.exits(for: id) {
            addExit(exit, on: art)
        }
        addLitter(on: art)
        addBackButton(to: router.previous ?? .title)
    }

    /// The litter lying in this environment. Tapping a piece moves it somewhere else.
    private func addLitter(on art: SKSpriteNode) {
        guard let field = router.world.litter[id] else { return }
        for piece in field.pieces {
            let node = LitterNode(piece: piece) { [weak field, weak art] in
                guard let field, let art, let spot = field.relocate(id: piece.id) else { return nil }
                return art.point(u: spot.x, v: spot.y)
            }
            node.position = art.point(u: piece.position.x, v: piece.position.y)
            addChild(node)
        }
    }

    private func addExit(_ exit: Exit, on art: SKSpriteNode) {
        let spot = hotspot(exit.id, at: art.point(u: exit.u, v: exit.v), size: art.size(u: exit.width, v: exit.height),
                           shape: .ellipse) { [weak self] in
            self?.router.go(to: exit.target)
        }

        // A small tag so the player can see where it leads.
        let text = SKLabelNode(text: "→ \(exit.label)")
        text.fontName = "AvenirNext-Bold"
        text.fontSize = 26
        text.fontColor = Palette.ink
        text.verticalAlignmentMode = .center
        let pill = SKShapeNode(rectOf: CGSize(width: text.frame.width + 28, height: 44), cornerRadius: 22)
        pill.fillColor = SKColor(white: 1, alpha: 0.8)
        pill.strokeColor = Palette.ink
        pill.lineWidth = 2
        pill.zPosition = -1
        text.addChild(pill)
        text.zPosition = 10
        spot.addChild(text)
    }
}
