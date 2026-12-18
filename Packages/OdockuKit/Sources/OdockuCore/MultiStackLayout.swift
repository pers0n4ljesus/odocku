import Foundation

/// Pure non-overlapping placement for multiple simultaneously open folder stacks around the ring
/// (overlay-local points, y down).
public enum MultiStackLayout {
    public static let maxOpenStacks = 4

    public struct OccupiedRect: Equatable, Sendable {
        public let x: Double
        public let y: Double
        public let width: Double
        public let height: Double
        public let side: PreviewPanelLayout.Side

        public init(x: Double, y: Double, width: Double, height: Double, side: PreviewPanelLayout.Side) {
            self.x = x
            self.y = y
            self.width = width
            self.height = height
            self.side = side
        }
    }

    public static func place(
        screen: (width: Double, height: Double),
        ringCenter: (x: Double, y: Double),
        platterRadius: Double,
        slotCenter: (x: Double, y: Double),
        slotHalfExtent: Double,
        panel: (width: Double, height: Double),
        existing: [OccupiedRect],
        gap: Double,
        stackGap: Double,
        margin: Double
    ) -> PreviewPanelLayout.Placement {
        if existing.isEmpty {
            return PreviewPanelLayout.place(
                screen: screen, ringCenter: ringCenter, platterRadius: platterRadius, slotCenter: slotCenter,
                slotHalfExtent: slotHalfExtent, panel: panel, gap: gap, margin: margin)
        }

        let panelWidth = panel.width
        let panelHeight = min(panel.height, max(0, screen.height - 2 * margin))
        let trailingX = ringCenter.x + platterRadius + gap
        let leadingX = ringCenter.x - platterRadius - gap - panelWidth
        let trailingFits = trailingX >= margin && trailingX + panelWidth <= screen.width - margin
        let leadingFits = leadingX >= margin && leadingX + panelWidth <= screen.width - margin
        let naturalSide: PreviewPanelLayout.Side = slotCenter.x >= ringCenter.x ? .trailing : .leading

        let fittingSides = orderedSides(
            trailingFits: trailingFits, leadingFits: leadingFits, existing: existing, naturalSide: naturalSide)

        let pad = stackGap * 0.5
        for side in fittingSides {
            let x = side == .trailing ? trailingX : leadingX
            if let placement = placeOnSide(
                side, x: x, width: panelWidth, height: panelHeight, isNarrowed: false,
                slotY: slotCenter.y, screenHeight: screen.height, existing: existing,
                stackGap: stackGap, margin: margin, pad: pad)
            {
                return placement
            }
        }

        // Narrow display fallback: try narrowed placement on the least-occupied side before cascading.
        let rightEdge = ringCenter.x + platterRadius + gap
        let leftEdge = ringCenter.x - platterRadius - gap
        let allSides = orderedSides(
            trailingFits: true, leadingFits: true, existing: existing, naturalSide: naturalSide)
        for side in allSides {
            let available = max(0, side == .trailing ? screen.width - margin - rightEdge : leftEdge - margin)
            let narrowedWidth = min(panelWidth, available)
            guard narrowedWidth > 0 else { continue }
            let x = side == .trailing ? rightEdge : leftEdge - narrowedWidth
            if let placement = placeOnSide(
                side, x: x, width: narrowedWidth, height: panelHeight, isNarrowed: narrowedWidth < panelWidth,
                slotY: slotCenter.y, screenHeight: screen.height, existing: existing,
                stackGap: stackGap, margin: margin, pad: pad)
            {
                return placement
            }
        }

        // Final fallback when no non-overlapping spot fits anywhere: cascade slightly inside screen bounds.
        let base = PreviewPanelLayout.place(
            screen: screen, ringCenter: ringCenter, platterRadius: platterRadius, slotCenter: slotCenter,
            slotHalfExtent: slotHalfExtent, panel: panel, gap: gap, margin: margin)
        let offset = stackGap * Double(existing.count)
        let maxX = max(margin, screen.width - margin - base.width)
        let fallbackMaxY = max(margin, screen.height - margin - base.height)
        let shiftedX = base.side == .trailing ? base.x + offset : base.x - offset
        let x = min(max(shiftedX, margin), maxX)
        let y = min(max(base.y + offset, margin), fallbackMaxY)
        return PreviewPanelLayout.Placement(
            x: x, y: y, width: base.width, height: base.height, side: base.side, isNarrowed: base.isNarrowed)
    }

