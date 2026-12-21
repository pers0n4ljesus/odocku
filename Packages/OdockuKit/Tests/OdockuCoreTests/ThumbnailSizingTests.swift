import Testing

@testable import OdockuCore

struct ThumbnailSizingTests {
    private let max = (width: 200.0, height: 120.0)

    @Test func landscapeFitsWidth() {
        let size = ThumbnailSizing.pixelSize(
            window: WindowFrame(x: 0, y: 0, width: 1000, height: 500), maxPoints: max, scale: 2)
        #expect(size.width == 400 && size.height == 200)
    }

    @Test func portraitFitsHeight() {
        let size = ThumbnailSizing.pixelSize(
            window: WindowFrame(x: 0, y: 0, width: 300, height: 600), maxPoints: max, scale: 2)
        #expect(size.width == 120 && size.height == 240)
    }

    @Test func tinyWindowIsNotUpscaled() {
        let size = ThumbnailSizing.pixelSize(
            window: WindowFrame(x: 0, y: 0, width: 50, height: 40), maxPoints: max, scale: 2)
        #expect(size.width == 100 && size.height == 80)
    }

    @Test func degenerateFramesGiveOnePixel() {
        let zero = ThumbnailSizing.pixelSize(
            window: WindowFrame(x: 0, y: 0, width: 0, height: 0), maxPoints: max, scale: 2)
        #expect(zero.width == 1 && zero.height == 1)
        let sliver = ThumbnailSizing.pixelSize(
            window: WindowFrame(x: 0, y: 0, width: 5000, height: 1), maxPoints: max, scale: 1)
        #expect(sliver.width == 200 && sliver.height == 1)
    }

    @Test func bucketRoundsLongestSideUp() {
        #expect(ThumbnailSizing.bucket(for: (400, 200)) == 416)
        #expect(ThumbnailSizing.bucket(for: (416, 100)) == 416)
        #expect(ThumbnailSizing.bucket(for: (1, 1)) == 32)
        #expect(ThumbnailSizing.bucket(for: (120, 417)) == 448)
    }

    @Test func fittedPointsPreservesAspectForSquareAndPortrait() {
        let box = (width: 200.0, height: 125.0)
        let square = ThumbnailSizing.fittedPoints(size: (800, 800), in: box)
        #expect(square?.width == 125 && square?.height == 125)

        let portrait = ThumbnailSizing.fittedPoints(size: (450, 900), in: box)
        #expect(portrait?.width == 63 && portrait?.height == 125)

        let ultraWide = ThumbnailSizing.fittedPoints(size: (2000, 400), in: box)
        #expect(ultraWide?.width == 200 && ultraWide?.height == 40)

        let landscape = ThumbnailSizing.fittedPoints(size: (1600, 1000), in: box)
        #expect(landscape?.width == 200 && landscape?.height == 125)

        #expect(ThumbnailSizing.fittedPoints(size: (0, 0), in: box) == nil)
    }

    @Test func tileWidthTightensSquareAndClampsSliver() {
        let box = (width: 200.0, height: 125.0)
        #expect(ThumbnailSizing.tileWidth(for: (800, 800), in: box) == 125)
        #expect(ThumbnailSizing.tileWidth(for: (1600, 1000), in: box) == 200)
        #expect(ThumbnailSizing.tileWidth(for: (100, 1000), in: box) == 44)
        #expect(ThumbnailSizing.tileWidth(for: nil, in: box) == 125)
        #expect(ThumbnailSizing.tileWidth(for: (0, 0), in: box) == 125)
    }
}
