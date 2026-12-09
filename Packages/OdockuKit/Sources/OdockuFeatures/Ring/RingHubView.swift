import OdockuCore
import OdockuDesign
import SwiftUI

/// Centre hub: a Settings button when idle, hovered item name + subtitle otherwise. No search (Spotlight
/// does it) and no hide-Dock toggle (menu bar + Settings have it) — user decisions 2026-12-09.
/// Its glass disc is part of `RingGlassShape`; this view only draws the content on top.
struct RingHubView: View {
    let title: String?
    let subtitle: String?
    let geometry: RingGeometry
    let onSettings: () -> Void

    private typealias R = GlassTokens.Ring
    private var scale: CGFloat { geometry.slotSize / RingGeometry.referenceSlot }

    var body: some View {
        VStack(spacing: R.hubSpacing * scale) {
            if let title {
                Text(title).font(.caption.weight(.semibold)).foregroundStyle(.primary)
                    .lineLimit(2).multilineTextAlignment(.center)
                if let subtitle {
                    Text(subtitle).font(.caption2).foregroundStyle(.secondary)
                }
            } else {
                hubButton("gearshape", label: "Settings", action: onSettings)
            }
        }
        .padding(R.hubSpacing * 3 * scale)
        .frame(width: geometry.hubDiameter, height: geometry.hubDiameter)
    }

    private func hubButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        let size = R.hubButtonSize * scale
        return Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: R.hubButtonGlyphSize * scale, weight: .semibold))
                .foregroundStyle(.primary)
                .frame(width: size, height: size)
                .background(Circle().fill(.white.opacity(R.chipFill)))
                .overlay(Circle().strokeBorder(.white.opacity(R.chipStroke), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}
