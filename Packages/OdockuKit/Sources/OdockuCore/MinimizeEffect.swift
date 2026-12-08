/// Dock › "Minimise windows using" (`com.apple.dock` `mineffect`).
public enum MinimizeEffect: String, CaseIterable, Sendable {
    case genie, scale

    /// The Dock's default when the key is absent or holds a value we don't offer (e.g. the hidden "suck").
    public static let `default` = MinimizeEffect.genie

    public init(prefValue: Any?) {
        self = (prefValue as? String).flatMap(MinimizeEffect.init(rawValue:)) ?? .default
    }
}
