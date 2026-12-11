import OdockuCore
import OdockuDesign
import SwiftUI

/// Pager dots: the current page is a pill.
struct OnboardingPageDots: View {
    let current: OnboardingPage
    private typealias T = GlassTokens.Onboarding

    var body: some View {
        HStack(spacing: T.dotSpacing) {
            ForEach(OnboardingPage.allCases, id: \.self) { page in
                Capsule()
                    .fill(Color.primary.opacity(page == current ? 0.85 : T.inactiveDotOpacity))
                    .frame(width: page == current ? T.activeDotWidth : T.dot, height: T.dot)
            }
        }
        .animation(T.pageSwitch, value: current)
        .accessibilityElement()
        .accessibilityLabel("Page \(current.rawValue + 1) of \(OnboardingPage.allCases.count)")
    }
}
