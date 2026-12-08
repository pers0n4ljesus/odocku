import Foundation
import CoreGraphics

/// Decides when the pointer "arrives" in a hot corner. Pure; fed every mouse move. Global y-up coordinates.
public struct HotCornerDetector: Sendable {
    /// Distance from the corner point (on both axes) that counts as arrived, in points.
    public static let triggerDistance: Double = 2
    /// The pointer must get farther than this from the corner before it can fire again, in points.
    public static let rearmDistance: Double = 40

    private var armed = true
    private var seenFirstUpdate = false

    public init() {}

    public mutating func reset() {
        armed = true
        seenFirstUpdate = false
    }

    /// True exactly once per arrival. Shared corners (adjoining another display) never fire.
    public mutating func update(pointer: CGPoint, corner: HotCorner, screens: [CGRect]) -> Bool {
        guard corner != .none, let index = RingPosition.screenIndex(for: pointer, in: screens),
            let target = Self.cornerPoint(of: screens[index], corner)
        else { return false }
        let distance = max(abs(pointer.x - target.x), abs(pointer.y - target.y))
        let inCorner = distance <= Self.triggerDistance && Self.isHard(corner, of: index, in: screens)
        defer { seenFirstUpdate = true }

        if !armed {
            if distance > Self.rearmDistance { armed = true }
            return false
        }
        guard inCorner else { return false }
        armed = false
        return seenFirstUpdate
    }

    private static func cornerPoint(of f: CGRect, _ corner: HotCorner) -> CGPoint? {
        switch corner {
        case .none: nil
        case .topLeft: CGPoint(x: f.minX, y: f.maxY)
        case .topRight: CGPoint(x: f.maxX, y: f.maxY)
        case .bottomLeft: CGPoint(x: f.minX, y: f.minY)
        case .bottomRight: CGPoint(x: f.maxX, y: f.minY)
        }
    }

    /// A corner is hard when nothing lies just outside it: the points 1pt beyond it horizontally, vertically
    /// and diagonally (each kept 1pt inside the other axis so equal-height neighbours are caught) are on no other screen.
    private static func isHard(_ corner: HotCorner, of index: Int, in screens: [CGRect]) -> Bool {
        guard let p = cornerPoint(of: screens[index], corner) else { return false }
        let dx: Double = (corner == .topLeft || corner == .bottomLeft) ? -1 : 1
        let dy: Double = (corner == .topLeft || corner == .topRight) ? 1 : -1
        let probes = [
            CGPoint(x: p.x + dx, y: p.y - dy), CGPoint(x: p.x - dx, y: p.y + dy), CGPoint(x: p.x + dx, y: p.y + dy),
        ]
        return !screens.indices.contains { i in i != index && probes.contains { screens[i].contains($0) } }
    }
}
