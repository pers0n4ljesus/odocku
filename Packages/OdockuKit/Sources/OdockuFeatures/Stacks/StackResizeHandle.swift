import AppKit
import OdockuCore
import OdockuDesign
import SwiftUI

/// Invisible outward bottom-corner resize grip for an open stack or Quick Look panel.
/// Reveals a subtle resize glyph only while hovered or actively dragging.
struct StackResizeHandle: View {
    let currentSize: CGSize
    var side: PreviewPanelLayout.Side = .trailing
    let onResize: (CGSize) -> Void

    @State private var isHovered = false
    @State private var startSize: CGSize?
    @State private var startMouseLocation: NSPoint?
    private typealias S = GlassTokens.Stack

    var body: some View {
        let sign: CGFloat = side == .leading ? -1 : 1
        let active = isHovered || startSize != nil
        ZStack {
            Color.clear
            Image(
                systemName: side == .leading
                    ? "arrow.up.right.and.arrow.down.left" : "arrow.up.left.and.arrow.down.right"
            )
            .font(.system(size: S.resizeGlyphSize, weight: .semibold))
            .foregroundStyle(.secondary)
            .opacity(active ? 0.75 : 0)
        }
        .frame(width: S.resizeHandleSize, height: S.resizeHandleSize)
        .contentShape(Rectangle())
        .offset(x: sign * S.resizeHandleOutset, y: S.resizeHandleOutset)
        .onHover { isHovered = $0 }
        .gesture(
            DragGesture(minimumDistance: 1, coordinateSpace: .global)
                .onChanged { _ in
                    let baseSize = startSize ?? currentSize
                    let startMouse = startMouseLocation ?? NSEvent.mouseLocation
                    if startSize == nil {
                        startSize = baseSize
                        startMouseLocation = startMouse
                    }
                    let currentMouse = NSEvent.mouseLocation
                    let dx = currentMouse.x - startMouse.x
                    let dy = startMouse.y - currentMouse.y  // NSEvent.mouseLocation is y-up; panel height grows downward
                    onResize(
                        CGSize(
                            width: baseSize.width + sign * dx,
                            height: baseSize.height + dy
                        ))
                }
                .onEnded { _ in
                    startSize = nil
                    startMouseLocation = nil
                }
        )
        .accessibilityLabel("Resize panel")
    }
}
