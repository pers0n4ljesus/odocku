import Foundation

/// How a file drop or paste transfers an item into a destination folder.
public enum FileTransferOperation: Equatable, Sendable {
    case move
    case copy
}

/// Summary of a batch file transfer or trash operation.
public struct FileTransferOutcome: Equatable, Sendable {
    public let succeeded: Int
    public let failed: Int

    public init(succeeded: Int, failed: Int) {
        self.succeeded = succeeded
        self.failed = failed
    }
}

/// Pure file-transfer rules shared by stack drops and clipboard copy/paste/move.
public enum FileTransferPlan {
    /// Standard macOS Finder drag semantics: Option always copies; otherwise move on the same volume, copy across volumes.
    public static func operation(optionPressed: Bool, sameVolume: Bool) -> FileTransferOperation {
        if optionPressed { return .copy }
        return sameVolume ? .move : .copy
    }

    /// Rejects self-drops, dropping a folder into its own descendant, and moving an item into its current folder.
    /// Copying into the same folder is allowed (resolved with a `" copy"` suffix).
    public static func canTransfer(source: URL, into destinationFolder: URL, operation: FileTransferOperation) -> Bool {
        guard source.isFileURL, destinationFolder.isFileURL else { return false }
        let srcURL = source.standardizedFileURL
        let dstURL = destinationFolder.standardizedFileURL
        let src = srcURL.path
        let dst = dstURL.path
        if src == dst { return false }
        let descendantPrefix = src.hasSuffix("/") ? src : src + "/"
        if dst.hasPrefix(descendantPrefix) { return false }
        if operation == .move, srcURL.deletingLastPathComponent().path == dst {
            return false
        }
        return true
    }

    /// Returns a collision-free destination URL inside `destinationFolder` (Finder-style `" copy"`, `" copy 2"`, …).
    public static func uniqueDestinationURL(
        for source: URL, in destinationFolder: URL, exists: (URL) -> Bool
    ) -> URL {
        let name = source.lastPathComponent
        let initial = destinationFolder.appendingPathComponent(name)
        guard exists(initial) else { return initial }

        let ext = source.pathExtension
        let stem = ext.isEmpty ? name : String(name.dropLast(ext.count + 1))
        let suffix = ext.isEmpty ? "" : ".\(ext)"

        let firstCopy = destinationFolder.appendingPathComponent("\(stem) copy\(suffix)")
        if !exists(firstCopy) { return firstCopy }

        var index = 2
        while true {
            let candidate = destinationFolder.appendingPathComponent("\(stem) copy \(index)\(suffix)")
            if !exists(candidate) { return candidate }
            index += 1
        }
    }

    /// Returns a collision-free URL for a new folder inside `parentFolder`
    /// (Finder-style `"untitled folder"`, `"untitled folder 2"`, …).
    public static func uniqueNewFolderURL(
        baseName: String = "untitled folder", in parentFolder: URL, exists: (URL) -> Bool
    ) -> URL {
        let initial = parentFolder.appendingPathComponent(baseName)
        guard exists(initial) else { return initial }
        var index = 2
        while true {
            let candidate = parentFolder.appendingPathComponent("\(baseName) \(index)")
            if !exists(candidate) { return candidate }
            index += 1
        }
    }
}
