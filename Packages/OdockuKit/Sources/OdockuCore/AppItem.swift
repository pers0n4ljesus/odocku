import Foundation

/// An application shown on the ring. Identity is the bundle identifier when known, else the path.
public struct AppItem: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let url: URL?
    public var isRunning: Bool

    public init(id: String, name: String, url: URL?, isRunning: Bool) {
        self.id = id
        self.name = name
        self.url = url
        self.isRunning = isRunning
    }
}
