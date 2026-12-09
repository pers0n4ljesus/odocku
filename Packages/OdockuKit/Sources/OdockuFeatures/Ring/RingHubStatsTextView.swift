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
        .font(.system(size: G.textFontSize))
        .lineLimit(1)
        .minimumScaleFactor(G.textMinScale)
        .frame(width: diameter - G.inset * 2 - G.textInset * 2)
        .frame(width: diameter, height: diameter)
        .accessibilityElement()
        .accessibilityLabel(gauges.textSummary)
    }

    private func row(_ label: String, _ value: Double?) -> some View {
        HStack(spacing: G.textColumnGap) {
            Text(label).foregroundStyle(.secondary)
            Spacer(minLength: 0)
            Text(value.map { "\(Int(($0 * 100).rounded()))%" } ?? "–")
                .foregroundStyle(.primary)
                .monospacedDigit()
        }
    }
}
