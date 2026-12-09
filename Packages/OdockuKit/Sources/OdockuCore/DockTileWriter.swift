import Foundation

/// Builds the `persistent-apps` array for an edited pinned list. Pure; no AppKit.
/// Existing app tiles are kept byte-for-byte (every key, GUIDs included) and only reordered.
public enum DockTileWriter {
    private struct Group {
        let id: String
        let tile: [String: Any]
        /// Tiles that followed this app tile in the original: spacers, duplicates, anything unmanaged.
        /// A duplicate of an earlier app is unmanaged: removing the visible app leaves it be.
        var trailing: [[String: Any]] = []
    }

    public static func persistentApps(from original: Any?, pinned: [AppItem]) -> [[String: Any]] {
        var leading: [[String: Any]] = []
        var groups: [Group] = []
        var seen = Set<String>()
        for case let tile as [String: Any] in (original as? [Any]) ?? [] {
            let id = DockTileParser.tileID(tile).flatMap { $0 == DockTileParser.finderID ? nil : $0 }
            if let id, seen.insert(id).inserted {
                groups.append(Group(id: id, tile: tile))
            } else if groups.isEmpty {
                leading.append(tile)
            } else {
                groups[groups.count - 1].trailing.append(tile)
            }
        }

        var wanted: [AppItem] = []
        var wantedIDs = Set<String>()
        for app in pinned where app.id != DockTileParser.finderID && wantedIDs.insert(app.id).inserted {
            wanted.append(app)
        }

        // Re-anchor what trailed a removed app onto the nearest surviving app before it (or the front).
        var survivors: [Group] = []
        for group in groups {
            if wantedIDs.contains(group.id) {
                survivors.append(group)
            } else if survivors.isEmpty {
                leading += group.trailing
            } else {
                survivors[survivors.count - 1].trailing += group.trailing
            }
        }

        let existing = Dictionary(survivors.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var result = leading
        for app in wanted {
            if let group = existing[app.id] {
                result.append(group.tile)
                result += group.trailing
            } else if let tile = newTile(for: app) {
                result.append(tile)
            }
        }
        return result
    }

    static func newTile(for app: AppItem) -> [String: Any]? {
        guard let url = app.url else { return nil }
        var data: [String: Any] = [
            "file-label": app.name,
            "file-type": 41,
            "file-data": ["_CFURLString": url.absoluteString, "_CFURLStringType": 15] as [String: Any],
        ]
        if app.id != url.path { data["bundle-identifier"] = app.id }
        return ["tile-type": "file-tile", "tile-data": data]
    }
}
