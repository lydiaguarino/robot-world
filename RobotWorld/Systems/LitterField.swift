import CoreGraphics

/// A patch of ground on a background picture where things may lie, as fractions of the picture
/// (u across, v up from the bottom edge).
struct PictureZone: Equatable {
    let minU: CGFloat
    let maxU: CGFloat
    let minV: CGFloat
    let maxV: CGFloat

    var area: CGFloat { (maxU - minU) * (maxV - minV) }

    func contains(_ p: CGPoint) -> Bool {
        (minU...maxU).contains(p.x) && (minV...maxV).contains(p.y)
    }
}

/// The litter lying around one environment. No SpriteKit, so the rules are unit tested.
///
/// Pieces start at random spots inside the allowed zones, never too close to each other.
/// `relocate` moves a piece somewhere else (the player picked it up; later, robots will).
final class LitterField {
    struct Piece: Equatable {
        let id: Int
        let kind: LitterKind
        /// Where it lies, in picture fractions (u, v).
        var position: CGPoint
    }

    /// The pictures are 16:9, so a step in v is shorter on screen than the same step in u.
    static let pictureAspect: CGFloat = 9.0 / 16.0

    let zones: [PictureZone]
    /// Closest two pieces may be, measured in picture widths.
    let minSpacing: CGFloat
    /// A relocated piece lands at least this far from where it was, in picture widths.
    let minMove: CGFloat
    private(set) var pieces: [Piece] = []
    private var generator: SeededGenerator

    init(count: Int, zones: [PictureZone], minSpacing: CGFloat = 0.07, minMove: CGFloat = 0.15, seed: UInt64) {
        precondition(!zones.isEmpty, "litter needs somewhere to lie")
        self.zones = zones
        self.minSpacing = minSpacing
        self.minMove = minMove
        generator = SeededGenerator(seed: seed)

        let kinds = LitterKind.all.shuffled(using: &generator)
        for id in 0..<min(count, kinds.count) {
            let spot = freeSpot(avoiding: pieces.map(\.position), awayFrom: nil)
            pieces.append(Piece(id: id, kind: kinds[id], position: spot))
        }
    }

    /// Moves a piece somewhere else in the zones. Returns its new spot, or nil for an unknown id.
    @discardableResult
    func relocate(id: Int) -> CGPoint? {
        guard let index = pieces.firstIndex(where: { $0.id == id }) else { return nil }
        let others = pieces.filter { $0.id != id }.map(\.position)
        let spot = freeSpot(avoiding: others, awayFrom: pieces[index].position)
        pieces[index].position = spot
        return spot
    }

    static func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
        hypot(a.x - b.x, (a.y - b.y) * pictureAspect)
    }

    // MARK: - Picking spots

    /// A random spot that is clear of `others` (and far from `awayFrom`). Tries many times; if the
    /// zones are too crowded it settles for the roomiest spot it saw rather than looping forever.
    private func freeSpot(avoiding others: [CGPoint], awayFrom old: CGPoint?) -> CGPoint {
        var best = randomSpot(), bestRoom = room(at: best, others: others, old: old)
        for _ in 0..<300 {
            if bestRoom >= 0 { break }
            let candidate = randomSpot()
            let candidateRoom = room(at: candidate, others: others, old: old)
            if candidateRoom > bestRoom { best = candidate; bestRoom = candidateRoom }
        }
        return best
    }

    /// How much space a spot has: negative if it is too close to something. Zero or more is fine.
    private func room(at p: CGPoint, others: [CGPoint], old: CGPoint?) -> CGFloat {
        var room = CGFloat.greatestFiniteMagnitude
        for other in others { room = min(room, Self.distance(p, other) - minSpacing) }
        if let old { room = min(room, Self.distance(p, old) - minMove) }
        return room
    }

    /// A random spot in the zones, in proportion to their areas.
    private func randomSpot() -> CGPoint {
        var pick = CGFloat.random(in: 0..<zones.reduce(0) { $0 + $1.area }, using: &generator)
        var zone = zones[0]
        for candidate in zones {
            zone = candidate
            if pick < candidate.area { break }
            pick -= candidate.area
        }
        return CGPoint(x: CGFloat.random(in: zone.minU...zone.maxU, using: &generator),
                       y: CGFloat.random(in: zone.minV...zone.maxV, using: &generator))
    }
}
