import OdockuCore
import OdockuDesign
import SwiftUI

/// A radial divider line across the slot track at a placement's angle.
struct RingDividerView: View {
    let placement: RingPlacement
    let geometry: RingGeometry

    private typealias R = GlassTokens.Ring

    var body: some View {
        Path { path in
            let a = RingLayout.point(for: placement, radius: geometry.dividerInnerRadius, center: geometry.center)
            let b = RingLayout.point(for: placement, radius: geometry.dividerOuterRadius, center: geometry.center)
            path.move(to: CGPoint(x: a.x, y: a.y))
            path.addLine(to: CGPoint(x: b.x, y: b.y))
        }
        .stroke(GlassTokens.Color.separator, style: StrokeStyle(lineWidth: R.dividerWidth, lineCap: .round))
        .frame(width: geometry.platterDiameter, height: geometry.platterDiameter)
        .allowsHitTesting(false)
    }
}
