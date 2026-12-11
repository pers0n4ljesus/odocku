import Foundation
import Testing
@testable import OdockuCore

@Suite struct SettingsStoreTests {
    /// A throwaway defaults suite, removed when `done()` runs.
    struct Sandbox {
        let name = UUID().uuidString
        let defaults: UserDefaults
        var store: SettingsStore { SettingsStore(defaults: defaults) }
        init() { defaults = UserDefaults(suiteName: name)! }
        func done() { defaults.removePersistentDomain(forName: name) }
    }

    private func json(_ settings: String, format: String = "odocku-settings", version: Int = 1) -> Data {
        Data(#"{"format":"\#(format)","version":\#(version),"settings":\#(settings)}"#.utf8)
    }

    @Test func schemaCoversEveryKeyExactlyOnce() {
        let keys = SettingsSchema.all.map(\.key)
        #expect(Set(keys).count == keys.count)
        #expect(Set(keys) == Set(SettingsKey.all))
        #expect(Set(SettingsKey.all).count == SettingsKey.all.count)
    }

    @Test func welcomeGuideDefaultsToUnseen() {
        #expect(SettingsSchema.definition(for: SettingsKey.onboardingSeen)?.defaultValue == .bool(false))
    }

    @Test func schemaDefaultsMatchEnumDefaults() {
        func d(_ key: String) -> SettingValue? { SettingsSchema.definition(for: key)?.defaultValue }
        #expect(d(SettingsKey.hubStatsStyle) == .string(HubStatsStyle.default.rawValue))
        #expect(d(SettingsKey.ringAnchor) == .string(RingAnchor.default.rawValue))
        #expect(d(SettingsKey.hotCorner) == .string(HotCorner.default.rawValue))
        #expect(d(SettingsKey.otherMouseButton) == .string(OtherMouseButton.default.rawValue))
        #expect(d(SettingsKey.shortcutBehaviour) == .string(ShortcutBehaviour.default.rawValue))
        #expect(d(SettingsKey.stacksView) == .string(StackViewStyle.default.rawValue))
        #expect(d(SettingsKey.ringFullMode) == .string(RingFullMode.default.rawValue))
        #expect(d(SettingsKey.thumbnailSize) == .double(ThumbnailSize.defaultWidth))
    }

    @Test func registerDefaultsMakesAbsentKeysReadAsDefaults() {
        let box = Sandbox(); defer { box.done() }
        box.store.registerDefaults()
        #expect(box.defaults.bool(forKey: SettingsKey.showInMenuBar))
        #expect(!box.defaults.bool(forKey: SettingsKey.hideNativeDock))
        #expect(box.defaults.integer(forKey: SettingsKey.recentAppsCount) == 3)
        #expect(box.defaults.string(forKey: SettingsKey.theme) == "system")
    }

    @Test func roundTripReproducesEffectiveValues() throws {
        let a = Sandbox(), b = Sandbox(); defer { a.done(); b.done() }
        a.store.registerDefaults(); b.store.registerDefaults()
        a.defaults.set("dark", forKey: SettingsKey.theme)
        a.defaults.set(false, forKey: SettingsKey.runningDots)
        a.defaults.set(0.4, forKey: SettingsKey.previewHoverDelay)
        a.defaults.set(5, forKey: SettingsKey.recentAppsCount)
        a.defaults.set(["com.apple.Safari"], forKey: SettingsKey.disabledApps)
        ShortcutStore.save(KeyCombo(keyCode: 49, modifiers: [.command, .shift]), to: a.defaults)
        let data = try a.store.exportJSON()
        let report = try b.store.importJSON(data)
        #expect(report.skipped.isEmpty && report.ignored.isEmpty)
        #expect(try b.store.exportJSON() == data)
        #expect(b.defaults.string(forKey: SettingsKey.theme) == "dark")
        #expect(b.defaults.stringArray(forKey: SettingsKey.disabledApps) == ["com.apple.Safari"])
        #expect(ShortcutStore.load(from: b.defaults) == KeyCombo(keyCode: 49, modifiers: [.command, .shift]))
    }

    @Test func exportNestsShortcutJSONAndOmitsAbsentPins() throws {
        let box = Sandbox(); defer { box.done() }
        let data = try box.store.exportJSON()
        let root = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(root["format"] as? String == "odocku-settings")
        #expect(root["version"] as? Int == 1)
        let settings = try #require(root["settings"] as? [String: Any])
        #expect(settings[SettingsKey.shortcut] is [String: Any])
        #expect(settings[SettingsKey.ownPinnedApps] == nil)
        #expect(settings[SettingsKey.hideNativeDock] as? Bool == false)
    }

    @Test func clearedShortcutSurvivesRoundTrip() throws {
        let a = Sandbox(), b = Sandbox(); defer { a.done(); b.done() }
        ShortcutStore.save(nil, to: a.defaults)
        let data = try a.store.exportJSON()
        #expect(String(decoding: data, as: UTF8.self).contains(#""shortcut" : null"#))
        _ = try b.store.importJSON(data)
        #expect(ShortcutStore.load(from: b.defaults) == nil)
    }

    @Test func importRejectsWrongFormatOrVersion() {
        let box = Sandbox(); defer { box.done() }
        #expect(throws: SettingsStoreError.notSettingsFile) { try box.store.importJSON(Data("nope".utf8)) }
        #expect(throws: SettingsStoreError.notSettingsFile) { try box.store.importJSON(json("{}", format: "other")) }
        #expect(throws: SettingsStoreError.unsupportedVersion(2)) { try box.store.importJSON(json("{}", version: 2)) }
    }

    @Test func importIgnoresUnknownAndSkipsBadValues() throws {
        let box = Sandbox(); defer { box.done() }
        let report = try box.store.importJSON(json(#"""
        {"mystery": 1, "theme": "purple", "showInMenuBar": "yes", "runningDots": false,
         "recentAppsCount": 2.5, "magnificationAmount": "big", "hotCorner": "topLeft"}
        """#))
        #expect(report.ignored == ["mystery"])
        #expect(report.applied == ["hotCorner", "runningDots"])
        #expect(report.skipped.contains(.init(key: "theme", reason: .notAllowed("purple"))))
        #expect(report.skipped.contains(.init(key: "showInMenuBar", reason: .wrongType)))
        #expect(report.skipped.contains(.init(key: "recentAppsCount", reason: .wrongType)))
        #expect(report.skipped.contains(.init(key: "magnificationAmount", reason: .wrongType)))
        #expect(box.defaults.string(forKey: SettingsKey.hotCorner) == "topLeft")
        #expect(box.defaults.persistentDomain(forName: box.name)?[SettingsKey.theme] == nil)
    }

    @Test func resetKeepsPinsSyncSwitchAndWelcomeFlag() throws {
        let box = Sandbox(); defer { box.done() }
        box.store.registerDefaults()
        box.defaults.set(true, forKey: SettingsKey.hideNativeDock)
        box.defaults.set(false, forKey: SettingsKey.syncWithMacDock)
        box.defaults.set(Data("[]".utf8), forKey: SettingsKey.ownPinnedApps)
        box.defaults.set(true, forKey: SettingsKey.onboardingSeen)
        ShortcutStore.save(nil, to: box.defaults)
        box.store.reset()
        let stored = box.defaults.persistentDomain(forName: box.name) ?? [:]
        #expect(Set(stored.keys) == [SettingsKey.syncWithMacDock, SettingsKey.ownPinnedApps, SettingsKey.onboardingSeen])
        #expect(!box.defaults.bool(forKey: SettingsKey.hideNativeDock))
        #expect(ShortcutStore.load(from: box.defaults) == .default)
    }
}
