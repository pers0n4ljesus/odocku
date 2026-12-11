import Foundation

/// What the ring draws behind its icons (General › Ring background).
public enum RingBackground: String, CaseIterable, Sendable {
    /// Native Liquid Glass. Looks best; glass costs GPU memory for about a second whenever it appears or resizes.
    case glass
    /// An opaque fill. Cheapest surface that still has a platter.
    case solid
    /// No platter at all: bare icons, buttons and hub text. Popovers (stacks, hints) fall back to `solid`.
    case none
}

/// How Liquid Glass appears (General › Glass animation). Only applies to `RingBackground.glass`.
public enum GlassAnimation: String, CaseIterable, Sendable {
    /// The platter stays full size and fades with the window: ~93 MB peak on a 5K display, no spike on close.
    case fade
    /// The platter grows out of the pointer and shrinks back: ~130 MB peak, also on close.
    case grow
}

/// The ring's look, read once per opening.
public struct RingAppearance: Equatable, Sendable {
    public var background: RingBackground
    public var glassAnimation: GlassAnimation
    public var dimsDesktop: Bool

    public init(background: RingBackground = .glass, glassAnimation: GlassAnimation = .fade, dimsDesktop: Bool = true) {
        self.background = background
        self.glassAnimation = glassAnimation
        self.dimsDesktop = dimsDesktop
    }

    public static func load(from defaults: UserDefaults = .standard) -> RingAppearance {
        RingAppearance(
            background: defaults.string(forKey: SettingsKey.ringBackground).flatMap(RingBackground.init) ?? .glass,
            glassAnimation: defaults.string(forKey: SettingsKey.glassAnimation).flatMap(GlassAnimation.init) ?? .fade,
            dimsDesktop: defaults.object(forKey: SettingsKey.dimDesktop) as? Bool ?? true)
    }

    /// The platter keeps its full size and the window fades instead (resizing glass is what costs memory).
    public var platterFades: Bool { background == .glass && glassAnimation == .fade }

    /// Moves the old on/off "Liquid Glass ring" setting to `ringBackground` (off → solid), once.
    /// Reads only what is stored in `domain` (the app's own by default), never registered defaults.
    public static func migrateLegacySetting(
        in defaults: UserDefaults = .standard, domain: String = Bundle.main.bundleIdentifier ?? ""
    ) {
        let stored = defaults.persistentDomain(forName: domain) ?? [:]
        guard let legacy = stored[SettingsKey.legacyLiquidGlassRing] as? Bool else { return }
        if stored[SettingsKey.ringBackground] == nil {
            defaults.set((legacy ? RingBackground.glass : .solid).rawValue, forKey: SettingsKey.ringBackground)
        }
        defaults.removeObject(forKey: SettingsKey.legacyLiquidGlassRing)
    }
}
