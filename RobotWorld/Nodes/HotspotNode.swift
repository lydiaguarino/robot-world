import SpriteKit

/// Anything the player can tap: doors, buildings, characters, buttons.
///
/// Invisible by default (it sits on top of art), with a soft highlight and a small
/// shrink while pressed. Add `children` such as a label or sprite and they share the
/// press effect. Launch with `-showHotspots` to see every hotspot's tap area.
final class HotspotNode: SKNode {
    /// True when the app was launched with `-showHotspots`.
    static let showOutlines = ProcessInfo.processInfo.arguments.contains("-showHotspots")

    var onTap: (() -> Void)?
    /// Like `onTap`, but also says where in the scene the finger lifted. For wide areas such as
    /// the ground, where it matters where the player tapped.
    var onTapAt: ((CGPoint) -> Void)?

    private let geometry: HotspotGeometry
    private var tracker = TapTracker()
    private var activeTouch: UITouch?
    private let highlight: SKShapeNode
    private let showsPressedLook: Bool

    /// - Parameters:
    ///   - size: how big it looks. The tap area is never smaller than 72 units.
    ///   - label: optional text drawn in the middle.
    ///   - showsPressedLook: false for a huge area that should not flash or shrink.
    init(size: CGSize, shape: HotspotShape = .rectangle, label: String? = nil,
         showsPressedLook: Bool = true, onTap: (() -> Void)? = nil) {
        geometry = HotspotGeometry(visualSize: size, shape: shape)
        self.showsPressedLook = showsPressedLook
        self.onTap = onTap

        let hit = geometry.hitSize
        let path = Self.path(for: shape, size: hit)
        highlight = SKShapeNode(path: path)
        highlight.fillColor = SKColor(white: 1, alpha: 0.35)
        highlight.strokeColor = .clear
        highlight.alpha = 0

        super.init()
        isUserInteractionEnabled = true
        name = label

        // SpriteKit only sends touches to nodes that have an area, so give it a
        // nearly invisible one the size of the tap area.
        let area = SKSpriteNode(color: .white, size: hit)
        area.alpha = 0.01
        addChild(area)
        addChild(highlight)

        if let label {
            let text = SKLabelNode(text: label)
            text.fontName = "AvenirNext-Bold"
            text.fontSize = 32
            text.fontColor = Palette.ink
            text.verticalAlignmentMode = .center
            addChild(text)
        }

        if Self.showOutlines {
            let outline = SKShapeNode(path: path)
            outline.strokeColor = SKColor.magenta
            outline.lineWidth = 3
            outline.fillColor = .clear
            outline.zPosition = 1000
            addChild(outline)
        }
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("HotspotNode is created in code only")
    }

    static func path(for shape: HotspotShape, size: CGSize) -> CGPath {
        let rect = CGRect(x: -size.width / 2, y: -size.height / 2, width: size.width, height: size.height)
        switch shape {
        case .rectangle: return CGPath(roundedRect: rect, cornerWidth: 12, cornerHeight: 12, transform: nil)
        case .ellipse: return CGPath(ellipseIn: rect, transform: nil)
        }
    }

    // MARK: - Touches

    /// Is the finger on the tap area? Worked out from the resting position and size, not from
    /// where it is drawn right now: while pressed it shrinks a little, and a tap near its edge
    /// would otherwise count as having slid off.
    private func isInside(_ touch: UITouch) -> Bool {
        guard let parent else { return geometry.contains(touch.location(in: self)) }
        let p = touch.location(in: parent)
        return geometry.contains(CGPoint(x: p.x - position.x, y: p.y - position.y))
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        // One finger at a time: ignore extra touches while one is already pressing.
        guard activeTouch == nil, let touch = touches.first else { return }
        activeTouch = touch
        tracker.begin(inside: isInside(touch))
        updatePressedLook()
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = activeTouch, touches.contains(touch) else { return }
        tracker.move(inside: isInside(touch))
        updatePressedLook()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = activeTouch, touches.contains(touch) else { return }
        let fired = tracker.end(inside: isInside(touch))
        activeTouch = nil
        updatePressedLook()
        if fired {
            onTap?()
            if let onTapAt, let scene { onTapAt(touch.location(in: scene)) }
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = activeTouch, touches.contains(touch) else { return }
        tracker.cancel()
        activeTouch = nil
        updatePressedLook()
    }

    private func updatePressedLook() {
        guard showsPressedLook else { return }
        let pressed = tracker.isPressed
        removeAction(forKey: "press")
        run(.group([
            .scale(to: pressed ? 0.96 : 1, duration: 0.08),
            .run { [highlight] in highlight.run(.fadeAlpha(to: pressed ? 1 : 0, duration: 0.08)) }
        ]), withKey: "press")
    }
}
