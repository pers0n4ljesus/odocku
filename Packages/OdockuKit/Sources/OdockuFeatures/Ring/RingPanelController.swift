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
    /// The panel's content, created once and reused (see `RingOverlayRoot`).
    private var hosting: NSHostingView<RingOverlayRoot>?
    /// The part of the screen the panel covers this opening, and that screen's frame (global, y up).
    let canvas = RingCanvasModel()
    var screenFrame: CGRect = .zero
    lazy var hint = RingHintPanelController(model: model)
    /// General › Ring appearance, read on each opening.
    var appearance = RingAppearance()
    lazy var dim: RingDimPanel = {
        let dim = RingDimPanel()
        dim.onClick = { [weak self] in self?.cancel() }
        return dim
    }()
    /// Thumbnail session of the current (or next) opening; bumped each time the ring finishes hiding.
    public private(set) var thumbnailSession = 0
    /// Called once the ring has finished hiding, with the session that just ended.
    var onHidden: (@MainActor (_ endedSession: Int) -> Void)?
    /// The ring's Settings item; set by `AppCoordinator`, which owns the Settings window.
    var openSettings: (@MainActor () -> Void)?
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
    /// Scroll distance not yet turned into fan steps.
    var fanScroll = 0.0
    let appActions: any AppActions
    /// Retained while its menu is up (NSMenu items only hold it weakly).
    var contextMenu: AppContextMenu?
    var binMenu: BinContextMenu?
    let trash: any TrashService
    let fileTransfer: any FileTransferService
    let pinsWriter: any DockPinsWriting
    let aim = StackAimTracker()

    public init(
        launcher: any AppLauncher = LiveAppLauncher(), windowService: any WindowService = LiveWindowService(),
        thumbnails: any ThumbnailService = LiveThumbnailService(), appActions: any AppActions = LiveAppActions(),
        trash: any TrashService = LiveTrashService(),
        fileTransfer: any FileTransferService = LiveFileTransferService(),
        pinsWriter: any DockPinsWriting = LiveDockPinsWriter()
    ) {
        self.pinsWriter = pinsWriter
        self.trash = trash
        self.fileTransfer = fileTransfer
        self.appActions = appActions
        self.launcher = launcher
        self.windowService = windowService
        preview = PreviewController(model: model, windowService: windowService, thumbnailService: thumbnails)
        preview.session = { [weak self] in self?.thumbnailSession ?? 0 }
        preview.onActivate = { [weak self] window in
            _ = self?.windowService.focus(window)
            self?.hide()
        }
        preview.onShow = { [weak self] rect in self?.showOnCanvas(rect) }
        stacks.session = { [weak self] in self?.thumbnailSession ?? 0 }
        stacks.onShow = { [weak self] rect in self?.showOnCanvas(rect) }
        stacks.onPermissionPrompt = { [weak self] in self?.hide() }
        model.onDragBegan = { [weak self] in self?.showWholeScreenForDrag() }
        model.onBinDrop = { [weak self] urls in self?.handleBinDrop(urls) ?? false }
        model.onFolderDrop = { [weak self] urls, destination in self?.handleFolderDrop(urls, to: destination) ?? false }
        model.onPinEdit = { [weak self] edit in self?.apply(edit) }
        stacks.onList = { [weak self] request in self?.presentStackList(request) }
        model.suppressHover = { [weak self] id in self?.shouldDeferHover(of: id) ?? false }
        aim.onSettle = { [weak self] in
            guard self?.stacks.isQuickLookOpen != true else { return }
            self?.model.applyDeferredHover()
        }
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
        flushPendingPins()  // never drop edits held by a ring that is reopened without closing
        // Keep the ring out of the camera notch.
        let frame = screen.frame
        screenFrame = frame
        var usable = frame
        usable.size.height -= screen.safeAreaInsets.top
        prepareRingFull(usable: usable)
        model.reload()
        model.cancelDrag()
        model.hoveredID = nil
        model.pointerDrivesHover = false
        let reduceMotion = RingMotion.reduceMotion
        appearance = RingAppearance.load()
        // Normal: RingOverlayView animates it in on appear. Reduce Motion: start presented, fade the window.
        model.isPresented = reduceMotion
        isOpen = true
        generation &+= 1

        let panel = self.panel ?? makePanel()
        self.panel = panel

        let center = RingPosition.centre(
            anchor: RingAnchor.load(), pointer: mouse, usable: usable, radius: model.footprintRadius)
        ringCenter = center
        let x = center.x - frame.minX
        let y = frame.maxY - center.y
        let pointer = CGPoint(x: mouse.x - frame.minX, y: frame.maxY - mouse.y)
        startCanvas(ringCenter: CGPoint(x: x, y: y), pointer: pointer)

        stacks.configure(
            ringCenter: CGPoint(x: x, y: y), screenSize: frame.size, scale: Double(screen.backingScaleFactor))
        preview.configure(
            ringCenter: CGPoint(x: x, y: y), screenSize: frame.size, scale: screen.backingScaleFactor)
        let overlay = RingOverlayView(
            model: model,
            preview: preview,
            stacks: stacks,
            canvas: canvas,
            appearance: appearance,
            ringCenter: CGPoint(x: x, y: y),
            pointer: pointer,
            screenSize: frame.size,
            onOpen: { [weak self] item in self?.open(item) },
            stackActions: { [weak self] targetID in self?.stackActions(for: targetID) ?? .empty },
            onDismiss: { [weak self] in self?.cancel() })
        if let hosting {
            hosting.rootView = RingOverlayRoot(overlay: overlay, opening: generation)
        } else {
            let view = NSHostingView(rootView: RingOverlayRoot(overlay: overlay, opening: generation))
            view.sizingOptions = []  // the controller sizes the panel (`RingCanvas`), never the content
            hosting = view
        }
        if panel.contentView !== hosting { panel.contentView = hosting }
        panel.ignoresMouseEvents = false
        dim.ignoresMouseEvents = false
        if appearance.dimsDesktop { dim.show(on: frame) } else { dim.orderOut(nil) }  // ordered in before the panel
        panel.alphaValue = windowFades(reduceMotion: reduceMotion) ? 0 : 1
        panel.makeKeyAndOrderFront(nil)
        showHint(ringCenter: CGPoint(x: x, y: y), alpha: reduceMotion ? 0 : 1)
        model.gauges.start()
        model.badges.start { [weak model] in model.map { $0.model.pinned + $0.model.recent } ?? [] }
        refreshBinCount()
        fadeIn(panel, reduceMotion: reduceMotion)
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
            fadeOut(panel, reduceMotion: true) { [weak self] in self?.finishHide(token) }
        } else {
            fadeOut(panel, reduceMotion: false) {}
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
            hide()
            launcher.open(app)
        case .inner(let inner):
            let target = inner.target()
            guard target != .unavailable else { return }
            if allowsStack, case .folder(let url) = target { return toggleStack(for: inner, folder: url) }
            hide()
            guard target != .settings else {
                openSettings?()
                return
            }
            launcher.open(target)
        case .bin:
            openBin()
        }
    }

    /// Spacebar/arrows/Return drive stack Quick Look when open; otherwise arrows/Return drive window previews.
    func handleKey(_ event: NSEvent) -> Bool {
        guard isOpen else { return false }
        if handleStackKey(event) { return true }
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
        hint.hide()
        dim.ignoresMouseEvents = false
        dim.orderOut(nil)
        hosting?.rootView = RingOverlayRoot(overlay: nil)  // release the SwiftUI tree + icons while closed
        panel.alphaValue = 1
        log.info("Ring hidden")
        let ended = thumbnailSession
        thumbnailSession += 1
        stacks.endSession(ended)
        onHidden?(ended)
    }
}
