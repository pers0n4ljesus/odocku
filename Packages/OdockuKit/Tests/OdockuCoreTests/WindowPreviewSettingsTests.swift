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

    @Test func cycleAdvancesInStableOrderAndWraps() {
        // Front to back: 7 is frontmost.
        let list = [window(7), window(3), window(9)]
        #expect(WindowCycle.next(in: list, frontID: 7)?.id == 9)
        #expect(WindowCycle.next(in: list, frontID: 9)?.id == 3)
        #expect(WindowCycle.next(in: list, frontID: 3)?.id == 7)
    }

    @Test func cycleWithoutFrontFocusesFirst() {
        let list = [window(7), window(3)]
        #expect(WindowCycle.next(in: list, frontID: nil)?.id == 7)
        #expect(WindowCycle.next(in: list, frontID: 99)?.id == 7)
        #expect(WindowCycle.next(in: [], frontID: nil) == nil)
        #expect(WindowCycle.next(in: [window(5)], frontID: 5)?.id == 5)
    }

    @Test func clickActionLoad() {
        let d = UserDefaults(suiteName: UUID().uuidString)!
        #expect(AppClickAction.load(defaults: d) == .bringAllForward)
        d.set("cycle", forKey: SettingsKey.clickAppWithWindows)
        #expect(AppClickAction.load(defaults: d) == .cycle)
        d.set("appExpose", forKey: SettingsKey.clickAppWithWindows)
        #expect(AppClickAction.load(defaults: d) == .bringAllForward)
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
