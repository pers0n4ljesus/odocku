import CoreFoundation
import Foundation
import OdockuCore

/// `DockPinsWriting` over CFPreferences. Existing tiles keep every key; the Dock is restarted to pick the change up.
public struct LiveDockPinsWriter: DockPinsWriting {
    public init() {}

    public func write(_ pinned: [AppItem]) -> Bool {
        let domain = DockProcess.bundleID as CFString
        let key = "persistent-apps" as CFString
        // A managed (MDM/profile) value can't be changed by us.
        guard !CFPreferencesAppValueIsForced(key, domain) else { return false }
        CFPreferencesAppSynchronize(domain)
        let original = CFPreferencesCopyAppValue(key, domain)
        let tiles = DockTileWriter.persistentApps(from: original, pinned: pinned)
        CFPreferencesSetAppValue(key, tiles as NSArray, domain)
        guard CFPreferencesAppSynchronize(domain) else { return false }
        DockProcess.restart()
        return true
    }
}
