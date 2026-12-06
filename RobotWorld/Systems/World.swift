import Foundation

/// The state of the game world while playing: what lies where and what is growing. Scenes draw
/// it and forward taps; the rules live in the types it holds. Created once per run and kept by
/// the `SceneRouter`, so it survives moving between scenes.
final class World {
    /// The litter in each environment that has any.
    private(set) var litter: [SceneID: LitterField] = [:]

    /// The farmyard's garden beds.
    let garden: Garden

    /// What time it is. Replaceable so tests (and debugging) can control growth.
    let now: () -> Date

    init(seed: UInt64 = .random(in: .min ... .max),
         secondsPerStage: TimeInterval = Garden.defaultSecondsPerStage,
         now: @escaping () -> Date = Date.init) {
        self.now = now
        garden = Garden(secondsPerStage: secondsPerStage)
        var seeds = SeededGenerator(seed: seed)
        for id in SceneID.allCases {
            let count = WorldMap.litterCount(for: id)
            guard count > 0 else { continue }
            litter[id] = LitterField(count: count, zones: WorldMap.litterZones(for: id), seed: seeds.next())
        }
    }
}
