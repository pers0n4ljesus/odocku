import Foundation

/// One item of a folder shown in a stack.
public struct StackEntry: Equatable, Hashable, Sendable, Identifiable {
    public let url: URL
    /// Finder's display name (localised, extension hidden where Finder hides it).
    public let name: String
    /// True for folders; packages such as .app bundles are files.
    public let isDirectory: Bool
    public let dateAdded: Date?
    public let dateModified: Date?

    public var id: URL { url }

    public init(url: URL, name: String, isDirectory: Bool, dateAdded: Date? = nil, dateModified: Date? = nil) {
        self.url = url
        self.name = name
        self.isDirectory = isDirectory
        self.dateAdded = dateAdded
        self.dateModified = dateModified
    }
}
