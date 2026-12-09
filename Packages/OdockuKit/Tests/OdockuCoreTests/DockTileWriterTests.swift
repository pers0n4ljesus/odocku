import Foundation
import Testing

@testable import OdockuCore

@Suite struct DockTileWriterTests {
    private func tile(_ id: String, guid: Int = 0) -> [String: Any] {
        [
            "GUID": guid, "tile-type": "file-tile",
            "tile-data": [
                "bundle-identifier": id, "file-label": id,
                "file-data": ["_CFURLString": "file:///Applications/\(id).app/", "_CFURLStringType": 15],
            ] as [String: Any],
        ]
    }

    private let spacer: [String: Any] = ["tile-type": "spacer-tile", "GUID": 99]

    private func app(_ id: String, url: Bool = true) -> AppItem {
        AppItem(id: id, name: id, url: url ? URL(fileURLWithPath: "/Applications/\(id).app") : nil, isRunning: false)
    }

    private func ids(_ tiles: [[String: Any]]) -> [String] {
        tiles.map { DockTileParser.tileID($0) ?? ($0["tile-type"] as? String ?? "?") }
    }

    @Test func reorderKeepsDicts() {
        let out = DockTileWriter.persistentApps(from: [tile("a", guid: 1), tile("b", guid: 2)], pinned: [app("b"), app("a")])
        #expect(ids(out) == ["b", "a"])
        #expect(out[0]["GUID"] as? Int == 2 && out[1]["GUID"] as? Int == 1)
    }

    @Test func insertsMinimalTile() throws {
        let out = DockTileWriter.persistentApps(from: [tile("a")], pinned: [app("a"), app("n")])
        #expect(ids(out) == ["a", "n"])
        let data = try #require(out[1]["tile-data"] as? [String: Any])
        #expect(data["bundle-identifier"] as? String == "n")
        #expect(data["file-type"] as? Int == 41)
        let file = try #require(data["file-data"] as? [String: Any])
        #expect(file["_CFURLString"] as? String == "file:///Applications/n.app")
        #expect(file["_CFURLStringType"] as? Int == 15)
    }

    @Test func pathIDOmitsBundleIdentifier() throws {
        let item = AppItem(id: "/Applications/X.app", name: "X", url: URL(fileURLWithPath: "/Applications/X.app"), isRunning: false)
        let out = DockTileWriter.persistentApps(from: nil, pinned: [item])
        let data = try #require(out.first?["tile-data"] as? [String: Any])
        #expect(data["bundle-identifier"] == nil)
    }

    @Test func removeDropsTile() {
        let out = DockTileWriter.persistentApps(from: [tile("a"), tile("b"), tile("c")], pinned: [app("a"), app("c")])
        #expect(ids(out) == ["a", "c"])
    }

    @Test func spacersStayAnchored() {
        let original: [Any] = [spacer, tile("a"), tile("b"), spacer, tile("c")]
        let out = DockTileWriter.persistentApps(from: original, pinned: [app("c"), app("b"), app("a")])
        #expect(ids(out) == ["spacer-tile", "c", "b", "spacer-tile", "a"])
    }

    @Test func removedAnchorHandsTrailingToPrevious() {
        let original: [Any] = [tile("a"), tile("b"), spacer, tile("c")]
        let out = DockTileWriter.persistentApps(from: original, pinned: [app("a"), app("c")])
        #expect(ids(out) == ["a", "spacer-tile", "c"])
    }

    @Test func removedFirstAnchorHandsTrailingToFront() {
        let out = DockTileWriter.persistentApps(from: [tile("a"), spacer, tile("b")], pinned: [app("b")])
        #expect(ids(out) == ["spacer-tile", "b"])
    }

    @Test func duplicatesAreUnmanagedAndFollowTheirAnchor() {
        let original: [Any] = [tile("a"), tile("b"), tile("a", guid: 7), tile("c")]
        #expect(ids(DockTileWriter.persistentApps(from: original, pinned: [app("b"), app("a"), app("c")]))
            == ["b", "a", "a", "c"])
        // Removing the visible app drops only its own tile; the hidden duplicate stays.
        let out = DockTileWriter.persistentApps(from: original, pinned: [app("b"), app("c")])
        #expect(ids(out) == ["b", "a", "c"])
        #expect(out[1]["GUID"] as? Int == 7)
    }

    @Test func finderIsNeverWritten() {
        let out = DockTileWriter.persistentApps(from: [tile("a")], pinned: [app("com.apple.finder"), app("a")])
        #expect(ids(out) == ["a"])
    }

    @Test func skipsAppsWithoutURL() {
        let out = DockTileWriter.persistentApps(from: nil, pinned: [app("x", url: false), app("y")])
        #expect(ids(out) == ["y"])
    }

    @Test func nilAndGarbageOriginal() {
        #expect(DockTileWriter.persistentApps(from: nil, pinned: [app("a")]).count == 1)
        #expect(DockTileWriter.persistentApps(from: "junk", pinned: [app("a")]).count == 1)
        #expect(DockTileWriter.persistentApps(from: [1, "x", [String: Any]()], pinned: []).count == 1)  // empty dict kept
    }
}
