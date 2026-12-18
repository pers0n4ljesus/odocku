import AppKit
import Foundation

/// Reads and writes file URLs on the macOS general pasteboard (`⌘C` / `⌘V` / `⌥⌘V`).
@MainActor
public enum FileClipboard {
    public static func copy(_ urls: [URL]) {
        let fileURLs = urls.filter(\.isFileURL)
        guard !fileURLs.isEmpty else { return }
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.writeObjects(fileURLs as [NSURL])
    }

    public static func hasFileURLs() -> Bool {
        let options: [NSPasteboard.ReadingOptionKey: Any] = [.urlReadingFileURLsOnly: true]
        return NSPasteboard.general.canReadObject(forClasses: [NSURL.self], options: options)
    }

    public static func fileURLs() -> [URL] {
        let options: [NSPasteboard.ReadingOptionKey: Any] = [.urlReadingFileURLsOnly: true]
        return NSPasteboard.general.readObjects(forClasses: [NSURL.self], options: options) as? [URL] ?? []
    }
}
