import Foundation

/// One row of an app's context menu. The ⌥ "Force Quit" alternate of `.quit` is a UI detail.
public enum AppMenuEntry: Equatable, Sendable {
    case window(WindowInfo, checked: Bool)
    case separator
    case keepInOdocku(checked: Bool)
    case showInFinder(enabled: Bool)
    case open
    case hide
    case quit
}

/// Pure description of the trimmed Dock-style app menu (DESIGN Interactions 8).
public enum AppMenuModel {
    /// - Parameters:
    ///   - canEditPins: true only when Odocku owns its pinned list (sync with the macOS Dock is off).
    ///   - isFrontmost: the app is the frontmost app; only then is its first window checkmarked.
    public static func entries(
        for app: AppItem, isPinned: Bool, canEditPins: Bool, isFrontmost: Bool, windows: [WindowInfo]
    ) -> [AppMenuEntry] {
        var entries: [AppMenuEntry] = []
        let showWindows = app.isRunning && !windows.isEmpty
        if showWindows {
            for (index, window) in windows.enumerated() {
                entries.append(.window(window, checked: isFrontmost && index == 0))
            }
            entries.append(.separator)
        }
        if canEditPins { entries.append(.keepInOdocku(checked: isPinned)) }
        entries.append(.showInFinder(enabled: app.url != nil))
        entries.append(.separator)
        if app.isRunning {
            entries.append(.hide)
            entries.append(.quit)
        } else {
            entries.append(.open)
        }
        return entries
    }
}
