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

    /// The open fan has more entries than fit: the wheel moves through them, one entry per notch or ~14 pt of trackpad.
    private func scrollFan(_ event: NSEvent, targetID: String) -> Bool {
        fanScroll += event.scrollingDeltaY
        let unit = event.hasPreciseScrollingDeltas ? GlassTokens.Stack.fanScrollUnit : 1
        let steps = Int((-fanScroll / unit).rounded(.towardZero))
        if steps != 0 {
            fanScroll += Double(steps) * unit
            stacks.scrollFan(id: targetID, by: steps)
        }
        return true
    }

    /// Scroll wheel / trackpad: passes through to Quick Look and Grid stacks, scrolls open Fans, or turns ring pages.
    func handleScroll(_ event: NSEvent) -> Bool {
        guard isOpen else { return false }
        let local = overlayPoint(fromWindow: event.locationInWindow)
        if let ql = stacks.quickLookPlacement,
            CGRect(x: ql.x, y: ql.y, width: ql.width, height: ql.height).contains(local)
        {
            return false
        }
        for target in stacks.targets.reversed() {
            let panel = CGRect(
                x: target.placement.x, y: target.placement.y,
                width: target.placement.width, height: target.placement.height)
            if target.style == .grid, panel.contains(local) {
                stacks.activeTargetID = target.id
                return false
            }
            if target.canScroll, StackController.area(of: target).contains(local) {
                return scrollFan(event, targetID: target.id)
            }
        }
        guard !stacks.isOpen, model.hasPages else { return false }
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
