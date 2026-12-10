import Foundation

/// Pure helpers for Dock notification badges (the Dock's `AXStatusLabel` per app tile).
public enum DockBadge {
    /// Trimmed label; nil when absent or empty.
    public static func normalize(_ raw: String?) -> String? {
        guard let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else { return nil }
        return trimmed
    }

    /// Path used to compare a Dock tile's URL with an app's URL.
    static func key(_ url: URL) -> String {
        var path = url.standardizedFileURL.resolvingSymlinksInPath().path
        while path.count > 1, path.hasSuffix("/") { path.removeLast() }
        return path
    }

    /// `AppItem.id` to label for every app whose Dock tile (matched by URL) has a badge.
    public static func match(labels: [URL: String], apps: [AppItem]) -> [String: String] {
        var byPath: [String: String] = [:]
        for (url, label) in labels {
            guard let label = normalize(label) else { continue }
            byPath[key(url)] = label
        }
        var result: [String: String] = [:]
        for app in apps {
            guard let url = app.url, let label = byPath[key(url)] else { continue }
            result[app.id] = label
        }
        return result
    }

    /// Accessibility text: digits read as a count, anything else as a plain notification.
    public static func accessibilityValue(_ label: String) -> String {
        guard label.allSatisfy(\.isNumber) else { return "notification" }
        return label == "1" ? "1 notification" : "\(label) notifications"
    }
}
