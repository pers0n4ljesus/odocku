import OdockuCore

extension OtherMouseButton {
    var displayName: String {
        switch self {
        case .none: "None"
        case .button4: "Button 4"
        case .button5: "Button 5"
        }
    }
}
