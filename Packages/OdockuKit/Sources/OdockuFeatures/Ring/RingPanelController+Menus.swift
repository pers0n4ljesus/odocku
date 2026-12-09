import AppKit
import OdockuCore
import OdockuSystem

/// Context menus (apps, Bin), the Bin's count, Empty Bin and drops onto the Bin.
extension RingPanelController {
    /// Right-/⌃-click on an app slot pops its menu and consumes the click; anything else passes through.
    func handleSecondaryClick(_ event: NSEvent) -> Bool {
        guard isOpen, let panel, let content = panel.contentView else { return false }
        let g = model.geometry
        let screenPoint = panel.convertPoint(toScreen: event.locationInWindow)
        let local = (x: g.center.x + screenPoint.x - ringCenter.x, y: g.center.y - (screenPoint.y - ringCenter.y))
        guard let id = RingHitTest.itemID(at: local, geometry: g, outer: model.placements, inner: model.innerPlacements),
            let item = model.model.item(id: id)
        else { return false }
        let point = content.convert(event.locationInWindow, from: nil)
        switch item {
        case .app(let app, _): showContextMenu(for: app, at: point, in: content)
        case .bin: showBinMenu(at: point, in: content)
        case .inner: return false
        }
        return true
    }

    func showBinMenu(at point: NSPoint, in view: NSView) {
        model.hoveredID = RingItem.bin.id
        preview.reset()
        let handler = BinContextMenu { [weak self] action in
            switch action {
            case .open: self?.openBin()
            case .empty: self?.emptyBin()
            }
        }
        binMenu = handler
        handler.menu(canEmpty: model.binCount != 0).popUp(positioning: nil, at: point, in: view)
        binMenu = nil
    }

    func refreshBinCount() {
        let token = generation
        Task { [weak self, trash] in
            let count = await trash.itemCount()
            guard let self, self.generation == token, self.isOpen else { return }
            self.model.binCount = count
        }
    }

    func openBin() {
        hide()
        trash.openInFinder()
    }

    /// Closes the ring, confirms with a stock alert on the ring's screen, then empties via Finder.
    func emptyBin() {
        let screen = NSScreen.screens.first { $0.frame.contains(ringCenter) }
        let count = model.binCount
        hide()
        // Defer past the menu's tracking loop and the ring's close.
        Task { [trash, log] in
            guard EmptyBinAlert.confirm(count: count, on: screen) else { return }
            if await !trash.empty() {
                NSSound.beep()
                log.error("Empty Bin failed or was denied")
            }
        }
    }

    /// Volumes are ejected, everything else goes to the Bin; the ring then closes.
    /// Returns whether anything was done with the drop.
    func handleBinDrop(_ urls: [URL]) -> Bool {
        let keys: Set<URLResourceKey> = [
            .isVolumeKey, .volumeIsEjectableKey, .volumeIsRemovableKey, .volumeIsRootFileSystemKey, .volumeIsInternalKey,
        ]
        let candidates = urls.map { url -> BinDropCandidate in
            let values = try? url.resourceValues(forKeys: keys)
            let ejectable = values?.volumeIsEjectable == true || values?.volumeIsRemovable == true
            return BinDropCandidate(
                url: url, isVolume: values?.isVolume == true, isEjectable: ejectable,
                isRoot: values?.volumeIsRootFileSystem == true, isInternal: values?.volumeIsInternal == true)
        }
        let actions = BinDrop.classify(candidates)
        guard !actions.isEmpty else { return false }
        hide()
        Task { [trash, log] in
            var toTrash: [URL] = []
            for action in actions {
                switch action {
                case .eject(let url):
                    do { try await trash.unmount(url) } catch {
                        NSSound.beep()
                        log.error("Unmount failed: \(error.localizedDescription)")
                    }
                case .trash(let url): toTrash.append(url)
                }
            }
            if !toTrash.isEmpty { await trash.moveToTrash(toTrash) }
        }
        return true
    }

    func showContextMenu(for app: AppItem, at point: NSPoint, in view: NSView) {
        // Read the windows from the warmup cache before `reset()` drops it.
        let windows = app.isRunning ? AppMonitor.pid(for: app).map { preview.windows(forPID: $0) } ?? [] : []
        model.hoveredID = app.id
        preview.reset()
        let canEdit = !RingItemSource.syncEnabled()
        let entries = AppMenuModel.entries(
            for: app, isPinned: PinnedApps.isPinned(app, in: model.model.pinned), canEditPins: canEdit,
            isFrontmost: appActions.isFrontmost(app), windows: windows)
        let handler = AppContextMenu { [weak self] action in self?.perform(action, on: app) }
        contextMenu = handler
        handler.menu(for: entries, appName: app.name).popUp(positioning: nil, at: point, in: view)
        contextMenu = nil
    }

    func perform(_ action: AppContextMenu.Action, on app: AppItem) {
        switch action {
        case .keepInOdocku:
            let current = PinnedAppsStore.load() ?? model.model.pinned
            PinnedAppsStore.save(PinnedApps.toggling(app, in: current))
            model.reload()
            return
        case .focus(let window): _ = windowService.focus(window)
        case .showInFinder: appActions.showInFinder(app)
        case .open: launcher.open(app)
        case .hide: appActions.hide(app)
        case .quit: appActions.quit(app)
        case .forceQuit: appActions.forceQuit(app)
        }
        hide()
    }

}
