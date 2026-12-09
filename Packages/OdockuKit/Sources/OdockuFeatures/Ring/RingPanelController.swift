import AppKit
import OdockuCore
import OdockuDesign
import OdockuSystem
import SwiftUI
import os

/// Borderless panel that can take key focus (for Esc and preview navigation) without activating Odocku.
final class RingPanel: NSPanel {
    var onCancel: (() -> Void)?
    /// Sees every key press first; return true to consume it (preview navigation).
    var onKeyDown: ((NSEvent) -> Bool)?
    /// Sees secondary clicks (right-click, ⌃-click) first; return true to consume them (app context menu).
    var onSecondaryClick: ((NSEvent) -> Bool)?

    override func sendEvent(_ event: NSEvent) {
        let isSecondary = event.type == .rightMouseDown
            || (event.type == .leftMouseDown && event.modifierFlags.contains(.control))
        if isSecondary, onSecondaryClick?(event) == true { return }
        if event.type == .keyDown, onKeyDown?(event) == true { return }
        super.sendEvent(event)
    }

    override var canBecomeKey: Bool { true }
    override func cancelOperation(_ sender: Any?) { onCancel?() }
    override func resignKey() {
        super.resignKey()
        onCancel?()
    }
}

/// Owns the single, reused ring panel (created on first use, then only ordered in/out).
@MainActor
public final class RingPanelController {
    private var panel: RingPanel?
    /// Thumbnail session of the current (or next) opening; bumped each time the ring finishes hiding.
    public private(set) var thumbnailSession = 0
    /// Called once the ring has finished hiding, with the session that just ended.
    var onHidden: (@MainActor (_ endedSession: Int) -> Void)?
    private let model = RingViewModel()
    private let log = Logger(subsystem: "app.odocku", category: "ring")
    /// Logical state: false as soon as closing starts, while the panel is still fading out.
    private var isOpen = false
    /// Bumped on every show/hide so a stale close completion never orders out a reopened ring.
    private var generation = 0
    /// The ring's centre in global screen coordinates (y-up), set on show.
    private var ringCenter: NSPoint = .zero

    private let launcher: any AppLauncher
    private let windowService: any WindowService
    private let preview: PreviewController
    private let appActions: any AppActions
    /// Retained while its menu is up (NSMenu items only hold it weakly).
    private var contextMenu: AppContextMenu?
    private var binMenu: BinContextMenu?
    private let trash: any TrashService

