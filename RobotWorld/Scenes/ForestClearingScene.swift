import SpriteKit

/// The first real scene: a sunlit forest clearing. The template for the other environments:
/// background art, then tap areas placed as fractions of the picture.
final class ForestClearingScene: BaseScene {
    override func didMove(to view: SKView) {
        let art = setBackgroundArt(BackgroundArt.forestClearing.rawValue)

        // (u, v) are fractions of the picture, from its bottom-left corner.
        hotspot("cave", at: art.point(u: 0.77, v: 0.67), size: art.size(u: 0.12, v: 0.15), shape: .ellipse) { [weak self] in
            self?.router.go(to: .cave)
        }
        // The waterfall itself is cropped off the right edge in the 4:3 scene (see #8), so the
        // stream's tap area sits on the water that stays visible at the bottom right.
        hotspot("stream", at: art.point(u: 0.77, v: 0.10), size: art.size(u: 0.12, v: 0.11), shape: .ellipse) { [weak self] in
            self?.router.go(to: .stream)
        }

        addBackButton(to: .title)
    }
}
