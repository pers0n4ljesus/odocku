import Foundation

/// Outcome of a fast `opendir` probe on a folder before listing its contents.
public enum FolderAccessStatus: Equatable, Sendable {
    case granted
    case denied
    case unreadable
}
