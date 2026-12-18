import AppKit
import OdockuDesign
import OdockuSystem
import SwiftUI

/// AppKit drag source overlay for stack entries: distinguishes taps from drags past `dragMinDistance`,
/// exports the file URL via `NSDraggingSession`, and notifies start/end so `RingDimPanel` passes drops through.
struct StackFileDragSource: NSViewRepresentable {
    let url: URL
    let onTap: () -> Void
    let onDragBegan: () -> Void
    let onDragEnded: (NSDragOperation) -> Void

    func makeNSView(context: Context) -> DragSourceNSView {
        let view = DragSourceNSView()
        view.url = url
        view.onTap = onTap
        view.onDragBegan = onDragBegan
        view.onDragEnded = onDragEnded
        return view
    }

    func updateNSView(_ nsView: DragSourceNSView, context: Context) {
        nsView.url = url
        nsView.onTap = onTap
        nsView.onDragBegan = onDragBegan
        nsView.onDragEnded = onDragEnded
    }

    final class DragSourceNSView: NSView, NSDraggingSource {
        var url: URL?
        var onTap: (() -> Void)?
        var onDragBegan: (() -> Void)?
        var onDragEnded: ((NSDragOperation) -> Void)?

        private var downEvent: NSEvent?
        private var downPoint: NSPoint = .zero
        private var didStartDrag = false

        override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

        override func mouseDown(with event: NSEvent) {
            downEvent = event
            downPoint = convert(event.locationInWindow, from: nil)
            didStartDrag = false
        }

        override func mouseDragged(with event: NSEvent) {
            guard !didStartDrag, let downEvent, let url else { return }
            let current = convert(event.locationInWindow, from: nil)
            let distance = hypot(current.x - downPoint.x, current.y - downPoint.y)
            guard distance >= GlassTokens.Ring.dragMinDistance else { return }
            didStartDrag = true
            let item = NSDraggingItem(pasteboardWriter: url as NSURL)
            let size = GlassTokens.Stack.iconSize
            let origin = NSPoint(x: current.x - size / 2, y: current.y - size / 2)
            let icon = IconCache.shared.icon(forFileAt: url, pointSize: size)
            item.setDraggingFrame(NSRect(origin: origin, size: NSSize(width: size, height: size)), contents: icon)
            onDragBegan?()
            beginDraggingSession(with: [item], event: downEvent, source: self)
        }

        override func mouseUp(with event: NSEvent) {
            defer {
                downEvent = nil
                didStartDrag = false
            }
            guard !didStartDrag else { return }
            let point = convert(event.locationInWindow, from: nil)
            if bounds.contains(point) {
                onTap?()
            }
        }

        func draggingSession(_ session: NSDraggingSession, sourceOperationMaskFor context: NSDraggingContext)
            -> NSDragOperation
        {
            [.copy, .move, .delete]
        }

        func draggingSession(_ session: NSDraggingSession, endedAt screenPoint: NSPoint, operation: NSDragOperation) {
            onDragEnded?(operation)
        }
    }
}
