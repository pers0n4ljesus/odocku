import OdockuCore
import OdockuDesign
import OdockuSystem
import SwiftUI

/// One window: its thumbnail alone (the app icon while there is none). Faded = minimised, on another Space
/// or hidden. The title is only a tooltip and accessibility label; the hover stroke and close button sit
/// directly on the fitted thumbnail itself so square/tall/wide windows keep the × snugly inside.
struct PreviewTileView: View {
    let window: WindowInfo
    let app: AppItem
    let image: CGImage?
    let isHovered: Bool
    let onHover: (Bool) -> Void
    let onTap: () -> Void
    let tile: CGSize
    let columnWidth: CGFloat
    /// Nil hides the × (Close windows from preview is off).
    let onClose: (() -> Void)?

    @State private var pointerInside = false

    private typealias P = GlassTokens.Preview
    private var title: String { window.title.isEmpty ? app.name : window.title }

    var body: some View {
        thumbnail
            .frame(width: columnWidth, height: tile.height)
            .opacity(window.isFaded ? P.fadedOpacity : 1)
            .contentShape(Rectangle())
            .onHover { inside in
                pointerInside = inside
                onHover(inside)
            }
            .onTapGesture(perform: onTap)
            .help(title)
            .accessibilityElement()
            .accessibilityLabel(title)
            .accessibilityAddTraits(.isButton)
    }

    private func closeButton(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: P.closeGlyphSize, weight: .bold))
                .frame(width: P.closeButtonSize, height: P.closeButtonSize)
                .glassControlSurface(in: .circle)
        }
        .buttonStyle(.plain)
        .padding(P.closeButtonInset)
        .help("Close window")
        .accessibilityLabel("Close \(title)")
    }

    @ViewBuilder
    private var thumbnail: some View {
        let shape = RoundedRectangle(cornerRadius: P.thumbnailCorner, style: .continuous)
        if let image {
            Image(decorative: image, scale: 1)
                .resizable()
                .scaledToFit()
                .clipShape(shape)
                .overlay { shape.strokeBorder(.white, lineWidth: P.hoverStrokeWidth).opacity(isHovered ? 1 : 0) }
                .overlay(alignment: .topLeading) {
                    if let onClose, pointerInside { closeButton(onClose) }
                }
                .shadow(color: .black.opacity(P.shadowOpacity), radius: P.shadowRadius, y: P.shadowY)
        } else {
            Image(nsImage: IconCache.shared.icon(for: app, pointSize: P.iconSize))
                .resizable()
                .frame(width: P.iconSize, height: P.iconSize)
                .scaleEffect(isHovered ? GlassTokens.Ring.hoverScale : 1)
                .animation(GlassTokens.Ring.hoverSpring, value: isHovered)
                .frame(width: P.iconSize + 24, height: P.iconSize + 24)
                .overlay(alignment: .topLeading) {
                    if let onClose, pointerInside { closeButton(onClose) }
                }
        }
    }
}
