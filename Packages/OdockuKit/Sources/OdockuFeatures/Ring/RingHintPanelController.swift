import AppKit
import OdockuDesign
import SwiftUI

/// The key-hint pill's own small panel at the bottom of the screen. It used to live in the full-screen ring
/// panel; with a ring-sized panel it needs one of its own (a 640×118 pt surface instead of the whole screen).
/// Click-through, never key. The pill slides with `model.isPresented`, in step with the ring.
@MainActor
final class RingHintPanelController {
    private(set) var panel: NSPanel?
    private let model: RingViewModel
    private typealias H = GlassTokens.Hint

    init(model: RingViewModel) {
        self.model = model
    }

    /// Shows the hint centred at the bottom of `screenFrame` (global, y up).
    func show(on screenFrame: CGRect, alpha: CGFloat) {
        let panel = self.panel ?? makePanel()
        self.panel = panel
        let height = H.height + H.bottomMargin + GlassTokens.Ring.canvasPadding
        panel.setFrame(
            CGRect(x: screenFrame.midX - H.panelWidth / 2, y: screenFrame.minY, width: H.panelWidth, height: height),
            display: false)
        panel.alphaValue = alpha
        panel.orderFrontRegardless()
    }

    func hide() {
        panel?.orderOut(nil)
        panel?.alphaValue = 1
    }

    private func makePanel() -> NSPanel {
        let panel = NSPanel(
            contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.ignoresMouseEvents = true
        panel.level = .popUpMenu
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        let hosting = NSHostingView(rootView: RingHintOverlay(model: model))
        hosting.sizingOptions = []
        panel.contentView = hosting
        return panel
    }
}

/// Slides the pill up from below the panel's bottom edge by animating its real position (glass is never
/// transformed).
private struct RingHintOverlay: View {
    let model: RingViewModel
    private typealias H = GlassTokens.Hint

    var body: some View {
        RingHintPill()
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .padding(.bottom, model.isPresented ? H.bottomMargin : -(H.height + H.bottomMargin))
            .ignoresSafeArea()
    }
}
