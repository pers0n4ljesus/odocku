import Foundation

/// A user-pinned folder shown in the inner ring (or outer ring when the inner ring is off).
public struct CustomFolder: Codable, Hashable, Sendable, Identifiable {
    public static let maxCount = 5
    public static let defaultSymbol = "folder.fill"

    /// Curated SF Symbols offered in Settings › Ring › Custom folders.
    public static let curatedSymbols: [String] = [
        "folder.fill",
        "briefcase.fill",
        "chevron.left.forwardslash.chevron.right",
        "terminal.fill",
        "photo.fill",
        "film.fill",
        "music.note",
        "doc.text.fill",
        "book.fill",
        "archivebox.fill",
        "tray.full.fill",
        "star.fill",
        "heart.fill",
        "bookmark.fill",
        "tag.fill",
        "wrench.and.screwdriver.fill",
        "paintbrush.fill",
        "hammer.fill",
        "desktopcomputer",
        "externaldrive.fill",
        "cloud.fill",
        "globe",
        "graduationcap.fill",
        "gamecontroller.fill",
    ]

    public let id: UUID
    public var path: String
    public var name: String
    public var symbolName: String
    public var tint: FolderTint

    public init(
        id: UUID = UUID(),
        path: String,
        name: String = "",
        symbolName: String = CustomFolder.defaultSymbol,
        tint: FolderTint = .none
    ) {
        self.id = id
        self.path = URL(fileURLWithPath: path).standardizedFileURL.path
        self.name = name
        let trimmedSymbol = symbolName.trimmingCharacters(in: .whitespacesAndNewlines)
        self.symbolName = trimmedSymbol.isEmpty ? Self.defaultSymbol : trimmedSymbol
        self.tint = tint
    }

    public init(
        id: UUID = UUID(),
        url: URL,
        name: String? = nil,
        symbolName: String = CustomFolder.defaultSymbol,
        tint: FolderTint = .none
    ) {
        self.init(id: id, path: url.standardizedFileURL.path, name: name ?? "", symbolName: symbolName, tint: tint)
    }

    public var url: URL { URL(fileURLWithPath: path, isDirectory: true) }

    /// Trimmed custom name when set, otherwise the folder's filename.
    public var displayName: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? url.lastPathComponent : trimmed
    }

    /// Standardized path used for duplicate detection.
    public var standardizedPath: String { URL(fileURLWithPath: path).standardizedFileURL.path }

    /// Path with the home directory abbreviated to `~`.
    public func abbreviatedPath(home: String = FileManager.default.homeDirectoryForCurrentUser.path) -> String {
        let cleanHome = URL(fileURLWithPath: home).standardizedFileURL.path
        let cleanPath = standardizedPath
        if cleanPath == cleanHome { return "~" }
        if cleanPath.hasPrefix(cleanHome + "/") {
            return "~" + cleanPath.dropFirst(cleanHome.count)
        }
        return cleanPath
    }
}
