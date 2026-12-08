import Foundation

/// Apps imported from the user's Dock preferences.
public struct DockItems: Sendable, Equatable {
    public var pinned: [AppItem]
    public var recent: [AppItem]
    public var showRecents: Bool
    /// The Dock's icon size (`tilesize`), clamped; used as the ring's slot size.
    public var tileSize: Double

    public init(pinned: [AppItem], recent: [AppItem], showRecents: Bool, tileSize: Double = RingGeometry.defaultSlot) {
        self.pinned = pinned
        self.recent = recent
        self.showRecents = showRecents
        self.tileSize = tileSize
    }
}
