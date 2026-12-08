import Foundation
import CoreGraphics

/// Pure ring placement maths in global, y-up screen coordinates (like AppKit).
public enum RingPosition {
    /// Index of the frame containing `point` (edges inclusive: `NSEvent.mouseLocation` can sit exactly on
    /// maxX/maxY, which `CGRect.contains` rejects), else the nearest frame. Nil only for an empty list.
    public static func screenIndex(for point: CGPoint, in frames: [CGRect]) -> Int? {
        if let i = frames.firstIndex(where: { inclusiveContains($0, point) }) { return i }
        return frames.indices.min { distance(from: point, to: frames[$0]) < distance(from: point, to: frames[$1]) }
    }

    /// Ring centre: the pointer clamped so a circle of `radius` stays inside `usable`, or `usable`'s midpoint.
    /// On an axis where `usable` is smaller than the ring, the midpoint is used.
    public static func centre(anchor: RingAnchor, pointer: CGPoint, usable: CGRect, radius: Double) -> CGPoint {
        switch anchor {
        case .screenCentre:
            return CGPoint(x: usable.midX, y: usable.midY)
        case .pointer:
            return CGPoint(
                x: clamp(pointer.x, usable.minX + radius, usable.maxX - radius, mid: usable.midX),
                y: clamp(pointer.y, usable.minY + radius, usable.maxY - radius, mid: usable.midY))
        }
    }

    private static func clamp(_ v: Double, _ lo: Double, _ hi: Double, mid: Double) -> Double {
        lo > hi ? mid : min(max(v, lo), hi)
    }

    private static func inclusiveContains(_ r: CGRect, _ p: CGPoint) -> Bool {
        p.x >= r.minX && p.x <= r.maxX && p.y >= r.minY && p.y <= r.maxY
    }

    private static func distance(from p: CGPoint, to r: CGRect) -> Double {
        let dx = max(r.minX - p.x, 0, p.x - r.maxX)
        let dy = max(r.minY - p.y, 0, p.y - r.maxY)
        return (dx * dx + dy * dy).squareRoot()
    }
}
