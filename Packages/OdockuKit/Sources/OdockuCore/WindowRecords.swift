import Foundation

/// One entry of `CGWindowListCopyWindowInfo`, reduced to the fields the merge needs.
public struct CGWindowRecord: Equatable, Sendable {
    public var id: UInt32
    public var layer: Int
    public var alpha: Double
    public var frame: WindowFrame
    /// `kCGWindowName`; nil without Screen Recording permission.
    public var title: String?
    public var isOnScreen: Bool
    /// Whether the window belongs to any Space (private SkyLight lookup, off-screen windows only).
    /// False = closed-but-retained buffer; nil = unknown (lookup unavailable or not asked).
    public var isOnAnySpace: Bool?
    /// Whether one of its Spaces is showing on a display right now (same lookup, off-screen windows only). An
    /// off-screen window on a visible Space is ordered out, not on another Space: e.g. browsers keep hidden
    /// windows there, which capture blank. nil = unknown.
    public var isOnCurrentSpace: Bool?

    public init(
        id: UInt32, layer: Int = 0, alpha: Double = 1, frame: WindowFrame, title: String? = nil, isOnScreen: Bool,
        isOnAnySpace: Bool? = nil, isOnCurrentSpace: Bool? = nil
    ) {
        self.id = id
        self.layer = layer
        self.alpha = alpha
        self.frame = frame
        self.title = title
        self.isOnScreen = isOnScreen
        self.isOnAnySpace = isOnAnySpace
        self.isOnCurrentSpace = isOnCurrentSpace
    }
}

/// One AX window of an app. `id` is nil when the private id lookup is unavailable (match falls back to title + frame).
public struct AXWindowRecord: Equatable, Sendable {
    public var id: UInt32?
    public var title: String
    public var frame: WindowFrame?
    public var isMinimized: Bool

    public init(id: UInt32?, title: String, frame: WindowFrame?, isMinimized: Bool) {
        self.id = id
        self.title = title
        self.frame = frame
        self.isMinimized = isMinimized
    }
}
