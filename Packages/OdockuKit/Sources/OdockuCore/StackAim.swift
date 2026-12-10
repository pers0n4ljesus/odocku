import Foundation

/// "Menu aim" for an open stack, like macOS submenus: is the pointer heading into the stack's panel?
/// All points share one coordinate space.
public enum StackAim {
    /// True when `current` is inside `panel`, or inside the triangle from `previous` to the two panel corners that
    /// span the widest angle seen from `previous`. No movement, or `previous` already inside the panel with the
    /// pointer leaving it, never counts as heading in (except being inside, which is always true).
    public static func isHeading(from previous: CGPoint, to current: CGPoint, panel: CGRect) -> Bool {
        if panel.contains(current) { return true }
        guard previous != current, !panel.contains(previous) else { return false }
        let corners = [
            CGPoint(x: panel.minX, y: panel.minY), CGPoint(x: panel.maxX, y: panel.minY),
            CGPoint(x: panel.maxX, y: panel.maxY), CGPoint(x: panel.minX, y: panel.maxY),
        ]
        var widest: (CGPoint, CGPoint, Double)?
        for i in 0..<corners.count {
            for j in (i + 1)..<corners.count {
                let angle = angle(at: previous, corners[i], corners[j])
                if widest == nil || angle > widest!.2 { widest = (corners[i], corners[j], angle) }
            }
        }
        guard let (a, b, _) = widest else { return false }
        return inTriangle(current, previous, a, b)
    }

    private static func angle(at apex: CGPoint, _ a: CGPoint, _ b: CGPoint) -> Double {
        let (ax, ay, bx, by) = (a.x - apex.x, a.y - apex.y, b.x - apex.x, b.y - apex.y)
        return abs(atan2(ax * by - ay * bx, ax * bx + ay * by))
    }

    private static func inTriangle(_ p: CGPoint, _ a: CGPoint, _ b: CGPoint, _ c: CGPoint) -> Bool {
        func side(_ p1: CGPoint, _ p2: CGPoint, _ p3: CGPoint) -> Double {
            (p1.x - p3.x) * (p2.y - p3.y) - (p2.x - p3.x) * (p1.y - p3.y)
        }
        let d1 = side(p, a, b), d2 = side(p, b, c), d3 = side(p, c, a)
        let hasNeg = d1 < 0 || d2 < 0 || d3 < 0
        let hasPos = d1 > 0 || d2 > 0 || d3 > 0
        return !(hasNeg && hasPos)
    }
}
