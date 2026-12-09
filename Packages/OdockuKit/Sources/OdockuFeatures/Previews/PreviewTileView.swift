import OdockuCore
import OdockuDesign
import OdockuSystem
import SwiftUI

/// One window: its thumbnail alone (the app icon while there is none). Faded = minimised, on another Space
/// or hidden. The title is only a tooltip and accessibility label; the hover stroke is on the thumbnail.
struct PreviewTileView: View {
    let window: WindowInfo
    let app: AppItem
    let image: CGImage?
    let isHovered: Bool
    let onHover: (Bool) -> Void
    let onTap: () -> Void

    private typealias P = GlassTokens.Preview
    private var title: String { window.title.isEmpty ? app.name : window.title }

    var body: some View {
        thumbnail
            .frame(width: P.thumbnailWidth, height: P.thumbnailHeight)
            .opacity(window.isFaded ? P.fadedOpacity : 1)
            .contentShape(Rectangle())
            .onHover(perform: onHover)
            .onTapGesture(perform: onTap)
            .help(title)
            .accessibilityElement()
            .accessibilityLabel(title)
            .accessibilityAddTraits(.isButton)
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
                .shadow(color: .black.opacity(P.shadowOpacity), radius: P.shadowRadius, y: P.shadowY)
        } else {
            Image(nsImage: IconCache.shared.icon(for: app, pointSize: P.iconSize))
                .resizable()
                .frame(width: P.iconSize, height: P.iconSize)
                .scaleEffect(isHovered ? GlassTokens.Ring.hoverScale : 1)
                .animation(GlassTokens.Ring.hoverSpring, value: isHovered)
        }
    }
}
