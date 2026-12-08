import Foundation

/// Dock-style hover easing on a closed ring: when one slot magnifies, the entries beside it slide
/// along the arc to make room, the nearest by the full `push`, then easing linearly back to 0 over
/// `reach` further steps. The far side of the ring never moves, so both halves meet at rest.
public enum RingHover {
    /// Steps beyond the immediate neighbours over which the push fades out.
    public static let defaultReach: Double = 2

    /// Angular offsets in degrees (clockwise positive), one per placement, for the entry at
    /// `hoveredIndex` being magnified. `step` is the angle of one slot unit; `push` is in degrees.
    /// Offsets never reorder entries: the push is capped below the fade's width.
    public static func offsets(
        for placements: [RingPlacement], hoveredIndex: Int?, step: Double, push: Double,
        reach: Double = defaultReach
    ) -> [Double] {
        let none = Array(repeating: 0.0, count: placements.count)
        guard let hoveredIndex, placements.indices.contains(hoveredIndex), step > 0, step < 180, push > 0
        else { return none }

        let end = min(step * (1 + max(reach, 0)), 180)
        let fade = end - step
        // Within the fade, offset slope is push/fade; keeping it < 1 keeps entries in order.
        let push = fade > 0 ? min(push, fade * 0.9) : min(push, step * 0.45)
        let origin = placements[hoveredIndex].angle

        return placements.indices.map { index in
            guard index != hoveredIndex else { return 0 }
            let delta = signedDelta(from: origin, to: placements[index].angle)
            let distance = abs(delta)
            guard distance > 0, distance < 180 else { return 0 }
            let amount = distance <= step ? push : push * max(0, (end - distance) / max(fade, .ulpOfOne))
            return delta > 0 ? amount : -amount
        }
    }

    /// Shortest signed angle from `a` to `b`, in (-180, 180].
    static func signedDelta(from a: Double, to b: Double) -> Double {
        var d = (b - a).truncatingRemainder(dividingBy: 360)
        if d > 180 { d -= 360 }
        if d <= -180 { d += 360 }
        return d
    }
}
