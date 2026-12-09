import OdockuDesign
import SwiftUI

/// A filled region below a gently waving surface. `level` (0…1, from the bottom) is animatable so changes ease.
struct FluidWaveShape: Shape {
    var level: Double
    /// Wave phase in radians; 0 amplitude gives a flat surface.
    var phase: Double
    var amplitude: CGFloat

    var animatableData: Double {
        get { level }
        set { level = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard level > 0 else { return path }
        let surface = rect.maxY - rect.height * CGFloat(min(level, 1))
        let amp = rect.height * amplitude
        let steps = 24
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        for i in 0...steps {
            let t = Double(i) / Double(steps)
            let y = surface + amp * CGFloat(sin(t * GlassTokens.Gauge.waveCount * 2 * .pi + phase))
            path.addLine(to: CGPoint(x: rect.minX + rect.width * CGFloat(t), y: y))
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
