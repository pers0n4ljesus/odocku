import Testing

@testable import OdockuCore

struct StackQuickLookLayoutTests {
    @Test func placesOnFarSideOfTrailingStackWhenItFits() {
        let p = StackQuickLookLayout.place(
            screen: (1920, 1080),
            stackFrame: (x: 920, y: 340, width: 320, height: 300),
            stackSide: .trailing,
            ringCenter: (700, 490),
            platterRadius: 200,
            preferredSize: (420, 420),
            gap: 12,
            margin: 12
        )
        #expect(p.x == 920 + 320 + 12)
        #expect(p.y == 340 + 150 - 210)
        #expect(p.width == 420)
        #expect(p.height == 420)
    }

    @Test func placesOnFarSideOfLeadingStackWhenItFits() {
        let p = StackQuickLookLayout.place(
            screen: (1920, 1080),
            stackFrame: (x: 680, y: 340, width: 320, height: 300),
            stackSide: .leading,
            ringCenter: (1220, 490),
            platterRadius: 200,
            preferredSize: (420, 420),
            gap: 12,
            margin: 12
        )
        #expect(p.x == 680 - 12 - 420)
        #expect(p.y == 340 + 150 - 210)
    }

    @Test func fallsBackToOppositeSideOfRingWhenTrailingFarSideIsTight() {
        let p = StackQuickLookLayout.place(
            screen: (1440, 900),
            stackFrame: (x: 1020, y: 300, width: 380, height: 300),
            stackSide: .trailing,
            ringCenter: (800, 450),
            platterRadius: 200,
            preferredSize: (420, 420),
            gap: 12,
            margin: 12
        )
        #expect(p.x == 800 - 200 - 12 - 420)
        #expect(p.x >= 12)
    }

    @Test func fallsBackToOppositeSideOfRingWhenLeadingFarSideIsTight() {
        let p = StackQuickLookLayout.place(
            screen: (1440, 900),
            stackFrame: (x: 40, y: 300, width: 380, height: 300),
            stackSide: .leading,
            ringCenter: (640, 450),
            platterRadius: 200,
            preferredSize: (420, 420),
            gap: 12,
            margin: 12
        )
        #expect(p.x == 640 + 200 + 12)
        #expect(p.x + p.width <= 1440 - 12)
    }

    @Test func clampsInsideScreenWhenNeitherSideHasFullRoom() {
        let p = StackQuickLookLayout.place(
            screen: (900, 700),
            stackFrame: (x: 560, y: 200, width: 300, height: 300),
            stackSide: .trailing,
            ringCenter: (360, 350),
            platterRadius: 180,
            preferredSize: (420, 420),
            gap: 12,
            margin: 12
        )
        #expect(p.x >= 12)
        #expect(p.x + p.width <= 900 - 12)
        #expect(p.y >= 12)
        #expect(p.y + p.height <= 700 - 12)
    }

    @Test func clampsVerticallyAndSizesToSmallScreen() {
        let top = StackQuickLookLayout.place(
            screen: (1440, 900),
            stackFrame: (x: 920, y: 20, width: 240, height: 100),
            stackSide: .trailing,
            ringCenter: (700, 450),
            platterRadius: 200,
            preferredSize: (420, 420),
            gap: 12,
            margin: 12
        )
        #expect(top.y == 12)

        let bottom = StackQuickLookLayout.place(
            screen: (1440, 900),
            stackFrame: (x: 920, y: 780, width: 240, height: 100),
            stackSide: .trailing,
            ringCenter: (700, 450),
            platterRadius: 200,
            preferredSize: (420, 420),
            gap: 12,
            margin: 12
        )
        #expect(bottom.y + bottom.height == 900 - 12)

        let tiny = StackQuickLookLayout.place(
            screen: (320, 300),
            stackFrame: (x: 100, y: 50, width: 100, height: 100),
            stackSide: .trailing,
            ringCenter: (50, 100),
            platterRadius: 40,
            preferredSize: (420, 420),
            gap: 12,
            margin: 12
        )
        #expect(tiny.width == 296)
        #expect(tiny.height == 276)
    }

