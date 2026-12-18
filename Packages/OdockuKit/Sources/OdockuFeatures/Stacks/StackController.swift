import CoreGraphics
import Foundation
import Observation
import OdockuCore
import OdockuDesign
import OdockuSystem

/// The open stack (Downloads, Documents, Applications) beside the ring: reads the folder off the main thread,
/// sizes and places the result like the window previews, and drops late reads that no longer matter.
@MainActor
@Observable
final class StackController {
    struct Target {
        let item: InnerItem
        let folder: URL
        /// `.fan` or `.grid` (a list is a menu and never becomes a target).
        let style: StackViewStyle
        /// Every entry; a fan shows `visibleCount` of them starting at `offset` (the scroll wheel moves it).
        let entries: [StackEntry]
        let visibleCount: Int
        var offset = 0
        let placement: PreviewPanelLayout.Placement
        /// The clicked item's centre y; the fan's first icon lines up with it.
        let slotY: Double
        let screenHeight: Double
        /// True when macOS denied Files & Folders access; renders a glass permission card instead of entries.
        let permissionDenied: Bool

        init(
            item: InnerItem, folder: URL, style: StackViewStyle, entries: [StackEntry], visibleCount: Int,
            offset: Int = 0, placement: PreviewPanelLayout.Placement, slotY: Double, screenHeight: Double,
            permissionDenied: Bool = false
        ) {
            self.item = item
            self.folder = folder
            self.style = style
            self.entries = entries
            self.visibleCount = visibleCount
            self.offset = offset
            self.placement = placement
            self.slotY = slotY
            self.screenHeight = screenHeight
            self.permissionDenied = permissionDenied
        }

        /// What a fan draws now; a grid scrolls itself and draws all.
        var visibleEntries: [StackEntry] {
            style == .fan ? Array(entries.dropFirst(offset).prefix(visibleCount)) : entries
        }
        var canScroll: Bool { !permissionDenied && style == .fan && entries.count > visibleCount }
    }

    /// A list stack is popped as a stock menu by the panel controller.
    struct ListRequest {
        let folder: URL
        let entries: [StackEntry]
        /// Overlay-local top corner of the menu, on the side with room.
        let point: CGPoint
        let permissionDenied: Bool

        init(folder: URL, entries: [StackEntry], point: CGPoint, permissionDenied: Bool = false) {
            self.folder = folder
            self.entries = entries
            self.point = point
            self.permissionDenied = permissionDenied
        }
    }

    private(set) var target: Target?
    var thumbnails: [URL: CGImage] = [:]
    @ObservationIgnored var session: () -> Int = { 0 }
    @ObservationIgnored var onList: (ListRequest) -> Void = { _ in }
    /// Called with the area (overlay coordinates) a fan or grid will cover, just before it is shown.
    @ObservationIgnored var onShow: (CGRect) -> Void = { _ in }
    /// Called when probing folder access blocks long enough to indicate macOS is showing the TCC prompt.
    @ObservationIgnored var onPermissionPrompt: () -> Void = {}
    /// Overlay-local (y down), set when the ring opens.
    @ObservationIgnored private(set) var ringCenter = CGPoint.zero
    @ObservationIgnored private var screenSize = CGSize.zero
    @ObservationIgnored var scale = 2.0
    @ObservationIgnored private var pendingItem: InnerItem?
    /// Bumped on every open/close: a read that finishes after that is dropped.
    @ObservationIgnored var generation = 0
    @ObservationIgnored private let reader: any FolderContentsReading
    @ObservationIgnored let fileThumbnails: any FileThumbnailService
    @ObservationIgnored var thumbnailTask: Task<Void, Never>?

    typealias S = GlassTokens.Stack

    init(
        reader: any FolderContentsReading = LiveFolderContentsReader(),
        fileThumbnails: any FileThumbnailService = LiveFileThumbnailService()
    ) {
        self.reader = reader
        self.fileThumbnails = fileThumbnails
    }

    var isOpen: Bool { target != nil || pendingItem != nil }

    func configure(ringCenter: CGPoint, screenSize: CGSize, scale: Double = 2) {
        close()
        self.ringCenter = ringCenter
        self.screenSize = screenSize
        self.scale = scale
    }

    func close() {
        generation &+= 1
        thumbnailTask?.cancel()
        thumbnailTask = nil
        thumbnails = [:]
        pendingItem = nil
        target = nil
    }

