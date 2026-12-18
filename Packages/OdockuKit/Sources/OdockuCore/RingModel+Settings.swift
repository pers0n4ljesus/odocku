import Foundation

extension RingModel.Options {
    /// Largest "Show recent apps" count offered in Settings.
    public static let maxRecentCount = 6

    /// Reads the Ring pane's content settings. Missing keys fall back to the registered defaults.
    /// `dividerSpan` is a design metric the caller supplies.
    public static func load(from defaults: UserDefaults = .standard, dividerSpan: Double = 1) -> RingModel.Options {
        func flag(_ key: String, _ fallback: Bool = true) -> Bool { defaults.object(forKey: key) as? Bool ?? fallback }
        let toggles: [(InnerItem, String)] = [
            (.applications, SettingsKey.showApplicationsFolder), (.downloads, SettingsKey.showDownloads),
            (.documents, SettingsKey.showDocuments),
        ]
        let enabled = Set(toggles.filter { flag($0.1, InnerItem.defaultEnabled.contains($0.0)) }.map(\.0))
        let builtInFolders = InnerItem.builtInFolderCases.filter(enabled.contains)
        let customFolders = CustomFolderStore.load(from: defaults).map(InnerItem.custom)
        // Settings is always present and last.
        let items = builtInFolders + customFolders + [.settings]
        let count = (defaults.object(forKey: SettingsKey.recentAppsCount) as? Int) ?? Self().recentLimit
        return .init(
            showInnerRing: flag(SettingsKey.showInnerRing), innerItems: items,
            showRecent: flag(SettingsKey.showRecentApps), recentLimit: min(max(count, 1), maxRecentCount),
            dividerSpan: dividerSpan)
    }
}
