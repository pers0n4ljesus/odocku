import Foundation

/// What clicking an inner-ring item opens.
public enum InnerTarget: Equatable, Sendable {
    /// An application bundle to launch or activate.
    case app(URL)
    /// A folder: opens as a stack on click (Finder via the stack's "Open in Finder").
    case folder(URL)
    /// Odocku's own Settings window. The ring's view opens it (SwiftUI owns `openSettings`).
    case settings
    /// Nothing yet: needs a service from a later milestone.
    case unavailable
}

extension InnerItem {
    /// macOS 26 replaced Launchpad with the Apps launcher (`com.apple.apps.launcher`).
    public static let appsLauncherURL = URL(fileURLWithPath: "/System/Applications/Apps.app", isDirectory: true)
    public static let applicationsURL = URL(fileURLWithPath: "/Applications", isDirectory: true)

    /// The target for this item. Folder names on disk are not localised, so they hang off `home`.
    public func target(home: URL = FileManager.default.homeDirectoryForCurrentUser) -> InnerTarget {
        switch self {
        case .launchpad: .app(Self.appsLauncherURL)
        case .downloads: .folder(home.appending(path: "Downloads", directoryHint: .isDirectory))
        case .documents: .folder(home.appending(path: "Documents", directoryHint: .isDirectory))
        case .applications: .folder(Self.applicationsURL)
        case .settings: .settings
        // Restoring minimised windows needs Accessibility (M2) and the window service (M4).
        case .minimisedWindows: .unavailable
        }
    }
}
