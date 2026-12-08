import AppKit
import OdockuCore
import OdockuDesign
import OdockuSystem
import SwiftUI
import os

/// Borderless panel that can take key focus (for Esc / type-to-search) without activating Odocku.
final class RingPanel: NSPanel {
    var onCancel: (() -> Void)?

    override var canBecomeKey: Bool { true }
    override func cancelOperation(_ sender: Any?) { onCancel?() }
    override func resignKey() {
        super.resignKey()
        onCancel?()
    }
}

/// Owns the single, reused ring panel (created on first use, then only ordered in/out).
@MainActor
public final class RingPanelController {
    private var panel: RingPanel?
    private let model = RingViewModel()
    private let log = Logger(subsystem: "app.odocku", category: "ring")

    public init() {}

    public var isVisible: Bool { panel?.isVisible ?? false }

    public func toggle() { isVisible ? hide() : show() }

    public func show() {
        let mouse = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where: { $0.frame.contains(mouse) }) ?? NSScreen.main else { return }
        model.reload()
        model.hoveredID = nil

        let panel = self.panel ?? makePanel()
        self.panel = panel
        panel.setFrame(screen.frame, display: false)

        // Clamp so the whole ring stays on screen; convert to the panel's y-down SwiftUI space.
        let half = GlassTokens.Ring.diameter / 2
        let frame = screen.frame
        let x = min(max(mouse.x, frame.minX + half), frame.maxX - half) - frame.minX
        let y = frame.maxY - min(max(mouse.y, frame.minY + half), frame.maxY - half)

        panel.contentView = NSHostingView(
            rootView: RingOverlayView(
                model: model,
                ringCenter: CGPoint(x: x, y: y),
                onOpen: { [weak self] app in
                    AppMonitor.open(app)
                    self?.hide()
                },
                onDismiss: { [weak self] in self?.hide() }))
        panel.makeKeyAndOrderFront(nil)
        log.info("Ring shown with \(self.model.apps.count) apps")
    }

    public func hide() {
        guard let panel, panel.isVisible else { return }
        panel.orderOut(nil)
        log.info("Ring hidden")
        panel.contentView = nil  // release the SwiftUI tree + icons while closed
    }

    private func makePanel() -> RingPanel {
        let panel = RingPanel(
            contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .popUpMenu
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.onCancel = { [weak self] in self?.hide() }
        return panel
    }
}
