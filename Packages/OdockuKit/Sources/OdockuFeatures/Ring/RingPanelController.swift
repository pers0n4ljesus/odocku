import AppKit
import OdockuCore
import OdockuDesign
import OdockuSystem
import SwiftUI
import os

/// Owns the single, reused ring panel (created on first use, then only ordered in/out).
@MainActor
public final class RingPanelController {
    var panel: RingPanel?
    /// Thumbnail session of the current (or next) opening; bumped each time the ring finishes hiding.
    public private(set) var thumbnailSession = 0
    /// Called once the ring has finished hiding, with the session that just ended.
    var onHidden: (@MainActor (_ endedSession: Int) -> Void)?
    let model = RingViewModel()
    let log = Logger(subsystem: "app.odocku", category: "ring")
    /// Logical state: false as soon as closing starts, while the panel is still fading out.
    var isOpen = false
    /// Bumped on every show/hide so a stale close completion never orders out a reopened ring.
    var generation = 0
    /// The ring's centre in global screen coordinates (y-up), set on show.
    var ringCenter: NSPoint = .zero
    var pageScroll = RingPageScroll()

    let launcher: any AppLauncher
    let windowService: any WindowService
    let preview: PreviewController
    let stacks = StackController()
    var stackMenu: StackListMenu?
    let appActions: any AppActions
    /// Retained while its menu is up (NSMenu items only hold it weakly).
    var contextMenu: AppContextMenu?
    var binMenu: BinContextMenu?
    let trash: any TrashService
    let pinsWriter: any DockPinsWriting
    let aim = StackAimTracker()

    public init(
        launcher: any AppLauncher = LiveAppLauncher(), windowService: any WindowService = LiveWindowService(),
        thumbnails: any ThumbnailService = LiveThumbnailService(), appActions: any AppActions = LiveAppActions(),
        trash: any TrashService = LiveTrashService(), pinsWriter: any DockPinsWriting = LiveDockPinsWriter()
    ) {
        self.pinsWriter = pinsWriter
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
        model.onPinEdit = { [weak self] edit in self?.apply(edit) }
        stacks.onList = { [weak self] request in self?.presentStackList(request) }
        model.suppressHover = { [weak self] id in self?.shouldDeferHover(of: id) ?? false }
        aim.onSettle = { [weak self] in self?.model.applyDeferredHover() }
        model.onHoveredChange = { [weak self] id in self?.hoveredChanged(id) }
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
        flushPendingPins() // never drop edits held by a ring that is reopened without closing
        // Keep the ring out of the camera notch; the panel itself still covers the full frame.
        let frame = screen.frame
        var usable = frame
        usable.size.height -= screen.safeAreaInsets.top
        prepareRingFull(usable: usable)
        model.reload()
        model.cancelDrag()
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

        let center = RingPosition.centre(
            anchor: RingAnchor.load(), pointer: mouse, usable: usable, radius: model.footprintRadius)
        ringCenter = center
        let x = center.x - frame.minX
        let y = frame.maxY - center.y

        stacks.configure(ringCenter: CGPoint(x: x, y: y), screenSize: frame.size)
        preview.configure(
            ringCenter: CGPoint(x: x, y: y), screenSize: frame.size, scale: screen.backingScaleFactor)
        panel.contentView = NSHostingView(
            rootView: RingOverlayView(
                model: model,
                preview: preview,
                stacks: stacks,
                ringCenter: CGPoint(x: x, y: y),
                pointer: CGPoint(x: mouse.x - frame.minX, y: frame.maxY - mouse.y),
                screenHeight: frame.height,
                onOpen: { [weak self] item in self?.open(item) },
                onOpenStackEntry: { [weak self] url in self?.openStackEntry(url) },
                onOpenStackFolder: { [weak self] in self?.openStackFolder() },
                onDismiss: { [weak self] in self?.cancel() }))
        panel.ignoresMouseEvents = false
        panel.alphaValue = reduceMotion ? 0 : 1
        panel.makeKeyAndOrderFront(nil)
        model.gauges.start()
        model.badges.start { [weak model] in model.map { $0.model.pinned + $0.model.recent } ?? [] }
        refreshBinCount()
        if reduceMotion { fade(panel, to: 1) {} }
        log.info("Ring shown with \(self.model.appCount) apps")
    }

    public func hide() {
        guard isOpen, let panel else { return }
        isOpen = false
        flushPendingPins()
        generation &+= 1
        let token = generation
        panel.ignoresMouseEvents = true  // clicks during the close animation go to what's underneath
        model.cancelDrag()
        model.hoveredID = nil
        model.gauges.stop()
        model.badges.stop()
        preview.reset()
        stacks.close()
        aim.reset()
        model.clearDeferredHover()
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
        if let item = model.hoveredItem { open(item, allowsStack: false) }
        hide()
    }

    /// Hold-to-peek with a mouse button: a held button sends drags, not hovers, so hover follows the pointer
    /// here. `screenPoint` is in global screen coordinates (`NSEvent.mouseLocation`).
    public func hover(at screenPoint: NSPoint) {
        guard isOpen else { return }
        let g = model.geometry
        let local = (x: g.center.x + screenPoint.x - ringCenter.x, y: g.center.y - (screenPoint.y - ringCenter.y))
        let id = model.itemID(at: local)
        model.pointerDrivesHover = true
        if model.hoveredID != id { model.hoveredID = id }
    }

    /// The held button is up: ordinary hover takes over again (the ring may stay open after a quick tap).
    public func endPointerHover() { model.pointerDrivesHover = false }

    /// The ring always closes once something is opened; items with nothing to open leave it up.
    func open(_ item: RingItem, allowsStack: Bool = true) {
        switch item {
        case .app(let app, _):
            if let window = cycleTarget(for: app) {  // read before hide() drops the window cache
                hide()
                if !windowService.focus(window) { launcher.open(app) }
                return
            }
            hide()
            launcher.open(app)
        case .inner(let inner):
            let target = inner.target()
            guard target != .unavailable else { return }
            if allowsStack, case .folder(let url) = target { return toggleStack(for: inner, folder: url) }
            hide()
            guard target != .settings else {
                model.openSettings?()
                return
            }
            launcher.open(target)
        case .bin:
            openBin()
        }
    }

    /// With "Cycle windows": the window to focus instead of activating `app`. Nil → plain open.
    private func cycleTarget(for app: AppItem) -> WindowInfo? {
        guard AppClickAction.load() == .cycle, app.isRunning, let pid = AppMonitor.pid(for: app) else { return nil }
        let windows = preview.windows(forPID: pid)
        let front = appActions.isFrontmost(app) ? windows.first?.id : nil
        return WindowCycle.next(in: windows, frontID: front)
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
        return panel
    }
}
