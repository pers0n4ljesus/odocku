import CoreGraphics
import Foundation
import Observation
import OdockuCore
import OdockuDesign
import OdockuSystem

/// Window previews for the hovered running app: hover delay, panel placement, thumbnails, and how long the
/// panel survives the pointer travelling from the slot to it. Only one-shot sleep Tasks, no polling.
@MainActor
@Observable
final class PreviewController {
    struct Target {
        let app: AppItem
        let windows: [WindowInfo]
        let grid: PreviewGrid
        let placement: PreviewPanelLayout.Placement
        /// Thumbnail size at the time the ring opened.
        let tile: CGSize
    }

    private(set) var target: Target?
    private(set) var thumbnails: [UInt32: CGImage] = [:]
    /// The highlighted window (lit dot): starts on the frontmost window, then follows the pointer over tiles
    /// and the arrow keys. Never cleared while previews show, so the arrows always continue from it.
    private(set) var selectedWindow: UInt32?

    /// Thumbnail session of the current ring opening.
    @ObservationIgnored var session: () -> Int = { 0 }
    /// A tile was clicked.
    @ObservationIgnored var onActivate: (WindowInfo) -> Void = { _ in }
    /// Called with the area (overlay coordinates) the previews will cover, just before they are shown.
    @ObservationIgnored var onShow: (CGRect) -> Void = { _ in }

    @ObservationIgnored private let model: RingViewModel
    @ObservationIgnored private let windowService: any WindowService
    @ObservationIgnored private let thumbnailService: any ThumbnailService
    @ObservationIgnored private let warmup: PreviewWarmup
    /// Laid out and loading thumbnails; becomes `target` once they land (or after `revealTimeout`).
    @ObservationIgnored private var pending: Target?
    @ObservationIgnored private var screenSize = CGSize.zero
    @ObservationIgnored private var ringCenter = CGPoint.zero
    @ObservationIgnored private var scale = 2.0
    @ObservationIgnored private var tile = CGSize(
        width: ThumbnailSize.defaultWidth, height: ThumbnailSize.height(forWidth: ThumbnailSize.defaultWidth))
    @ObservationIgnored private(set) var closeEnabled = true
    @ObservationIgnored private var slotHovered = false
    @ObservationIgnored private var panelHovered = false
    @ObservationIgnored private var delayTask: Task<Void, Never>?
    @ObservationIgnored private var graceTask: Task<Void, Never>?
    @ObservationIgnored private var loadTask: Task<Void, Never>?

    private typealias P = GlassTokens.Preview

    init(model: RingViewModel, windowService: any WindowService, thumbnailService: any ThumbnailService) {
        self.model = model
        self.windowService = windowService
        self.thumbnailService = thumbnailService
        warmup = PreviewWarmup(windowService: windowService, thumbnailService: thumbnailService)
    }

    /// Called when the ring opens: `ringCenter` and `screenSize` are overlay-local (y down).
    func configure(ringCenter: CGPoint, screenSize: CGSize, scale: CGFloat) {
        reset()
        self.ringCenter = ringCenter
        self.screenSize = screenSize
        self.scale = Double(scale)
        tile = PreviewMetrics.currentTile()
        closeEnabled = UserDefaults.standard.object(forKey: SettingsKey.closeFromPreview) as? Bool ?? true
        let running = (model.model.pinned + model.model.recent).filter(\.isRunning)
        warmup.start(
            apps: running, session: session(), scale: Double(scale), tile: tile, filter: WindowFilter.load())
    }

    /// The app's windows from this opening's warmup cache (listed on demand if missing).
    func windows(forPID pid: Int32) -> [WindowInfo] { warmup.windows(pid: pid) }

    /// Ring hid: cancel everything and drop the panel.
    func reset() {
        delayTask?.cancel()
        graceTask?.cancel()
        loadTask?.cancel()
        slotHovered = false
        panelHovered = false
        warmup.reset()
        dismiss()
    }

