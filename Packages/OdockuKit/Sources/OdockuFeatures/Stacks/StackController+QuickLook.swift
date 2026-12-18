import CoreGraphics
import Foundation
import OdockuCore

/// Spacebar Quick Look preview state and keyboard navigation for open fan and grid stacks.
extension StackController {
    var isQuickLookOpen: Bool { quickLookEntry != nil }

    func toggleQuickLook() -> Bool {
        guard let target, !target.permissionDenied, !target.entries.isEmpty else { return false }
        if let current = quickLookEntry {
            if let hovered = hoveredEntryURL, hovered != current.url,
                let next = target.entries.first(where: { $0.url == hovered })
            {
                quickLookEntry = next
                return true
            }
            closeQuickLook()
            return true
        }
        guard
            let entry = hoveredEntryURL.flatMap({ url in target.entries.first { $0.url == url } })
                ?? target.visibleEntries.first
                ?? target.entries.first
        else { return false }
        openQuickLook(for: entry)
        return true
    }

    func openQuickLook(for entry: StackEntry) {
        guard let target, !target.permissionDenied else { return }
        if quickLookPlacement == nil {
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
        quickLookEntry = entry
    }

    func closeQuickLook() {
        quickLookEntry = nil
        quickLookPlacement = nil
    }

    func moveQuickLook(_ direction: PreviewGrid.Direction) -> Bool {
        guard isQuickLookOpen, var target, !target.entries.isEmpty else { return false }
        let currentIndex = quickLookEntry.flatMap { entry in target.entries.firstIndex { $0.url == entry.url } }
        let columns = StackGridLayout(
            count: target.entries.count, maxColumns: S.gridMaxColumns, maxVisibleRows: S.gridMaxVisibleRows
        ).columns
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
                self.target = target
            } else if nextIndex >= target.offset + target.visibleCount {
                target.offset = nextIndex - target.visibleCount + 1
                self.target = target
            }
        }
        return true
    }

    func openQuickLookEntry() -> URL? {
        quickLookEntry?.url
    }
}
