import SpriteKit

/// A garden bed with its crop. Shows the crop sprite for the current growth stage, and gives it
/// a small bounce when it grows to the next one.
final class GardenBedNode: SKNode {
    private let crop: Crop
    private let plant: SKSpriteNode
    private var stage = -1
    /// How big a crop sprite is drawn compared with its picture. The same for every crop and stage,
    /// so a plant really gets bigger as it grows.
    private let restScale: CGFloat

    /// - Parameter width: how wide the bed is drawn, in scene units.
    init(bed: GardenBed, width: CGFloat) {
        crop = bed.crop
        let bedSprite = SKSpriteNode(imageNamed: FarmSprites.bed)
        bedSprite.texture?.filteringMode = .nearest
        let scale = bedSprite.size.width > 0 ? width / bedSprite.size.width : 1
        bedSprite.setScale(scale)

        plant = SKSpriteNode()
        // Crops sit with their soil at the bottom centre of the bed.
        plant.anchorPoint = CGPoint(x: 0.5, y: 0)
        restScale = scale * 0.75
        plant.position = CGPoint(x: 0, y: -bedSprite.size.height * scale * 0.14)
        plant.zPosition = 1

        super.init()
        name = "bed\(bed.id)"
        addChild(bedSprite)
        addChild(plant)
        show(stage: 0, animated: false)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("GardenBedNode is created in code only")
    }

    /// Shows the crop at this growth stage. Does nothing if it is already showing it.
    func show(stage newStage: Int, animated: Bool) {
        guard newStage != stage else { return }
        stage = newStage
        let texture = SKTexture(imageNamed: crop.spriteName(stage: newStage))
        texture.filteringMode = .nearest
        plant.texture = texture
        plant.size = CGSize(width: texture.size().width * restScale, height: texture.size().height * restScale)
        guard animated else { return }
        // A small bounce: the node's own scale goes 0.85 -> 1.08 -> 1 while `size` stays put.
        plant.removeAction(forKey: "grow")
        plant.setScale(0.85)
        plant.run(.sequence([.scale(to: 1.08, duration: 0.18), .scale(to: 1, duration: 0.12)]), withKey: "grow")
    }
}
