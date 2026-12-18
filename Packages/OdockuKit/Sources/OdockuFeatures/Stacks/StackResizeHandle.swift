import OdockuCore
import OdockuDesign
import SwiftUI

/// Outward bottom-corner resize grip for an open stack or Quick Look panel.
struct StackResizeHandle: View {
    let currentSize: CGSize
    var side: PreviewPanelLayout.Side = .trailing
    let onResize: (CGSize) -> Void

    @State private var isHovered = false
    @State private var startSize: CGSize?
    private typealias S = GlassTokens.Stack

    var body: some View {
        let sign: CGFloat = side == .leading ? -1 : 1
        Image(
            systemName: side == .leading ? "arrow.up.right.and.arrow.down.left" : "arrow.up.left.and.arrow.down.right"
        )
        .font(.system(size: S.resizeGlyphSize, weight: .semibold))
        .foregroundStyle(isHovered ? .primary : .tertiary)
        .frame(width: S.resizeHandleSize, height: S.resizeHandleSize)
        .contentShape(Rectangle())
        .onHover { isHovered = $0 }
        .gesture(
            DragGesture(minimumDistance: 1, coordinateSpace: .global)
                .onChanged { value in
                    let base = startSize ?? currentSize
                    if startSize == nil { startSize = base }
                    onResize(
                        CGSize(
                            width: base.width + sign * value.translation.width,
                            height: base.height + value.translation.height
                        ))
                }
                .onEnded { _ in
                    startSize = nil
                }
        )
        .accessibilityLabel("Resize panel")
    }
}
