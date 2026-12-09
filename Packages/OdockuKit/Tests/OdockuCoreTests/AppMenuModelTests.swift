import Foundation
import Testing

@testable import OdockuCore

@Suite struct AppMenuModelTests {
    private func app(running: Bool, url: URL? = URL(fileURLWithPath: "/Applications/A.app")) -> AppItem {
        AppItem(id: "a", name: "A", url: url, isRunning: running)
    }

    private func window(_ id: UInt32) -> WindowInfo {
        WindowInfo(
            id: id, pid: 1, appID: "a", title: "W\(id)", frame: .init(x: 0, y: 0, width: 1, height: 1),
            isMinimized: false, isOnCurrentSpace: true, isAppHidden: false)
    }

    @Test func runningWithWindows() {
        let w = [window(1), window(2)]
        let e = AppMenuModel.entries(
            for: app(running: true), isPinned: true, canEditPins: true, isFrontmost: true, windows: w)
        #expect(
            e == [
                .window(w[0], checked: true), .window(w[1], checked: false), .separator,
                .keepInOdocku(checked: true), .showInFinder(enabled: true), .separator, .hide, .quit,
            ])
    }

    @Test func runningWithoutWindowsHasNoLeadingSeparator() {
        let e = AppMenuModel.entries(
            for: app(running: true), isPinned: false, canEditPins: false, isFrontmost: false, windows: [])
        #expect(e == [.showInFinder(enabled: true), .separator, .hide, .quit])
    }

    @Test func notRunning() {
        let e = AppMenuModel.entries(
            for: app(running: false), isPinned: false, canEditPins: true, isFrontmost: false, windows: [window(1)])
        #expect(e == [.keepInOdocku(checked: false), .showInFinder(enabled: true), .separator, .open])
    }

    @Test func syncOnHidesKeep() {
        let e = AppMenuModel.entries(
            for: app(running: false), isPinned: true, canEditPins: false, isFrontmost: false, windows: [])
        #expect(!e.contains(.keepInOdocku(checked: true)) && !e.contains(.keepInOdocku(checked: false)))
    }

    @Test func checkOnlyWhenFrontmost() {
        let w = [window(1)]
        let e = AppMenuModel.entries(
            for: app(running: true), isPinned: false, canEditPins: false, isFrontmost: false, windows: w)
        #expect(e.first == .window(w[0], checked: false))
    }

    @Test func nilURLDisablesShowInFinder() {
        let e = AppMenuModel.entries(
            for: app(running: false, url: nil), isPinned: false, canEditPins: false, isFrontmost: false, windows: [])
        #expect(e.contains(.showInFinder(enabled: false)))
    }

    @Test func toggleAddsRemovesKeepsOrder() {
        let a = AppItem(id: "a", name: "A", url: nil, isRunning: false)
        let b = AppItem(id: "b", name: "B", url: nil, isRunning: false)
        let c = AppItem(id: "c", name: "C", url: nil, isRunning: false)
        #expect(PinnedApps.toggling(c, in: [a, b]).map(\.id) == ["a", "b", "c"])
        #expect(PinnedApps.toggling(a, in: [a, b, c]).map(\.id) == ["b", "c"])
    }
}
