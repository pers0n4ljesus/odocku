import OdockuDesign
import SwiftUI

/// One small dot per page, just below the platter. Plain fills, not glass.
struct RingPageDots: View {
    let count: Int
    let current: Int
    let platterDiameter: CGFloat

    private typealias R = GlassTokens.Ring

    var body: some View {
        HStack(spacing: R.pageDotSpacing) {
            ForEach(0..<count, id: \.self) { index in
                Circle()
                    .fill(.primary.opacity(index == current ? R.pageDotActiveOpacity : R.pageDotOpacity))
                    .frame(width: R.pageDot, height: R.pageDot)
            }
        }
        .position(x: platterDiameter / 2, y: platterDiameter + R.pageDotGap + R.pageDot / 2)
        .allowsHitTesting(false)
        .accessibilityElement()
        .accessibilityLabel("Page \(current + 1) of \(count)")
    }
}
