import OdockuCore
import OdockuDesign
import OdockuSystem
import SwiftUI

/// An inner-ring item that grows on hover: the real app icon for app targets , a symbol chip for the rest. (With the inner ring off, items sit on the outer track
/// as regular slots instead.)
struct RingInnerItemView: View {
    let item: InnerItem
    let diameter: CGFloat
    let isHovered: Bool
    var isStackOpen: Bool = false
    let onHover: (Bool) -> Void
    let onTap: () -> Void
    var onDropFiles: (([URL]) -> Bool)? = nil
    var onDropTargeted: ((Bool) -> Void)? = nil

    @State private var isDropTargeted = false
    private typealias R = GlassTokens.Ring

    var body: some View {
        let active = isHovered || isDropTargeted
        applyDropDestination(
            to:
                icon
                .overlay {
                    if isDropTargeted {
                        Circle().strokeBorder(Color.accentColor, lineWidth: R.dropStrokeWidth)
                    } else if isStackOpen {
                        Circle().strokeBorder(
                            Color.accentColor, lineWidth: GlassTokens.Stack.openIndicatorStrokeWidth)
                    }
                }
                .scaleEffect(active ? R.hoverScale : 1)
                .animation(.spring(duration: 0.25), value: active)
                .onHover(perform: onHover)
                .onTapGesture(perform: onTap)
                .accessibilityLabel(item.displayName)
                .accessibilityAddTraits(.isButton)
        )
    }

    @ViewBuilder
    private func applyDropDestination<Content: View>(to content: Content) -> some View {
        if let onDropFiles {
            content.dropDestination(for: URL.self) { urls, _ in
                onDropFiles(urls)
            } isTargeted: { targeted in
                isDropTargeted = targeted
                (onDropTargeted ?? onHover)(targeted)
            }
        } else {
            content
        }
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
