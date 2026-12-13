import Foundation

/// A system shortcut shown on the inner ring. `allCases` order is the display order.
public enum InnerItem: String, CaseIterable, Hashable, Sendable {
    case applications, downloads, documents, settings

    /// Items enabled out of the box.
    public static let defaultEnabled: [InnerItem] = [.applications, .downloads, .documents, .settings]

    public var id: String { "inner.\(rawValue)" }

    /// Name shown in the hub and to VoiceOver (design copy, British spelling).
    public var displayName: String {
        switch self {
        case .downloads: "Downloads"
        case .documents: "Documents"
        case .applications: "Applications"
        case .settings: "Settings"
        }
    }
}
