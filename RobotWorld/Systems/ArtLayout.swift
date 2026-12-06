import CoreGraphics

/// How a background picture is placed in the scene. No SpriteKit, so it is unit tested.
///
/// **Decision (#8): letterbox.** The art is 16:9 and the scene is 4:3, so the picture is scaled
/// to the scene's width and centered, with a bar above and below (filled with `Palette.night`).
/// Nothing is cropped, so every tap area on the art stays on screen on every iPad. The bars are
/// a good home for the Back button and later for HUD.
enum ArtLayout {
    /// The picture's size when it is as wide as the scene (never cropped).
    static func fittedSize(image: CGSize, scene: CGSize) -> CGSize {
        guard image.width > 0, image.height > 0 else { return scene }
        let scale = scene.width / image.width
        return CGSize(width: scene.width, height: image.height * scale)
    }
}
