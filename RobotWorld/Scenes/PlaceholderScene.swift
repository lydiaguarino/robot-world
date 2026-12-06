import SpriteKit

/// Stand-in for places that are not built yet: shows the scene's name, a back button, and
/// three demo hotspots (big, elliptical, tiny) that count their taps, to show feedback and that
/// each tap fires once. Each real scene replaces its placeholder in `SceneFactory`.
final class PlaceholderScene: BaseScene {
    private let id: SceneID

    init(id: SceneID, size: CGSize, router: SceneRouter) {
        self.id = id
        super.init(size: size, router: router)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("PlaceholderScene is created in code only")
    }

    override func didMove(to view: SKView) {
        setBackground(color: Palette.paper)

        let label = SKLabelNode(text: id.displayName)
        label.fontName = "AvenirNext-Bold"
        label.fontSize = 72
        label.fontColor = Palette.ink
        label.verticalAlignmentMode = .center
        label.position = CGPoint(x: size.width / 2, y: size.height / 2 + 150)
        addChild(label)

        addBackButton(to: router.previous ?? .title)
        addDemoHotspots()
    }

    private func addDemoHotspots() {
        let specs: [(CGSize, HotspotShape, CGFloat, String)] = [
            (CGSize(width: 300, height: 160), .rectangle, -400, "Rectangle"),
            (CGSize(width: 240, height: 160), .ellipse, 0, "Ellipse"),
            (CGSize(width: 30, height: 30), .rectangle, 400, "Tiny"),
        ]
        for (size, shape, x, name) in specs {
            var count = 0
            let counter = SKLabelNode(text: "taps: 0")
            counter.fontName = "AvenirNext-Medium"
            counter.fontSize = 28
            counter.fontColor = Palette.ink

            let spot = HotspotNode(size: size, shape: shape, label: name) {
                count += 1
                counter.text = "taps: \(count)"
            }
            spot.position = CGPoint(x: self.size.width / 2 + x, y: self.size.height / 2 - 60)
            counter.position = CGPoint(x: spot.position.x, y: spot.position.y - 110)

            // A visible shape so you can see what you are tapping (hotspots are invisible).
            let art = SKShapeNode(path: HotspotNode.path(for: shape, size: size))
            art.fillColor = Palette.sage
            art.strokeColor = Palette.ink
            art.zPosition = -1
            spot.addChild(art)

            addChild(spot)
            addChild(counter)
        }
    }
}
