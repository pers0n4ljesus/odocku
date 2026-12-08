import Foundation

/// Which outer-ring section an app belongs to.
public enum AppSection: Hashable, Sendable {
    case pinned, recent
}
