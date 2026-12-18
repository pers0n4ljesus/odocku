import Foundation

/// How a stack orders its entries, like the macOS Dock's defaults. `.name` groups folders before files.
public enum StackSort: Equatable, Sendable {
    /// Newest first by date added, falling back to date modified (Downloads).
    case dateAdded
    /// Finder-style name order with folders grouped first (Documents, Applications, subfolders).
    case name

    public static func policy(for item: InnerItem, isAtRoot: Bool = true) -> StackSort {
        isAtRoot && item == .downloads ? .dateAdded : .name
    }

    public func sorted(_ entries: [StackEntry]) -> [StackEntry] {
        switch self {
        case .name:
            return entries.sorted { a, b in
                if a.isDirectory != b.isDirectory {
                    return a.isDirectory
                }
                return Self.nameOrder(a, b)
            }
        case .dateAdded:
            return entries.sorted { a, b in
                switch (a.dateAdded ?? a.dateModified, b.dateAdded ?? b.dateModified) {
                case (let x?, let y?) where x != y: return x > y
                case (nil, _?): return false
                case (_?, nil): return true
                default: return Self.nameOrder(a, b)
                }
            }
        }
    }

    private static func nameOrder(_ a: StackEntry, _ b: StackEntry) -> Bool {
        a.name.localizedStandardCompare(b.name) == .orderedAscending
    }
}
