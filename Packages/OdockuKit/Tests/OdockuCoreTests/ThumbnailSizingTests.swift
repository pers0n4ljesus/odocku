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
        let zero = ThumbnailSizing.pixelSize(window: WindowFrame(x: 0, y: 0, width: 0, height: 0), maxPoints: max, scale: 2)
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
}
