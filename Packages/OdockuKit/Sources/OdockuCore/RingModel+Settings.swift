import Foundation

extension RingModel.Options {
    /// Largest "Show recent apps" count offered in Settings.
    public static let maxRecentCount = 6

    /// Reads the Ring pane's content settings. Missing keys fall back to the registered defaults.
    /// `dividerSpan` is a design metric the caller supplies.
    public static func load(from defaults: UserDefaults = .standard, dividerSpan: Double = 1) -> RingModel.Options {
        func flag(_ key: String, _ fallback: Bool = true) -> Bool { defaults.object(forKey: key) as? Bool ?? fallback }
        let toggles: [(InnerItem, String)] = [
            (.launchpad, SettingsKey.showLaunchpad), (.downloads, SettingsKey.showDownloads),
            (.documents, SettingsKey.showDocuments), (.minimisedWindows, SettingsKey.showMinimisedWindows),
            (.applications, SettingsKey.showApplicationsFolder),
        ]
        let enabled = Set(toggles.filter { flag($0.1, InnerItem.defaultEnabled.contains($0.0)) }.map(\.0))
        // Settings is always present; `allCases` order puts it last.
        let items = InnerItem.allCases.filter { $0 == .settings || enabled.contains($0) }
        let count = (defaults.object(forKey: SettingsKey.recentAppsCount) as? Int) ?? Self().recentLimit
        return .init(
            showInnerRing: flag(SettingsKey.showInnerRing), innerItems: items,
            showRecent: flag(SettingsKey.showRecentApps), recentLimit: min(max(count, 1), maxRecentCount),
            dividerSpan: dividerSpan)
    }
}