    public init(
        launcher: any AppLauncher = LiveAppLauncher(), windowService: any WindowService = LiveWindowService(),
        thumbnails: any ThumbnailService = LiveThumbnailService(), appActions: any AppActions = LiveAppActions(),
        trash: any TrashService = LiveTrashService()
    ) {
        self.trash = trash
        self.appActions = appActions
        self.launcher = launcher
        self.windowService = windowService
        preview = PreviewController(model: model, windowService: windowService, thumbnailService: thumbnails)
        preview.session = { [weak self] in self?.thumbnailSession ?? 0 }
        preview.onActivate = { [weak self] window in
            _ = self?.windowService.focus(window)
            self?.hide()
        }
        model.onBinDrop = { [weak self] urls in self?.handleBinDrop(urls) ?? false }
        model.onHoveredChange = { [weak preview] id in preview?.hoverChanged(id) }
        // Event-driven: a display change while open would leave the ring on a stale frame.
        NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.hide() }
        }
    }

    public var isVisible: Bool { isOpen }

    public func toggle() { isVisible ? hide() : show() }

    public func show() {
        let mouse = NSEvent.mouseLocation
        let screens = NSScreen.screens
        guard let index = RingPosition.screenIndex(for: mouse, in: screens.map(\.frame)) else { return }
        let screen = screens[index]
        model.reload()
        model.hoveredID = nil
        model.pointerDrivesHover = false
        let reduceMotion = RingMotion.reduceMotion
        // Normal: RingOverlayView animates it in on appear. Reduce Motion: start presented, fade the window.
        model.isPresented = reduceMotion
        isOpen = true
        generation &+= 1

        let panel = self.panel ?? makePanel()
        self.panel = panel
        panel.setFrame(screen.frame, display: false)

        // Keep the ring out of the camera notch; the panel itself still covers the full frame.
        let frame = screen.frame
        var usable = frame
        usable.size.height -= screen.safeAreaInsets.top
        let center = RingPosition.centre(
            anchor: RingAnchor.load(), pointer: mouse, usable: usable, radius: model.geometry.platterRadius)
        ringCenter = center
        let x = center.x - frame.minX
        let y = frame.maxY - center.y

        preview.configure(
            ringCenter: CGPoint(x: x, y: y), screenSize: frame.size, scale: screen.backingScaleFactor)
        panel.contentView = NSHostingView(
            rootView: RingOverlayView(
                model: model,
                preview: preview,
                ringCenter: CGPoint(x: x, y: y),
                pointer: CGPoint(x: mouse.x - frame.minX, y: frame.maxY - mouse.y),
                screenHeight: frame.height,
                onOpen: { [weak self] item in self?.open(item) },
                onDismiss: { [weak self] in self?.hide() }))
        panel.ignoresMouseEvents = false
        panel.alphaValue = reduceMotion ? 0 : 1
        panel.makeKeyAndOrderFront(nil)
        model.gauges.start()
        refreshBinCount()
        if reduceMotion { fade(panel, to: 1) {} }
        log.info("Ring shown with \(self.model.appCount) apps")
    }

    public func hide() {
        guard isOpen, let panel else { return }
        isOpen = false
        generation &+= 1
        let token = generation
        panel.ignoresMouseEvents = true  // clicks during the close animation go to what's underneath
        model.hoveredID = nil
        model.gauges.stop()
        preview.reset()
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

    /// Hold-to-peek release: launches the hovered item (if any) and always closes the ring.
    public func commitHovered() {
        guard isOpen else { return }
        if let item = model.hoveredItem { open(item) }
        hide()
    }

    /// Hold-to-peek with a mouse button: a held button sends drags, not hovers, so hover follows the pointer
    /// here. `screenPoint` is in global screen coordinates (`NSEvent.mouseLocation`).
    public func hover(at screenPoint: NSPoint) {
        guard isOpen else { return }
        let g = model.geometry
        let local = (x: g.center.x + screenPoint.x - ringCenter.x, y: g.center.y - (screenPoint.y - ringCenter.y))
        let id = RingHitTest.itemID(at: local, geometry: g, outer: model.placements, inner: model.innerPlacements)
        model.pointerDrivesHover = true
        if model.hoveredID != id { model.hoveredID = id }
    }

    /// The held button is up: ordinary hover takes over again (the ring may stay open after a quick tap).
    public func endPointerHover() { model.pointerDrivesHover = false }

    /// Right-/⌃-click on an app slot pops its menu and consumes the click; anything else passes through.
    private func handleSecondaryClick(_ event: NSEvent) -> Bool {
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

    private func showBinMenu(at point: NSPoint, in view: NSView) {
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

    private func refreshBinCount() {
        let token = generation
        Task { [weak self, trash] in
            let count = await trash.itemCount()
            guard let self, self.generation == token, self.isOpen else { return }
            self.model.binCount = count
        }
    }

    private func openBin() {
        hide()
        trash.openInFinder()
    }

    /// Closes the ring, confirms with a stock alert on the ring's screen, then empties via Finder.
    private func emptyBin() {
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
    private func handleBinDrop(_ urls: [URL]) -> Bool {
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

    private func showContextMenu(for app: AppItem, at point: NSPoint, in view: NSView) {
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

    private func perform(_ action: AppContextMenu.Action, on app: AppItem) {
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

    /// The ring always closes once something is opened; items with nothing to open leave it up.
    private func open(_ item: RingItem) {
        switch item {
        case .app(let app, _):
            hide()
            launcher.open(app)
        case .inner(let inner):
            let target = inner.target()
            guard target != .unavailable else { return }
            hide()
            if target == .settings { model.openSettings?() } else { launcher.open(target) }
        case .bin:
            openBin()
        }
    }

    /// ← → ↑ ↓ choose a window preview, Return focuses it. Other keys (Esc) go on as usual.
    private func handleKey(_ event: NSEvent) -> Bool {
        guard isOpen else { return false }
        switch event.specialKey {
        case .leftArrow?: return preview.moveSelection(.left)
        case .rightArrow?: return preview.moveSelection(.right)
        case .upArrow?: return preview.moveSelection(.up)
        case .downArrow?: return preview.moveSelection(.down)
        case .carriageReturn?, .enter?: return preview.activateSelection()
        default: return false
        }
    }

    private func finishHide(_ token: Int) {
        guard generation == token, let panel else { return }  // reopened meanwhile
        panel.orderOut(nil)
        panel.contentView = nil  // release the SwiftUI tree + icons while closed
        panel.alphaValue = 1
        log.info("Ring hidden")
        let ended = thumbnailSession
        thumbnailSession += 1
        onHidden?(ended)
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
        panel.onKeyDown = { [weak self] event in self?.handleKey(event) ?? false }
        panel.onSecondaryClick = { [weak self] event in self?.handleSecondaryClick(event) ?? false }
        return panel
    }
}
