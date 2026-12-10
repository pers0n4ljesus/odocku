import OdockuCore
import SwiftUI

/// A ring surface: native Liquid Glass, or a solid fill when General › Liquid Glass ring is off.
/// Lets views stay free of branching; the setting is re-read whenever the ring's views are built.
private struct RingSurface<S: Shape>: ViewModifier {
    let glass: Glass
    let shape: S
    @AppStorage(SettingsKey.liquidGlassRing) private var liquidGlass = true

    func body(content: Content) -> some View {
        if liquidGlass {
            content.glassEffect(glass, in: shape)
        } else {
            content.background {
                shape.fill(GlassTokens.Color.solidSurface)
                shape.stroke(GlassTokens.Color.solidSurfaceStroke, lineWidth: 0.5)
            }
        }
    }
}

extension View {
    /// Glass in `shape`, or a solid fill of the same shape when the user turned Liquid Glass off.
    public func ringSurface(_ glass: Glass = .regular, in shape: some Shape) -> some View {
        modifier(RingSurface(glass: glass, shape: shape))
    }
}
