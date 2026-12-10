import Foundation
import Testing
@testable import OdockuCore

struct RingSettingsLoadTests {
    private func defaults() -> UserDefaults {
        let name = "odocku.test.\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        return d
    }

    @Test func defaultsMatchOptionsDefaults() {
        let o = RingModel.Options.load(from: defaults())
        #expect(o.showInnerRing && o.showRecent && o.recentLimit == 3)
        #expect(o.innerItems == InnerItem.defaultEnabled)
    }

    @Test func eachInnerItemCanBeTurnedOff() {
        for (item, key) in [
            (InnerItem.launchpad, SettingsKey.showLaunchpad), (.downloads, SettingsKey.showDownloads),
            (.documents, SettingsKey.showDocuments), (.minimisedWindows, SettingsKey.showMinimisedWindows),
        ] {
            let d = defaults(); d.set(false, forKey: key)
            let items = RingModel.Options.load(from: d).innerItems
            #expect(!items.contains(item) && items.contains(.settings))
        }
    }

    @Test func applicationsFolderCanBeTurnedOn() {
        let d = defaults(); d.set(true, forKey: SettingsKey.showApplicationsFolder)
        #expect(RingModel.Options.load(from: d).innerItems == InnerItem.allCases)
    }

    @Test func innerOrderIsFixedWithSettingsLast() {
        let d = defaults()
        d.set(true, forKey: SettingsKey.showApplicationsFolder)
        d.set(false, forKey: SettingsKey.showDownloads)
        let items = RingModel.Options.load(from: d).innerItems
        #expect(items == [.launchpad, .documents, .minimisedWindows, .applications, .settings])
    }

    @Test func recentOffAndCountClamp() {
        let d = defaults()
        d.set(false, forKey: SettingsKey.showRecentApps)
        #expect(!RingModel.Options.load(from: d).showRecent)
        d.set(99, forKey: SettingsKey.recentAppsCount)
        #expect(RingModel.Options.load(from: d).recentLimit == 6)
        d.set(0, forKey: SettingsKey.recentAppsCount)
        #expect(RingModel.Options.load(from: d).recentLimit == 1)
    }

    @Test func magnification() {
        let d = defaults()
        #expect(RingMagnification.load(from: d).scale == 1.6)
        d.set(false, forKey: SettingsKey.magnification)
        #expect(RingMagnification.load(from: d).scale == 1)
        d.set(true, forKey: SettingsKey.magnification)
        d.set(5.0, forKey: SettingsKey.magnificationAmount)
        #expect(RingMagnification.load(from: d).scale == 2.0)
    }

    @Test func iconSizeClamps() {
        let d = defaults()
        #expect(RingGeometry.loadSlotSize(from: d) == RingGeometry.defaultSlot)
        d.set(500.0, forKey: SettingsKey.iconSize)
        #expect(RingGeometry.loadSlotSize(from: d) == RingGeometry.maxSlot)
    }
}
