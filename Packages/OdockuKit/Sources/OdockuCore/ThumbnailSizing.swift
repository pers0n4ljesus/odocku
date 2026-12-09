import Foundation

/// Pixel sizes for window thumbnail captures, plus the size bucket used in cache keys.
public enum ThumbnailSizing {
    /// Cache keys round the longest side up to a multiple of this many pixels.
    public static let bucketPixels = 32

    /// Aspect-fit of `window` inside `maxPoints`, in pixels. Never larger than the window's own size × scale, at least 1×1.
    public static func pixelSize(
        window: WindowFrame, maxPoints: (width: Double, height: Double), scale: Double
    ) -> (width: Int, height: Int) {
        guard window.width > 0, window.height > 0, maxPoints.width > 0, maxPoints.height > 0, scale > 0 else {
            return (1, 1)
        }
        let fit = min(maxPoints.width / window.width, maxPoints.height / window.height, 1)
        let width = max(1, (window.width * fit * scale).rounded())
        let height = max(1, (window.height * fit * scale).rounded())
        return (Int(width), Int(height))
    }

    /// Longest side rounded up to a multiple of `bucketPixels`.
    public static func bucket(for size: (width: Int, height: Int)) -> Int {
        let longest = max(size.width, size.height, 1)
        return (longest + bucketPixels - 1) / bucketPixels * bucketPixels
    }
}
