import Foundation
import Testing
@testable import OdockuCore

struct DockTileParserTests {
    private func tile(
        _ type: String? = "file-tile", bundle: String? = nil, label: String? = nil, url: String? = nil
    ) -> [String: Any] {
        var data: [String: Any] = [:]
        if let bundle { data["bundle-identifier"] = bundle }
        if let label { data["file-label"] = label }
        if let url { data["file-data"] = ["_CFURLString": url, "_CFURLStringType": 15] }
        var t: [String: Any] = ["tile-data": data]
        if let type { t["tile-type"] = type }
        return t
    }

    @Test func bundleIdentifierTile() {
        let apps = DockTileParser.apps(fromTiles: [
            tile(bundle: "md.obsidian", label: "Obsidian", url: "file:///Applications/Obsidian.app/")])
        #expect(apps.count == 1)
        #expect(apps[0].id == "md.obsidian")
        #expect(apps[0].name == "Obsidian")
        #expect(apps[0].isRunning == false)
    }

    @Test func pathIdWithoutTrailingSlash() {
        let apps = DockTileParser.apps(fromTiles: [tile(url: "file:///Applications/Foo.app/")])
        #expect(apps.first?.id == "/Applications/Foo.app")
    }

    @Test func skipsSpacersAndMalformed() {
        let apps = DockTileParser.apps(fromTiles: [
            tile("spacer-tile"), tile("small-spacer-tile"), tile("flex-spacer"),
            "junk", 3, tile(bundle: "a"), tile(url: "not a url"), tile(url: "https://x.com/a"),
            tile(bundle: "ok", url: "file:///Applications/Ok.app/"),
        ] as [Any])
        #expect(apps.map(\.id) == ["ok"])
    }

    @Test func missingTileTypeAccepted() {
        let apps = DockTileParser.apps(fromTiles: [tile(nil, bundle: "x", url: "file:///Applications/X.app/")])
        #expect(apps.count == 1)
    }

    @Test func labelFallback() {
        let apps = DockTileParser.apps(fromTiles: [tile(url: "file:///Applications/Some%20App.app/")])
        #expect(apps.first?.name == "Some App")
    }

    @Test func dedupeFirstWins() {
        let apps = DockTileParser.apps(fromTiles: [
            tile(bundle: "a", label: "One", url: "file:///Applications/A.app/"),
            tile(bundle: "a", label: "Two", url: "file:///Applications/A2.app/"),
        ])
        #expect(apps.count == 1)
        #expect(apps[0].name == "One")
    }

    @Test func finderPrepended() {
        let items = DockTileParser.items(
            persistentApps: [tile(bundle: "a", url: "file:///Applications/A.app/")], recentApps: nil, showRecents: nil)
        #expect(items.pinned.map(\.id) == ["com.apple.finder", "a"])
    }

    @Test func finderMovedToFront() {
        let items = DockTileParser.items(
            persistentApps: [
                tile(bundle: "a", url: "file:///Applications/A.app/"),
                tile(bundle: "com.apple.finder", label: "Finder", url: "file:///System/Library/CoreServices/Finder.app/"),
            ], recentApps: nil, showRecents: nil)
        #expect(items.pinned.map(\.id) == ["com.apple.finder", "a"])
    }

    @Test func nilInputs() {
        let items = DockTileParser.items(persistentApps: nil, recentApps: nil, showRecents: nil)
        #expect(items.pinned.map(\.id) == ["com.apple.finder"])
        #expect(items.recent.isEmpty)
        #expect(items.showRecents)
    }

    @Test func showRecentsFalse() {
        #expect(!DockTileParser.items(persistentApps: nil, recentApps: nil, showRecents: false).showRecents)
        #expect(!DockTileParser.items(persistentApps: nil, recentApps: nil, showRecents: NSNumber(value: 0)).showRecents)
        #expect(DockTileParser.items(persistentApps: nil, recentApps: nil, showRecents: "no").showRecents)
    }
}

@Suite struct TileSizeTests {
    @Test func readsNumbersAndClamps() {
        #expect(DockTileParser.slotSize(from: NSNumber(value: 64.0)) == 64)
        #expect(DockTileParser.slotSize(from: 50 as Int) == 50)
        #expect(DockTileParser.slotSize(from: NSNumber(value: 10)) == RingGeometry.minSlot)
        #expect(DockTileParser.slotSize(from: NSNumber(value: 500)) == RingGeometry.maxSlot)
    }
    @Test func missingOrGarbageIsDefault() {
        #expect(DockTileParser.slotSize(from: nil) == 48)
        #expect(DockTileParser.slotSize(from: "big") == 48)
        #expect(DockTileParser.items(persistentApps: nil, recentApps: nil, showRecents: nil, tileSize: 60).tileSize == 60)
    }
}
