import OdockuCore
import OdockuDesign
import SwiftUI

/// A subtle filled circle with a vibrant glyph for an inner item. Not glass: it sits on the platter's glass.
struct RingSymbolChip: View {
    let item: InnerItem
    let diameter: CGFloat
    var onGlass: Bool = true

    private typealias R = GlassTokens.Ring

    var body: some View {
        if let tint = item.folderTint.swiftUIColor {
            Image(systemName: item.symbolName)
                .font(.system(size: diameter * R.innerGlyphRatio, weight: .semibold))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(R.tintedGlyphShadowOpacity), radius: R.tintedGlyphShadowRadius)
                .frame(width: diameter, height: diameter)
                .background(Circle().fill(tint.opacity(onGlass ? R.tintedChipFill : R.tintedChipStroke)))
                .overlay(Circle().strokeBorder(tint.opacity(R.tintedChipStroke), lineWidth: 1))
        } else {
            let base: Color = onGlass ? .white : .primary
            Image(systemName: item.symbolName)
                .font(.system(size: diameter * R.innerGlyphRatio, weight: .semibold))
                .foregroundStyle(.primary)
                .frame(width: diameter, height: diameter)
                .background(Circle().fill(base.opacity(R.chipFill)))
                .overlay(Circle().strokeBorder(base.opacity(R.chipStroke), lineWidth: 1))
        }
    }
}
