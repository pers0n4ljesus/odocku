import Testing
@testable import OdockuCore

struct WindowListMergerTests {
    private let frame = WindowFrame(x: 0, y: 0, width: 800, height: 600)

    private func cg(
        _ id: UInt32, layer: Int = 0, alpha: Double = 1, frame: WindowFrame? = nil, title: String? = nil,
        onScreen: Bool = true, onAnySpace: Bool? = nil, onCurrentSpace: Bool? = nil
    ) -> CGWindowRecord {
        CGWindowRecord(
            id: id, layer: layer, alpha: alpha, frame: frame ?? self.frame, title: title, isOnScreen: onScreen,
            isOnAnySpace: onAnySpace, isOnCurrentSpace: onCurrentSpace)
    }

    private func ax(_ id: UInt32?, _ title: String = "", frame: WindowFrame? = nil, minimized: Bool = false) -> AXWindowRecord {
        AXWindowRecord(id: id, title: title, frame: frame, isMinimized: minimized)
    }

    private func merge(_ cgs: [CGWindowRecord], _ axs: [AXWindowRecord] = [], hidden: Bool = false) -> [WindowInfo] {
        WindowListMerger.merge(cg: cgs, ax: axs, appHidden: hidden, appID: "com.x", appName: "X", pid: 7)
    }

    @Test func filtersLayerAlphaAndSize() {
        let small = WindowFrame(x: 0, y: 0, width: 49, height: 600)
        let result = merge([cg(1, layer: 25), cg(2, alpha: 0), cg(3, frame: small), cg(4)], [ax(4, "ok")])
        #expect(result.map(\.id) == [4])
    }

    @Test func dedupesDuplicateIDs() {
        #expect(merge([cg(1, title: "a"), cg(1, title: "b")]).map(\.id) == [1])
    }

    @Test func dropsUnmatchedOffscreenUntitled() {
        #expect(merge([cg(1, onScreen: false), cg(2, title: "t", onScreen: false), cg(3, onScreen: false)], [ax(3, "w")]).map(\.id) == [2, 3])
    }

    @Test func titleFallbackChain() {
        let result = merge([cg(1, title: "cg"), cg(2, title: "cg2"), cg(3)], [ax(1, "ax"), ax(2, "")])
        #expect(result.map(\.title) == ["ax", "cg2", "X"])
    }

    @Test func minimisedFlagsAndOrdering() {
        let result = merge(
            [cg(1, title: "space", onScreen: false), cg(2, onScreen: false), cg(3, title: "front")],
            [ax(2, "min", minimized: true), ax(3, "front")])
        #expect(result.map(\.id) == [3, 1, 2])
        #expect(result[0].isFaded == false)
        #expect(result[1].isOnCurrentSpace == false && result[1].isFaded)
        #expect(result[2].isMinimized && result[2].isOnCurrentSpace && result[2].isFaded)
    }

    @Test func hiddenAppWindowsAreFadedNotOtherSpace() {
        let result = merge([cg(1, title: "a", onScreen: false)], hidden: true)
        #expect(result[0].isAppHidden && result[0].isOnCurrentSpace && result[0].isFaded)
    }

    @Test func matchesByTitleAndFrameWhenIDUnavailable() {
        let result = merge([cg(1, title: "doc")], [ax(nil, "doc", frame: frame, minimized: true)])
        #expect(result.count == 1 && result[0].isMinimized)
    }

    @Test func axOnlyMinimisedWindowIsAppended() {
        let result = merge([cg(1, title: "a")], [ax(9, "gone", frame: frame, minimized: true), ax(8, "ghost", frame: frame)])
        #expect(result.map(\.id) == [1, 9])
        #expect(result[1].pid == 7 && result[1].appID == "com.x")
    }

    @Test func spaceLookupDecidesUnmatchedOffscreenWindows() {
        let result = merge([
            cg(1, title: "Closed but retained", onScreen: false, onAnySpace: false),
            cg(2, onScreen: false, onAnySpace: true), // other Space, untitled without Screen Recording
        ])
        #expect(result.map(\.id) == [2])
        #expect(result.first?.isOnCurrentSpace == false)
    }

    /// Browsers keep ordered-out windows on the visible Space; AX doesn't list them and they capture blank.
    @Test func dropsOrderedOutWindowOnVisibleSpace() {
        let result = merge(
            [cg(1, title: "Start Page"), cg(2, title: "Old tab", onScreen: false, onAnySpace: true, onCurrentSpace: true)],
            [ax(1, "Start Page")])
        #expect(result.map(\.id) == [1])
    }

