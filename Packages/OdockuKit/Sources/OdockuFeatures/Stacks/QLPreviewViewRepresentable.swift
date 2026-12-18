import Quartz
import SwiftUI

/// Wraps AppKit's `QLPreviewView` for inline Quick Look previews inside the reused `RingPanel`.
struct QLPreviewViewRepresentable: NSViewRepresentable {
    let url: URL

    func makeNSView(context: Context) -> QLPreviewView {
        // `QLPreviewView.init(frame:style:)` is an unannotated ObjC initializer and returns an optional.
        let view = QLPreviewView(frame: .zero, style: .normal)!
        // `RingPanel` is reused and never closed, so we close explicitly in `dismantleNSView`.
        view.shouldCloseWithWindow = false
        view.autostarts = true
        view.previewItem = url as NSURL
        return view
    }

    func updateNSView(_ nsView: QLPreviewView, context: Context) {
        if (nsView.previewItem as? URL) != url {
            nsView.previewItem = url as NSURL
        }
    }

    static func dismantleNSView(_ nsView: QLPreviewView, coordinator: ()) {
        nsView.close()
    }
}
