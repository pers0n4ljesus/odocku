import Foundation

/// One window of a running app, as listed for previews and the "Minimised windows" item.
public struct WindowInfo: Identifiable, Equatable, Sendable {
    /// The CoreGraphics window number.
    public let id: UInt32
    public let pid: Int32
    /// Same identity as `AppItem.id` (bundle identifier, else path).
    public let appID: String
    public let title: String
    public let frame: WindowFrame
    public let isMinimized: Bool
    public let isOnCurrentSpace: Bool
    public let isAppHidden: Bool
    /// The raw AX title ("" if none), kept for re-finding the AX element when the id lookup is unavailable.
    public let axTitle: String

    public init(
        id: UInt32, pid: Int32, appID: String, title: String, frame: WindowFrame,
        isMinimized: Bool, isOnCurrentSpace: Bool, isAppHidden: Bool, axTitle: String = ""
    ) {
        self.id = id
        self.pid = pid
        self.appID = appID
        self.title = title
        self.frame = frame
        self.isMinimized = isMinimized
        self.isOnCurrentSpace = isOnCurrentSpace
        self.isAppHidden = isAppHidden
        self.axTitle = axTitle
    }

    /// Previews draw these faded (DESIGN Interactions 6).
    public var isFaded: Bool { isMinimized || !isOnCurrentSpace || isAppHidden }
}
