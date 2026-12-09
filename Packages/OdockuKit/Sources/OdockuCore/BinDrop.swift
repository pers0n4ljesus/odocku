import Foundation

/// What a dropped file URL is, as far as the Bin cares.
public struct BinDropCandidate: Equatable, Sendable {
    public var url: URL
    /// The URL is a volume's mount point (`URLResourceKey.isVolumeKey`).
    public var isVolume: Bool
    /// The volume is removable or ejectable (external disk, disk image, network share).
    public var isEjectable: Bool

    /// The volume is the root file system (`volumeIsRootFileSystemKey`).
    public var isRoot: Bool
    /// The volume is on an internal disk (`volumeIsInternalKey`).
    public var isInternal: Bool

    public init(url: URL, isVolume: Bool, isEjectable: Bool, isRoot: Bool = false, isInternal: Bool = false) {
        self.url = url
        self.isVolume = isVolume
        self.isEjectable = isEjectable
        self.isRoot = isRoot
        self.isInternal = isInternal
    }
}

public enum BinDropAction: Equatable, Sendable {
    case eject(URL)
    case trash(URL)
}

public enum BinDrop {
    /// Ejectable external volumes are ejected; other files are moved to the Bin. Non-file URLs, the root file
    /// system, internal volumes and non-ejectable volumes are skipped (trashing a volume is never meant).
    public static func classify(_ candidates: [BinDropCandidate]) -> [BinDropAction] {
        candidates.compactMap { candidate in
            guard candidate.url.isFileURL else { return nil }
            if candidate.isVolume {
                guard candidate.isEjectable, !candidate.isRoot, !candidate.isInternal,
                    candidate.url.standardizedFileURL.path != "/"
                else { return nil }
                return .eject(candidate.url)
            }
            return .trash(candidate.url)
        }
    }
}
