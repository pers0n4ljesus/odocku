import Foundation

/// What clicking an inner-ring item opens.
public enum InnerTarget: Equatable, Sendable {
    /// An application bundle to launch or activate.
    case app(URL)
    /// A folder: opens as a stack on click (Finder via the stack's "Open in Finder").
    case folder(URL)
    /// Odocku's own Settings window (`AppCoordinator.showSettings`).
    case settings
    /// Nothing yet: needs a service from a later milestone.
    case unavailable
}

extension InnerItem {
    public static let applicationsURL = URL(fileURLWithPath: "/Applications", isDirectory: true)

    /// Where the user-level Applications folder lives, for items whose stack merges two folders.
    public func extraStackFolders(home: URL = FileManager.default.homeDirectoryForCurrentUser) -> [URL] {
        self == .applications ? [home.appending(path: "Applications", directoryHint: .isDirectory)] : []
    }

    /// The target for this item. Folder names on disk are not localised, so they hang off `home`.
    public func target(home: URL = FileManager.default.homeDirectoryForCurrentUser) -> InnerTarget {
        switch self {
        case .downloads: .folder(home.appending(path: "Downloads", directoryHint: .isDirectory))
        case .documents: .folder(home.appending(path: "Documents", directoryHint: .isDirectory))
        case .applications: .folder(Self.applicationsURL)
        case .custom(let folder): .folder(folder.url)
        case .settings: .settings
        }
    }
}
