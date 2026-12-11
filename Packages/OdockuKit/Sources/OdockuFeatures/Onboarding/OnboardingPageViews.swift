import AppKit
import OdockuCore
import OdockuDesign
import SwiftUI

/// Shared header: icon, title, one line of copy.
struct OnboardingHeader: View {
    let subtitle: String
    var showsIcon = true
    private typealias T = GlassTokens.Onboarding

    var body: some View {
        VStack(spacing: 10) {
            if showsIcon {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable()
                    .frame(width: T.iconSize, height: T.iconSize)
            }
            Text("Your Dock, in a ring").font(.largeTitle.bold())
            Text(subtitle)
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: T.contentWidth)
        }
    }
}

/// Page 3: the one decision left, then Done.
struct OnboardingTryItPage: View {
    let coordinator: AppCoordinator
    private typealias T = GlassTokens.Onboarding

    var body: some View {
        VStack(spacing: 24) {
            OnboardingHeader(subtitle: "Change this any time in Settings › Native Dock.")
            HStack {
                Text("Hide the macOS Dock").font(.headline)
                Spacer()
                Toggle("Hide the macOS Dock", isOn: Binding(get: { coordinator.dockHidden }, set: { coordinator.setDockHidden($0) }))
                    .toggleStyle(.switch)
                    .labelsHidden()
            }
            .padding(T.rowPadding)
            .frame(maxWidth: T.contentWidth)
            .background(.background.opacity(T.rowFill), in: RoundedRectangle(cornerRadius: T.rowCornerRadius, style: .continuous))
        }
    }
}
