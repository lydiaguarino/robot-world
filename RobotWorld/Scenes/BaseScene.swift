import SpriteKit

/// Parent class for every game screen: fixed logical size, the router, a background
/// helper, hotspots, and a back button that stays inside the safe area.
///
/// Z order (SpriteKit draws equal-z nodes in no particular order): backgrounds at -10,
/// ordinary art around 0, tap areas at 50, UI such as the back button at 100.
class BaseScene: SKScene {
    static let backgroundZ: CGFloat = -10

    let router: SceneRouter

    private var backButton: SKNode?

    init(size: CGSize, router: SceneRouter) {
        self.router = router
        super.init(size: size)
        scaleMode = .aspectFill
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("BaseScene is created in code only")
    }

    /// The part of the scene that is really on screen and not under the notch, rounded corners
    /// or home indicator. Keep important UI inside this. (With `aspectFill`, the edges of the
    /// scene can be cropped on some iPads.)
    var safeRect: CGRect {
        guard let view else { return frame }
        let inner = view.bounds.inset(by: view.safeAreaInsets)
        let a = convertPoint(fromView: CGPoint(x: inner.minX, y: inner.minY))
        let b = convertPoint(fromView: CGPoint(x: inner.maxX, y: inner.maxY))
        return CGRect(x: min(a.x, b.x), y: min(a.y, b.y), width: abs(b.x - a.x), height: abs(b.y - a.y))
    }

    /// Fills the whole scene with a flat color. Real art replaces this later.
    func setBackground(color: SKColor) {
        backgroundColor = color
    }

    /// Shows a named image from the asset catalog filling the scene (aspect-fill, centered,
    /// crisp pixels). Returns the sprite so hotspots can be placed relative to it with
    /// `point(u:v:)`.
    @discardableResult
    func setBackgroundArt(_ imageName: String) -> SKSpriteNode {
        let sprite = SKSpriteNode(imageNamed: imageName)
        sprite.texture?.filteringMode = .nearest
        if sprite.size.width > 0, sprite.size.height > 0 {
            let scale = max(size.width / sprite.size.width, size.height / sprite.size.height)
            sprite.size = CGSize(width: sprite.size.width * scale, height: sprite.size.height * scale)
        }
        sprite.position = CGPoint(x: size.width / 2, y: size.height / 2)
        sprite.zPosition = Self.backgroundZ
        addChild(sprite)
        return sprite
    }

    /// Adds a tappable area and gives it an id (used as its `name`).
    @discardableResult
    func hotspot(_ id: String, at point: CGPoint, size: CGSize, shape: HotspotShape = .rectangle,
                 z: CGFloat = 50, onTap: @escaping () -> Void) -> HotspotNode {
        let spot = HotspotNode(size: size, shape: shape, onTap: onTap)
        spot.name = id
        spot.position = point
        spot.zPosition = z
        addChild(spot)
        return spot
    }

    /// Adds a "Back" button in the top-left safe corner that goes to `target`.
    /// Call from `didMove(to:)` (needs the view to know the safe area).
    func addBackButton(to target: SceneID) {
        backButton?.removeFromParent()

        let size = CGSize(width: 180, height: 72)
        let button = HotspotNode(size: size, label: "‹ Back") { [weak self] in
            self?.router.go(to: target)
        }
        button.name = "backButton"
        button.zPosition = 100

        // Drawn behind the label so the button reads as a button.
        let face = SKShapeNode(rectOf: size, cornerRadius: 16)
        face.fillColor = SKColor(white: 1, alpha: 0.85)
        face.strokeColor = Palette.ink
        face.lineWidth = 3
        face.zPosition = -1
        button.addChild(face)

        let safe = safeRect
        button.position = CGPoint(x: safe.minX + 24 + size.width / 2, y: safe.maxY - 24 - size.height / 2)
        addChild(button)
        backButton = button
    }
}

extension SKSpriteNode {
    /// A spot on the picture, as fractions of its width and height: (0,0) is the bottom-left
    /// corner and (1,1) the top-right. Lets tap areas stay lined up with what is drawn whatever
    /// size the picture is shown at. The result is in the parent's coordinates.
    func point(u: CGFloat, v: CGFloat) -> CGPoint {
        CGPoint(x: position.x + (u - anchorPoint.x) * size.width,
                y: position.y + (v - anchorPoint.y) * size.height)
    }

    /// A size given as fractions of the picture's width and height.
    func size(u: CGFloat, v: CGFloat) -> CGSize {
        CGSize(width: u * size.width, height: v * size.height)
    }
}
