import CoreGraphics
import Foundation
import OdockuCore

/// Sizing, non-overlapping placement, and bounding-area helpers for open stacks.
extension StackController {
    func buildTarget(
        item: InnerItem, navigation: FolderNavigation, extraFolders: [URL], entries: [StackEntry],
        style: StackViewStyle, slot: (centre: CGPoint, halfExtent: Double), platterRadius: Double,
        permissionDenied: Bool, anchoredTo existingPlacement: PreviewPanelLayout.Placement?,
        customSize: CGSize? = nil
    ) -> Target {
        let available = Double(screenSize.height - 2 * S.screenMargin)
        var visible = entries.count
        let size: (width: Double, height: Double)
        if permissionDenied && style != .list {
            visible = 0
            size = (Double(S.permissionCardWidth), Double(S.permissionCardHeight))
        } else {
            switch style {
            case .fan:
                visible = StackFanLayout.fittingEntries(
                    requested: entries.count, maxItems: S.maxFanItems, step: Double(S.fanStep),
                    availableHeight: available)
                let fan = StackFanLayout.layout(
                    count: visible + 1, maxItems: S.maxFanItems, step: Double(S.fanStep), bow: Double(S.fanBow),
                    side: .trailing)
                size = (
                    Double(S.iconSize * S.hoverScale + S.labelGap + S.labelMaxWidth) + fan.maxOffset,
                    Double(visible + 1) * Double(S.fanStep)
                )
            case .grid:
                let maxW = max(Double(S.gridMinWidth), Double(screenSize.width - 2 * S.screenMargin))
                let maxH = max(Double(S.gridMinHeight), Double(screenSize.height - 2 * S.screenMargin))
                let targetW = customSize.map { Double($0.width) } ?? Double(S.gridDefaultWidth)
                let targetH = customSize.map { Double($0.height) } ?? Double(S.gridDefaultHeight)
                size = StackGridLayout.resizedSize(
                    current: (targetW, targetH),
                    delta: (0, 0),
                    minSize: (Double(S.gridMinWidth), Double(S.gridMinHeight)),
                    maxSize: (maxW, maxH)
                )
            case .list:
                size = (Double(S.listEstimate.width), Double(S.listEstimate.height))
            }
        }
        let placement: PreviewPanelLayout.Placement
        if let existingPlacement {
            placement = MultiStackLayout.anchored(
                existingPlacement: existingPlacement,
                screen: (screenSize.width, screenSize.height),
                ringCenter: (ringCenter.x, ringCenter.y),
                platterRadius: platterRadius,
                newPanel: size,
                gap: Double(S.gapFromRing),
                margin: Double(S.screenMargin))
        } else if style == .list {
            placement = PreviewPanelLayout.place(
                screen: (screenSize.width, screenSize.height), ringCenter: (ringCenter.x, ringCenter.y),
                platterRadius: platterRadius, slotCenter: (slot.centre.x, slot.centre.y),
                slotHalfExtent: slot.halfExtent,
                panel: size, gap: Double(S.gapFromRing), margin: Double(S.screenMargin))
        } else {
            placement = MultiStackLayout.place(
                screen: (screenSize.width, screenSize.height), ringCenter: (ringCenter.x, ringCenter.y),
                platterRadius: platterRadius, slotCenter: (slot.centre.x, slot.centre.y),
                slotHalfExtent: slot.halfExtent,
                panel: size, existing: occupiedRects(excluding: item.id),
                gap: Double(S.gapFromRing), stackGap: Double(S.multiStackGap), margin: Double(S.screenMargin))
        }
        return Target(
            item: item, navigation: navigation, extraFolders: extraFolders, style: style, entries: entries,
            visibleCount: visible, customSize: customSize, placement: placement, slotCentre: slot.centre,
            slotHalfExtent: slot.halfExtent,
            screenHeight: Double(screenSize.height), permissionDenied: permissionDenied)
    }

    func resizeStack(id: String, size: CGSize) {
        guard let index = targetIndex(for: id) else { return }
        var target = targets[index]
        guard target.style == .grid, !target.permissionDenied else { return }
        let maxW = max(Double(S.gridMinWidth), Double(screenSize.width - 2 * S.screenMargin))
        let maxH = max(Double(S.gridMinHeight), Double(screenSize.height - 2 * S.screenMargin))
        let clamped = StackGridLayout.resizedSize(
            current: (Double(size.width), Double(size.height)),
            delta: (0, 0),
            minSize: (Double(S.gridMinWidth), Double(S.gridMinHeight)),
            maxSize: (maxW, maxH)
        )
        target.customSize = CGSize(width: clamped.width, height: clamped.height)
        target.placement = MultiStackLayout.anchored(
            existingPlacement: target.placement,
            screen: (screenSize.width, screenSize.height),
            ringCenter: (ringCenter.x, ringCenter.y),
            platterRadius: platterRadius,
            newPanel: clamped,
            gap: Double(S.gapFromRing),
            margin: Double(S.screenMargin)
        )
        targets[index] = target
        onShow(Self.area(of: target))
    }

    func occupiedRects(excluding excludedID: String? = nil) -> [MultiStackLayout.OccupiedRect] {
        targets.compactMap { target in
            guard target.id != excludedID else { return nil }
            let area = Self.area(of: target)
            return MultiStackLayout.OccupiedRect(
                x: Double(area.minX), y: Double(area.minY),
                width: Double(area.width), height: Double(area.height),
                side: target.placement.side)
        }
    }

    /// What `target` draws: its panel, and for a fan the full column its icons rise along.
    static func area(of target: Target) -> CGRect {
        let p = target.placement
        let panel = CGRect(x: p.x, y: p.y, width: p.width, height: p.height)
        guard !target.permissionDenied, target.style == .fan else { return panel }
        let count = target.visibleCount + 1
        let fan = StackFanLayout.layout(
            count: count, maxItems: S.maxFanItems, step: Double(S.fanStep), bow: Double(S.fanBow), side: p.side)
        let anchorY = p.y + p.height - Double(S.fanStep) / 2
        let dys = fan.items.map(\.dy)
        let icon = Double(S.iconSize * S.hoverScale)
        let top = anchorY + (dys.min() ?? 0) - icon
        let bottom = anchorY + (dys.max() ?? 0) + icon
        return panel.union(CGRect(x: p.x, y: top, width: p.width, height: bottom - top))
    }
}
