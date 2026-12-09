import OdockuCore
import OdockuDesign
import OdockuSystem
import SwiftUI

/// An inner-ring item that grows on hover: the real app icon for app targets (Launchpad shows the macOS
/// launcher's own icon), a symbol chip for the rest. (With the inner ring off, items sit on the outer track
/// as regular slots instead.)
struct RingInnerItemView: View {
    let item: InnerItem
    let diameter: CGFloat
    let isHovered: Bool
    let onHover: (Bool) -> Void
    let onTap: () -> Void

    private typealias R = GlassTokens.Ring

    var body: some View {
        icon
            .scaleEffect(isHovered ? R.hoverScale : 1)
            .animation(.spring(duration: 0.25), value: isHovered)
            .onHover(perform: onHover)
            .onTapGesture(perform: onTap)
            .accessibilityLabel(item.displayName)
            .accessibilityAddTraits(.isButton)
    }

    @ViewBuilder private var icon: some View {
        if case .app(let url) = item.target() {
            // Rasterised at the hovered size so it stays sharp when it grows.
            Image(nsImage: IconCache.shared.icon(forFileAt: url, pointSize: diameter * R.hoverScale))
                .resizable()
                .frame(width: diameter, height: diameter)
        } else {
            RingSymbolChip(item: item, diameter: diameter)
        }
    }
}
