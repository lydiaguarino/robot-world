/// Names of the sprites cut from the sheets in `art-inbox/` by `tools/cutout.swift`
/// (see `art-inbox/README.md`). Names are `<prefix>_<row>_<column>`, counting from 1.

/// A piece of litter. The sheet has 37 pieces in 4 rows.
struct LitterKind: Hashable {
    let name: String

    static let all: [LitterKind] = {
        let rowLengths = [8, 10, 10, 9]
        return rowLengths.enumerated().flatMap { row, count in
            (1...count).map { LitterKind(name: "litter_\(row + 1)_\($0)") }
        }
    }()
}

/// The crops on the crop sheet: one row each, seven growth stages from left to right.
enum Crop: Int, CaseIterable {
    case cabbage, carrot, tomato, wheat, corn, pumpkin

    /// Stage 0 is seeds in the soil, stage 6 is ripe.
    static let stageCount = 7
    static let ripeStage = stageCount - 1

    func spriteName(stage: Int) -> String {
        "crop_\(rawValue + 1)_\(min(max(stage, 0), Self.ripeStage) + 1)"
    }
}

enum FarmSprites {
    /// An empty garden bed with a wooden fence.
    static let bed = "plot_2_1"
}
