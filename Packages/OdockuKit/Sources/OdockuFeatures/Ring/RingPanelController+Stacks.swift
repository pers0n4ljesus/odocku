import AppKit
import OdockuCore
import OdockuDesign
import OdockuSystem

/// Stacks: clicking a folder item (Downloads, Documents, Applications) opens its contents beside the ring.
extension RingPanelController {
    /// Esc or a click on empty space: closes Quick Look first, then an open stack, otherwise the ring.
    func cancel() {
        if stacks.isQuickLookOpen {
            stacks.closeQuickLook()
            model.clearDeferredHover()
        } else if stacks.isOpen {
            stacks.close()
        } else {
            hide()
        }
    }

    /// Handles stack Quick Look keys: Esc (while Quick Look is open), Spacebar, arrow navigation, and Return.
    func handleStackKey(_ event: NSEvent) -> Bool {
        if event.keyCode == 53, stacks.isQuickLookOpen {
            stacks.closeQuickLook()
            model.clearDeferredHover()
            return true
        }
        if event.charactersIgnoringModifiers == " ",
            event.modifierFlags.intersection([.command, .control, .option]).isEmpty
        {
            if event.isARepeat { return stacks.isOpen }
            let wasOpen = stacks.isQuickLookOpen
            if stacks.toggleQuickLook() {
                if wasOpen, !stacks.isQuickLookOpen { model.clearDeferredHover() }
                return true
            }
        }
        switch event.specialKey {
        case .leftArrow?: return stacks.moveQuickLook(.left)
        case .rightArrow?: return stacks.moveQuickLook(.right)
        case .upArrow?: return stacks.moveQuickLook(.up)
        case .downArrow?: return stacks.moveQuickLook(.down)
        case .carriageReturn?, .enter?:
            guard let url = stacks.openQuickLookEntry() else { return false }
            openStackEntry(url)
            return true
        default: return false
        }
    }

    /// Hover changed: the pointer settling on an app (window previews) closes the stack.
    func hoveredChanged(_ id: String?) {
        guard !stacks.isQuickLookOpen else { return }
        if stacks.isOpen, let id, case .app? = model.model.item(id: id) { stacks.close() }
        preview.hoverChanged(id)
    }

    func toggleStack(for inner: InnerItem, folder: URL) {
        guard let slot = stackSlot(for: inner.id) else { return }
        preview.reset()
        stacks.toggle(
            item: inner, folder: folder, extraFolders: inner.extraStackFolders(), slot: slot,
            platterRadius: model.geometry.platterRadius)
    }

    func openStackEntry(_ url: URL) {
        hide()
        NSWorkspace.shared.open(url)
    }

    func openStackFolder() {
        guard let folder = stacks.target?.folder else { return }
        openStackEntry(folder)
    }

    func openFilesAndFoldersPrivacy() {
        hide()
        NSWorkspace.shared.open(FolderReadResult.privacySettingsURL)
    }

    /// The list view: a stock menu popped beside the item. The ring stays open if nothing is chosen.
    func presentStackList(_ request: StackController.ListRequest) {
        guard isOpen, let content = panel?.contentView else { return }
        let handler = StackListMenu { [weak self] url in self?.openStackEntry(url) }
        stackMenu = handler
        handler.menu(
            folder: request.folder, entries: request.entries, permissionDenied: request.permissionDenied,
            onOpenPrivacySettings: { [weak self] in self?.openFilesAndFoldersPrivacy() }
        )
        .popUp(positioning: nil, at: viewPoint(fromOverlay: request.point), in: content)
        stackMenu = nil
    }

    /// The item's centre in overlay coordinates and half its (popped) size.
    func stackSlot(for id: String) -> (centre: CGPoint, halfExtent: Double)? {
        let g = model.geometry
        let origin = stacks.ringCenter
        func centre(_ placement: RingPlacement, radius: Double, lift: Double = 0) -> CGPoint {
            let point = RingLayout.point(for: placement, radius: radius, center: g.center)
            let v = placement.unitVector
            return CGPoint(
                x: origin.x + point.x - g.center.x + v.x * lift, y: origin.y + point.y - g.center.y + v.y * lift)
        }
        if let slot = model.outerSlot(id: id) {
            let lift = model.popLift
            return (centre(slot.placement, radius: slot.radius, lift: lift), g.slotSize * model.popScale / 2)
        }
        if let placement = model.innerPlacements.first(where: { $0.entry == .item(id: id) }) {
            return (centre(placement, radius: g.innerItemRadius), g.innerItemDiameter * GlassTokens.Ring.hoverScale / 2)
        }
        return nil
    }
}

/// Menu aim: while a stack is open, a pointer heading toward it doesn't take the ring's hover on the way.
extension RingPanelController {
    /// `point` is in window coordinates (y up); the overlay and stack placement are y down from the screen's top-left.
    func pointerMoved(toWindowPoint point: NSPoint) {
        guard panel != nil else { return }
        let local = overlayPoint(fromWindow: point)
        let frame = stacks.target.map {
            CGRect(x: $0.placement.x, y: $0.placement.y, width: $0.placement.width, height: $0.placement.height)
        }
        aim.move(to: local, panel: frame)
    }

    /// True when hovering `id` should wait: Quick Look is open, or the pointer is heading into the open stack.
    func shouldDeferHover(of id: String) -> Bool {
        if stacks.isQuickLookOpen { return true }
        guard let target = stacks.target, id != target.item.id else { return false }
        return aim.isAiming
    }
}
