import OdockuCore
import OdockuDesign
import SwiftUI

/// One permission: icon, name, purpose, then "Granted ✓" or a Grant… button (primary only while pending).
struct OnboardingPermissionRow: View {
    let kind: PermissionKind
    let granted: Bool
    let grant: () -> Void

    private typealias T = GlassTokens.Onboarding

    var body: some View {
        HStack(spacing: T.rowSpacing) {
            Image(systemName: symbol)
                .font(.system(size: T.rowIconSize * 0.5, weight: .medium))
                .foregroundStyle(.white)
                .frame(width: T.rowIconSize, height: T.rowIconSize)
                .background(tint, in: RoundedRectangle(cornerRadius: T.rowIconSize * 0.25, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(kind.displayName).font(.headline)
                Text(purpose).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer(minLength: T.rowSpacing)
            if granted {
                Label {
                    Text("Granted").foregroundStyle(.secondary)
                } icon: {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                }
                .font(.subheadline)
            } else {
                Button("Grant…", action: grant)
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.capsule)
                    .controlSize(.large)
            }
        }
        .padding(T.rowPadding)
        .background(.background.opacity(T.rowFill), in: shape)
        .overlay {
            if !granted { shape.strokeBorder(Color.accentColor.opacity(T.pendingRowStroke), lineWidth: 1.5) }
        }
        .accessibilityElement(children: .combine)
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: T.rowCornerRadius, style: .continuous) }

    private var symbol: String {
        switch kind {
        case .accessibility: "accessibility"
        case .screenRecording: "display"
        }
    }

    private var tint: Color {
        switch kind {
        case .accessibility: .blue
        case .screenRecording: .black
        }
    }

    private var purpose: String {
        switch kind {
        case .accessibility: "Detect shortcut and middle-click, focus windows"
        case .screenRecording: "Draw window thumbnails on hover"
        }
    }
}
