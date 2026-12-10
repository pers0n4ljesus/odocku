import CoreFoundation
import Foundation
import OdockuCore

/// `DockOptionsService` over CFPreferences: `com.apple.dock` for Dock keys, the global domain for the title bar.
public struct LiveDockOptionsService: DockOptionsService {
    private enum Key {
        static let minimizeEffect = "mineffect"
        static let showRecents = "show-recents"
        static let minimizeToApplication = "minimize-to-application"
        static let titleBarAction = "AppleActionOnDoubleClick"
        static let legacyMiniaturize = "AppleMiniaturizeOnDoubleClick"
    }

    private var dock: CFString { DockProcess.bundleID as CFString }
    private var global: CFString { kCFPreferencesAnyApplication }

    public init() {}

    public func read() -> DockOptions {
        CFPreferencesAppSynchronize(dock)
        CFPreferencesAppSynchronize(global)
        func value(_ key: String, _ domain: CFString) -> Any? { CFPreferencesCopyAppValue(key as CFString, domain) }
        return DockOptions(
            minimizeEffect: MinimizeEffect(prefValue: value(Key.minimizeEffect, dock)),
            titleBarDoubleClick: TitleBarDoubleClick(
                action: value(Key.titleBarAction, global), legacyMiniaturize: value(Key.legacyMiniaturize, global)),
            showRecents: (value(Key.showRecents, dock) as? Bool) ?? true,
            minimizeToApplication: (value(Key.minimizeToApplication, dock) as? Bool) ?? false)
    }

    public func apply(_ options: DockOptions) {
        let changes = DockOptions.changes(from: read(), to: options)
        func set(_ key: String, _ value: CFPropertyList, _ domain: CFString) {
            CFPreferencesSetAppValue(key as CFString, value, domain)
        }
        if let effect = changes.minimizeEffect { set(Key.minimizeEffect, effect.rawValue as CFString, dock) }
        if let recents = changes.showRecents { set(Key.showRecents, recents as NSNumber, dock) }
        if let toApp = changes.minimizeToApplication { set(Key.minimizeToApplication, toApp as NSNumber, dock) }
        if let action = changes.titleBarDoubleClick {
            set(Key.titleBarAction, action.rawValue as CFString, global)
            set(Key.legacyMiniaturize, action.legacyMiniaturize as NSNumber, global)
            CFPreferencesAppSynchronize(global)
        }
        if changes.restartDock {
            CFPreferencesAppSynchronize(dock)
            DockProcess.restart()
        }
    }
}
