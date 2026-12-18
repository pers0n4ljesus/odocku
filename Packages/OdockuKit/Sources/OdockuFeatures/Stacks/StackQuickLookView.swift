import OdockuCore
import OdockuDesign
import SwiftUI

/// Inline Liquid Glass Quick Look preview panel positioned beside an open stack.
struct StackQuickLookView: View {
    let entry: StackEntry
    let index: Int?
    let total: Int
    let placement: StackQuickLookLayout.Placement
    let stackCenterX: Double
    let side: PreviewPanelLayout.Side
    let zoom: Double
    let onOpen: (URL) -> Void
    let onClose: () -> Void
    let onZoomIn: () -> Void
    let onZoomOut: () -> Void
    let onResetZoom: () -> Void
    let onZoomChanged: (Double) -> Void
    let onResize: (CGSize) -> Void

    @State private var shown = RingMotion.reduceMotion
    private typealias S = GlassTokens.Stack

    var body: some View {
        let centerX = placement.x + placement.width / 2
        let slide = (centerX >= stackCenterX ? -1 : 1) * S.slideDistance
        let zoomPercent = Int((zoom * 100).rounded())
        VStack(spacing: S.quickLookHeaderSpacing) {
            HStack(spacing: S.quickLookHeaderSpacing) {
                Text(entry.name)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .truncationMode(.middle)
                if let index, total > 1 {
                    Text("\(index + 1) / \(total)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .fixedSize()
                }
                Spacer(minLength: S.quickLookHeaderSpacing)
                HStack(spacing: S.quickLookZoomButtonGap) {
                    Button(action: onZoomOut) {
                        Image(systemName: "minus.magnifyingglass")
                            .frame(width: S.headerButtonSize, height: S.headerButtonSize)
                    }
                    .buttonStyle(.plain)
                    .disabled(zoom <= StackQuickLookLayout.minZoom)
                    .help("Zoom Out (⌘-)")
                    .accessibilityLabel("Zoom Out")

                    Button(action: onResetZoom) {
                        Text("\(zoomPercent)%")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)
                            .fixedSize()
                    }
                    .buttonStyle(.plain)
                    .help("Reset Zoom (⌘0)")
                    .accessibilityLabel("Reset Zoom, \(zoomPercent) percent")

                    Button(action: onZoomIn) {
                        Image(systemName: "plus.magnifyingglass")
                            .frame(width: S.headerButtonSize, height: S.headerButtonSize)
                    }
                    .buttonStyle(.plain)
                    .disabled(zoom >= StackQuickLookLayout.maxZoom)
                    .help("Zoom In (⌘+)")
                    .accessibilityLabel("Zoom In")
                }
                Button {
                    onOpen(entry.url)
                } label: {
                    Image(systemName: "arrow.up.forward.square")
                        .frame(width: S.quickLookHeaderHeight, height: S.quickLookHeaderHeight)
                }
                .buttonStyle(.plain)
                .help("Open")
                .accessibilityLabel("Open \(entry.name)")
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .frame(width: S.quickLookHeaderHeight, height: S.quickLookHeaderHeight)
                }
                .buttonStyle(.plain)
                .help("Close Quick Look")
                .accessibilityLabel("Close Quick Look")
            }
            .frame(height: S.quickLookHeaderHeight)

            QLPreviewViewRepresentable(url: entry.url, zoom: zoom, onZoomChange: onZoomChanged)
                .clipShape(RoundedRectangle(cornerRadius: S.quickLookContentCorner, style: .continuous))
        }
        .padding(S.quickLookPadding)
        .frame(width: placement.width, height: placement.height)
        .ringSurface(.regular, in: RoundedRectangle(cornerRadius: S.gridCorner, style: .continuous))
        .overlay(alignment: side == .leading ? .bottomLeading : .bottomTrailing) {
            StackResizeHandle(
                currentSize: CGSize(width: placement.width, height: placement.height),
                side: side,
                onResize: onResize
            )
            .padding(S.quickLookPadding * 0.5)
        }
        .contentShape(Rectangle())
        .onTapGesture {}  // clicks inside never dismiss the ring
        .position(x: centerX + (shown ? 0 : slide), y: placement.y + placement.height / 2)
        .animation(S.spring, value: shown)
        .onAppear { shown = true }
    }
}
