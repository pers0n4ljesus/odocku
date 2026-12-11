import CoreGraphics
import Foundation
import OdockuCore
import OdockuSystem

/// Dragging app slots to reorder, remove or pin, and dropping apps from Finder.
///
/// Reordering only maps onto the first ring (page 0 when paging): those slots are the leading pinned apps, so
/// slot index = pinned index. A pinned app dragged from the second ring or another page can be removed (drop
/// outside) but any other drop snaps back; the pinned list is never edited by a position it can't map.
extension RingViewModel {
    /// Leading pinned apps whose slots are on the first ring now (0 on a later page).
    var reorderablePinned: Int {
        if overflow.kind == .pages && page > 0 { return 0 }
        return min(model.pinned.count, placements.prefix { if case .item = $0.entry { true } else { false } }.count)
    }

    /// Offsets that reflow the pinned slots: the drag's while dragging, else the hover push.
    var slotOffsets: [Double] {
        guard let drag else { return hoverOffsets }
        guard let target = drag.target else { return Array(repeating: 0, count: placements.count) }
        return RingDrag.offsets(
            total: placements.count, pinnedCount: reorderablePinned, from: drag.from, target: target,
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
            onDragBegan?()
        }
        guard var state = drag, state.id == id else { return }
        let zone = RingDrag.zone(of: (location.x, location.y), geometry: geometry)
        state.location = location
        state.isOutside = zone == .outside
        state.target = zone == .band ? slotIndex(at: location, from: state.from) : nil
        drag = state
    }

    func dragEnded(location: CGPoint) {
        guard let state = drag else { return }
        let id = state.id
        dragChanged(id: id, location: location)
        let final = drag ?? state
        cancelDrag()
        let overBin = itemID(at: (location.x, location.y)) == RingItem.bin.id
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
        onPinEdit?(.insert(apps, atGap: slotIndex(at: location, from: nil) ?? model.pinned.count))
        return true
    }

    /// Pinned slot index for a point on the first ring: the final index when moving a pinned app (`from`), an
    /// insertion gap otherwise (nil when that gap is beyond the pinned run, or the point is off the first ring).
    private func slotIndex(at point: CGPoint, from: Int?) -> Int? {
        let count = reorderablePinned
        let distance = hypot(point.x - geometry.center.x, point.y - geometry.center.y)
        guard count > 0 else { return nil }
        if geometry.hasSecondRing, distance < geometry.outerBandInnerRadius || distance > geometry.firstBandOuterRadius {
            return nil  // over the second ring: nothing there maps to a pinned slot
        }
        let pinnedPlacements = Array(placements.prefix(count))
        let angle = RingDrag.angle(of: (point.x, point.y), geometry: geometry)
        let first = PinEdit.firstMovable(in: model.pinned)
        if let from {
            guard from < count else { return nil }
            let raw = RingDrag.insertionIndex(angle: angle, pinnedPlacements: pinnedPlacements, step: geometry.stepAngle)
            return min(max(raw, first), count - 1)
        }
        guard let gap = RingDrag.insertionGap(angle: angle, pinnedPlacements: pinnedPlacements, step: geometry.stepAngle)
        else { return nil }
        return max(gap, first)
    }
}
