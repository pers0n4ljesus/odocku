import Foundation

/// Tint colour for a custom pinned folder's icon chip.
public enum FolderTint: String, CaseIterable, Codable, Hashable, Sendable {
    case none
    case blue
    case indigo
    case purple
    case pink
    case red
    case orange
    case yellow
    case green
    case teal
    case cyan

    public var displayName: String {
        self == .none ? "Default" : rawValue.capitalized
    }
}
