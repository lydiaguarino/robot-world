import CoreGraphics

/// A tappable way out of an environment, placed as fractions of the background picture
/// (u, v from its bottom-left corner), so it stays lined up with the art.
struct Exit: Equatable {
    let id: String
    let label: String
    let target: SceneID
    let u: CGFloat
    let v: CGFloat
    let width: CGFloat
    let height: CGFloat
}

/// Which background each environment uses and how the environments connect.
/// The village crossroads is the hub; every other environment has a way back to it.
enum WorldMap {
    static func background(for id: SceneID) -> BackgroundArt? {
        switch id {
        case .villageCrossroads: return .villageCrossroads
        case .forestClearing: return .forestClearing
        case .forestRecyclingStation: return .forestRecyclingStation
        case .forestFarmyard: return .forestFarmyard
        case .harborDock: return .harborDock
        case .title, .cave, .stream, .placeholder: return nil
        }
    }

    static func exits(for id: SceneID) -> [Exit] {
        switch id {
        case .villageCrossroads:
            return [
                Exit(id: "northRoad", label: "Forest", target: .forestClearing, u: 0.50, v: 0.88, width: 0.16, height: 0.20),
                Exit(id: "westRoad", label: "Farm", target: .forestFarmyard, u: 0.19, v: 0.40, width: 0.12, height: 0.16),
                Exit(id: "bridge", label: "Harbor", target: .harborDock, u: 0.80, v: 0.17, width: 0.14, height: 0.16),
                Exit(id: "southRoad", label: "Recycling", target: .forestRecyclingStation, u: 0.50, v: 0.07, width: 0.20, height: 0.12),
            ]
        case .forestClearing:
            return [Exit(id: "pathToVillage", label: "Village", target: .villageCrossroads, u: 0.45, v: 0.07, width: 0.26, height: 0.10)]
        case .forestRecyclingStation:
            return [Exit(id: "pathToVillage", label: "Village", target: .villageCrossroads, u: 0.50, v: 0.10, width: 0.26, height: 0.10)]
        case .forestFarmyard:
            return [Exit(id: "pathToVillage", label: "Village", target: .villageCrossroads, u: 0.72, v: 0.09, width: 0.14, height: 0.12)]
        case .harborDock:
            return [Exit(id: "pathToVillage", label: "Village", target: .villageCrossroads, u: 0.22, v: 0.10, width: 0.16, height: 0.14)]
        case .title, .cave, .stream, .placeholder:
            return []
        }
    }

    /// Where litter may lie in an environment: open ground that is not under a building, a
    /// plant or an exit tap area. Empty for environments without litter.
    static func litterZones(for id: SceneID) -> [PictureZone] {
        switch id {
        case .villageCrossroads:
            // The dirt in the middle of the crossroads, and the road north.
            return [PictureZone(minU: 0.26, maxU: 0.74, minV: 0.22, maxV: 0.55),
                    PictureZone(minU: 0.47, maxU: 0.54, minV: 0.58, maxV: 0.72)]
        case .harborDock:
            // The cobbled deck, and the dirt path down to the village.
            return [PictureZone(minU: 0.20, maxU: 0.78, minV: 0.42, maxV: 0.58),
                    PictureZone(minU: 0.13, maxU: 0.27, minV: 0.22, maxV: 0.36)]
        default:
            return []
        }
    }

    /// How many pieces of litter each environment starts with.
    static func litterCount(for id: SceneID) -> Int {
        switch id {
        case .villageCrossroads: return 8
        case .harborDock: return 7
        default: return 0
        }
    }

    /// Every environment you can walk to from `start`, including `start`.
    static func reachable(from start: SceneID) -> Set<SceneID> {
        var seen: Set<SceneID> = [start]
        var queue = [start]
        while let next = queue.popLast() {
            for exit in exits(for: next) where seen.insert(exit.target).inserted {
                queue.append(exit.target)
            }
        }
        return seen
    }
}
