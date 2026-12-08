import AppKit
import CoreFoundation
import OdockuCore

/// `DockAutohideStore` over CFPreferences on `com.apple.dock`; restarts the Dock with SIGTERM (launchd relaunches it).
public struct LiveDockAutohideStore: DockAutohideStore {
    private static let domainName = "com.apple.dock"
    private var domain: CFString { Self.domainName as CFString }
    private enum Key {
        static let autohide = "autohide"
        static let delay = "autohide-delay"
        static let timeModifier = "autohide-time-modifier"
    }

    public init() {}

    public func read() -> DockAutohide {
        CFPreferencesAppSynchronize(domain)
        // Same layer SetAppValue writes (current user, any host): no global-domain or managed fallback,
        // so an absent key is saved as absent. Untyped `defaults write` stores strings; read those too.
        func raw(_ key: String) -> Any? {
            CFPreferencesCopyValue(key as CFString, domain, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
        }
        func bool(_ key: String) -> Bool? {
            switch raw(key) {
            case let n as NSNumber: n.boolValue
            case let s as NSString: s.boolValue
            default: nil
            }
        }
        func double(_ key: String) -> Double? {
            switch raw(key) {
            case let n as NSNumber: n.doubleValue
            case let s as NSString: s.doubleValue
            default: nil
            }
        }
        return DockAutohide(
            autohide: bool(Key.autohide), delay: double(Key.delay), timeModifier: double(Key.timeModifier))
    }

    public func write(_ value: DockAutohide) {
        func set(_ key: String, _ v: CFPropertyList?) { CFPreferencesSetAppValue(key as CFString, v, domain) }
        set(Key.autohide, value.autohide.map { $0 as NSNumber })
        set(Key.delay, value.delay.map { $0 as NSNumber })
        set(Key.timeModifier, value.timeModifier.map { $0 as NSNumber })
        CFPreferencesAppSynchronize(domain)
    }

    public var isManaged: Bool {
        [Key.autohide, Key.delay, Key.timeModifier].contains { CFPreferencesAppValueIsForced($0 as CFString, domain) }
    }

    public func restartDock() {
        for app in NSRunningApplication.runningApplications(withBundleIdentifier: Self.domainName) {
            kill(app.processIdentifier, SIGTERM)
        }
    }
}
