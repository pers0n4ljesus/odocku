import OdockuCore
import OdockuDesign
import OdockuSystem
import SwiftUI

/// One window: aspect-fit thumbnail (app icon while there is none), title below. Faded windows are
/// minimised or on another Space. The hover highlight is a stroke on the content, never on the glass.
struct PreviewTileView: View {
    let window: WindowInfo
    let app: AppItem
    let image: CGImage?
    let onTap: () -> Void

    @State private var hovered = false
    private typealias P = GlassTokens.Preview

    var body: some View {
        VStack(alignment: .leading, spacing: P.titleSpacing) {
            thumbnail
                .frame(width: P.thumbnailWidth, height: P.thumbnailHeight)
            Text(window.title.isEmpty ? app.name : window.title)
                .font(.caption)
                .lineLimit(1)
                .truncationMode(.tail)
                .foregroundStyle(hovered ? .primary : .secondary)
                .frame(width: P.thumbnailWidth, height: P.titleHeight, alignment: .leading)
        }
        .opacity(window.isFaded ? P.fadedOpacity : 1)
        .contentShape(Rectangle())
        .onHover { hovered = $0 }
        .onTapGesture(perform: onTap)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(window.title.isEmpty ? app.name : window.title)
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
                .overlay { highlight(shape) }
        } else {
            Image(nsImage: IconCache.shared.icon(for: app, pointSize: P.iconSize))
                .resizable()
                .frame(width: P.iconSize, height: P.iconSize)
                .frame(width: P.thumbnailWidth, height: P.thumbnailHeight)
                .background(shape.fill(.white.opacity(GlassTokens.Ring.chipFill)))
                .overlay { highlight(shape) }
        }
    }

    private func highlight(_ shape: RoundedRectangle) -> some View {
        shape.strokeBorder(.white, lineWidth: P.hoverStrokeWidth).opacity(hovered ? 1 : 0)
    }
}
