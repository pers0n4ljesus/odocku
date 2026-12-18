import AppKit
import OdockuCore
import OdockuDesign
import OdockuSystem

/// Stacks: clicking folder items (Downloads, Documents, Applications, custom folders) opens their contents
/// beside the ring, supporting multiple simultaneously open folders for side-by-side browsing and drag-and-drop.
extension RingPanelController {
    /// Esc or a click on empty space: closes Quick Look first, then the topmost open stack, otherwise the ring.
    func cancel() {
        if stacks.isQuickLookOpen {
            stacks.closeQuickLook()
            model.clearDeferredHover()
        } else if stacks.isOpen {
            stacks.closeTop()
        } else {
            hide()
        }
    }

    /// Handles mouse Back/Forward buttons (buttons 3 and 4) inside an open folder stack.
    func handleOtherMouseDown(_ event: NSEvent) -> Bool {
        guard stacks.isOpen else { return false }
        let local = overlayPoint(fromWindow: event.locationInWindow)
        guard let target = stacks.targets.last(where: { StackController.area(of: $0).contains(local) }) else {
            return false
        }
        stacks.activeTargetID = target.id
        switch event.buttonNumber {
        case 3:
            stacks.goBack(in: target.id)
            return true
        case 4:
            stacks.goForward(in: target.id)
            return true
        default:
            return false
        }
    }

