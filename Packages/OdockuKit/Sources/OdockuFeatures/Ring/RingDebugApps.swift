import Foundation
import OdockuCore

/// Dev hook for seeing "ring full" without a huge Dock: `defaults write app.odocku.Odocku OdockuDebugExtraApps 30`
/// adds that many apps from /System/Applications to the ring as if they were running. Absent (0) in normal use.
enum RingDebugApps {
    static let key = "OdockuDebugExtraApps"

    static func extra(excluding ids: Set<String>, defaults: UserDefaults = .standard) -> [AppItem] {
        let count = defaults.integer(forKey: key)
        guard count > 0 else { return [] }
        let folder = URL(fileURLWithPath: "/System/Applications", isDirectory: true)
        let urls = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        return urls.filter { $0.pathExtension == "app" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
            .compactMap { url -> AppItem? in
                let id = Bundle(url: url)?.bundleIdentifier ?? url.path
                guard !ids.contains(id) else { return nil }
                return AppItem(id: id, name: url.deletingPathExtension().lastPathComponent, url: url, isRunning: false)
            }
            .prefix(count)
            .map { $0 }
    }
}