    /// Click on a folder item: opens its stack, or closes it when it is the one already open.
    func toggle(
        item: InnerItem, folder: URL, extraFolders: [URL] = [], slot: (centre: CGPoint, halfExtent: Double),
        platterRadius: Double,
        style: StackViewStyle = .load()
    ) {
        let wasOpen = (target?.item ?? pendingItem) == item
        close()
        guard !wasOpen else { return }
        pendingItem = item
        let token = generation
        Task { [weak self, reader] in
            let promptTimer = Task { @MainActor [weak self] in
                try? await Task.sleep(for: .seconds(S.tccPromptDismissDelay))
                guard !Task.isCancelled, let self, self.generation == token else { return }
                self.onPermissionPrompt()
            }
            let status = await reader.probeAccess(of: folder)
            promptTimer.cancel()
            guard let self, self.generation == token else { return }
            if status == .denied {
                self.pendingItem = nil
                self.present(item, folder, [], style, slot, platterRadius, permissionDenied: true)
                return
            }
            switch await reader.readResult(of: folder) {
            case .permissionDenied:
                guard self.generation == token else { return }
                self.pendingItem = nil
                self.present(item, folder, [], style, slot, platterRadius, permissionDenied: true)
            case .entries(var read):
                for extra in extraFolders where FileManager.default.fileExists(atPath: extra.path) {
                    if case .entries(let more) = await reader.readResult(of: extra) {
                        let known = Set(read.map(\.url.lastPathComponent))
                        read += more.filter { !known.contains($0.url.lastPathComponent) }
                    }
                }
                guard self.generation == token else { return }
                self.pendingItem = nil
                let entries = StackSort.policy(for: item).sorted(read)
                self.present(item, folder, entries, style, slot, platterRadius, permissionDenied: false)
            }
        }
    }

    private func present(
        _ item: InnerItem, _ folder: URL, _ all: [StackEntry], _ style: StackViewStyle,
        _ slot: (centre: CGPoint, halfExtent: Double), _ platterRadius: Double,
        permissionDenied: Bool = false
    ) {
        let available = Double(screenSize.height - 2 * S.screenMargin)
        var visible = all.count
        var size: (width: Double, height: Double)
        if permissionDenied && style != .list {
            visible = 0
            size = (Double(S.permissionCardWidth), Double(S.permissionCardHeight))
        } else {
            switch style {
            case .fan:
                visible = StackFanLayout.fittingEntries(
                    requested: all.count, maxItems: S.maxFanItems, step: Double(S.fanStep), availableHeight: available)
                let fan = StackFanLayout.layout(
                    count: visible + 1, maxItems: S.maxFanItems, step: Double(S.fanStep), bow: Double(S.fanBow),
                    side: .trailing)
                size = (
                    Double(S.iconSize * S.hoverScale + S.labelGap + S.labelMaxWidth) + fan.maxOffset,
                    Double(visible + 1) * Double(S.fanStep)
                )
            case .grid:
                let grid = StackGridLayout(
                    count: all.count, maxColumns: S.gridMaxColumns, maxVisibleRows: S.gridMaxVisibleRows)
                size = (
                    max(
                        Double(S.gridMinWidth),
                        Double(grid.columns) * Double(S.gridCellWidth) + 2 * Double(S.gridPadding)),
                    Double(S.gridHeaderHeight) + Double(grid.visibleRows) * Double(S.gridCellHeight) + 2
                        * Double(S.gridPadding)
                )
            case .list:
                size = (Double(S.listEstimate.width), Double(S.listEstimate.height))
            }
        }
        let placement = PreviewPanelLayout.place(
            screen: (screenSize.width, screenSize.height), ringCenter: (ringCenter.x, ringCenter.y),
            platterRadius: platterRadius, slotCenter: (slot.centre.x, slot.centre.y), slotHalfExtent: slot.halfExtent,
            panel: size, gap: Double(S.gapFromRing), margin: Double(S.screenMargin))
        if style == .list {
            onList(
                ListRequest(
                    folder: folder, entries: all, point: CGPoint(x: placement.x, y: placement.y),
                    permissionDenied: permissionDenied))
        } else {
            let next = Target(
                item: item, folder: folder, style: style, entries: all, visibleCount: visible, placement: placement,
                slotY: slot.centre.y, screenHeight: Double(screenSize.height), permissionDenied: permissionDenied)
            onShow(Self.area(of: next))
            target = next
            if !permissionDenied, StackThumbnailPolicy.loadEnabled() {
                loadThumbnails(for: next, token: generation)
            }
        }
    }

    /// Scroll wheel over an open fan with more entries than fit: moves the window by `step` entries.
    func scrollFan(by step: Int) {
        guard var next = target, next.canScroll else { return }
        let offset = min(max(next.offset + step, 0), next.entries.count - next.visibleCount)
        guard offset != next.offset else { return }
        next.offset = offset
        target = next
    }

    /// What `target` draws: its panel, and for a fan the full column its icons rise along.
    private static func area(of target: Target) -> CGRect {
        let p = target.placement
        let panel = CGRect(x: p.x, y: p.y, width: p.width, height: p.height)
        guard !target.permissionDenied, target.style == .fan else { return panel }
        let count = target.visibleCount + 1
        let fan = StackFanLayout.layout(
            count: count, maxItems: S.maxFanItems, step: Double(S.fanStep), bow: Double(S.fanBow), side: p.side)
        let anchorY = StackFanLayout.anchorY(
            slotY: target.slotY, count: count, step: Double(S.fanStep), screenHeight: target.screenHeight,
            margin: Double(S.screenMargin))
        let dys = fan.items.map(\.dy)
        let icon = Double(S.iconSize * S.hoverScale)
        let top = anchorY + (dys.min() ?? 0) - icon
        let bottom = anchorY + (dys.max() ?? 0) + icon
        return panel.union(CGRect(x: p.x, y: top, width: p.width, height: bottom - top))
    }
}
