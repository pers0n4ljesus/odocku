import Foundation

/// Geometry of dragging an app slot along the pinned run (pinned apps lead the outer track, clockwise from
/// 12 o'clock). Pure.
public enum RingDrag {
    /// Index a drop at `angle` (degrees clockwise from 12) would take in the pinned list: the nearest pinned
    /// slot; anywhere past the last slot's cell (recents, Bin, the wrap back to 12) → the end (`count`).
    /// `step` is the angle of one slot.
    public static func insertionIndex(angle: Double, pinnedPlacements: [RingPlacement], step: Double) -> Int {
        guard let first = pinnedPlacements.first, step > 0 else { return 0 }
        let relative = RingLayout.normalized(angle - first.angle + step / 2)  // shifted so cells start at 0
        let index = Int(relative / step)
        return index >= pinnedPlacements.count ? pinnedPlacements.count : index
    }

    /// Gap an app inserted from outside the pinned run would open at `angle`: gap `i` spans slot `i-1`'s
    /// centre to slot `i`'s centre, so the last gap (`count`) follows the last pinned slot. nil beyond that
    /// (recents, inner-off items, the Bin, the wrap back to 12): the drop does nothing.
    public static func insertionGap(angle: Double, pinnedPlacements: [RingPlacement], step: Double) -> Int? {
        guard let first = pinnedPlacements.first, step > 0 else { return nil }
        let gap = Int(RingLayout.normalized(angle - first.angle + step) / step)
        return gap <= pinnedPlacements.count ? gap : nil
    }

    /// Per-placement angle offsets (degrees, clockwise positive) that reflow the pinned slots while a slot is
    /// dragged to `target`. `total` is every outer placement; slots after the pinned run never move.
    /// - Moving a pinned slot (`from` set): slots between its origin and `target` ease over one `step`.
    /// - Inserting an outside app (`from` nil): a gap opens at `target`, each side easing half a step away.
    public static func offsets(total: Int, pinnedCount: Int, from: Int?, target: Int, step: Double) -> [Double] {
        var result = Array(repeating: 0.0, count: max(total, 0))
        let limit = min(pinnedCount, result.count)
        for index in 0..<max(limit, 0) {
            if let from {
                if index == from { continue }
                if target > from, index > from, index <= target { result[index] = -step }
                if target < from, index >= target, index < from { result[index] = step }
            } else {
                result[index] = index < target ? -step / 2 : step / 2
            }
        }
        return result
    }

    /// Where a pointer is relative to the ring's outer band.
    public enum Zone: Equatable, Sendable { case outside, band, inside }

    /// Zone of `point` (platter space, y-down; `geometry.center` is the ring's centre).
    public static func zone(of point: (x: Double, y: Double), geometry g: RingGeometry) -> Zone {
        let distance = hypot(point.x - g.center.x, point.y - g.center.y)
        if distance > g.platterRadius { return .outside }
        return distance >= g.outerBandInnerRadius ? .band : .inside
    }

    /// Degrees clockwise from 12 o'clock of `point` around the ring's centre.
    public static func angle(of point: (x: Double, y: Double), geometry g: RingGeometry) -> Double {
        RingLayout.normalized(atan2(point.x - g.center.x, -(point.y - g.center.y)) * 180 / .pi)
    }
}
