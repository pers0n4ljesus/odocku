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
        /// Without Screen Recording every tile shows the app icon; the footer offers to turn it on.
        let needsScreenRecording: Bool
        var hasFaded: Bool { windows.contains(where: \.isFaded) }
        var showsFooter: Bool { hasFaded || needsScreenRecording }
    }

    private(set) var target: Target?
    private(set) var thumbnails: [UInt32: CGImage] = [:]

    /// Thumbnail session of the current ring opening.
    @ObservationIgnored var session: () -> Int = { 0 }
    /// A tile was clicked.
    @ObservationIgnored var onActivate: (WindowInfo) -> Void = { _ in }
    /// "Turn On…" in the footer: the ring must close first, or it covers the prompt / System Settings.
    @ObservationIgnored var onRequestScreenRecording: () -> Void = {}

    @ObservationIgnored private let model: RingViewModel
    @ObservationIgnored private let windowService: any WindowService
    @ObservationIgnored private let thumbnailService: any ThumbnailService
    @ObservationIgnored private let permissions: any Permissions
    @ObservationIgnored private var screenSize = CGSize.zero
    @ObservationIgnored private var ringCenter = CGPoint.zero
    @ObservationIgnored private var scale = 2.0
    @ObservationIgnored private var slotHovered = false
    @ObservationIgnored private var panelHovered = false
    @ObservationIgnored private var delayTask: Task<Void, Never>?
    @ObservationIgnored private var graceTask: Task<Void, Never>?
    @ObservationIgnored private var loadTask: Task<Void, Never>?

    private typealias P = GlassTokens.Preview

    init(
        model: RingViewModel, windowService: any WindowService, thumbnailService: any ThumbnailService,
        permissions: any Permissions
    ) {
        self.model = model
        self.windowService = windowService
        self.thumbnailService = thumbnailService
        self.permissions = permissions
    }

    /// Called when the ring opens: `ringCenter` and `screenSize` are overlay-local (y down).
    func configure(ringCenter: CGPoint, screenSize: CGSize, scale: CGFloat) {
        reset()
        self.ringCenter = ringCenter
        self.screenSize = screenSize
        self.scale = Double(scale)
    }

    /// Ring hid: cancel everything and drop the panel.
    func reset() {
        delayTask?.cancel()
        graceTask?.cancel()
        loadTask?.cancel()
        slotHovered = false
        panelHovered = false
        dismiss()
    }

    /// `RingViewModel.hoveredID` changed (pointer or hold-to-peek).
    func hoverChanged(_ id: String?) {
        slotHovered = id != nil
        delayTask?.cancel()
        if let id, id == target?.app.id {
            graceTask?.cancel()
            return
        }
        if target != nil {
            if id == nil {
                if !panelHovered { scheduleGrace() }
                return
            }
            dismiss()  // another slot: switch
        }
        guard let id, case .app(let app, _)? = model.model.item(id: id), app.isRunning, Self.isEnabled else { return }
        let delay = Self.hoverDelay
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
        } else if !slotHovered, target != nil {
            scheduleGrace()
        }
    }

    func activate(_ window: WindowInfo) { onActivate(window) }

    func requestScreenRecording() { onRequestScreenRecording() }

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
        target = nil
        thumbnails = [:]
        model.previewCount = nil
    }

    private func show(for app: AppItem) {
        guard let pid = AppMonitor.pid(for: app), let slot = slotGeometry(for: app.id) else { return }
        let windows = windowService.windows(forPID: pid)
        guard !windows.isEmpty else { return }
        let needsScreenRecording = !permissions.isGranted(.screenRecording)
        let hasFooter = needsScreenRecording || windows.contains(where: \.isFaded)
        var grid = PreviewMetrics.grid(count: windows.count)
        var size = PreviewMetrics.panelSize(grid: grid, hasFooter: hasFooter)
        var placement = layout(slot: slot, size: size)
        if placement.isNarrowed {  // no room on either side: shrink the grid to fit and scroll
            grid = PreviewMetrics.grid(count: windows.count, availableWidth: PreviewMetrics.gridWidth(forPanelWidth: placement.width))
            size = PreviewMetrics.panelSize(grid: grid, hasFooter: hasFooter)
            placement = layout(slot: slot, size: size)
        }
        target = Target(
            app: app, windows: windows, grid: grid, placement: placement, needsScreenRecording: needsScreenRecording)
        model.previewCount = (app.id, windows.count)
        loadThumbnails(windows)
    }

    private func layout(slot: (centre: CGPoint, halfExtent: Double), size: (width: Double, height: Double))
        -> PreviewPanelLayout.Placement
    {
        PreviewPanelLayout.place(
            screen: (screenSize.width, screenSize.height), ringCenter: (ringCenter.x, ringCenter.y),
            platterRadius: model.geometry.platterRadius, slotCenter: (slot.centre.x, slot.centre.y),
            slotHalfExtent: slot.halfExtent, panel: size, gap: P.gapFromRing, margin: P.screenMargin,
            tailInset: P.panelCorner + P.tailWidth / 2)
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

    private func loadThumbnails(_ windows: [WindowInfo]) {
        let service = thumbnailService
        let session = session()
        let scale = scale
        let max = (width: Double(P.thumbnailWidth), height: Double(P.thumbnailHeight))
        loadTask = Task { [weak self] in
            await withTaskGroup(of: (UInt32, CGImage?).self) { group in
                for window in windows where !window.isMinimized {
                    group.addTask { (window.id, await service.thumbnail(for: window, maxPoints: max, scale: scale, session: session)) }
                }
                for await (id, image) in group {
                    guard !Task.isCancelled else { return }
                    if let image { self?.thumbnails[id] = image }
                }
            }
        }
    }
}
