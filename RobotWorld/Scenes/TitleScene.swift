import SpriteKit

/// Placeholder first scene: the game title, centered.
final class TitleScene: SKScene {
    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.12, green: 0.2, blue: 0.16, alpha: 1)
        let label = SKLabelNode(text: "Robot World")
        label.fontName = "AvenirNext-Bold"
        label.fontSize = 96
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        label.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(label)
    }
}
