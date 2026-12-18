import CoreGraphics
import Foundation
import OdockuCore

/// Spacebar Quick Look preview state and keyboard navigation for open fan and grid stacks.
extension StackController {
    var isQuickLookOpen: Bool { quickLookEntry != nil }
    var quickLookTarget: Target? { quickLookTargetID.flatMap { target(for: $0) } ?? activeTarget }

    func toggleQuickLook() -> Bool {
        if let current = quickLookEntry {
            if let target = activeTarget, !target.permissionDenied,
                let hovered = hoveredEntryURL, hovered != current.url,
                let next = target.entries.first(where: { $0.url == hovered })
            {
                openQuickLook(for: next, in: target.id)
                return true
            }
            closeQuickLook()
            return true
        }
        guard let target = activeTarget, !target.permissionDenied, !target.entries.isEmpty else { return false }
        guard
            let entry = hoveredEntryURL.flatMap({ url in target.entries.first { $0.url == url } })
                ?? target.visibleEntries.first
                ?? target.entries.first
        else { return false }
        openQuickLook(for: entry, in: target.id)
        return true
    }

    func openQuickLook(for entry: StackEntry, in targetID: String) {
        guard let target = target(for: targetID), !target.permissionDenied else { return }
        activeTargetID = targetID
        if quickLookPlacement == nil || quickLookTargetID != targetID {
            let area = Self.area(of: target)
            let placement = StackQuickLookLayout.place(
                screen: (Double(screenSize.width), Double(screenSize.height)),
                stackFrame: (Double(area.minX), Double(area.minY), Double(area.width), Double(area.height)),
                stackSide: target.placement.side,
                ringCenter: (Double(ringCenter.x), Double(ringCenter.y)),
                platterRadius: platterRadius,
                preferredSize: (Double(S.quickLookSize.width), Double(S.quickLookSize.height)),
                gap: Double(S.quickLookGap),
                margin: Double(S.screenMargin)
            )
            onShow(CGRect(x: placement.x, y: placement.y, width: placement.width, height: placement.height))
            quickLookPlacement = placement
        }
        quickLookTargetID = targetID
        quickLookEntry = entry
    }

    func closeQuickLook() {
        quickLookEntry = nil
        quickLookPlacement = nil
        quickLookTargetID = nil
    }

    func moveQuickLook(_ direction: PreviewGrid.Direction) -> Bool {
        guard isQuickLookOpen,
            let targetID = quickLookTargetID ?? activeTarget?.id,
            let index = targetIndex(for: targetID)
        else { return false }
        var target = targets[index]
        guard !target.entries.isEmpty else { return false }
        let currentIndex = quickLookEntry.flatMap { entry in target.entries.firstIndex { $0.url == entry.url } }
        let cellWidth = StackExplorerShortcuts.cellSize(forIconSize: stackIconSize).width
        let innerWidth = max(cellWidth, target.placement.width - 2 * Double(S.gridPadding))
        let columns = min(
            target.entries.count,
            StackGridLayout.columns(forWidth: innerWidth, cellWidth: cellWidth))
        guard
            let nextIndex = StackQuickLookLayout.nextIndex(
                current: currentIndex,
                count: target.entries.count,
                direction: direction,
                columns: columns,
                isGrid: target.style == .grid
            )
        else { return false }
        quickLookEntry = target.entries[nextIndex]
        if target.style == .fan, target.visibleCount > 0 {
            if nextIndex < target.offset {
                target.offset = nextIndex
                targets[index] = target
            } else if nextIndex >= target.offset + target.visibleCount {
                target.offset = nextIndex - target.visibleCount + 1
                targets[index] = target
            }
        }
        return true
    }

    func openQuickLookEntry() -> URL? {
        quickLookEntry?.url
    }
}
