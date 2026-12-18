import Foundation

/// Policy and limits for asynchronous Quick Look file thumbnails shown inside stack views.
public enum StackThumbnailPolicy {
    /// Bytes of decoded file thumbnails kept per ring session (LRU).
    public static let cacheByteBudget = 8 * 1024 * 1024
    /// Maximum concurrent Quick Look thumbnail requests while loading a stack.
    public static let maxConcurrent = 4

    /// Reads Settings › Ring › Show file thumbnails in stacks (default off).
    public static func loadEnabled(from defaults: UserDefaults = .standard) -> Bool {
        defaults.object(forKey: SettingsKey.stackFileThumbnails) as? Bool ?? false
    }

    /// True for non-directory files in user folder stacks; false for Applications, Settings, and directories.
    public static func shouldThumbnail(item: InnerItem, entry: StackEntry) -> Bool {
        guard !entry.isDirectory else { return false }
        switch item {
        case .downloads, .documents, .custom: return true
        case .applications, .settings: return false
        }
    }

    /// Estimated RGBA byte cost when `CGImage.bytesPerRow * height` is unavailable.
    public static func estimatedBytes(width: Int, height: Int) -> Int {
        max(1, width) * max(1, height) * 4
    }
}