    @Test func keepsHiddenAppWindowsOnVisibleSpace() {
        let result = merge([cg(1, title: "a", onScreen: false, onAnySpace: true, onCurrentSpace: true)], hidden: true)
        #expect(result.map(\.id) == [1])
    }

    @Test func keepsWindowsOnOtherSpaces() {
        let result = merge([cg(1, onScreen: false, onAnySpace: true, onCurrentSpace: false)])
        #expect(result.map(\.id) == [1])
        #expect(result.first?.isOnCurrentSpace == false)
    }

    @Test func keepsRawAXTitleForMatching() {
        let result = merge([cg(1, title: "CG title")], [ax(1, "")])
        #expect(result.first?.title == "CG title")
        #expect(result.first?.axTitle == "")
    }

    @Test func dropsUntitledPanelsOnOtherSpacesWhenTitlesAreReadable() {
        // Lightroom on another Space: titled main window plus untitled side panels, none listed by AX.
        let panel = WindowFrame(x: 0, y: 88, width: 324, height: 492)
        let result = merge([
            cg(1, title: "Catalog - Lightroom", onScreen: false, onAnySpace: true, onCurrentSpace: false),
            cg(2, frame: panel, title: "", onScreen: false, onAnySpace: true, onCurrentSpace: false),
        ])
        #expect(result.map(\.id) == [1])
    }

    @Test func untitledOtherSpaceWindowKeptWithoutScreenRecording() {
        // nil title = titles unreadable: the Space lookup alone decides, as before.
        let result = merge([cg(1, title: nil, onScreen: false, onAnySpace: true, onCurrentSpace: false)])
        #expect(result.map(\.id) == [1])
    }

    @Test func dropsFullScreenCopyOfAVisibleWindow() {
        // A full-screen browser leaves an off-screen copy with the same title and size.
        let result = merge(
            [
                cg(287, title: "Video - YouTube", onScreen: false, onAnySpace: true, onCurrentSpace: false),
                cg(49, title: "Video - YouTube", onScreen: true),
            ], [ax(49, "Video - YouTube")])
        #expect(result.map(\.id) == [49])
    }

    @Test func keepsSameTitledWindowsThatDiffer() {
        let other = WindowFrame(x: 100, y: 100, width: 800, height: 600)
        let result = merge(
            [
                cg(1, frame: other, title: "New Tab", onScreen: false, onAnySpace: true, onCurrentSpace: false),
                cg(2, title: "New Tab", onScreen: true),
            ], [ax(2, "New Tab")])
        #expect(Set(result.map(\.id)) == [1, 2])
    }

    @Test func dropsUntitledPanelsInsideTheMainWindow() {
        // Lightroom on screen: the main window (in AX) plus untitled panel windows on top of it (not in AX).
        let main = WindowFrame(x: 0, y: 0, width: 1280, height: 720)
        let left = WindowFrame(x: 0, y: 88, width: 324, height: 492)
        let filmstrip = WindowFrame(x: 0, y: 570, width: 1280, height: 150)
        let result = merge(
            [cg(3400, frame: main, title: "Catalog - Lightroom"), cg(3403, frame: left, title: ""),
             cg(3401, frame: filmstrip, title: "")],
            [ax(3400, "Catalog - Lightroom")])
        #expect(result.map(\.id) == [3400])
    }

    @Test func keepsUntitledWindowOutsideOthers() {
        let main = WindowFrame(x: 0, y: 0, width: 1280, height: 720)
        let apart = WindowFrame(x: 1400, y: 0, width: 400, height: 300)
        let result = merge(
            [cg(1, frame: main, title: "Doc"), cg(2, frame: apart, title: "")], [ax(1, "Doc")])
        #expect(result.map(\.id) == [1, 2])
    }

    @Test func dropsUntitledPanelsEvenWhenAXListsThem() {
        let main = WindowFrame(x: 0, y: 0, width: 1280, height: 720)
        let right = WindowFrame(x: 945, y: 88, width: 335, height: 492)
        let result = merge(
            [cg(1, frame: main, title: "Catalog - Lightroom"), cg(2, frame: right, title: "")],
            [ax(1, "Catalog - Lightroom"), ax(2, "")])
        #expect(result.map(\.id) == [1])
    }
}
