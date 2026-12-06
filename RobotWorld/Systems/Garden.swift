import CoreGraphics
import Foundation

/// One garden bed and the crop growing in it. Growth is worked out from the time since it was
/// planted, so it carries on while the player is somewhere else. No SpriteKit: unit tested.
struct GardenBed: Equatable {
    let id: Int
    let crop: Crop
    /// Where the bed is on the farmyard picture, in picture fractions (u across, v up).
    let position: CGPoint
    /// How long each growth stage lasts.
    let secondsPerStage: TimeInterval
    /// nil until it is planted; until then it shows seeds (stage 0).
    var plantedAt: Date?

    /// 0 = seeds in the soil ... `Crop.ripeStage` = ripe. Ripe crops stay ripe.
    func stage(at now: Date) -> Int {
        guard let plantedAt, secondsPerStage > 0 else { return 0 }
        let elapsed = now.timeIntervalSince(plantedAt)
        guard elapsed > 0 else { return 0 }
        return min(Crop.ripeStage, Int(elapsed / secondsPerStage))
    }

    func isRipe(at now: Date) -> Bool { stage(at: now) == Crop.ripeStage }
}

/// The farmyard's garden beds. Later, robots will plant and harvest; for now every bed is
/// planted the first time the player looks at the farm, and then grows by itself.
final class Garden {
    /// How long one growth stage lasts for the fastest crop, in seconds.
    static let defaultSecondsPerStage: TimeInterval = 12

    private(set) var beds: [GardenBed]

    /// A 3x2 block of beds on the open grass. Each crop grows at a slightly different speed, so
    /// the beds do not all change at once.
    init(secondsPerStage: TimeInterval = Garden.defaultSecondsPerStage) {
        let speeds: [Double] = [1.0, 1.25, 0.9, 1.1, 0.8, 1.35]   // multiples of the stage time
        let columns: [CGFloat] = [0.26, 0.38, 0.50]
        let rows: [CGFloat] = [0.56, 0.37]
        beds = Crop.allCases.enumerated().map { i, crop in
            GardenBed(id: i, crop: crop, position: CGPoint(x: columns[i % 3], y: rows[i / 3]),
                      secondsPerStage: secondsPerStage * speeds[i], plantedAt: nil)
        }
    }

    /// Plants every bed that is not planted yet. Beds already growing are left alone.
    func plantAll(at now: Date) {
        for i in beds.indices where beds[i].plantedAt == nil { beds[i].plantedAt = now }
    }
}
