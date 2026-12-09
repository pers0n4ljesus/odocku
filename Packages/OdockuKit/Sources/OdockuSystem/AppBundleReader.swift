import Foundation
import OdockuCore

/// Turns a dropped file URL into a pin-able app. Only `.app` bundles qualify.
public enum AppBundleReader {
    public static func appItem(at url: URL) -> AppItem? {
        guard url.isFileURL, url.pathExtension.lowercased() == "app" else { return nil }
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory), isDirectory.boolValue
        else { return nil }
        let bundleID = Bundle(url: url)?.bundleIdentifier.flatMap { $0.isEmpty ? nil : $0 }
        var name = FileManager.default.displayName(atPath: url.path)
        if name.lowercased().hasSuffix(".app") { name = String(name.dropLast(4)) }
        return AppItem(id: bundleID ?? url.path, name: name, url: url, isRunning: false)
    }
}
