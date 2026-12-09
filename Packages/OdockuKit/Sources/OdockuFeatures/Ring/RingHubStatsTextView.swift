import OdockuDesign
import SwiftUI

/// Plain-text hub stats: CPU / GPU / RAM as percentages, "–" when unreadable.
struct RingHubStatsTextView: View {
    let gauges: HubGaugeModel
    let diameter: CGFloat

    private typealias G = GlassTokens.Gauge

    var body: some View {
        VStack(alignment: .leading, spacing: G.textRowSpacing) {
            row("CPU", gauges.cpu)
            row("GPU", gauges.gpu)
            row("RAM", gauges.memory)
        }
        .font(.system(size: fontSize, design: .rounded))
        .lineLimit(1)
        .minimumScaleFactor(G.textMinScale)
        .shadow(color: .black.opacity(G.textShadowOpacity), radius: G.textShadowRadius)
        .frame(width: diameter * G.textWidthRatio)
        .frame(width: diameter, height: diameter)
        .accessibilityElement()
        .accessibilityLabel(gauges.textSummary)
    }

    private var fontSize: CGFloat { min(max(diameter * G.textFontRatio, G.textFontMin), G.textFontMax) }

    private func row(_ label: String, _ value: Double?) -> some View {
        HStack(spacing: G.textColumnGap) {
            Text(label).fontWeight(.medium).foregroundStyle(.primary.opacity(G.textLabelOpacity))
            Spacer(minLength: 0)
            Text(value.map { "\(Int(($0 * 100).rounded()))%" } ?? "–")
                .fontWeight(.semibold)
                .foregroundStyle(.primary)
                .monospacedDigit()
        }
    }
}
