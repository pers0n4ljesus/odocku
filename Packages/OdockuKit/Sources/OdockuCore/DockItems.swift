import Foundation

/// Apps imported from the user's Dock preferences.
public struct DockItems: Sendable, Equatable {
    public var pinned: [AppItem]
    public var recent: [AppItem]
    public var showRecents: Bool

    public init(pinned: [AppItem], recent: [AppItem], showRecents: Bool) {
        self.pinned = pinned
        self.recent = recent
        self.showRecents = showRecents
    }
}
