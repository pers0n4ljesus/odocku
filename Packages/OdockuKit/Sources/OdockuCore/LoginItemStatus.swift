import Foundation

/// Mirror of `SMAppService.Status` for the main-app login item, so the mapping to UI is testable.
public enum LoginItemStatus: Sendable, Equatable {
    case enabled
    /// Registered, but the user must allow it in System Settings › General › Login Items.
    case requiresApproval
    case notRegistered
    case notFound

    /// Toggle position: on once registered, even while waiting for approval (the request stands).
    public var isOn: Bool { self == .enabled || self == .requiresApproval }

    public var needsApproval: Bool { self == .requiresApproval }

    /// Footer shown under the toggle while approval is pending.
    public var footer: String? {
        needsApproval ? "Allow Odocku in System Settings › General › Login Items." : nil
    }
}
