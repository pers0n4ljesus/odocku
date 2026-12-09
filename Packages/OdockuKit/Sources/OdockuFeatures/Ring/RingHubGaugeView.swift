import OdockuDesign
import SwiftUI

/// Two fluid gauges inside the hub: memory used (left, blue) │ GPU busy (right, green). No text: the numbers
/// are in the tooltip and the accessibility label.
struct RingHubGaugeView: View {
    let gauges: HubGaugeModel
    let diameter: CGFloat
    /// Pauses the wave timeline (gauges hidden).
    let isActive: Bool

    private typealias G = GlassTokens.Gauge
    private var reduceMotion: Bool { RingMotion.reduceMotion }

    var body: some View {
        let size = diameter - G.inset * 2
        TimelineView(.animation(paused: !isActive || reduceMotion)) { context in
            let t = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate / G.wavePeriod * 2 * .pi
            HStack(spacing: G.gap) {
                half(level: gauges.memory, color: G.memoryColor, phase: t)
                half(level: gauges.gpu, color: G.gpuColor, phase: t + G.phaseOffset)
            }
            .frame(width: size, height: size)
            .clipShape(.circle)
        }
        .frame(width: diameter, height: diameter)
        .help(gauges.summary)
        .accessibilityElement()
        .accessibilityLabel(gauges.summary)
    }

    private func half(level: Double?, color: Color, phase: Double) -> some View {
        FluidWaveShape(level: level ?? 0, phase: phase, amplitude: reduceMotion ? 0 : G.amplitude)
            .fill(LinearGradient(
                colors: [color.opacity(G.topOpacity), color.opacity(G.bottomOpacity)], startPoint: .top, endPoint: .bottom))
            .animation(reduceMotion ? nil : .easeInOut(duration: G.levelDuration), value: level)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
