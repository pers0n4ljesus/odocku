import Foundation

/// Turns hotkey press/release events into ring actions. Pure; the caller supplies timestamps.
public struct ShortcutGesture: Sendable {
    public enum Action: Equatable, Sendable { case none, open, close, commit }

    public static let defaultTapThreshold: TimeInterval = 0.3

    private let tapThreshold: TimeInterval
    private var held = false
    private var pressedAt: TimeInterval = 0
    private var behaviour: ShortcutBehaviour = .toggle
    private var pressOpened = false

    public init(tapThreshold: TimeInterval = ShortcutGesture.defaultTapThreshold) {
        self.tapThreshold = tapThreshold
    }

    public mutating func press(behaviour: ShortcutBehaviour, ringOpen: Bool, at time: TimeInterval) -> Action {
        // Auto-repeat or a missed release: ignore until the next release clears it.
        if held && ringOpen { return .none }
        held = true
        pressedAt = time
        self.behaviour = behaviour
        pressOpened = !ringOpen
        return ringOpen ? .close : .open
    }

    public mutating func release(at time: TimeInterval) -> Action {
        guard held else { return .none }
        held = false
        guard behaviour == .holdToPeek, pressOpened, time - pressedAt >= tapThreshold else { return .none }
        return .commit
    }

    /// Routes a trigger event to `press` or `release`; `.cancelled` forgets the current press.
    public mutating func handle(
        _ phase: TriggerPhase, behaviour: ShortcutBehaviour, ringOpen: Bool, at time: TimeInterval
    ) -> Action {
        switch phase {
        case .pressed: return press(behaviour: behaviour, ringOpen: ringOpen, at: time)
        case .released: return release(at: time)
        case .cancelled:
            reset()
            return .none
        }
    }

    /// True while a hold-to-peek press that opened the ring is still held; the pointer then picks the item.
    public var isPeeking: Bool { held && pressOpened && behaviour == .holdToPeek }

    public mutating func reset() {
        held = false
        pressOpened = false
    }
}