    private static func placeOnSide(
        _ side: PreviewPanelLayout.Side,
        x: Double,
        width: Double,
        height: Double,
        isNarrowed: Bool,
        slotY: Double,
        screenHeight: Double,
        existing: [OccupiedRect],
        stackGap: Double,
        margin: Double,
        pad: Double
    ) -> PreviewPanelLayout.Placement? {
        let maxY = max(margin, screenHeight - margin - height)
        let sideRects = existing.filter { $0.side == side }.sorted { $0.y < $1.y }
        let centeredY = min(max(slotY - height / 2, margin), maxY)
        var candidates: [Double] = [centeredY]
        candidates.append(contentsOf: sideRects.map { $0.y + $0.height + stackGap })
        candidates.append(contentsOf: sideRects.map { $0.y - stackGap - height })
        for candidateY in candidates {
            guard candidateY >= margin - 1e-9, candidateY + height <= screenHeight - margin + 1e-9 else {
                continue
            }
            let y = min(max(candidateY, margin), maxY)
            if !overlapsAny(x: x, y: y, width: width, height: height, existing: existing, pad: pad) {
                return PreviewPanelLayout.Placement(
                    x: x, y: y, width: width, height: height, side: side, isNarrowed: isNarrowed)
            }
        }
        return nil
    }

    /// Keeps an already-open stack anchored to its current side and top-y when navigating subfolders or reloading.
    public static func anchored(
        existingPlacement: PreviewPanelLayout.Placement,
        screen: (width: Double, height: Double),
        ringCenter: (x: Double, y: Double),
        platterRadius: Double,
        newPanel: (width: Double, height: Double),
        gap: Double,
        margin: Double
    ) -> PreviewPanelLayout.Placement {
        let side = existingPlacement.side
        let rightEdge = ringCenter.x + platterRadius + gap
        let leftEdge = ringCenter.x - platterRadius - gap
        let availableWidth = max(0, side == .trailing ? screen.width - margin - rightEdge : leftEdge - margin)
        let width = min(newPanel.width, availableWidth)
        let height = min(newPanel.height, max(0, screen.height - 2 * margin))
        let rawX = side == .trailing ? rightEdge : leftEdge - width
        let maxX = max(margin, screen.width - margin - width)
        let maxY = max(margin, screen.height - margin - height)
        let x = min(max(rawX, margin), maxX)
        let y = min(max(existingPlacement.y, margin), maxY)
        return PreviewPanelLayout.Placement(
            x: x, y: y, width: width, height: height, side: side, isNarrowed: width < newPanel.width)
    }

    private static func orderedSides(
        trailingFits: Bool,
        leadingFits: Bool,
        existing: [OccupiedRect],
        naturalSide: PreviewPanelLayout.Side
    ) -> [PreviewPanelLayout.Side] {
        var sides: [PreviewPanelLayout.Side] = []
        if trailingFits { sides.append(.trailing) }
        if leadingFits { sides.append(.leading) }
        let trailingCount = existing.filter { $0.side == .trailing }.count
        let leadingCount = existing.filter { $0.side == .leading }.count
        func count(_ side: PreviewPanelLayout.Side) -> Int {
            side == .trailing ? trailingCount : leadingCount
        }
        return sides.sorted { lhs, rhs in
            let lc = count(lhs)
            let rc = count(rhs)
            if lc != rc { return lc < rc }
            return lhs == naturalSide && rhs != naturalSide
        }
    }

    private static func overlapsAny(
        x: Double, y: Double, width: Double, height: Double, existing: [OccupiedRect], pad: Double
    ) -> Bool {
        for rect in existing {
            let rx = rect.x - pad
            let ry = rect.y - pad
            let rw = rect.width + 2 * pad
            let rh = rect.height + 2 * pad
            if x < rx + rw && x + width > rx && y < ry + rh && y + height > ry {
                return true
            }
        }
        return false
    }
}
