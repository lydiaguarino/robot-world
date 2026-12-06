import CoreGraphics
import Foundation

/// Launch arguments that make scenes easy to open and check by screenshot (the simulator
/// cannot be tapped from the command line). Only used in debug builds. No SpriteKit, so it is
/// unit tested.
///
/// - `-startScene <id>`: open any `SceneID` directly.
/// - `-showHotspots`: outline every tap area in magenta (read by `HotspotNode`).
/// - `-tap "a;b"`: tap those hotspots (by `node.name`) a few seconds after the scene opens, one
///   every 3.5 seconds. `ground@900,150` taps `ground` at that spot of the scene (x,y in scene
///   units, y up). Items are split on `;` so a spot can keep its comma.
/// - `-secondsPerStage <n>`: how long a crop's growth stage lasts (default 12), so plants can be
///   watched grow in seconds.
struct DebugArguments {
    struct Tap: Equatable {
        let name: String
        let spot: CGPoint?
    }

    let startScene: SceneID?
    let taps: [Tap]
    let secondsPerStage: TimeInterval?

    init(_ arguments: [String]) {
        func value(after flag: String) -> String? {
            guard let i = arguments.firstIndex(of: flag), arguments.indices.contains(i + 1) else { return nil }
            return arguments[i + 1]
        }
        startScene = value(after: "-startScene").flatMap(SceneID.init(rawValue:))
        secondsPerStage = value(after: "-secondsPerStage").flatMap(TimeInterval.init).flatMap { $0 > 0 ? $0 : nil }
        taps = (value(after: "-tap") ?? "").split(separator: ";").compactMap(Self.parseTap)
    }

    private static func parseTap(_ item: Substring) -> Tap? {
        let parts = item.split(separator: "@", maxSplits: 1, omittingEmptySubsequences: false)
        guard let name = parts.first, !name.isEmpty else { return nil }
        var spot: CGPoint?
        if parts.count == 2 {
            let xy = parts[1].split(separator: ",").compactMap { Double($0) }
            guard xy.count == 2 else { return nil }
            spot = CGPoint(x: xy[0], y: xy[1])
        }
        return Tap(name: String(name), spot: spot)
    }
}
