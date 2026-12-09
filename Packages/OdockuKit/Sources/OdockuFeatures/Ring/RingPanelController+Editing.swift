import AppKit
import OdockuCore
import OdockuSystem

/// Committing edits of the pinned list. The ring stays open after an edit.
extension RingPanelController {
    func apply(_ edit: RingPinEdit) {
        let current = model.model.pinned
        var list = current
        switch edit {
        case .move(let id, let index): list = PinEdit.moving(id, to: index, in: list)
        case .remove(let id): list = PinEdit.removing(id, from: list)
        case .insert(let apps, let index):
            list = PinEdit.inserting(apps, atGap: index, in: list)
        }
        guard list.map(\.id) != current.map(\.id) else { return }
        commitPins(list)
    }

    /// Context menu's Keep in Odocku: pins (at the end) or unpins.
    func toggleKeep(_ app: AppItem) {
        commitPins(PinnedApps.toggling(app, in: model.model.pinned))
    }

    /// Sync on: the edit is held (and shown) until the ring closes, so one Dock restart covers a whole session
    /// of edits. Sync off: Odocku's own list, saved at once.
    private func commitPins(_ pinned: [AppItem]) {
        if RingItemSource.syncEnabled() {
            model.pinnedOverride = pinned
        } else {
            PinnedAppsStore.save(pinned)
        }
        model.reload()
    }

    /// Writes the held pinned list to the Dock (and restarts it). Called when the ring closes and at quit.
    public func flushPendingPins() {
        guard let pending = model.pinnedOverride else { return }
        model.pinnedOverride = nil
        guard RingItemSource.syncEnabled() else { return }
        if !pinsWriter.write(pending) {
            NSSound.beep()
            log.error("Could not write the Dock's persistent-apps (managed or write failed)")
        }
    }
}
