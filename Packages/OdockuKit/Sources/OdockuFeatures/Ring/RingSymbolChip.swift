import OdockuCore
import OdockuDesign
import SwiftUI

/// A subtle filled circle with a vibrant glyph for an inner item. Not glass: it sits on the platter's glass.
struct RingSymbolChip: View {
    let item: InnerItem
    let diameter: CGFloat

    private typealias R = GlassTokens.Ring

    var body: some View {
        Image(systemName: item.symbolName)
            .font(.system(size: diameter * R.innerGlyphRatio, weight: .semibold))
            .foregroundStyle(.primary)
            .frame(width: diameter, height: diameter)
            .background(Circle().fill(.white.opacity(R.chipFill)))
            .overlay(Circle().strokeBorder(.white.opacity(R.chipStroke), lineWidth: 1))
    }
}
