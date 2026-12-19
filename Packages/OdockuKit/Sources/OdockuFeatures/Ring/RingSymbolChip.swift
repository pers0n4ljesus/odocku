import OdockuCore
import OdockuDesign
import SwiftUI

/// A subtle filled circle with a vibrant glyph for an inner item. Not glass: it sits on the platter's glass.
struct RingSymbolChip: View {
    let item: InnerItem
    let diameter: CGFloat
    var onGlass: Bool = true

    @Environment(\.colorScheme) private var colorScheme
    private typealias R = GlassTokens.Ring

    var body: some View {
        if let tint = item.folderTint.swiftUIColor {
            let fillOpacity =
                colorScheme == .dark
                ? (onGlass ? R.tintedChipFill : R.tintedChipStroke)
                : R.tintedChipFillLight
            Image(systemName: item.symbolName)
                .font(.system(size: diameter * R.innerGlyphRatio, weight: .semibold))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(R.tintedGlyphShadowOpacity), radius: R.tintedGlyphShadowRadius)
                .frame(width: diameter, height: diameter)
                .background(Circle().fill(tint.opacity(fillOpacity)))
                .overlay(Circle().strokeBorder(tint.opacity(R.tintedChipStroke), lineWidth: 1))
        } else {
            Image(systemName: item.symbolName)
                .font(.system(size: diameter * R.innerGlyphRatio, weight: .semibold))
                .foregroundStyle(.primary)
                .frame(width: diameter, height: diameter)
                .background(Circle().fill(Color.primary.opacity(R.chipFill)))
                .overlay(Circle().strokeBorder(Color.primary.opacity(R.chipStroke), lineWidth: 1))
        }
    }
}