    /// Handles stack keyboard shortcuts on the active open stack: Esc (Quick Look), Back/Forward/Up/Down
    /// (`⌘[`/`⌘]`/`⌘↑`/`⌘↓`/⌫), thumbnail zoom (`⌘+`/`⌘-`/`⌘0`), `⇧⌘N` (New Folder), Spacebar, arrows, Return,
    /// `⌘C`, `⌘V`, `⌥⌘V`, `⌘⌫`.
    func handleStackKey(_ event: NSEvent) -> Bool {
        if event.keyCode == 53, stacks.isQuickLookOpen {
            stacks.closeQuickLook()
            model.clearDeferredHover()
            return true
        }
        if let target = stacks.activeTarget {
            let flags = event.modifierFlags.intersection([.command, .option, .control, .shift])
            let chars = event.charactersIgnoringModifiers?.lowercased()
            let keyCode = UInt32(event.keyCode)
            let comboMods = Self.comboModifiers(from: flags)
            if StackExplorerShortcuts.matches(.back, keyCode: keyCode, modifiers: comboMods)
                || (flags == .command && chars == "[")
                || (flags.isEmpty && event.keyCode == 51 && !stacks.isQuickLookOpen)
            {
                guard target.navigation.canGoBack else { return false }
                if !event.isARepeat { stacks.goBack(in: target.id) }
                return true
            }
            if StackExplorerShortcuts.matches(.forward, keyCode: keyCode, modifiers: comboMods)
                || (flags == .command && chars == "]")
            {
                guard target.navigation.canGoForward else { return false }
                if !event.isARepeat { stacks.goForward(in: target.id) }
                return true
            }
            if flags == .command, event.specialKey == .upArrow {
                guard target.navigation.canGoUp else { return false }
                if !event.isARepeat { stacks.goUp(in: target.id) }
                return true
            }
            if flags == .command, event.specialKey == .downArrow {
                guard let url = stacks.activeEntryURL,
                    let entry = target.entries.first(where: { $0.url == url })
                else { return false }
                if !event.isARepeat {
                    if entry.isDirectory {
                        stacks.navigateInto(url, in: target.id)
                    } else {
                        openStackEntry(url)
                    }
                }
                return true
            }
            let isZoomIn =
                StackExplorerShortcuts.matches(.zoomIn, keyCode: keyCode, modifiers: comboMods)
                || (flags == .command && (chars == "=" || chars == "+"))
                || (flags == [.command, .shift] && chars == "+")
            let isZoomOut =
                StackExplorerShortcuts.matches(.zoomOut, keyCode: keyCode, modifiers: comboMods)
                || (flags == .command && (chars == "-" || chars == "_"))
            let isZoomReset = flags == .command && chars == "0"
            if isZoomIn {
                if stacks.isQuickLookOpen {
                    stacks.adjustQuickLookZoom(by: StackQuickLookLayout.zoomStep)
                } else {
                    stacks.adjustThumbnailSize(by: StackExplorerShortcuts.iconSizeStep)
                }
                return true
            }
            if isZoomOut {
                if stacks.isQuickLookOpen {
                    stacks.adjustQuickLookZoom(by: -StackQuickLookLayout.zoomStep)
                } else {
                    stacks.adjustThumbnailSize(by: -StackExplorerShortcuts.iconSizeStep)
                }
                return true
            }
            if isZoomReset {
                if stacks.isQuickLookOpen {
                    stacks.resetQuickLookZoom()
                } else {
                    stacks.resetThumbnailSize()
                }
                return true
            }
            if !target.permissionDenied {
                if flags == [.command, .shift], chars == "n" {
                    if !event.isARepeat { createNewFolder(in: target.folder) }
                    return true
                }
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

    private static func comboModifiers(from flags: NSEvent.ModifierFlags) -> KeyCombo.Modifiers {
        var m: KeyCombo.Modifiers = []
        if flags.contains(.command) { m.insert(.command) }
        if flags.contains(.option) { m.insert(.option) }
        if flags.contains(.control) { m.insert(.control) }
        if flags.contains(.shift) { m.insert(.shift) }
        return m
    }

    /// Hover changed: while stacks are open, moving across outer-ring apps never closes stacks or opens previews.
    func hoveredChanged(_ id: String?) {
        guard !stacks.isQuickLookOpen, !stacks.isOpen else { return }
        preview.hoverChanged(id)
    }

    func toggleStack(for inner: InnerItem, folder: URL) {
        guard let slot = stackSlot(for: inner.id) else { return }
        preview.reset()
        stacks.toggle(
            item: inner, folder: folder, extraFolders: inner.extraStackFolders(), slot: slot,
            platterRadius: model.geometry.platterRadius)
    }

    func stackActions(for targetID: String) -> StackActions {
        let activate: @MainActor () -> Void = { [weak self] in self?.stacks.activeTargetID = targetID }
        return StackActions(
            onActivate: activate,
            onOpen: { [weak self] url in self?.openStackEntry(url) },
            onNavigate: { [weak self] folder in
                activate()
                self?.stacks.navigateInto(folder, in: targetID)
            },
            onGoBack: { [weak self] in
                activate()
                self?.stacks.goBack(in: targetID)
            },
            onGoForward: { [weak self] in
                activate()
                self?.stacks.goForward(in: targetID)
            },
            onJumpBreadcrumb: { [weak self] folder in
                activate()
                self?.stacks.jump(to: folder, in: targetID)
            },
            onCreateFolder: { [weak self] folder in
                activate()
                self?.createNewFolder(in: folder)
            },
            onCloseStack: { [weak self] in
                self?.stacks.close(id: targetID)
                self?.model.clearDeferredHover()
            },
            onOpenFolder: { [weak self] in
                activate()
                self?.openStackFolder(in: targetID)
            },
            onOpenPrivacySettings: { [weak self] in self?.openFilesAndFoldersPrivacy() },
            onQuickLook: { [weak self] entry in
                activate()
                self?.stacks.openQuickLook(for: entry, in: targetID)
            },
            onShowInFinder: { [weak self] url in self?.showStackEntryInFinder(url) },
            onCopy: { [weak self] url in
                activate()
                self?.copyStackEntry(url)
            },
            onPasteInto: { [weak self] folder, operation in
                activate()
                self?.pasteClipboard(into: folder, operation: operation)
            },
            onDropInto: { [weak self] urls, destination in
                activate()
                return self?.handleFolderDrop(urls, to: destination) ?? false
            },
            onTrash: { [weak self] url in
                activate()
                self?.trashStackEntry(url)
            },
            onHoverEntry: { [weak self] url in
                guard let self else { return }
                if let url {
                    self.stacks.activeTargetID = targetID
                    self.stacks.hoveredEntryURL = url
                } else if self.stacks.activeTargetID == targetID {
                    self.stacks.hoveredEntryURL = nil
                }
            },
            onFileDragBegan: { [weak self] in
                activate()
                self?.dim.ignoresMouseEvents = true
            },
            onFileDragEnded: { [weak self] operation in self?.finishStackFileDrag(operation) },
            onResizeStack: { [weak self] size in
                activate()
                self?.stacks.resizeStack(id: targetID, size: size)
            }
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

    func openStackFolder(in targetID: String) {
        guard let folder = stacks.target(for: targetID)?.folder else { return }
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

/// Menu aim: while stacks are open, a pointer heading toward them doesn't take the ring's hover on the way.
extension RingPanelController {
    /// `point` is in window coordinates (y up); the overlay and stack placement are y down from the screen's top-left.
    func pointerMoved(toWindowPoint point: NSPoint) {
        guard panel != nil else { return }
        let local = overlayPoint(fromWindow: point)
        var panels = stacks.targets.map { StackController.area(of: $0) }
        if let ql = stacks.quickLookPlacement {
            panels.append(CGRect(x: ql.x, y: ql.y, width: ql.width, height: ql.height))
        }
        aim.move(to: local, panels: panels)
    }

    /// True when hovering `id` should wait: Quick Look is open, or the pointer is heading into an open stack.
    func shouldDeferHover(of id: String) -> Bool {
        if stacks.isQuickLookOpen { return true }
        guard stacks.isOpen, !stacks.openItemIDs.contains(id) else { return false }
        return aim.isAiming
    }
}
