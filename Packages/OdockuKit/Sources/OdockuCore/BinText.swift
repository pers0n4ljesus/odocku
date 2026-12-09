import Foundation

/// User-facing wording for the Bin; `count` is nil when it can't be read (no permission).
public enum BinText {
    /// Hub subtitle while the Bin is hovered; nil (omitted) when the count is unknown.
    public static func subtitle(count: Int?) -> String? {
        guard let count else { return nil }
        switch count {
        case ..<1: return "Empty"
        case 1: return "1 item"
        default: return "\(count) items"
        }
    }

    /// Headline of the Empty Bin confirmation alert.
    public static func eraseMessage(count: Int?) -> String {
        guard let count, count > 0 else { return "Permanently erase the items in the Bin?" }
        return count == 1 ? "Permanently erase 1 item in the Bin?" : "Permanently erase \(count) items in the Bin?"
    }
}
