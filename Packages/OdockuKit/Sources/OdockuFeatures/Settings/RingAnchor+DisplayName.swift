import OdockuCore

extension RingAnchor {
    var displayName: String {
        switch self {
        case .pointer: "Pointer position"
        case .screenCentre: "Screen centre"
        }
    }
}
