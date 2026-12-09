import Foundation

/// Persisted form of a pinned `AppItem` (running state is never stored).
public struct PinnedApp: Codable, Equatable, Sendable {
    public let id: String
    public let name: String
    /// File-system path of the app bundle; nil when unknown.
    public let path: String?

    public init(id: String, name: String, path: String?) {
        self.id = id
        self.name = name
        self.path = path
    }

    public init(_ item: AppItem) {
        self.init(id: item.id, name: item.name, path: item.url?.path)
    }

    public var item: AppItem {
        AppItem(id: id, name: name, url: path.map { URL(fileURLWithPath: $0) }, isRunning: false)
    }
}
