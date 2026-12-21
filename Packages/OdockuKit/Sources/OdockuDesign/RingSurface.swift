import OdockuCore
import SwiftUI

/// What a surface is: the ring's platter, or a panel such as a stack or the key hints.
public enum RingSurfaceRole: Sendable {
    case platter
    case panel
}

/// Availability-neutral glass style so callers never reference macOS 26-only `SwiftUI.Glass`.
public enum RingSurfaceStyle: Sendable {
    case regular
    case clear

    @available(macOS 26.0, *)
    var nativeGlass: Glass {
        switch self {
        case .regular: .regular
        case .clear: .clear
        }
    }
}

/// A ring surface per General › Ring background: native Liquid Glass on macOS 26+, frosted material on
/// macOS 14–15, or a solid fill. Lets views stay free of branching.
private struct RingSurface<S: Shape>: ViewModifier {
    let style: RingSurfaceStyle
    let shape: S
    let role: RingSurfaceRole
    @AppStorage(SettingsKey.ringBackground) private var background: RingBackground = .glass
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        switch (background, role) {
        case (.glass, .platter):
            if #available(macOS 26.0, *) {
                // `.clear` glass works over dark backdrops with white text, but in Light Mode dark text needs
                // `.regular` frosted glass so labels and icons stay legible over any wallpaper.
                content.glassEffect(colorScheme == .light ? .regular : style.nativeGlass, in: shape)
            } else {
                content.background {
                    shape.fill(colorScheme == .light || style == .regular ? .regularMaterial : .ultraThinMaterial)
                    shape.stroke(GlassTokens.Color.materialStroke, lineWidth: 0.75)
                }
            }
        case (.glass, .panel):
            if #available(macOS 26.0, *) {
                content.glassEffect(style.nativeGlass, in: shape)
            } else {
                content.background {
                    shape.fill(.regularMaterial)
                    shape.stroke(GlassTokens.Color.materialStroke, lineWidth: 0.75)
                }
            }
        case (.solid, _):
            content.background {
                shape.fill(GlassTokens.Color.solidSurface)
                shape.stroke(GlassTokens.Color.solidSurfaceStroke, lineWidth: 0.5)
            }
        }
    }
}

/// Interactive glass control chrome (e.g. preview close button): Liquid Glass on macOS 26+, material on 14–15.
private struct GlassControlSurface<S: Shape>: ViewModifier {
    let shape: S

    func body(content: Content) -> some View {
        if #available(macOS 26.0, *) {
            content.glassEffect(.regular.interactive(), in: shape)
        } else {
            content.background {
                shape.fill(.regularMaterial)
                shape.stroke(GlassTokens.Color.materialStroke, lineWidth: 0.75)
            }
        }
    }
}

/// Availability-safe wrapper around `GlassEffectContainer` (macOS 26+); passes content through on 14–15.
public struct RingGlassContainer<Content: View>: View {
    private let spacing: CGFloat
    private let content: () -> Content

    public init(spacing: CGFloat = 0, @ViewBuilder content: @escaping () -> Content) {
        self.spacing = spacing
        self.content = content
    }

    public var body: some View {
        if #available(macOS 26.0, *) {
            GlassEffectContainer(spacing: spacing, content: content)
        } else {
            content()
        }
    }
}

extension View {
    /// Glass in `shape` (Liquid Glass on macOS 26+, frosted material on 14–15), or a solid fill of the same shape.
    public func ringSurface(_ style: RingSurfaceStyle = .regular, in shape: some Shape, role: RingSurfaceRole = .panel)
        -> some View
    {
        modifier(RingSurface(style: style, shape: shape, role: role))
    }

    /// Interactive glass surface for small floating controls (Liquid Glass on macOS 26+, material on 14–15).
    public func glassControlSurface(in shape: some Shape) -> some View {
        modifier(GlassControlSurface(shape: shape))
    }
}
