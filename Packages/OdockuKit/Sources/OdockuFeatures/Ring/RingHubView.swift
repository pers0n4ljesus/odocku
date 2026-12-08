import OdockuCore
import OdockuDesign
import SwiftUI

/// Centre hub: search prompt + quick buttons when idle, hovered item name + subtitle otherwise.
/// A plain fill (not glass) so it never stacks glass on the platter's glass.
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
                Image(systemName: "magnifyingglass")
                    .font(.system(size: R.hubSearchGlyphSize * scale))
                    .foregroundStyle(.primary)
                Text("Type to search").font(.caption2).foregroundStyle(.secondary)
                    .lineLimit(1).minimumScaleFactor(0.8)  // the compact hub is ~84pt wide
                HStack(spacing: R.hubButtonSpacing * scale) {
                    hubButton("gearshape", label: "Settings", action: onSettings)
                    hubButton("eye.slash", label: "Hide Dock") {}  // Native Dock hiding lands in M3.
                }
            }
        }
        .padding(R.hubSpacing * 3 * scale)
        .frame(width: geometry.hubDiameter, height: geometry.hubDiameter)
        .background(Circle().fill(.white.opacity(R.chipFill)))
        .overlay(Circle().strokeBorder(.white.opacity(R.chipStroke), lineWidth: 1))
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
