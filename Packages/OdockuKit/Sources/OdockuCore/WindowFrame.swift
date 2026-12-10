import Foundation

/// A window rectangle in global screen points. Core stays free of CoreGraphics types, so this mirrors `CGRect`.
public struct WindowFrame: Hashable, Sendable {
    public var x: Double
    public var y: Double
    public var width: Double
    public var height: Double

    public init(x: Double, y: Double, width: Double, height: Double) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }

    /// Whether `other` lies entirely within this frame (edges may touch).
    public func contains(_ other: WindowFrame) -> Bool {
        other.x >= x && other.y >= y && other.x + other.width <= x + width && other.y + other.height <= y + height
    }
}
