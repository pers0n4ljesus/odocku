import AppKit
import OdockuCore
import OdockuDesign

/// Window-level fades for the ring, its dim and its hints, per General › Ring appearance and Reduce Motion.
/// Window alpha is animated by the window server: unlike a SwiftUI opacity it keeps the glass sampling the
/// desktop, and unlike resizing glass it costs no GPU memory.
extension RingPanelController {
    /// The ring's own panel fades (instead of only the SwiftUI swirl) with Reduce Motion, or when the glass
    /// stays full size (Glass animation › Fade).
    func windowFades(reduceMotion: Bool) -> Bool {
        reduceMotion || appearance.platterFades
    }

    func fadeIn(_ panel: NSPanel, reduceMotion: Bool) {
        var panels: [NSPanel] = []
        if windowFades(reduceMotion: reduceMotion) { panels.append(panel) }
        if appearance.dimsDesktop { panels.append(dim) }
        if reduceMotion, let hintPanel = hint.panel { panels.append(hintPanel) }
        guard !panels.isEmpty else { return }
        fade(panels, to: 1, duration: reduceMotion ? GlassTokens.Motion.fadeDuration : GlassTokens.Motion.openDuration) {}
    }

    /// With Reduce Motion everything fades and `done` runs after; otherwise the SwiftUI close animation leads.
    func fadeOut(_ panel: NSPanel, reduceMotion: Bool, then done: @escaping @MainActor @Sendable () -> Void) {
        var panels: [NSPanel] = []
        if windowFades(reduceMotion: reduceMotion) { panels.append(panel) }
        if dim.isVisible { panels.append(dim) }
        if reduceMotion, let hintPanel = hint.panel { panels.append(hintPanel) }
        fade(panels, to: 0, duration: reduceMotion ? GlassTokens.Motion.fadeDuration : GlassTokens.Motion.closeDuration) {
            done()
        }
    }
}
