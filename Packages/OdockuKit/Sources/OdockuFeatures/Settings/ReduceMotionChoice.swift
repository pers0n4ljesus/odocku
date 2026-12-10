import OdockuCore

/// General › Reduce motion. Raw values match the `reduceMotion` setting's allowed strings.
enum ReduceMotionChoice: String, CaseIterable {
    case system, on, off

    var displayName: String {
        switch self {
        case .system: "Use system setting"
        case .on: "On"
        case .off: "Off"
        }
    }
}
