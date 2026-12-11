import Foundation

/// The first-run guide's pages, in order (user decision 2026-12-11).
public enum OnboardingPage: Int, CaseIterable, Sendable {
    case welcome, permissions, tryIt

    public var next: OnboardingPage? { OnboardingPage(rawValue: rawValue + 1) }
    public var previous: OnboardingPage? { OnboardingPage(rawValue: rawValue - 1) }
    public var isLast: Bool { next == nil }

    /// Permissions still missing, given the current status of each.
    public static func pending(accessibility: Bool, screenRecording: Bool) -> [PermissionKind] {
        PermissionKind.allCases.filter { kind in
            switch kind {
            case .accessibility: !accessibility
            case .screenRecording: !screenRecording
            }
        }
    }

    /// Whether Continue (Done on the last page) is the primary action. On the permissions page it is muted
    /// while any permission is pending, so Grant… is the only primary button there.
    public func continueIsPrimary(pending: [PermissionKind]) -> Bool {
        self != .permissions || pending.isEmpty
    }
}
