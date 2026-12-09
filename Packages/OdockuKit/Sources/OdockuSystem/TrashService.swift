import Foundation

/// The user's Bin (Trash): count, open, empty, drop-to-delete, unmount. Not main-actor: the slow calls
/// (file system, Apple events) must run off the main thread.
public protocol TrashService: Sendable {
    /// Items in the Bin, or nil when it can't be read without prompting (no Full Disk Access and no
    /// already-granted Finder Automation), or when a count is already in flight.
    func itemCount() async -> Int?
    /// Empties the Bin via Finder (first use shows the Automation prompt). False on failure or denial.
    func empty() async -> Bool
    @MainActor func openInFinder()
    func moveToTrash(_ urls: [URL]) async
    /// Unmounts just this volume (siblings on the same disk stay mounted).
    func unmount(_ volume: URL) async throws
}
