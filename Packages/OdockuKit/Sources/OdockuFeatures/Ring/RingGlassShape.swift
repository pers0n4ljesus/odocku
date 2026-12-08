import SwiftUI

/// Concentric glass regions with see-through gaps (the ring is never a disc). `edges` are radii as fractions
/// of the frame's radius, outermost first (`RingGeometry.glassEdges`); circles alternate winding so the
/// gaps stay holes under either fill rule. Being relative, the bands scale with the frame when it animates.
struct RingGlassShape: Shape {
    let edges: [Double]

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        var path = Path()
        for (index, edge) in edges.enumerated() {
            let r = radius * edge
            path.move(to: CGPoint(x: center.x + r, y: center.y))
            path.addArc(
                center: center, radius: r, startAngle: .zero, endAngle: .degrees(360),
                clockwise: !index.isMultiple(of: 2))
            path.closeSubpath()
        }
        return path
    }
}
