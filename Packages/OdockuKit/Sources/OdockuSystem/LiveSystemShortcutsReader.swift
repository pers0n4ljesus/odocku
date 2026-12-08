import Foundation
import OdockuCore

/// Reads `com.apple.symbolichotkeys` on demand (no observation). IDs missing from the plist fall back to
/// the Core defaults (assumed enabled).
public struct LiveSystemShortcutsReader: SystemShortcutsReader {
    public init() {}

    public func read() -> [SystemShortcut] {
        let table = UserDefaults(suiteName: "com.apple.symbolichotkeys")?.dictionary(forKey: "AppleSymbolicHotKeys") ?? [:]
        var result: [SystemShortcut] = []
        var seen = Set<Int>()
        for (key, value) in table {
            guard let id = Int(key), let entry = value as? [String: Any] else { continue }
            seen.insert(id)
            guard let params = (entry["value"] as? [String: Any])?["parameters"] as? [Any], params.count >= 3,
                let keyCode = (params[1] as? NSNumber)?.uint32Value, keyCode != 0xFFFF,
                let mask = (params[2] as? NSNumber)?.uint64Value
            else { continue }
            let enabled = (entry["enabled"] as? Bool) ?? ((entry["enabled"] as? NSNumber)?.boolValue ?? false)
            result.append(SystemShortcut(id: id, combo: KeyCombo(keyCode: keyCode, modifiers: Self.modifiers(fromMask: mask)), enabled: enabled))
        }
        result += ShortcutConflicts.defaults.filter { !seen.contains($0.id ?? -1) }
        return result
    }

    /// NSEvent device-independent flags: cmd 1<<20, option 1<<19, control 1<<18, shift 1<<17.
    static func modifiers(fromMask mask: UInt64) -> KeyCombo.Modifiers {
        var m: KeyCombo.Modifiers = []
        if mask & (1 << 20) != 0 { m.insert(.command) }
        if mask & (1 << 19) != 0 { m.insert(.option) }
        if mask & (1 << 18) != 0 { m.insert(.control) }
        if mask & (1 << 17) != 0 { m.insert(.shift) }
        return m
    }
}
