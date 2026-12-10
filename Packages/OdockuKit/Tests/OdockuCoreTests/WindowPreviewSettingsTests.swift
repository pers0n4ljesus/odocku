import Foundation
import Testing

@testable import OdockuCore

@Suite("Window preview settings")
struct WindowPreviewSettingsTests {
    private func window(
        _ id: UInt32, minimised: Bool = false, space: Bool = true, hidden: Bool = false
    ) -> WindowInfo {
        WindowInfo(
            id: id, pid: 1, appID: "a", title: "", frame: WindowFrame(x: 0, y: 0, width: 100, height: 100),
            isMinimized: minimised, isOnCurrentSpace: space, isAppHidden: hidden)
    }

    @Test func defaultFilterKeepsEverything() {
        let all = [window(1), window(2, minimised: true), window(3, space: false), window(4, hidden: true)]
        #expect(WindowFilter().apply(all) == all)
    }

    @Test func filterDropsEachKind() {
        let all = [window(1), window(2, minimised: true), window(3, space: false), window(4, hidden: true)]
        #expect(WindowFilter(includeMinimised: false).apply(all).map(\.id) == [1, 3, 4])
        #expect(WindowFilter(includeOtherSpaces: false).apply(all).map(\.id) == [1, 2, 4])
        #expect(WindowFilter(includeHiddenApps: false).apply(all).map(\.id) == [1, 2, 3])
    }

    @Test func filteringEverythingLeavesNothing() {
        let f = WindowFilter(includeMinimised: false, includeOtherSpaces: false, includeHiddenApps: false)
        #expect(f.apply([window(1, minimised: true), window(2, space: false)]).isEmpty)
    }

    @Test func filterLoadDefaultsToTrue() {
        let d = UserDefaults(suiteName: UUID().uuidString)!
        #expect(WindowFilter.load(defaults: d) == WindowFilter())
        d.set(false, forKey: SettingsKey.includeOtherSpaces)
        #expect(WindowFilter.load(defaults: d).includeOtherSpaces == false)
    }

    @Test func thumbnailSizeClampsAndKeepsAspect() {
        let d = UserDefaults(suiteName: UUID().uuidString)!
        #expect(ThumbnailSize.loadWidth(defaults: d) == 200)
        d.set(9999.0, forKey: SettingsKey.thumbnailSize)
        #expect(ThumbnailSize.loadWidth(defaults: d) == 320)
        d.set(10.0, forKey: SettingsKey.thumbnailSize)
        #expect(ThumbnailSize.loadWidth(defaults: d) == 140)
        #expect(ThumbnailSize.height(forWidth: 200) == 125)
    }
}
