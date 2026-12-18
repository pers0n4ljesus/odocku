import Foundation
import OdockuCore

/// Lists a folder's contents for a stack. Not main-actor: reading a big folder must not block the UI.
public protocol FolderContentsReading: Sendable {
    /// Fast access probe (`opendir`/`closedir`). Blocks only when macOS shows the TCC Files & Folders alert.
    func probeAccess(of folder: URL) async -> FolderAccessStatus
    /// The folder's visible items (unsorted), or `.permissionDenied` when macOS blocks access.
    func readResult(of folder: URL) async -> FolderReadResult
    /// The folder's visible items (unsorted), or [] when it can't be read (e.g. no permission).
    func contents(of folder: URL) async -> [StackEntry]
}

extension FolderContentsReading {
    public func contents(of folder: URL) async -> [StackEntry] {
        switch await readResult(of: folder) {
        case .entries(let items): items
        case .permissionDenied: []
        }
    }
}
