/// One entry of the macOS symbolic hot key table (System Settings › Keyboard Shortcuts).
public struct SystemShortcut: Hashable, Sendable {
    public var id: Int?
    public var combo: KeyCombo
    public var enabled: Bool

    public init(id: Int?, combo: KeyCombo, enabled: Bool) {
        self.id = id
        self.combo = combo
        self.enabled = enabled
    }
}
