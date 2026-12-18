import Foundation
import Observation
import OdockuCore
import OdockuDesign
import OdockuSystem

@MainActor
@Observable
final class RingViewModel {
    private(set) var model = RingModel(pinned: [], recent: [], running: [])
    var placements: [RingPlacement] = []
    private(set) var innerPlacements: [RingPlacement] = []
    var geometry = RingGeometry(units: 0, slotSize: RingGeometry.defaultSlot, hasInnerRing: false)
    /// The concentric second ring's slots (empty unless the ring is full and set to a second ring).
    var secondPlacements: [RingPlacement] = []
    /// Angle of one slot unit on the second ring's track.
    var secondStep: Double = 0
    /// Ring-full state: the split, the page showing (scroll wheel) and the largest platter that fits the screen.
    private(set) var overflow = RingOverflow.plan(
        appEntries: [], tail: [], mode: .default, slotSize: RingGeometry.defaultSlot, hasInnerRing: false,
        maxPlatterRadius: nil)
    var page = 0
    /// Hover magnification (Settings › Ring), read at ring open. 1 when off.
    private(set) var popScale: CGFloat = GlassTokens.Ring.popScale
    /// Dot under running apps (Settings › Ring › Running dots), read at ring open.
    private(set) var showsRunningDots = true
    @ObservationIgnored var maxPlatterRadius: Double?
    var hoveredID: String? {
        didSet { if oldValue != hoveredID { onHoveredChange?(hoveredID) } }
    }
    /// Window count of the hovered app once its previews have loaded (shown in the hub).
    var previewCount: (id: String, count: Int)?
    @ObservationIgnored var onHoveredChange: ((String?) -> Void)?
    /// Items in the Bin, fetched when the ring opens; nil when unreadable.
    var binCount: Int?
    /// Moves/ejects files dropped on the Bin slot (true if handled); set by `RingPanelController`.
    @ObservationIgnored var onBinDrop: (([URL]) -> Bool)?
    /// Moves/copies files dropped onto an inner-ring folder icon (true if handled); set by `RingPanelController`.
    @ObservationIgnored var onFolderDrop: (([URL], URL) -> Bool)?
    /// True while a held mouse button drives hover (hold-to-peek); SwiftUI hover then stands aside so the two
    /// never fight over `hoveredID`.
    var pointerDrivesHover = false
    /// The app slot being dragged, if any (see `RingViewModel+Drag`).
    var drag: RingDragState?
    /// Applies a pin edit from a drag or drop; set by `RingPanelController`.
    /// Edited pinned list not yet written to the Dock (sync on); shown instead of the Dock's until flushed.
    var pinnedOverride: [AppItem]?
    @ObservationIgnored var onPinEdit: ((RingPinEdit) -> Void)?
    /// A slot drag started: the dragged icon may go anywhere on the screen.
    @ObservationIgnored var onDragBegan: (() -> Void)?

    /// SwiftUI `.onHover` for the item `id`.
    func hoverChanged(_ hovering: Bool, id: String) {
        guard !pointerDrivesHover else { return }
        if hovering, suppressHover?(id) == true {
            deferredHoverID = id
            return
        }
        if !hovering, deferredHoverID == id { deferredHoverID = nil }
        hoveredID = hovering ? id : (hoveredID == id ? nil : hoveredID)
    }

    /// Menu aim: true while the pointer is heading to an open stack, so hovering `id` must wait.
    @ObservationIgnored var suppressHover: ((String) -> Bool)?
    /// The hover held back by `suppressHover`; applied once the pointer settles or turns away.
    @ObservationIgnored private(set) var deferredHoverID: String?

    func applyDeferredHover() {
        guard let id = deferredHoverID, !pointerDrivesHover else { return }
        deferredHoverID = nil
        hoveredID = id
    }

    func clearDeferredHover() { deferredHoverID = nil }

    /// Outward lift of a popped outer icon: keeps its inner edge on the track; none when magnification is off.
    var popLift: Double {
        popScale > 1 ? geometry.slotSize * (popScale - 1) / 2 + GlassTokens.Ring.popLift : 0
    }

