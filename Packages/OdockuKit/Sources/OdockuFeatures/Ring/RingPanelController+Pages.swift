import AppKit
import OdockuCore
import OdockuDesign
import SwiftUI

/// Ring full: the largest ring that fits the screen, and the scroll wheel changing pages.
extension RingPanelController {
    /// Sets the model's biggest allowed platter before it lays out: half the usable height less a margin.
    func prepareRingFull(usable: CGRect) {
        var limit = max(0, usable.height / 2 - GlassTokens.Ring.fullScreenMargin)
        // Dev hook: `defaults write app.odocku.Odocku OdockuDebugMaxRingRadius 200` shrinks the limit so
        // "ring full" can be seen without a huge Dock. Absent (0) in normal use.
        let debug = UserDefaults.standard.double(forKey: "OdockuDebugMaxRingRadius")
        if debug > 0 { limit = min(limit, debug) }
        model.maxPlatterRadius = limit
        model.resetPage()
        pageScroll = RingPageScroll()
    }

    /// Scroll wheel / trackpad: one page per gesture. Consumed only while there are pages.
    func handleScroll(_ event: NSEvent) -> Bool {
        guard isOpen, model.hasPages else { return false }
        let phase: RingPageScroll.Phase =
            if !event.momentumPhase.isEmpty {
                .momentum
            } else if event.phase.contains(.began) || event.phase.contains(.mayBegin) {
                .began
            } else if event.phase.contains(.ended) || event.phase.contains(.cancelled) {
                .ended
            } else if !event.phase.isEmpty {
                .changed
            } else {
                .discrete
            }
        let step = pageScroll.feed(
            deltaY: event.scrollingDeltaY, phase: phase, threshold: GlassTokens.Ring.pageScrollThreshold)
        if step != 0 {
            stacks.close()
            withAnimation(GlassTokens.Ring.pageFade) { model.setPage(model.page + step) }
        }
        return true
    }
}
