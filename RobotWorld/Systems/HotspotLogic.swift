import CoreGraphics

/// Shape of the area that reacts to a tap.
enum HotspotShape {
    case rectangle
    case ellipse
}

/// Works out where a hotspot can be tapped. No SpriteKit, so it is unit tested.
struct HotspotGeometry {
    /// Smallest tap area in scene units. Scenes are 1366 wide and the smallest iPad
    /// shows them at about 0.83 points per unit, so 72 units is at least 60 points.
    static let minTargetSize: CGFloat = 72

    let visualSize: CGSize
    let shape: HotspotShape

    /// The real tap area: the visual size, but never smaller than the minimum.
    var hitSize: CGSize {
        CGSize(width: max(visualSize.width, Self.minTargetSize),
               height: max(visualSize.height, Self.minTargetSize))
    }

    /// `point` is relative to the hotspot's center.
    func contains(_ point: CGPoint) -> Bool {
        let size = hitSize
        switch shape {
        case .rectangle:
            return abs(point.x) <= size.width / 2 && abs(point.y) <= size.height / 2
        case .ellipse:
            let a = size.width / 2, b = size.height / 2
            return (point.x * point.x) / (a * a) + (point.y * point.y) / (b * b) <= 1
        }
    }
}

/// Decides when a touch counts as a tap: it must start inside, may be dragged off
/// (which cancels the press), and fires only if it ends inside. Fires at most once.
struct TapTracker {
    private(set) var isPressed = false
    private var startedInside = false

    mutating func begin(inside: Bool) {
        startedInside = inside
        isPressed = inside
    }

    mutating func move(inside: Bool) {
        guard startedInside else { return }
        isPressed = inside
    }

    /// Returns true if this touch should fire the tap.
    mutating func end(inside: Bool) -> Bool {
        let fired = startedInside && inside
        reset()
        return fired
    }

    mutating func cancel() {
        reset()
    }

    private mutating func reset() {
        startedInside = false
        isPressed = false
    }
}
