import Foundation

/// Pure edits of the pinned list. Finder (always first when present) is fixed: it can't be moved or removed,
/// and nothing can be placed before it.
public enum PinEdit {
    /// Moves `id` so it ends up at `index` of the resulting list (clamped).
    public static func moving(_ id: String, to index: Int, in pinned: [AppItem]) -> [AppItem] {
        guard id != DockTileParser.finderID, let from = pinned.firstIndex(where: { $0.id == id }) else { return pinned }
        var list = pinned
        let app = list.remove(at: from)
        list.insert(app, at: clamped(index, in: list))
        return list
    }

    /// Inserts `app` at `index` (clamped); already pinned → moved there instead.
    public static func inserting(_ app: AppItem, at index: Int, in pinned: [AppItem]) -> [AppItem] {
        guard app.id != DockTileParser.finderID else { return pinned }
        if pinned.contains(where: { $0.id == app.id }) { return moving(app.id, to: index, in: pinned) }
        var list = pinned
        list.insert(app, at: clamped(index, in: list))
        return list
    }

    /// Inserts `apps`, in order, into the gap at `gap` (an index into `pinned` before the edit). Apps already
    /// pinned are moved; one that sat before the gap doesn't push the rest over.
    public static func inserting(_ apps: [AppItem], atGap gap: Int, in pinned: [AppItem]) -> [AppItem] {
        var list = pinned
        var position = gap
        for app in apps where app.id != DockTileParser.finderID {
            if let from = list.firstIndex(where: { $0.id == app.id }) {
                list.remove(at: from)
                if from < position { position -= 1 }
            }
            position = clamped(position, in: list)
            list.insert(app, at: position)
            position += 1
        }
        return list
    }

    public static func removing(_ id: String, from pinned: [AppItem]) -> [AppItem] {
        id == DockTileParser.finderID ? pinned : pinned.filter { $0.id != id }
    }

    /// First index an app may take: 1 when Finder leads the list.
    public static func firstMovable(in pinned: [AppItem]) -> Int {
        pinned.first?.id == DockTileParser.finderID ? 1 : 0
    }

    /// `index` limited to `firstMovable...list.count`, where `list` is the list the app is inserted into.
    public static func clamped(_ index: Int, in list: [AppItem]) -> Int {
        min(max(index, firstMovable(in: list)), list.count)
    }
}
