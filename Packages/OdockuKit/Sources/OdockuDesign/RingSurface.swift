import OdockuCore
import SwiftUI

/// What a surface is: the ring's platter can disappear (Ring background › None); panels such as stacks and
/// the key hints never do, because their labels need something behind them.
public enum RingSurfaceRole: Sendable {
    case platter
    case panel
}

/// A ring surface per General › Ring background: native Liquid Glass, a solid fill, or (platter only) nothing.
/// Lets views stay free of branching; the setting is re-read whenever the ring's views are built.
private struct RingSurface<S: Shape>: ViewModifier {
    let glass: Glass
    let shape: S
    let role: RingSurfaceRole
    @AppStorage(SettingsKey.ringBackground) private var background: RingBackground = .glass

    func body(content: Content) -> some View {
        switch (background, role) {
        case (.glass, _):
            content.glassEffect(glass, in: shape)
        case (.none, .platter):
            content
        case (.solid, _), (.none, .panel):
            content.background {
                shape.fill(GlassTokens.Color.solidSurface)
                shape.stroke(GlassTokens.Color.solidSurfaceStroke, lineWidth: 0.5)
            }
        }
    }
}

extension View {
    /// Glass in `shape`, or a solid fill of the same shape, or nothing for a platter, per the user's setting.
    public func ringSurface(_ glass: Glass = .regular, in shape: some Shape, role: RingSurfaceRole = .panel)
        -> some View
    {
        modifier(RingSurface(glass: glass, shape: shape, role: role))
    }
}
