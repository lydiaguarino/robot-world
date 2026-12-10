import SpriteKit

/// The farmyard: the environment plus a garden of beds whose crops grow over time.
final class FarmyardScene: EnvironmentScene {
    /// How wide each bed is drawn, as a fraction of the picture's width.
    private static let bedWidth: CGFloat = 0.095

    private var beds: [(bed: Int, node: GardenBedNode)] = []

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        guard let art else { return }

        let world = router.world
        world.garden.plantAll(at: world.now())
        for bed in world.garden.beds {
            let node = GardenBedNode(bed: bed, width: art.size.width * Self.bedWidth)
            node.position = art.point(u: bed.position.x, v: bed.position.y)
            node.zPosition = 5   // above the picture, below litter (60) and tap areas (50)
            addChild(node)
            beds.append((bed.id, node))
            node.show(stage: bed.stage(at: world.now()), animated: false)
        }
        // Check for growth a few times a second; cheap, and the model does the real work.
        run(.repeatForever(.sequence([.wait(forDuration: 0.5), .run { [weak self] in self?.refreshGrowth() }])))
    }

    private func refreshGrowth() {
        let world = router.world
        let now = world.now()
        for (id, node) in beds {
            guard let bed = world.garden.beds.first(where: { $0.id == id }) else { continue }
            node.show(stage: bed.stage(at: now), animated: true)
        }
    }
}
