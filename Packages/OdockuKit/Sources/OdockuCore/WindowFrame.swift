import Foundation

/// A window rectangle in global screen points. Core stays free of CoreGraphics types, so this mirrors `CGRect`.
public struct WindowFrame: Equatable, Sendable {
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
}
