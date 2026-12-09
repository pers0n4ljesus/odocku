import Foundation
import Testing
@testable import OdockuCore

@Suite struct PinnedAppsTests {
    private func makeDefaults() -> (UserDefaults, String) {
        let name = "odocku.test.\(UUID().uuidString)"
        return (UserDefaults(suiteName: name)!, name)
    }

    private let safari = AppItem(id: "com.apple.Safari", name: "Safari", url: URL(fileURLWithPath: "/Applications/Safari.app"), isRunning: true)
    private let notes = AppItem(id: "com.apple.Notes", name: "Notes", url: nil, isRunning: false)

    @Test func storeRoundTripDropsRunningState() {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        #expect(PinnedAppsStore.load(from: defaults) == nil)
        PinnedAppsStore.save([safari, notes], to: defaults)
        let loaded = PinnedAppsStore.load(from: defaults)
        #expect(loaded?.map(\.id) == ["com.apple.Safari", "com.apple.Notes"])
        #expect(loaded?.first?.url?.path == "/Applications/Safari.app")
        #expect(loaded?.first?.isRunning == false)
        #expect(loaded?.last?.url == nil)
    }

    @Test func emptyListIsKeptDistinctFromNever() {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        PinnedAppsStore.save([], to: defaults)
        #expect(PinnedAppsStore.load(from: defaults) == [])
    }

    @Test func syncSettingDefaultsOn() {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        #expect(RingItemSource.syncEnabled(defaults: defaults))
        defaults.set(false, forKey: SettingsKey.syncWithMacDock)
        #expect(!RingItemSource.syncEnabled(defaults: defaults))
    }

    @Test func sourceRules() {
        let dock = DockItems(pinned: [safari], recent: [notes], showRecents: true, tileSize: 50)
        #expect(RingItemSource.effective(dock: dock, syncWithDock: true, ownPinned: [notes]) == dock)
        let own = RingItemSource.effective(dock: dock, syncWithDock: false, ownPinned: [notes])
        #expect(own.pinned == [notes])
        #expect(own.recent == dock.recent && own.showRecents && own.tileSize == 50)
        #expect(RingItemSource.effective(dock: dock, syncWithDock: false, ownPinned: nil) == dock)
    }
}
