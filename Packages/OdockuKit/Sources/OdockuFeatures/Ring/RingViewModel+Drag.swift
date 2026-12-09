import CoreGraphics
import Foundation
import OdockuCore
import OdockuSystem

/// Dragging app slots to reorder, remove or pin, and dropping apps from Finder.
extension RingViewModel {
    /// Offsets that reflow the pinned slots: the drag's while dragging, else the hover push.
    var slotOffsets: [Double] {
        guard let drag else { return hoverOffsets }
        guard let target = drag.target else { return Array(repeating: 0, count: placements.count) }
        return RingDrag.offsets(
            total: placements.count, pinnedCount: model.pinned.count, from: drag.from, target: target,
            step: geometry.stepAngle)
    }

    func canDrag(id: String) -> Bool {
        guard case .app(let app, _)? = model.item(id: id) else { return false }
        return app.id != DockTileParser.finderID
    }

    func dragChanged(id: String, location: CGPoint) {
        if drag == nil {
            guard canDrag(id: id), case .app(let app, _)? = model.item(id: id) else { return }
            hoveredID = nil  // hides previews
            pointerDrivesHover = true
            drag = RingDragState(app: app, from: model.pinned.firstIndex { $0.id == id }, location: location)
        }
        guard var state = drag, state.id == id else { return }
        let zone = RingDrag.zone(of: (location.x, location.y), geometry: geometry)
        state.location = location
        state.isOutside = zone == .outside
        state.target = zone == .band ? slotIndex(at: location, moving: state.from != nil) : nil
        drag = state
    }

    func dragEnded(location: CGPoint) {
        guard let state = drag else { return }
        let id = state.id
        dragChanged(id: id, location: location)
        let final = drag ?? state
        cancelDrag()
        let overBin = RingHitTest.itemID(
            at: (location.x, location.y), geometry: geometry, outer: placements, inner: innerPlacements)
            == RingItem.bin.id
        if final.isOutside || overBin {
            if final.from != nil { onPinEdit?(.remove(id)) }  // recents just snap back
        } else if let target = final.target, target != final.from {
            onPinEdit?(final.from != nil ? .move(id, to: target) : .insert([final.app], atGap: target))
        }
    }

    func cancelDrag() {
        guard drag != nil else { return }
        drag = nil
        pointerDrivesHover = false
    }

    /// Apps dropped from Finder pin at the gap nearest the drop (the end when past the pinned run).
    /// Returns whether any were apps.
    func dropFiles(_ urls: [URL], at location: CGPoint) -> Bool {
        let apps = urls.compactMap(AppBundleReader.appItem(at:))
        guard !apps.isEmpty else { return false }
        onPinEdit?(.insert(apps, atGap: slotIndex(at: location, moving: false) ?? model.pinned.count))
        return true
    }

    /// Pinned slot index for a point: the final index when moving a pinned app, an insertion gap otherwise
    /// (nil when that gap is beyond the pinned run).
    private func slotIndex(at point: CGPoint, moving: Bool) -> Int? {
        let pinnedPlacements = Array(placements.prefix(model.pinned.count))
        let angle = RingDrag.angle(of: (point.x, point.y), geometry: geometry)
        let first = PinEdit.firstMovable(in: model.pinned)
        if moving {
            let raw = RingDrag.insertionIndex(angle: angle, pinnedPlacements: pinnedPlacements, step: geometry.stepAngle)
            return min(max(raw, first), model.pinned.count - 1)
        }
        guard let gap = RingDrag.insertionGap(angle: angle, pinnedPlacements: pinnedPlacements, step: geometry.stepAngle)
        else { return nil }
        return max(gap, first)
    }
}
