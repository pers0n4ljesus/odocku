import Foundation

/// A system shortcut shown on the inner ring. `allCases` order is the display order.
public enum InnerItem: String, CaseIterable, Hashable, Sendable {
    case launchpad, downloads, documents, minimisedWindows, applications, settings

    /// Items enabled out of the box.
    public static let defaultEnabled: [InnerItem] = [.launchpad, .downloads, .documents, .minimisedWindows, .settings]

    public var id: String { "inner.\(rawValue)" }

    /// Name shown in the hub and to VoiceOver (design copy, British spelling).
    public var displayName: String {
        switch self {
        case .launchpad: "Launchpad"
        case .downloads: "Downloads"
        case .documents: "Documents"
        case .minimisedWindows: "Minimised windows"
        case .applications: "Applications"
        case .settings: "Settings"
        }
    }
}