    @Test func gridNavigationMovesAcrossRowsAndColumns() {
        #expect(
            StackQuickLookLayout.nextIndex(current: nil, count: 0, direction: .right, columns: 4, isGrid: true) == nil)
        #expect(
            StackQuickLookLayout.nextIndex(current: nil, count: 10, direction: .right, columns: 4, isGrid: true) == 0)
        #expect(StackQuickLookLayout.nextIndex(current: 0, count: 10, direction: .left, columns: 4, isGrid: true) == 0)
        #expect(StackQuickLookLayout.nextIndex(current: 0, count: 10, direction: .right, columns: 4, isGrid: true) == 1)
        #expect(StackQuickLookLayout.nextIndex(current: 1, count: 10, direction: .down, columns: 4, isGrid: true) == 5)
        #expect(StackQuickLookLayout.nextIndex(current: 5, count: 10, direction: .up, columns: 4, isGrid: true) == 1)
        #expect(StackQuickLookLayout.nextIndex(current: 2, count: 10, direction: .up, columns: 4, isGrid: true) == 0)
        #expect(StackQuickLookLayout.nextIndex(current: 7, count: 10, direction: .down, columns: 4, isGrid: true) == 9)
        #expect(StackQuickLookLayout.nextIndex(current: 9, count: 10, direction: .right, columns: 4, isGrid: true) == 9)
    }

    @Test func fanNavigationRisesWithUpAndRight() {
        #expect(
            StackQuickLookLayout.nextIndex(current: nil, count: 0, direction: .up, columns: 1, isGrid: false) == nil)
        #expect(StackQuickLookLayout.nextIndex(current: nil, count: 5, direction: .up, columns: 1, isGrid: false) == 0)
        #expect(StackQuickLookLayout.nextIndex(current: 0, count: 5, direction: .up, columns: 1, isGrid: false) == 1)
        #expect(StackQuickLookLayout.nextIndex(current: 1, count: 5, direction: .right, columns: 1, isGrid: false) == 2)
        #expect(StackQuickLookLayout.nextIndex(current: 2, count: 5, direction: .down, columns: 1, isGrid: false) == 1)
        #expect(StackQuickLookLayout.nextIndex(current: 1, count: 5, direction: .left, columns: 1, isGrid: false) == 0)
        #expect(StackQuickLookLayout.nextIndex(current: 0, count: 5, direction: .down, columns: 1, isGrid: false) == 0)
        #expect(StackQuickLookLayout.nextIndex(current: 4, count: 5, direction: .up, columns: 1, isGrid: false) == 4)
    }

    @Test func clampedZoomBoundsAndNonFinite() {
        #expect(StackQuickLookLayout.clampedZoom(0.1) == StackQuickLookLayout.minZoom)
        #expect(StackQuickLookLayout.clampedZoom(0.5) == 0.5)
        #expect(StackQuickLookLayout.clampedZoom(1.75) == 1.75)
        #expect(StackQuickLookLayout.clampedZoom(4.0) == 4.0)
        #expect(StackQuickLookLayout.clampedZoom(9.0) == StackQuickLookLayout.maxZoom)
        #expect(StackQuickLookLayout.clampedZoom(.nan) == StackQuickLookLayout.defaultZoom)
        #expect(StackQuickLookLayout.clampedZoom(.infinity) == StackQuickLookLayout.defaultZoom)
        #expect(StackQuickLookLayout.clampedZoom(-.infinity) == StackQuickLookLayout.defaultZoom)
    }

    @Test func resizedClampsSizeAndAnchorsTrailingEdge() {
        let initial = StackQuickLookLayout.Placement(x: 900, y: 200, width: 420, height: 420)
        let expanded = StackQuickLookLayout.resized(
            placement: initial,
            to: (600, 560),
            screen: (1920, 1080),
            ringCenter: (500, 500),
            margin: 12
        )
        #expect(expanded == StackQuickLookLayout.Placement(x: 900, y: 200, width: 600, height: 560))

        let tooSmall = StackQuickLookLayout.resized(
            placement: initial,
            to: (100, 120),
            screen: (1920, 1080),
            ringCenter: (500, 500),
            margin: 12
        )
        #expect(
            tooSmall
                == StackQuickLookLayout.Placement(
                    x: 900,
                    y: 200,
                    width: StackQuickLookLayout.minSize.width,
                    height: StackQuickLookLayout.minSize.height
                ))

        let clampedEdges = StackQuickLookLayout.resized(
            placement: StackQuickLookLayout.Placement(x: 1100, y: 700, width: 420, height: 420),
            to: (1000, 600),
            screen: (1440, 900),
            ringCenter: (500, 500),
            margin: 12
        )
        #expect(clampedEdges.width == 1000)
        #expect(clampedEdges.height == 600)
        #expect(clampedEdges.x + clampedEdges.width == 1440 - 12)
        #expect(clampedEdges.y + clampedEdges.height == 900 - 12)
    }

    @Test func resizedAnchorsRightEdgeWhenOnLeadingSide() {
        let initial = StackQuickLookLayout.Placement(x: 300, y: 200, width: 420, height: 420)
        let expanded = StackQuickLookLayout.resized(
            placement: initial,
            to: (520, 480),
            screen: (1920, 1080),
            ringCenter: (1000, 500),
            margin: 12
        )
        #expect(expanded.x + expanded.width == initial.x + initial.width)
        #expect(expanded.x == 200)
        #expect(expanded.y == 200)
        #expect(expanded.width == 520)
        #expect(expanded.height == 480)

        let clampedLeft = StackQuickLookLayout.resized(
            placement: initial,
            to: (800, 480),
            screen: (1920, 1080),
            ringCenter: (1000, 500),
            margin: 12
        )
        #expect(clampedLeft.x == 12)
        #expect(clampedLeft.width == 800)
    }
}
