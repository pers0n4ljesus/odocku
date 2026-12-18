import AppKit
import OdockuDesign

/// The ring panel itself and its window-level fade.
extension RingPanelController {
    /// Window-level fade. Unlike a SwiftUI opacity, it keeps the glass sampling the desktop.
    func fade(
        _ panels: [NSPanel], to alpha: CGFloat, duration: Double = GlassTokens.Motion.fadeDuration,
        then done: @escaping @MainActor @Sendable () -> Void
    ) {
        NSAnimationContext.runAnimationGroup { context in
            context.duration = duration
            for panel in panels { panel.animator().alphaValue = alpha }
        } completionHandler: {
            MainActor.assumeIsolated { done() }
        }
    }

    func makePanel() -> RingPanel {
        let panel = RingPanel(
            contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        panel.isOpaque = false
        panel.acceptsMouseMovedEvents = true
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .popUpMenu
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.onCancel = { [weak self] in self?.hide() }
        panel.onEscape = { [weak self] in self?.cancel() }
        panel.onKeyDown = { [weak self] event in self?.handleKey(event) ?? false }
        panel.onMouseMoved = { [weak self] point in self?.pointerMoved(toWindowPoint: point) }
        panel.onScroll = { [weak self] event in self?.handleScroll(event) ?? false }
        panel.onSecondaryClick = { [weak self] event in self?.handleSecondaryClick(event) ?? false }
        panel.onOtherMouseDown = { [weak self] event in self?.handleOtherMouseDown(event) ?? false }
        return panel
    }
}
