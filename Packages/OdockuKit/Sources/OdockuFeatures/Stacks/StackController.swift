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
        let entries: [StackEntry]
        let placement: PreviewPanelLayout.Placement
        /// The clicked item's centre y; the fan's first icon lines up with it.
        let slotY: Double
        let screenHeight: Double
    }

    /// A list stack is popped as a stock menu by the panel controller.
    struct ListRequest {
        let folder: URL
        let entries: [StackEntry]
        /// Overlay-local top corner of the menu, on the side with room.
        let point: CGPoint
    }

    private(set) var target: Target?
    @ObservationIgnored var onList: (ListRequest) -> Void = { _ in }
    /// Called with the area (overlay coordinates) a fan or grid will cover, just before it is shown.
    @ObservationIgnored var onShow: (CGRect) -> Void = { _ in }
    /// Overlay-local (y down), set when the ring opens.
    @ObservationIgnored private(set) var ringCenter = CGPoint.zero
    @ObservationIgnored private var screenSize = CGSize.zero
    @ObservationIgnored private var pendingItem: InnerItem?
    /// Bumped on every open/close: a read that finishes after that is dropped.
    @ObservationIgnored private var generation = 0
    @ObservationIgnored private let reader: any FolderContentsReading

    private typealias S = GlassTokens.Stack

    init(reader: any FolderContentsReading = LiveFolderContentsReader()) { self.reader = reader }

    var isOpen: Bool { target != nil || pendingItem != nil }

    func configure(ringCenter: CGPoint, screenSize: CGSize) {
        close()
        self.ringCenter = ringCenter
        self.screenSize = screenSize
    }

    func close() {
        generation &+= 1
        pendingItem = nil
        target = nil
    }

    /// Click on a folder item: opens its stack, or closes it when it is the one already open.
    func toggle(
        item: InnerItem, folder: URL, slot: (centre: CGPoint, halfExtent: Double), platterRadius: Double,
        style: StackViewStyle = .load()
    ) {
        let wasOpen = (target?.item ?? pendingItem) == item
        close()
        guard !wasOpen else { return }
        pendingItem = item
        let token = generation
        Task { [weak self, reader] in
            let read = await reader.contents(of: folder)
            guard let self, self.generation == token else { return }
            self.pendingItem = nil
            let entries = StackSort.policy(for: item).sorted(read)
            self.present(item, folder, entries, style, slot, platterRadius)
        }
    }

    private func present(
        _ item: InnerItem, _ folder: URL, _ all: [StackEntry], _ style: StackViewStyle,
        _ slot: (centre: CGPoint, halfExtent: Double), _ platterRadius: Double
    ) {
        let available = Double(screenSize.height - 2 * S.screenMargin)
        var entries = all
        var size: (width: Double, height: Double)
        switch style {
        case .fan:
            entries = Array(
                all.prefix(
                    StackFanLayout.fittingEntries(
                        requested: all.count, maxItems: S.maxFanItems, step: Double(S.fanStep), availableHeight: available)))
            let fan = StackFanLayout.layout(
                count: entries.count + 1, maxItems: S.maxFanItems, step: Double(S.fanStep), bow: Double(S.fanBow),
                side: .trailing)
            size = (
                Double(S.iconSize * S.hoverScale + S.labelGap + S.labelMaxWidth) + fan.maxOffset,
                Double(entries.count + 1) * Double(S.fanStep))
        case .grid:
            let grid = StackGridLayout(count: all.count, maxColumns: S.gridMaxColumns, maxVisibleRows: S.gridMaxVisibleRows)
            size = (
                max(Double(S.gridMinWidth), Double(grid.columns) * Double(S.gridCellWidth) + 2 * Double(S.gridPadding)),
                Double(S.gridHeaderHeight) + Double(grid.visibleRows) * Double(S.gridCellHeight) + 2 * Double(S.gridPadding))
        case .list:
            size = (Double(S.listEstimate.width), Double(S.listEstimate.height))
        }
        let placement = PreviewPanelLayout.place(
            screen: (screenSize.width, screenSize.height), ringCenter: (ringCenter.x, ringCenter.y),
            platterRadius: platterRadius, slotCenter: (slot.centre.x, slot.centre.y), slotHalfExtent: slot.halfExtent,
            panel: size, gap: Double(S.gapFromRing), margin: Double(S.screenMargin))
        if style == .list {
            onList(ListRequest(folder: folder, entries: all, point: CGPoint(x: placement.x, y: placement.y)))
        } else {
            let next = Target(
                item: item, folder: folder, style: style, entries: entries, placement: placement, slotY: slot.centre.y,
                screenHeight: Double(screenSize.height))
            onShow(Self.area(of: next))
            target = next
        }
    }

    /// What `target` draws: its panel, and for a fan the full column its icons rise along.
    private static func area(of target: Target) -> CGRect {
        let p = target.placement
        let panel = CGRect(x: p.x, y: p.y, width: p.width, height: p.height)
        guard target.style == .fan else { return panel }
        let count = target.entries.count + 1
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
