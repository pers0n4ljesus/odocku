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

    /// Handles stack keyboard shortcuts: Esc (Quick Look), Spacebar, arrows, Return, `⌘C`, `⌘V`, `⌥⌘V`, `⌘⌫`.
    func handleStackKey(_ event: NSEvent) -> Bool {
        if event.keyCode == 53, stacks.isQuickLookOpen {
            stacks.closeQuickLook()
            model.clearDeferredHover()
            return true
        }
        if let target = stacks.target, !target.permissionDenied {
            let flags = event.modifierFlags.intersection([.command, .option, .control, .shift])
            let chars = event.charactersIgnoringModifiers?.lowercased()
            if flags == .command, chars == "c" {
                guard let url = stacks.activeEntryURL else { return false }
                if !event.isARepeat { copyStackEntry(url) }
                return true
            }
            if flags == .command, chars == "v" {
                if !event.isARepeat { pasteClipboard(into: target.folder, operation: .copy) }
                return true
            }
            if flags == [.command, .option], chars == "v" {
                if !event.isARepeat { pasteClipboard(into: target.folder, operation: .move) }
                return true
            }
            if flags == .command, event.keyCode == 51 || event.charactersIgnoringModifiers == "\u{7F}" {
                guard let url = stacks.activeEntryURL else { return false }
                if !event.isARepeat { trashStackEntry(url) }
                return true
            }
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

    var stackActions: StackActions {
        StackActions(
            onOpen: { [weak self] url in self?.openStackEntry(url) },
            onOpenFolder: { [weak self] in self?.openStackFolder() },
            onOpenPrivacySettings: { [weak self] in self?.openFilesAndFoldersPrivacy() },
            onQuickLook: { [weak self] entry in self?.stacks.openQuickLook(for: entry) },
            onShowInFinder: { [weak self] url in self?.showStackEntryInFinder(url) },
            onCopy: { [weak self] url in self?.copyStackEntry(url) },
            onPasteInto: { [weak self] folder, operation in
                self?.pasteClipboard(into: folder, operation: operation)
            },
            onDropInto: { [weak self] urls, destination in self?.handleFolderDrop(urls, to: destination) ?? false },
            onTrash: { [weak self] url in self?.trashStackEntry(url) },
            onHoverEntry: { [weak self] url in self?.stacks.hoveredEntryURL = url },
            onFileDragBegan: { [weak self] in self?.dim.ignoresMouseEvents = true },
            onFileDragEnded: { [weak self] operation in self?.finishStackFileDrag(operation) }
        )
    }

    func openStackEntry(_ url: URL) {
        hide()
        NSWorkspace.shared.open(url)
    }

    func showStackEntryInFinder(_ url: URL) {
        hide()
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }

    func openStackFolder() {
        guard let folder = stacks.target?.folder else { return }
        openStackEntry(folder)
    }

    func openFilesAndFoldersPrivacy() {
        hide()
        NSWorkspace.shared.open(FolderReadResult.privacySettingsURL)
    }

    func finishStackFileDrag(_ operation: NSDragOperation) {
        dim.ignoresMouseEvents = false
        guard !operation.isEmpty else { return }
        if operation.contains(.move) || operation.contains(.delete) {
            stacks.reloadCurrent()
            refreshBinCount()
        }
    }

    func handleFolderDrop(_ urls: [URL], to destination: URL) -> Bool {
        let fileURLs = urls.filter(\.isFileURL)
        guard !fileURLs.isEmpty else { return false }
        let optionPressed = NSEvent.modifierFlags.contains(.option)
        let previewOp: FileTransferOperation = optionPressed ? .copy : .move
        guard
            fileURLs.contains(where: {
                FileTransferPlan.canTransfer(source: $0, into: destination, operation: previewOp)
            })
        else { return false }
        Task { [weak self, fileTransfer] in
            let outcome = await fileTransfer.transfer(
                fileURLs, to: destination, explicitOperation: nil, optionPressed: optionPressed)
            guard let self else { return }
            if outcome.succeeded > 0 {
                self.stacks.reloadCurrent()
                self.refreshBinCount()
            }
            if outcome.failed > 0 {
                NSSound.beep()
            }
        }
        return true
    }

    func copyStackEntry(_ url: URL) {
        FileClipboard.copy([url])
        stacks.refreshClipboardStatus()
    }

    func pasteClipboard(into destination: URL, operation: FileTransferOperation) {
        let urls = FileClipboard.fileURLs()
        guard !urls.isEmpty else {
            NSSound.beep()
            return
        }
        Task { [weak self, fileTransfer] in
            let outcome = await fileTransfer.transfer(
                urls, to: destination, explicitOperation: operation, optionPressed: false)
            guard let self else { return }
            if outcome.succeeded > 0 {
                self.stacks.reloadCurrent()
                self.refreshBinCount()
            }
            if outcome.failed > 0 {
                NSSound.beep()
            }
        }
    }

    func trashStackEntry(_ url: URL) {
        Task { [weak self, fileTransfer] in
            let outcome = await fileTransfer.moveToTrash([url])
            guard let self else { return }
            if outcome.succeeded > 0 {
                self.stacks.reloadCurrent()
                self.refreshBinCount()
            }
            if outcome.failed > 0 {
                NSSound.beep()
            }
        }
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
