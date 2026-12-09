import AppKit
import OdockuCore
import OdockuDesign
import OdockuSystem

/// Stacks: clicking a folder item (Downloads, Documents, Applications) opens its contents beside the ring.
extension RingPanelController {
    /// Esc or a click on the scrim: closes an open stack first, otherwise the ring.
    func cancel() {
        if stacks.isOpen { stacks.close() } else { hide() }
    }

    /// Hover changed: the pointer moving onto an app (window previews) closes the stack.
    func hoveredChanged(_ id: String?) {
        if stacks.isOpen, let id, case .app? = model.model.item(id: id) { stacks.close() }
        preview.hoverChanged(id)
    }

    func toggleStack(for inner: InnerItem, folder: URL) {
        guard let slot = stackSlot(for: inner.id) else { return }
        preview.reset()
        stacks.toggle(item: inner, folder: folder, slot: slot, platterRadius: model.geometry.platterRadius)
    }

    func openStackEntry(_ url: URL) {
        hide()
        NSWorkspace.shared.open(url)
    }

    func openStackFolder() {
        guard let folder = stacks.target?.folder else { return }
        openStackEntry(folder)
    }

    /// The list view: a stock menu popped beside the item. The ring stays open if nothing is chosen.
    func presentStackList(_ request: StackController.ListRequest) {
        guard isOpen, let content = panel?.contentView else { return }
        let handler = StackListMenu { [weak self] url in self?.openStackEntry(url) }
        stackMenu = handler
        handler.menu(folder: request.folder, entries: request.entries).popUp(positioning: nil, at: request.point, in: content)
        stackMenu = nil
    }

    /// The item's centre in overlay coordinates and half its (popped) size.
    private func stackSlot(for id: String) -> (centre: CGPoint, halfExtent: Double)? {
        let g = model.geometry
        let origin = stacks.ringCenter
        func centre(_ placement: RingPlacement, radius: Double, lift: Double = 0) -> CGPoint {
            let point = RingLayout.point(for: placement, radius: radius, center: g.center)
            let v = placement.unitVector
            return CGPoint(x: origin.x + point.x - g.center.x + v.x * lift, y: origin.y + point.y - g.center.y + v.y * lift)
        }
        if let placement = model.placements.first(where: { $0.entry == .item(id: id) }) {
            let lift = g.slotSize * (GlassTokens.Ring.popScale - 1) / 2 + GlassTokens.Ring.popLift
            return (centre(placement, radius: g.trackRadius, lift: lift), g.slotSize * GlassTokens.Ring.popScale / 2)
        }
        if let placement = model.innerPlacements.first(where: { $0.entry == .item(id: id) }) {
            return (centre(placement, radius: g.innerItemRadius), g.innerItemDiameter * GlassTokens.Ring.hoverScale / 2)
        }
        return nil
    }
}
