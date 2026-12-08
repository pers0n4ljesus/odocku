import AppKit
import OdockuCore
import OdockuDesign
import OdockuSystem
import SwiftUI
import os

/// Borderless panel that can take key focus (for Esc / type-to-search) without activating Odocku.
final class RingPanel: NSPanel {
    var onCancel: (() -> Void)?
    var onResignKey: (() -> Void)?

    override var canBecomeKey: Bool { true }
    override func cancelOperation(_ sender: Any?) { onCancel?() }
    override func resignKey() {
        super.resignKey()
        onResignKey?()
    }
}

/// Owns the single, reused ring panel (created on first use, then only ordered in/out).
@MainActor
public final class RingPanelController {
    private var panel: RingPanel?
    private let model = RingViewModel()
    private let log = Logger(subsystem: "app.odocku", category: "ring")
    /// Logical state: false as soon as closing starts, while the panel is still fading out.
    private var isOpen = false
    /// Bumped on every show/hide so a stale close completion never orders out a reopened ring.
    private var generation = 0

    private let launcher: any AppLauncher
    private let defaults: UserDefaults
    /// Set when the ring stays open after launching an app, so the resulting focus loss doesn't dismiss it.
    private var keepOpenOnNextResign = false

    public init(launcher: any AppLauncher = LiveAppLauncher(), defaults: UserDefaults = .standard) {
        self.launcher = launcher
        self.defaults = defaults
    }

    public var isVisible: Bool { isOpen }

    public func toggle() { isVisible ? hide() : show() }

    public func show() {
        let mouse = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where: { $0.frame.contains(mouse) }) ?? NSScreen.main else { return }
        model.reload()
        model.hoveredID = nil
        let reduceMotion = RingMotion.reduceMotion
        // Normal: RingOverlayView animates it in on appear. Reduce Motion: start presented, fade the window.
        model.isPresented = reduceMotion
        isOpen = true
        keepOpenOnNextResign = false
        generation &+= 1

        let panel = self.panel ?? makePanel()
        self.panel = panel
        panel.setFrame(screen.frame, display: false)

        // Clamp so the whole ring stays on screen; convert to the panel's y-down SwiftUI space.
        let half = model.geometry.platterRadius
        let frame = screen.frame
        let x = min(max(mouse.x, frame.minX + half), frame.maxX - half) - frame.minX
        let y = frame.maxY - min(max(mouse.y, frame.minY + half), frame.maxY - half)

        panel.contentView = NSHostingView(
            rootView: RingOverlayView(
                model: model,
                ringCenter: CGPoint(x: x, y: y),
                pointer: CGPoint(x: mouse.x - frame.minX, y: frame.maxY - mouse.y),
                onOpen: { [weak self] app in self?.open(app) },
                onDismiss: { [weak self] in self?.hide() }))
        panel.ignoresMouseEvents = false
        panel.alphaValue = reduceMotion ? 0 : 1
        panel.makeKeyAndOrderFront(nil)
        if reduceMotion { fade(panel, to: 1) {} }
        log.info("Ring shown with \(self.model.appCount) apps")
    }

    public func hide() {
        guard isOpen, let panel else { return }
        isOpen = false
        keepOpenOnNextResign = false
        generation &+= 1
        let token = generation
        panel.ignoresMouseEvents = true  // clicks during the close animation go to what's underneath
        model.hoveredID = nil
        if RingMotion.reduceMotion {
            fade(panel, to: 0) { [weak self] in self?.finishHide(token) }
        } else {
            withAnimation(RingMotion.close) {
                model.isPresented = false
            } completion: { [weak self] in
                self?.finishHide(token)
            }
        }
    }

    private func open(_ app: AppItem) {
        if defaults.value(.closeAfterOpeningApp) {
            hide()
        } else {
            keepOpenOnNextResign = true
        }
        launcher.open(app)
    }

    private func handleResignKey() {
        guard keepOpenOnNextResign else { return hide() }
        keepOpenOnNextResign = false
        // Next turn of the run loop: re-taking key from inside resignKey would fight the ongoing focus change.
        Task { @MainActor [weak self] in
            guard let self, self.isOpen else { return }
            self.panel?.makeKey()
        }
    }

    private func finishHide(_ token: Int) {
        guard generation == token, let panel else { return }  // reopened meanwhile
        panel.orderOut(nil)
        panel.contentView = nil  // release the SwiftUI tree + icons while closed
        panel.alphaValue = 1
        log.info("Ring hidden")
    }

    /// Window-level fade (Reduce Motion). Unlike a SwiftUI opacity, it keeps the glass sampling the desktop.
    private func fade(_ panel: NSPanel, to alpha: CGFloat, then done: @escaping @MainActor @Sendable () -> Void) {
        NSAnimationContext.runAnimationGroup { context in
            context.duration = GlassTokens.Motion.fadeDuration
            panel.animator().alphaValue = alpha
        } completionHandler: {
            MainActor.assumeIsolated { done() }
        }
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
        panel.onResignKey = { [weak self] in self?.handleResignKey() }
        return panel
    }
}
