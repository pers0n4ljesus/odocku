import Foundation

/// Decides whether a mouse button press should open the ring. Pure; evaluated on every `otherMouseDown`.
public struct MouseTriggerPolicy: Sendable, Equatable {
    /// CGEvent `mouseEventButtonNumber` values that trigger (middle = 2).
    public var enabledButtons: Set<Int64>
    public var disabledBundleIDs: Set<String>

    public static let middleButton: Int64 = 2

    public init(enabledButtons: Set<Int64> = [], disabledBundleIDs: Set<String> = []) {
        self.enabledButtons = enabledButtons
        self.disabledBundleIDs = disabledBundleIDs
    }

    /// Reads `middleClickTrigger` (default on) and `disabledApps` (default empty).
    public init(defaults: UserDefaults) {
        let middleOn = defaults.object(forKey: SettingsKey.middleClickTrigger) as? Bool ?? true
        self.init(
            enabledButtons: middleOn ? [Self.middleButton] : [],
            disabledBundleIDs: Set(defaults.stringArray(forKey: SettingsKey.disabledApps) ?? []))
    }

    public func shouldTrigger(button: Int64, frontmostBundleID: String?) -> Bool {
        guard enabledButtons.contains(button) else { return false }
        if let frontmostBundleID, disabledBundleIDs.contains(frontmostBundleID) { return false }
        return true
    }
}
