import Foundation
import OdockuCore
import os

/// An actor, so async reads run off the main thread; it also remembers which folders already logged a failure.
public actor LiveFolderContentsReader: FolderContentsReading {
    private static let log = Logger(subsystem: "app.odocku", category: "stacks")
    private var loggedFailures: Set<String> = []

    public init() {}

    public func contents(of folder: URL) async -> [StackEntry] {
        do {
            return try Self.read(folder)
        } catch {
            if loggedFailures.insert(folder.path).inserted {
                Self.log.error("Can't read \(folder.path, privacy: .public): \(error.localizedDescription, privacy: .public)")
            }
            return []
        }
    }

    /// Synchronous read, also used for lazily filled submenus (one folder level, cheap).
    public nonisolated static func read(_ folder: URL) throws -> [StackEntry] {
        let keys: [URLResourceKey] = [
            .addedToDirectoryDateKey, .contentModificationDateKey, .isDirectoryKey, .isPackageKey, .localizedNameKey,
        ]
        let urls = try FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: keys, options: [.skipsHiddenFiles])
        return urls.map { url in
            let values = try? url.resourceValues(forKeys: Set(keys))
            return StackEntry(
                url: url, name: values?.localizedName ?? url.lastPathComponent,
                isDirectory: (values?.isDirectory ?? false) && !(values?.isPackage ?? false),
                dateAdded: values?.addedToDirectoryDate, dateModified: values?.contentModificationDate)
        }
    }
}
