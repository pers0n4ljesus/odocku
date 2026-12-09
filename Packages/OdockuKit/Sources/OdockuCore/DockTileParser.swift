import Foundation

/// Turns raw `com.apple.dock` preference values into `AppItem`s. Pure; no AppKit.
public enum DockTileParser {
    public static let finderID = "com.apple.finder"

    static var finder: AppItem {
        AppItem(
            id: finderID, name: "Finder",
            url: URL(string: "file:///System/Library/CoreServices/Finder.app"), isRunning: false)
    }

    public static func apps(fromTiles tiles: Any?) -> [AppItem] {
        guard let tiles = tiles as? [Any] else { return [] }
        var seen = Set<String>()
        var result: [AppItem] = []
        for case let tile as [String: Any] in tiles {
            guard let id = tileID(tile), let data = tile["tile-data"] as? [String: Any],
                  let url = fileURL(data)
            else { continue }
            let label = (data["file-label"] as? String).flatMap { $0.isEmpty ? nil : $0 }
            let name = label ?? url.deletingPathExtension().lastPathComponent
            guard seen.insert(id).inserted else { continue }
            result.append(AppItem(id: id, name: name, url: url, isRunning: false))
        }
        return result
    }

    /// Identity of a file tile: its bundle identifier, else the file path; nil for anything that isn't a
    /// file tile with a file URL (spacers, folders, URLs).
    public static func tileID(_ tile: [String: Any]) -> String? {
        if let type = tile["tile-type"] as? String, type != "file-tile" { return nil }
        guard let data = tile["tile-data"] as? [String: Any], let url = fileURL(data) else { return nil }
        return (data["bundle-identifier"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? url.path
    }

    private static func fileURL(_ data: [String: Any]) -> URL? {
        guard let fileData = data["file-data"] as? [String: Any],
              let urlString = fileData["_CFURLString"] as? String,
              let url = URL(string: urlString), url.isFileURL, !url.path.isEmpty
        else { return nil }
        return url
    }

    public static func items(persistentApps: Any?, recentApps: Any?, showRecents: Any?, tileSize: Any? = nil) -> DockItems {
        var pinned = apps(fromTiles: persistentApps)
        if let index = pinned.firstIndex(where: { $0.id == finderID }) {
            pinned.insert(pinned.remove(at: index), at: 0)
        } else {
            pinned.insert(finder, at: 0)
        }
        let show: Bool
        if let flag = showRecents as? Bool { show = flag } else { show = true }
        return DockItems(pinned: pinned, recent: apps(fromTiles: recentApps), showRecents: show, tileSize: slotSize(from: tileSize))
    }

    /// `tilesize` as NSNumber/Double/Int; missing or garbage → Dock default; clamped to the ring's range.
    public static func slotSize(from value: Any?) -> Double {
        guard let number = value as? NSNumber, !(value is Bool) else { return RingGeometry.defaultSlot }
        let d = number.doubleValue
        return d.isFinite ? RingGeometry.clampedSlot(d) : RingGeometry.defaultSlot
    }
}
