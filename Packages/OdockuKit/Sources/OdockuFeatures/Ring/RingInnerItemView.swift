import OdockuCore
import OdockuDesign
import SwiftUI

/// A subtle filled circle with a vibrant glyph for an inner-ring item (also used on the outer track
/// when the inner ring is off). Not glass: it sits on the platter's glass.
struct RingInnerItemView: View {
    let item: InnerItem
    let diameter: CGFloat
    let isHovered: Bool
    let onHover: (Bool) -> Void

    private typealias R = GlassTokens.Ring

    var body: some View {
        Image(systemName: item.symbolName)
            .font(.system(size: diameter * R.innerGlyphRatio, weight: .semibold))
            .foregroundStyle(.primary)
            .frame(width: diameter, height: diameter)
            .background(Circle().fill(.white.opacity(R.chipFill)))
            .overlay(Circle().strokeBorder(.white.opacity(R.chipStroke), lineWidth: 1))
            .scaleEffect(isHovered ? R.hoverScale : 1)
            .animation(.spring(duration: 0.25), value: isHovered)
            .onHover(perform: onHover)
            .onTapGesture {}  // Inner item actions (open stack, Launchpad…) are a later task.
            .accessibilityLabel(item.displayName)
            .accessibilityAddTraits(.isButton)
    }
}
