import Darwin
import Foundation
import OdockuCore
import os

/// An actor, so async reads run off the main thread; it also remembers which folders already logged a failure.
public actor LiveFolderContentsReader: FolderContentsReading {
    private static let log = Logger(subsystem: "app.odocku", category: "stacks")
    private var loggedFailures: Set<String> = []

    public init() {}

    /// Runs off the Swift concurrency cooperative pool so a blocking TCC prompt never stalls cooperative threads or the actor.
    public nonisolated func probeAccess(of folder: URL) async -> FolderAccessStatus {
        await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                continuation.resume(returning: Self.probe(folder))
            }
        }
    }

    public func readResult(of folder: URL) async -> FolderReadResult {
        do {
            return .entries(try Self.read(folder))
        } catch {
            if FolderReadResult.isPermissionDenied(error) {
                return .permissionDenied
            }
            if loggedFailures.insert(folder.path).inserted {
                Self.log.error(
                    "Can't read \(folder.path, privacy: .public): \(error.localizedDescription, privacy: .public)")
            }
            return .entries([])
        }
    }

    /// Fast O(1) directory access check; blocks only when macOS presents the TCC Files & Folders consent dialog.
    public nonisolated static func probe(_ folder: URL) -> FolderAccessStatus {
        folder.withUnsafeFileSystemRepresentation { path in
            guard let path else { return .unreadable }
            if let dir = opendir(path) {
                closedir(dir)
                return .granted
            }
            let code = errno
            if code == EPERM || code == EACCES {
                return .denied
            }
            return .unreadable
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
