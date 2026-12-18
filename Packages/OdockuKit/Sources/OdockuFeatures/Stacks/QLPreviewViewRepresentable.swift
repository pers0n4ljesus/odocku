import OdockuCore
import Quartz
import SwiftUI

/// Wraps AppKit's `QLPreviewView` inside an `NSScrollView` for inline Quick Look previews with
/// magnification zoom (`0.5×–4.0×`) and panning inside the reused `RingPanel`.
struct QLPreviewViewRepresentable: NSViewRepresentable {
    let url: URL
    let zoom: Double
    let onZoomChange: (Double) -> Void

    @MainActor
    final class Coordinator {
        var onZoomChange: (Double) -> Void
        var magnificationObserver: NSObjectProtocol?
        weak var previewView: QLPreviewView?
        var lastURL: URL?

        init(onZoomChange: @escaping (Double) -> Void) {
            self.onZoomChange = onZoomChange
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onZoomChange: onZoomChange)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.drawsBackground = false
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = true
        scrollView.autohidesScrollers = true
        scrollView.allowsMagnification = true
        scrollView.minMagnification = CGFloat(StackQuickLookLayout.minZoom)
        scrollView.maxMagnification = CGFloat(StackQuickLookLayout.maxZoom)
        scrollView.magnification = CGFloat(zoom)

        // `QLPreviewView.init(frame:style:)` is an unannotated ObjC initializer and returns an optional.
        let previewView = QLPreviewView(frame: .zero, style: .normal)!
        // `RingPanel` is reused and never closed, so we close explicitly in `dismantleNSView`.
        previewView.shouldCloseWithWindow = false
        previewView.autostarts = true
        previewView.autoresizingMask = [.width, .height]
        previewView.previewItem = url as NSURL

        scrollView.documentView = previewView
        context.coordinator.previewView = previewView
        context.coordinator.lastURL = url
        context.coordinator.onZoomChange = onZoomChange

        let coordinator = context.coordinator
        coordinator.magnificationObserver = NotificationCenter.default.addObserver(
            forName: NSScrollView.didEndLiveMagnifyNotification,
            object: scrollView,
            queue: .main
        ) { [weak coordinator, weak scrollView] _ in
            MainActor.assumeIsolated {
                guard let coordinator, let scrollView else { return }
                coordinator.onZoomChange(Double(scrollView.magnification))
            }
        }

        return scrollView
    }

    func updateNSView(_ nsView: NSScrollView, context: Context) {
        context.coordinator.onZoomChange = onZoomChange

        if context.coordinator.lastURL != url {
            context.coordinator.lastURL = url
            context.coordinator.previewView?.previewItem = url as NSURL
            if abs(Double(nsView.magnification) - zoom) > 0.001 {
                nsView.magnification = CGFloat(zoom)
            }
        } else if abs(Double(nsView.magnification) - zoom) > 0.001 {
            nsView.setMagnification(
                CGFloat(zoom),
                centeredAt: NSPoint(x: nsView.bounds.midX, y: nsView.bounds.midY)
            )
        }

        if abs(Double(nsView.magnification) - StackQuickLookLayout.defaultZoom) <= 0.001,
            let previewView = context.coordinator.previewView,
            previewView.frame.size != nsView.contentView.bounds.size
        {
            previewView.setFrameSize(nsView.contentView.bounds.size)
        }
    }

    static func dismantleNSView(_ nsView: NSScrollView, coordinator: Coordinator) {
        if let observer = coordinator.magnificationObserver {
            NotificationCenter.default.removeObserver(observer)
            coordinator.magnificationObserver = nil
        }
        coordinator.previewView?.close()
    }
}
