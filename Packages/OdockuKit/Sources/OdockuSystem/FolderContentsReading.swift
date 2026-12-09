import Foundation
import OdockuCore

/// Lists a folder's contents for a stack. Not main-actor: reading a big folder must not block the UI.
public protocol FolderContentsReading: Sendable {
    /// The folder's visible items (unsorted), or [] when it can't be read (e.g. no permission).
    func contents(of folder: URL) async -> [StackEntry]
}
