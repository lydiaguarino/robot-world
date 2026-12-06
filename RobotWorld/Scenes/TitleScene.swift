import SpriteKit

/// The first scene: the game title and a button to go on.
final class TitleScene: BaseScene {
    override func didMove(to view: SKView) {
        setBackground(color: Palette.night)

        let label = SKLabelNode(text: SceneID.title.displayName)
        label.fontName = "AvenirNext-Bold"
        label.fontSize = 96
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        label.position = CGPoint(x: size.width / 2, y: size.height / 2 + 60)
        addChild(label)

        let size = CGSize(width: 260, height: 90)
        let button = HotspotNode(size: size, label: "Start") { [weak self] in
            self?.router.go(to: .villageCrossroads)
        }
        button.name = "start"
        button.zPosition = 50
        button.position = CGPoint(x: self.size.width / 2, y: self.size.height / 2 - 120)
        let face = SKShapeNode(rectOf: size, cornerRadius: 20)
        face.fillColor = SKColor(white: 1, alpha: 0.85)
        face.strokeColor = Palette.ink
        face.lineWidth = 3
        face.zPosition = -1
        button.addChild(face)
        addChild(button)
    }
}
