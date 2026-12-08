/// A global shortcut: virtual key code plus modifiers. No Carbon import; values match Carbon's.
public struct KeyCombo: Codable, Hashable, Sendable {
    public struct Modifiers: OptionSet, Codable, Hashable, Sendable {
        public let rawValue: UInt32
        public init(rawValue: UInt32) { self.rawValue = rawValue }

        /// Same values as Carbon `cmdKey`, `shiftKey`, `optionKey`, `controlKey`.
        public static let command = Modifiers(rawValue: 0x100)
        public static let shift = Modifiers(rawValue: 0x200)
        public static let option = Modifiers(rawValue: 0x800)
        public static let control = Modifiers(rawValue: 0x1000)
    }

    public var keyCode: UInt32
    public var modifiers: Modifiers

    public init(keyCode: UInt32, modifiers: Modifiers) {
        self.keyCode = keyCode
        self.modifiers = modifiers
    }

    /// ⌥Space.
    public static let `default` = KeyCombo(keyCode: 49, modifiers: .option)

    /// "Space", "K", "F5"…
    public var keyName: String { KeyNames.name(for: keyCode) ?? "Key \(keyCode)" }

    /// Modifier symbols in macOS order (⌃⌥⇧⌘), a space, then the key name: "⌥ Space", "⌃⌥⌘ K".
    public var displayString: String {
        var symbols = ""
        if modifiers.contains(.control) { symbols += "⌃" }
        if modifiers.contains(.option) { symbols += "⌥" }
        if modifiers.contains(.shift) { symbols += "⇧" }
        if modifiers.contains(.command) { symbols += "⌘" }
        let key = keyName
        return symbols.isEmpty ? key : "\(symbols) \(key)"
    }

    /// Needs control, option or command (shift alone is not enough); F1–F20 may stand alone.
    public var isValid: Bool {
        if KeyNames.functionKeyCodes.contains(keyCode) { return true }
        guard KeyNames.name(for: keyCode) != nil else { return false }
        return !modifiers.isDisjoint(with: [.control, .option, .command])
    }
}
