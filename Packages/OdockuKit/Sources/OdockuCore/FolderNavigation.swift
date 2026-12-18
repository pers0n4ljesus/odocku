import Foundation

/// One segment in an open stack's clickable breadcrumb trail.
public struct FolderBreadcrumb: Equatable, Hashable, Sendable, Identifiable {
    public let url: URL
    public let name: String

    public var id: URL { url }

    public init(url: URL, name: String) {
        self.url = url
        self.name = name
    }
}

/// Pure navigation state (current folder, Back/Forward stacks, breadcrumbs) for an open stack explorer.
public struct FolderNavigation: Equatable, Sendable {
    public let rootFolder: URL
    public let rootName: String
    public private(set) var currentFolder: URL
    public private(set) var backStack: [URL] = []
    public private(set) var forwardStack: [URL] = []

    public init(rootFolder: URL, rootName: String) {
        let normalized = Self.normalize(rootFolder)
        self.rootFolder = normalized
        self.rootName = rootName
        self.currentFolder = normalized
    }

    public var isAtRoot: Bool {
        currentFolder.path == rootFolder.path
    }

    public var canGoBack: Bool { !backStack.isEmpty }
    public var canGoForward: Bool { !forwardStack.isEmpty }
    public var canGoUp: Bool { !isAtRoot }

    public var breadcrumbs: [FolderBreadcrumb] {
        var crumbs = [FolderBreadcrumb(url: rootFolder, name: rootName)]
        guard !isAtRoot else { return crumbs }

        let rootPath = rootFolder.path
        let currentPath = currentFolder.path
        let rootPrefix = rootPath.hasSuffix("/") ? rootPath : rootPath + "/"

        if currentPath.hasPrefix(rootPrefix) {
            let relative = String(currentPath.dropFirst(rootPrefix.count))
            let components = relative.split(separator: "/").map(String.init)
            var running = rootFolder
            for component in components {
                running = Self.normalize(running.appendingPathComponent(component))
                crumbs.append(FolderBreadcrumb(url: running, name: running.lastPathComponent))
            }
        } else {
            let name = currentFolder.lastPathComponent.isEmpty ? currentPath : currentFolder.lastPathComponent
            crumbs.append(FolderBreadcrumb(url: currentFolder, name: name))
        }
        return crumbs
    }

    @discardableResult
    public mutating func navigate(to folder: URL) -> Bool {
        let target = Self.normalize(folder)
        guard target.path != currentFolder.path else { return false }
        backStack.append(currentFolder)
        forwardStack.removeAll()
        currentFolder = target
        return true
    }

    @discardableResult
    public mutating func goBack() -> URL? {
        guard let previous = backStack.popLast() else { return nil }
        forwardStack.append(currentFolder)
        currentFolder = previous
        return previous
    }

    @discardableResult
    public mutating func goForward() -> URL? {
        guard let next = forwardStack.popLast() else { return nil }
        backStack.append(currentFolder)
        currentFolder = next
        return next
    }

    @discardableResult
    public mutating func goUp() -> URL? {
        guard canGoUp else { return nil }
        let parent = Self.normalize(currentFolder.deletingLastPathComponent())
        return navigate(to: parent) ? currentFolder : nil
    }

    @discardableResult
    public mutating func jump(to folder: URL) -> Bool {
        navigate(to: folder)
    }

    private static func normalize(_ url: URL) -> URL {
        URL(fileURLWithPath: url.standardizedFileURL.path)
    }
}
