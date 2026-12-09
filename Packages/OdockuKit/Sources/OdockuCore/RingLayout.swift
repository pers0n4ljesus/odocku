import Foundation

/// One position on a ring track: an item slot or a divider.
public enum RingEntry: Hashable, Sendable {
    case item(id: String)
    /// A divider occupies `span` slot units of the track (0 = drawn between neighbours).
    case divider(span: Double)
}

/// A resolved position on the ring. Angles are degrees clockwise from 12 o'clock.
public struct RingPlacement: Hashable, Sendable {
    public let entry: RingEntry
    public let angle: Double

    /// Unit vector for `angle` in a y-down (screen/SwiftUI) coordinate space.
    public var unitVector: (x: Double, y: Double) {
        let radians = angle * .pi / 180
        return (sin(radians), -cos(radians))
    }

    /// The same entry moved `degrees` clockwise along the track.
    public func rotated(by degrees: Double) -> RingPlacement {
        RingPlacement(entry: entry, angle: RingLayout.normalized(angle + degrees))
    }
}

/// Pure angular layout for a ring track. See docs/design/DESIGN.md › Ring geometry.
public enum RingLayout {
    /// Start angle that makes `count` evenly spaced inner items mirror-symmetric about the vertical axis.
    /// Even counts straddle 12 o'clock (4 → the design's diagonals, first at top-left); odd counts put
    /// the first item at 12 o'clock.
    public static func innerStartAngle(count: Int) -> Double {
        guard count > 1, count.isMultiple(of: 2) else { return 0 }
        return 360 - 180 / Double(count)
    }

    /// Spaces entries evenly around 360°, starting at `startAngle`.
    /// Items take one unit each; dividers take their `span`. A zero-span divider sits
    /// halfway between its neighbours. `totalUnits` (when larger than the entries' own) spaces them over a
    /// longer track, leaving the rest empty: full-size rings with fewer entries keep the Dock pitch.
    public static func place(_ entries: [RingEntry], startAngle: Double = 0, totalUnits: Double? = nil)
        -> [RingPlacement]
    {
        let units = Self.units(entries)
        guard units > 0 else { return [] }
        let step = 360.0 / max(totalUnits ?? units, units)

        var placements: [RingPlacement] = []
        placements.reserveCapacity(entries.count)
        var cursor = 0.0
        for entry in entries {
            switch entry {
            case .item:
                placements.append(RingPlacement(entry: entry, angle: normalized(startAngle + cursor * step)))
                cursor += 1
            case .divider(let span):
                // Centre the divider in its own span; a zero span lands halfway between neighbours.
                let centre = span > 0 ? cursor + span / 2 - 0.5 : cursor - 0.5
                placements.append(RingPlacement(entry: entry, angle: normalized(startAngle + centre * step)))
                cursor += span
            }
        }
        return placements
    }

    /// Track length in slot units (items 1, dividers their span).
    public static func units(_ entries: [RingEntry]) -> Double {
        entries.reduce(0.0) { total, entry in
            switch entry {
            case .item: total + 1
            case .divider(let span): total + span
            }
        }
    }

    /// Centre point of a placement on a circle of `radius` around `center` (y-down space).
    public static func point(for placement: RingPlacement, radius: Double, center: (x: Double, y: Double))
        -> (x: Double, y: Double)
    {
        let v = placement.unitVector
        return (center.x + v.x * radius, center.y + v.y * radius)
    }

    static func normalized(_ angle: Double) -> Double {
        let a = angle.truncatingRemainder(dividingBy: 360)
        return a < 0 ? a + 360 : a
    }
}
