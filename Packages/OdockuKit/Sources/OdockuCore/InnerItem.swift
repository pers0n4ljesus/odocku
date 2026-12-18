import Foundation

/// A system shortcut or custom pinned folder shown on the inner ring.
public enum InnerItem: Hashable, Sendable {
    case applications
    case downloads
    case documents
    case custom(CustomFolder)
    case settings

    /// Built-in items in their canonical display order.
    public static let builtInCases: [InnerItem] = [.applications, .downloads, .documents, .settings]

    /// Built-in folder items in their canonical display order (placed before custom folders).
    public static let builtInFolderCases: [InnerItem] = [.applications, .downloads, .documents]

    /// Items enabled out of the box.
    public static let defaultEnabled: [InnerItem] = builtInCases

    public var id: String {
        switch self {
        case .applications: "inner.applications"
        case .downloads: "inner.downloads"
        case .documents: "inner.documents"
        case .custom(let folder): "inner.custom.\(folder.id.uuidString)"
        case .settings: "inner.settings"
        }
    }

    /// Name shown in the hub and to VoiceOver (design copy, British spelling).
    public var displayName: String {
        switch self {
        case .downloads: "Downloads"
        case .documents: "Documents"
        case .applications: "Applications"
        case .custom(let folder): folder.displayName
        case .settings: "Settings"
        }
    }
}