    var hoveredItem: RingItem? { hoveredID.flatMap { model.item(id: $0) } }
    /// Drives the open/close animation; false while the overlay animates in or out.
    var isPresented = false

    let gauges = HubGaugeModel()
    let badges = BadgeModel()
    private let dockPrefs: any DockPrefsReading

    init(dockPrefs: any DockPrefsReading = LiveDockPrefs()) {
        self.dockPrefs = dockPrefs
    }

    /// Number of apps on the ring (pinned + recent/running).
    var appCount: Int { model.pinned.count + model.recent.count }

    func reload() {
        var items = RingItemSource.effective(
            dock: dockPrefs.readItems(), syncWithDock: RingItemSource.syncEnabled(),
            ownPinned: PinnedAppsStore.load())
        if let pinnedOverride { items.pinned = pinnedOverride }
        var running = AppMonitor.runningApps()
        running += RingDebugApps.extra(excluding: Set((items.pinned + running).map(\.id)))
        let defaults = UserDefaults.standard
        let slotSize = RingGeometry.loadSlotSize(from: defaults)
        popScale = RingMagnification.load(from: defaults).scale
        showsRunningDots = defaults.object(forKey: SettingsKey.runningDots) as? Bool ?? true
        model = RingModel(
            pinned: items.pinned, recent: items.recent, running: running,
            options: .load(from: defaults, dividerSpan: GlassTokens.Ring.dividerSpan))
        overflow = RingOverflow.plan(
            appEntries: model.appEntries, tail: model.tailEntries, mode: RingFullMode.load(),
            slotSize: slotSize, hasInnerRing: !model.innerEntries.isEmpty, maxPlatterRadius: maxPlatterRadius,
            innerCount: model.innerEntries.count)
        page = overflow.clamped(page: page)
        layOutRings(slotSize: slotSize)
        innerPlacements = RingLayout.place(
            model.innerEntries, startAngle: RingLayout.innerStartAngle(count: model.innerEntries.count))
    }

    func item(for placement: RingPlacement) -> RingItem? {
        guard case .item(let id) = placement.entry else { return nil }
        return model.item(id: id)
    }

    /// Per-placement angle offsets (degrees) that ease the hovered slot's neighbours aside along the arc of
    /// the ring they sit on. The push is the popped icon's growth on each side, so the gap beside it stays
    /// the resting gap.
    func hoverOffsets(in ring: [RingPlacement], step: Double, radius: Double) -> [Double] {
        let hoveredIndex = hoveredID.flatMap { id in ring.firstIndex { $0.entry == .item(id: id) } }
        let push = geometry.angle(forArc: geometry.slotSize * (popScale - 1) / 2, onTrack: radius)
        return RingHover.offsets(for: ring, hoveredIndex: hoveredIndex, step: step, push: push)
    }

    var hoverOffsets: [Double] {
        hoverOffsets(in: placements, step: geometry.stepAngle, radius: geometry.trackRadius)
    }

    var secondOffsets: [Double] {
        guard let radius = geometry.secondTrackRadius else { return [] }
        return hoverOffsets(in: secondPlacements, step: secondStep, radius: radius)
    }

    /// "Running" for running apps; nothing for everything else (counts for stacks/windows come later).
    var hubSubtitle: String? {
        if hoveredID == RingItem.bin.id { return BinText.subtitle(count: binCount) }
        guard let id = hoveredID, case .app(let app, _)? = model.item(id: id), app.isRunning else { return nil }
        if let preview = previewCount, preview.id == id {
            return preview.count == 1 ? "1 window" : "\(preview.count) windows"
        }
        return "Running"
    }

    var hubTitle: String? {
        guard let id = hoveredID, let item = model.item(id: id) else { return nil }
        switch item {
        case .app(let app, _): return app.name
        case .bin: return "Bin"
        case .inner(let inner): return inner.displayName
        }
    }
}
