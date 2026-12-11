import OdockuCore
import OdockuDesign
import OdockuSystem
import SwiftUI

/// The first-run welcome guide: Welcome, Permissions, Try it (design: 06-07-menubar-onboarding.png).
struct OnboardingView: View {
    let coordinator: AppCoordinator
    let finish: () -> Void

    @State private var page = OnboardingPage.welcome
    private typealias T = GlassTokens.Onboarding

    private var permissions: LivePermissions { coordinator.permissions }
    private var pending: [PermissionKind] {
        OnboardingPage.pending(
            accessibility: permissions.accessibilityGranted, screenRecording: permissions.screenRecordingGranted)
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            content.frame(maxWidth: .infinity)
            Spacer(minLength: 0)
            footer
        }
        .padding(T.padding)
        .frame(width: T.windowSize.width, height: T.windowSize.height)
    }

    @ViewBuilder private var content: some View {
        switch page {
        case .welcome:
            OnboardingHeader(subtitle: openHint)
        case .permissions:
            VStack(spacing: 20) {
                OnboardingHeader(
                    subtitle: "Odocku needs two permissions to open with the middle mouse button and show live window previews.")
                VStack(spacing: T.rowSpacing) {
                    ForEach(PermissionKind.allCases, id: \.self) { kind in
                        OnboardingPermissionRow(kind: kind, granted: !pending.contains(kind)) { permissions.request(kind) }
                    }
                }
            }
        case .tryIt:
            OnboardingTryItPage(coordinator: coordinator)
        }
    }

    private var footer: some View {
        HStack {
            OnboardingPageDots(current: page)
            Spacer()
            if page == .permissions {
                Button("Skip for now", action: finish).buttonStyle(.plain).foregroundStyle(.secondary)
            }
            continueButton
        }
    }

    @ViewBuilder private var continueButton: some View {
        let title = page.isLast ? "Done" : "Continue"
        if page.continueIsPrimary(pending: pending) {
            Button(title, action: advance).buttonStyle(.borderedProminent).keyboardShortcut(.defaultAction)
        } else {
            Button(title, action: advance).buttonStyle(.bordered)
        }
    }

    private var openHint: String {
        guard let shortcut = coordinator.shortcut else { return "Middle-click to open it at your pointer." }
        return "Press \(shortcut.displayString) or middle-click to open it at your pointer."
    }

    private func advance() {
        if let next = page.next {
            withAnimation(T.pageSwitch) { page = next }
        } else {
            finish()
        }
    }
}
