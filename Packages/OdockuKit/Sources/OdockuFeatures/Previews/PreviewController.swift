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

    @ObservationIgnored private let model: RingViewModel
    @ObservationIgnored private let windowService: any WindowService
    @ObservationIgnored private let thumbnailService: any ThumbnailService
    @ObservationIgnored private let warmup: PreviewWarmup
    /// Laid out and loading thumbnails; becomes `target` once they land (or after `revealTimeout`).
    @ObservationIgnored private var pending: Target?
    @ObservationIgnored private var screenSize = CGSize.zero
    @ObservationIgnored private var ringCenter = CGPoint.zero
    @ObservationIgnored private var scale = 2.0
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
        let running = model.placements.compactMap { placement -> AppItem? in
            guard case .app(let app, _)? = model.item(for: placement), app.isRunning else { return nil }
            return app
        }
        warmup.start(apps: running, session: session(), scale: Double(scale))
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
        let value = UserDefaults.standard.object(forKey: SettingsKey.previewHoverDelay) as? Double ?? P.defaultHoverDelay
        return min(max(value, 0), 2)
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
        guard !windows.isEmpty else { return }
        var grid = PreviewMetrics.grid(count: windows.count)
        var size = PreviewMetrics.panelSize(grid: grid, windowCount: windows.count)
        var placement = layout(slot: slot, size: size)
        if placement.isNarrowed {  // no room on either side: shrink the grid to fit and scroll
            grid = PreviewMetrics.grid(count: windows.count, availableWidth: PreviewMetrics.gridWidth(forPanelWidth: placement.width))
            size = PreviewMetrics.panelSize(grid: grid, windowCount: windows.count)
            placement = layout(slot: slot, size: size)
        }
        let next = Target(app: app, windows: windows, grid: grid, placement: placement)
        pending = next
        loadThumbnails(for: next)
    }

    /// Shows `next` unless it was dismissed or replaced meanwhile.
    private func reveal(_ next: Target) {
        guard target == nil, pending?.app.id == next.app.id else { return }
        target = next
        // Windows are listed front to back (this Space first), so the first is the most recently active.
        selectedWindow = next.windows.first?.id
        model.previewCount = (next.app.id, next.windows.count)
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
        guard let placement = model.placements.first(where: { $0.entry == .item(id: id) }) else { return nil }
        let g = model.geometry
        let point = RingLayout.point(for: placement, radius: g.trackRadius, center: g.center)
        let lift = g.slotSize * (GlassTokens.Ring.popScale - 1) / 2 + GlassTokens.Ring.popLift
        let v = placement.unitVector
        let centre = CGPoint(
            x: ringCenter.x + point.x - g.center.x + v.x * lift, y: ringCenter.y + point.y - g.center.y + v.y * lift)
        return (centre, g.slotSize * GlassTokens.Ring.popScale / 2)
    }

    /// Loads `next`'s thumbnails and reveals it once they are all in (instant when prefetched), or after
    /// `revealTimeout` with app icons standing in for the rest.
    private func loadThumbnails(for next: Target) {
        let service = thumbnailService
        let session = session()
        let scale = scale
        let max = PreviewMetrics.thumbnailMaxPoints
        loadTask = Task { [weak self] in
            let fallback = Task { [weak self] in
                try? await Task.sleep(for: .seconds(P.revealTimeout))
                guard !Task.isCancelled else { return }
                self?.reveal(next)
            }
            defer { fallback.cancel() }
            await withTaskGroup(of: (UInt32, CGImage?).self) { group in
                for window in next.windows where !window.isMinimized {
                    group.addTask { (window.id, await service.thumbnail(for: window, maxPoints: max, scale: scale, session: session)) }
                }
                for await (id, image) in group {
                    guard !Task.isCancelled else { return }
                    if let image { self?.thumbnails[id] = image }
                }
            }
            guard !Task.isCancelled else { return }
            self?.reveal(next)
        }
    }
}
