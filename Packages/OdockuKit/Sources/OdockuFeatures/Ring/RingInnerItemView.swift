import OdockuCore
import OdockuDesign
import SwiftUI

/// An inner-ring item: a symbol chip that grows on hover. (With the inner ring off, items sit on the
/// outer track as regular slots instead.)
struct RingInnerItemView: View {
    let item: InnerItem
    let diameter: CGFloat
    let isHovered: Bool
    let onHover: (Bool) -> Void
    let onTap: () -> Void

    private typealias R = GlassTokens.Ring

    var body: some View {
        RingSymbolChip(item: item, diameter: diameter)
            .scaleEffect(isHovered ? R.hoverScale : 1)
            .animation(.spring(duration: 0.25), value: isHovered)
            .onHover(perform: onHover)
            .onTapGesture(perform: onTap)
            .accessibilityLabel(item.displayName)
            .accessibilityAddTraits(.isButton)
    }
}
