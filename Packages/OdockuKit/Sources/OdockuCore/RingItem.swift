import Foundation

/// Anything that can occupy an item slot on the ring.
public enum RingItem: Identifiable, Hashable, Sendable {
    case app(AppItem, section: AppSection)
    case inner(InnerItem)
    case bin

    public var id: String {
        switch self {
        case .app(let app, _): app.id
        case .inner(let item): item.id
        case .bin: "bin"
        }
    }
}
