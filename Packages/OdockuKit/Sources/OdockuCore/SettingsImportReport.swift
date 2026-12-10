import Foundation

/// What an import did. Nothing here is fatal: bad entries are skipped, the rest is applied.
public struct SettingsImportReport: Equatable, Sendable {
    public enum Reason: Equatable, Sendable {
        case wrongType
        /// A string outside the setting's `allowed` list.
        case notAllowed(String)
        /// A JSON-valued setting that does not decode.
        case invalid
    }

    public struct Skipped: Equatable, Sendable {
        public let key: String
        public let reason: Reason
    }

    /// Keys written, sorted.
    public internal(set) var applied: [String] = []
    /// Keys in the file that Odocku does not know (newer version or hand-edited), sorted.
    public internal(set) var ignored: [String] = []
    public internal(set) var skipped: [Skipped] = []
}

public enum SettingsStoreError: Error, Equatable, Sendable {
    /// Not JSON, or not an Odocku settings file.
    case notSettingsFile
    case unsupportedVersion(Int)
}