    /// `RingViewModel.hoveredID` changed (pointer or hold-to-peek).
    func hoverChanged(_ id: String?) {
        slotHovered = id != nil
        delayTask?.cancel()
        let current = target ?? pending
        if let id, id == current?.app.id {
            graceTask?.cancel()
            return
        }
        if current != nil {
            if id == nil {
                if !panelHovered { scheduleGrace() }
                return
            }
            dismiss()  // another slot: switch
        }
        guard let id, case .app(let app, _)? = model.model.item(id: id), app.isRunning, Self.isEnabled else { return }
        let delay = Self.hoverDelay
        guard delay > 0 else { return show(for: app) }
        delayTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(delay))
            guard !Task.isCancelled else { return }
            self?.show(for: app)
        }
    }

    func panelHoverChanged(_ over: Bool) {
        panelHovered = over
        if over {
            graceTask?.cancel()
        } else if !slotHovered, target ?? pending != nil {
            scheduleGrace()
        }
    }

    func activate(_ window: WindowInfo) { onActivate(window) }

    /// The × on a thumbnail: closes the window and drops its tile; the last one hides the panel.
    func close(_ window: WindowInfo) {
        guard let current = target, current.windows.contains(where: { $0.id == window.id }) else { return }
        _ = windowService.close(window)
        warmup.remove(window)
        thumbnails[window.id] = nil
        let remaining = current.windows.filter { $0.id != window.id }
        guard !remaining.isEmpty, let next = makeTarget(app: current.app, windows: remaining) else { return dismiss() }
        target = next
        pending = next
        if selectedWindow == window.id { selectedWindow = remaining.first?.id }
        model.previewCount = (next.app.id, remaining.count)
    }

    func tileHoverChanged(_ hovering: Bool, id: UInt32) {
        if hovering { selectedWindow = id }
    }

    /// Arrow keys. False when no previews are showing (the key isn't ours).
    func moveSelection(_ direction: PreviewGrid.Direction) -> Bool {
        guard let target else { return false }
        let current = selectedWindow.flatMap { id in target.windows.firstIndex { $0.id == id } }
        if let next = target.grid.step(from: current, direction) { selectedWindow = target.windows[next].id }
        return true
    }

    /// Return: focuses the selected window, or the frontmost one when none is. False when no previews are showing.
    func activateSelection() -> Bool {
        guard let target,
            let window = target.windows.first(where: { $0.id == selectedWindow }) ?? target.windows.first
        else { return false }
        activate(window)
        return true
    }

    // MARK: - Private

    private static var isEnabled: Bool {
        UserDefaults.standard.object(forKey: SettingsKey.showWindowPreviews) as? Bool ?? true
    }

    private static var hoverDelay: Double {
        let value =
            UserDefaults.standard.object(forKey: SettingsKey.previewHoverDelay) as? Double ?? P.defaultHoverDelay
        return min(max(value, 0), 1)
    }

    private func scheduleGrace() {
        graceTask?.cancel()
        graceTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(P.gracePeriod))
            guard !Task.isCancelled else { return }
            self?.dismiss()
        }
    }

    private func dismiss() {
        graceTask?.cancel()
        loadTask?.cancel()
        pending = nil
        target = nil
        selectedWindow = nil
        thumbnails = [:]
        model.previewCount = nil
    }

    private func show(for app: AppItem) {
        guard let pid = AppMonitor.pid(for: app), let slot = slotGeometry(for: app.id) else { return }
        let windows = warmup.windows(pid: pid)
        guard !windows.isEmpty, let next = makeTarget(app: app, windows: windows, slot: slot) else { return }
        pending = next
        loadThumbnails(for: next)
    }

    /// Lays out `windows` beside the app's slot (side-flipped, narrowed to a scrolling grid when cramped).
    private func makeTarget(
        app: AppItem, windows: [WindowInfo], slot knownSlot: (centre: CGPoint, halfExtent: Double)? = nil
    ) -> Target? {
        guard let slot = knownSlot ?? slotGeometry(for: app.id) else { return nil }
        var grid = PreviewMetrics.grid(windows: windows, thumbnails: thumbnails, tile: tile)
        var size = PreviewMetrics.panelSize(grid: grid, tile: tile, windowCount: windows.count)
        var placement = layout(slot: slot, size: size)
        if placement.isNarrowed {  // no room on either side: shrink the grid to fit and scroll
            grid = PreviewMetrics.grid(
                windows: windows, thumbnails: thumbnails, tile: tile,
                availableWidth: PreviewMetrics.gridWidth(forPanelWidth: placement.width))
            size = PreviewMetrics.panelSize(grid: grid, tile: tile, windowCount: windows.count)
            placement = layout(slot: slot, size: size)
        }
        return Target(app: app, windows: windows, grid: grid, placement: placement, tile: tile)
    }

    /// Shows `next` unless it was dismissed or replaced meanwhile.
    private func reveal(_ next: Target) {
        guard target == nil, pending?.app.id == next.app.id else { return }
        // Rebuild once thumbnails have landed so column widths match exact captured aspect ratios.
        let finalTarget = makeTarget(app: next.app, windows: next.windows) ?? next
        let p = finalTarget.placement
        onShow(CGRect(x: p.x, y: p.y, width: p.width, height: p.height))
        target = finalTarget
        // Windows are listed front to back (this Space first), so the first is the most recently active.
        selectedWindow = finalTarget.windows.first?.id
        model.previewCount = (finalTarget.app.id, finalTarget.windows.count)
    }

    private func layout(slot: (centre: CGPoint, halfExtent: Double), size: (width: Double, height: Double))
        -> PreviewPanelLayout.Placement
    {
        PreviewPanelLayout.place(
            screen: (screenSize.width, screenSize.height), ringCenter: (ringCenter.x, ringCenter.y),
            platterRadius: model.geometry.platterRadius, slotCenter: (slot.centre.x, slot.centre.y),
            slotHalfExtent: slot.halfExtent, panel: size, gap: P.gapFromRing, margin: P.screenMargin)
    }

    /// The popped slot's centre in overlay coordinates and half its size.
    private func slotGeometry(for id: String) -> (centre: CGPoint, halfExtent: Double)? {
        guard let (placement, radius) = model.outerSlot(id: id) else { return nil }
        let g = model.geometry
        let point = RingLayout.point(for: placement, radius: radius, center: g.center)
        let lift = model.popLift
        let v = placement.unitVector
        let centre = CGPoint(
            x: ringCenter.x + point.x - g.center.x + v.x * lift, y: ringCenter.y + point.y - g.center.y + v.y * lift)
        return (centre, g.slotSize * model.popScale / 2)
    }

    /// Loads `next`'s thumbnails and reveals it once they are all in (instant when prefetched), or after
    /// `revealTimeout` with app icons standing in for the rest.
    private func loadThumbnails(for next: Target) {
        let service = thumbnailService
        let session = session()
        let scale = scale
        let max = PreviewMetrics.thumbnailMaxPoints(tile)
        loadTask = Task { [weak self] in
            let fallback = Task { [weak self] in
                try? await Task.sleep(for: .seconds(P.revealTimeout))
                guard !Task.isCancelled else { return }
                self?.reveal(next)
            }
            defer { fallback.cancel() }
            await withTaskGroup(of: (UInt32, CGImage?).self) { group in
                for window in next.windows where !window.isMinimized {
                    group.addTask {
                        (
                            window.id,
                            await service.thumbnail(for: window, maxPoints: max, scale: scale, session: session)
                        )
                    }
                }
                for await (id, image) in group {
                    guard !Task.isCancelled else { return }
                    if let image {
                        self?.thumbnails[id] = image
                        if let self, let current = self.target, current.app.id == next.app.id,
                            let updated = self.makeTarget(app: current.app, windows: current.windows)
                        {
                            self.target = updated
                        }
                    }
                }
            }
            guard !Task.isCancelled else { return }
            self?.reveal(next)
        }
    }
}
