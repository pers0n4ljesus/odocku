import OdockuCore

extension ShortcutBehaviour {
    var displayName: String {
        switch self {
        case .toggle: "Toggle"
        case .holdToPeek: "Hold to peek"
        }
    }
}
