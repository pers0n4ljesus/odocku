import OdockuCore
import SwiftUI

extension KeyCombo {
    /// Menu key equivalent for letters, digits and Space; nil for anything else.
    var keyEquivalent: KeyEquivalent? {
        if keyCode == 49 { return .space }
        guard keyName.count == 1, let c = keyName.lowercased().first, c.isLetter || c.isNumber else { return nil }
        return KeyEquivalent(c)
    }

    var eventModifiers: EventModifiers {
        var m: EventModifiers = []
        if modifiers.contains(.command) { m.insert(.command) }
        if modifiers.contains(.option) { m.insert(.option) }
        if modifiers.contains(.control) { m.insert(.control) }
        if modifiers.contains(.shift) { m.insert(.shift) }
        return m
    }
}
