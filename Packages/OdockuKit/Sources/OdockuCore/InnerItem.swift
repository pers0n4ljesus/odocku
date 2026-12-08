import Foundation

/// A system shortcut shown on the inner ring. `allCases` order is the display order.
public enum InnerItem: String, CaseIterable, Hashable, Sendable {
    case launchpad, downloads, documents, minimisedWindows, applications

    /// Items enabled out of the box.
    public static let defaultEnabled: [InnerItem] = [.launchpad, .downloads, .documents, .minimisedWindows]

    public var id: String { "inner.\(rawValue)" }
}
