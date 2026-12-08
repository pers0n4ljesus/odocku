/// Detects combos already claimed by macOS system shortcuts. Pure; the reader lives in OdockuSystem.
public enum ShortcutConflicts {
    /// macOS defaults for the shortcuts most likely to collide with ours.
    public static let defaults: [SystemShortcut] = [
        SystemShortcut(id: 64, combo: KeyCombo(keyCode: 49, modifiers: .command), enabled: true),
        SystemShortcut(id: 65, combo: KeyCombo(keyCode: 49, modifiers: [.option, .command]), enabled: true),
        SystemShortcut(id: 60, combo: KeyCombo(keyCode: 49, modifiers: .control), enabled: true),
        SystemShortcut(id: 61, combo: KeyCombo(keyCode: 49, modifiers: [.control, .option]), enabled: true),
    ]

    /// Human name of the system feature that owns `combo`, or nil when free.
    /// Defaults apply only for IDs the system list doesn't mention (a disabled entry stays disabled).
    public static func owner(of combo: KeyCombo, in shortcuts: [SystemShortcut]) -> String? {
        if let hit = shortcuts.first(where: { $0.enabled && $0.combo == combo }) {
            return name(forID: hit.id)
        }
        let known = Set(shortcuts.compactMap(\.id))
        if let hit = defaults.first(where: { $0.combo == combo && !known.contains($0.id ?? -1) }) {
            return name(forID: hit.id)
        }
        return nil
    }

    static func name(forID id: Int?) -> String {
        switch id {
        case 64: "Spotlight"
        case 65: "Finder search"
        case 60, 61: "Input Sources"
        case .some(let id) where (32...36).contains(id) || (79...82).contains(id) || (118...133).contains(id):
            "Mission Control"
        default: "a macOS shortcut"
        }
    }
}
