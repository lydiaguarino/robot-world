import SpriteKit

/// One piece of litter lying on the ground. Tap it and it pops away, then reappears somewhere
/// else (the field decides where). The sprite is scaled to a consistent size whatever the picture.
final class LitterNode: SKNode {
    /// The longest side of every piece, in scene units.
    static let displaySize: CGFloat = 70
    /// Above the exit tap areas (z 50) so a piece lying on one gets the tap.
    static let z: CGFloat = 60

    let pieceID: Int
    private let sprite: SKSpriteNode
    private let hotspot: HotspotNode

    /// - Parameters:
    ///   - onPickUp: called after the pop; returns where the piece should reappear (scene
    ///     coordinates), or nil to stay put.
    init(piece: LitterField.Piece, onPickUp: @escaping () -> CGPoint?) {
        pieceID = piece.id
        sprite = SKSpriteNode(imageNamed: piece.kind.name)
        let longest = max(sprite.size.width, sprite.size.height)
        if longest > 0 { sprite.setScale(Self.displaySize / longest) }
        hotspot = HotspotNode(size: CGSize(width: Self.displaySize, height: Self.displaySize), shape: .ellipse,
                              showsPressedLook: false)
        super.init()
        hotspot.name = "litter\(piece.id)"   // only the tappable part is named, so `-tap litter3` finds it
        zPosition = Self.z
        addChild(sprite)
        addChild(hotspot)

        hotspot.onTap = { [weak self] in self?.pickUp(onPickUp) }
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("LitterNode is created in code only")
    }

    private func pickUp(_ relocate: @escaping () -> CGPoint?) {
        hotspot.isUserInteractionEnabled = false   // no double taps while it is popping
        let pop = SKAction.group([.scale(to: 1.35, duration: 0.15), .fadeOut(withDuration: 0.15)])
        pop.timingMode = .easeOut
        run(pop) { [weak self] in
            guard let self else { return }
            if let spot = relocate() { self.position = spot }
            self.setScale(0.3)
            self.run(.group([.scale(to: 1, duration: 0.25), .fadeIn(withDuration: 0.25)])) {
                self.hotspot.isUserInteractionEnabled = true
            }
        }
    }
}
