import OdockuCore
import SwiftUI

/// What a surface is: the ring's platter, or a panel such as a stack or the key hints.
public enum RingSurfaceRole: Sendable {
    case platter
    case panel
}

/// A ring surface per General › Ring background: native Liquid Glass or a solid fill.
/// Lets views stay free of branching; the setting is re-read whenever the ring's views are built.
private struct RingSurface<S: Shape>: ViewModifier {
    let glass: Glass
    let shape: S
    let role: RingSurfaceRole
    @AppStorage(SettingsKey.ringBackground) private var background: RingBackground = .glass
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        switch (background, role) {
        case (.glass, .platter):
            // `.clear` glass works over dark backdrops with white text, but in Light Mode dark text needs
            // `.regular` frosted glass so labels and icons stay legible over any wallpaper.
            content.glassEffect(colorScheme == .light ? .regular : glass, in: shape)
        case (.glass, .panel):
            content.glassEffect(glass, in: shape)
        case (.solid, _):
            content.background {
                shape.fill(GlassTokens.Color.solidSurface)
                shape.stroke(GlassTokens.Color.solidSurfaceStroke, lineWidth: 0.5)
            }
        }
    }
}

extension View {
    /// Glass in `shape`, or a solid fill of the same shape, per the user's setting.
    public func ringSurface(_ glass: Glass = .regular, in shape: some Shape, role: RingSurfaceRole = .panel)
        -> some View
    {
        modifier(RingSurface(glass: glass, shape: shape, role: role))
    }
}
