import Foundation

/// Which ring item lies under a point. Used while a mouse button is held (hold-to-peek), when the system
/// sends drags instead of hovers. Hits use resting angles: the hovered slot itself never moves.
public enum RingHitTest {
    /// Item id under `point`, in the platter's y-down space (`geometry.center` is the ring's centre), or nil.
    /// Anywhere on a band picks the item within half a slot unit of the pointer's angle, so moving along
    /// the track never crosses a dead gap; dividers, the hub and the clear space between bands miss.
    /// `second` is the concentric second ring's placements; `outerStep`/`secondStep` are the angles of one
    /// slot unit on each track (default: the placements' own).
    public static func itemID(
        at point: (x: Double, y: Double), geometry g: RingGeometry,
        outer: [RingPlacement], inner: [RingPlacement],
        second: [RingPlacement] = [], outerStep: Double? = nil, secondStep: Double? = nil
    ) -> String? {
        let dx = point.x - g.center.x
        let dy = point.y - g.center.y
        let distance = hypot(dx, dy)
        // Clockwise from 12 o'clock in y-down space, matching `RingPlacement.unitVector`.
        let angle = RingLayout.normalized(atan2(dx, -dy) * 180 / .pi)

        if let inner = g.secondBandInnerRadius, distance >= inner, distance <= g.platterRadius {
            return nearest(second, to: angle, step: secondStep)
        }
        if distance >= g.outerBandInnerRadius, distance <= g.firstBandOuterRadius {
            return nearest(outer, to: angle, step: outerStep)
        }
        if g.hasInnerRing, distance >= g.innerBandInnerRadius, distance <= g.innerBandOuterRadius {
            return nearest(inner, to: angle)
        }
        return nil
    }

    private static func nearest(_ placements: [RingPlacement], to angle: Double, step: Double? = nil) -> String? {
        let units = RingLayout.units(placements.map(\.entry))
        guard units > 0 else { return nil }
        let reach = (step ?? 360 / units) / 2 + 1e-9  // half a slot unit
        var best: (id: String, delta: Double)?
        for placement in placements {
            guard case .item(let id) = placement.entry else { continue }
            let delta = abs(RingHover.signedDelta(from: angle, to: placement.angle))
            if delta <= reach, delta < best?.delta ?? .infinity { best = (id, delta) }
        }
        return best?.id
    }
}
