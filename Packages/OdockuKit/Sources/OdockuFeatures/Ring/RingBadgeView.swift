import OdockuDesign
import SwiftUI

/// Dock-style red notification badge: a circle for one character, a capsule for more.
struct RingBadgeView: View {
    let label: String
    private typealias B = GlassTokens.Badge

    var body: some View {
        Text(label)
            .font(.system(size: B.fontSize, weight: .semibold))
            .foregroundStyle(B.textColor)
            .lineLimit(1)
            .padding(.horizontal, B.horizontalPadding)
            .frame(minWidth: B.height, minHeight: B.height)
            .background(B.color, in: Capsule())
            .accessibilityHidden(true)
            .allowsHitTesting(false)  // sticks out past the icon: must not steal hover/clicks from it or a neighbour
    }
}
