import Testing
@testable import OdockuCore

@Suite struct OnboardingPageTests {
    @Test func pagesAreOrdered() {
        #expect(OnboardingPage.allCases == [.welcome, .permissions, .tryIt])
        #expect(OnboardingPage.welcome.next == .permissions)
        #expect(OnboardingPage.tryIt.next == nil)
        #expect(OnboardingPage.tryIt.isLast)
        #expect(!OnboardingPage.welcome.isLast)
        #expect(OnboardingPage.welcome.previous == nil)
        #expect(OnboardingPage.tryIt.previous == .permissions)
    }

    @Test func pendingListsMissingPermissions() {
        #expect(OnboardingPage.pending(accessibility: true, screenRecording: true).isEmpty)
        #expect(OnboardingPage.pending(accessibility: false, screenRecording: true) == [.accessibility])
        #expect(OnboardingPage.pending(accessibility: false, screenRecording: false) == [.accessibility, .screenRecording])
    }

    @Test func continueMutedOnlyWhilePermissionsPending() {
        let pending: [PermissionKind] = [.screenRecording]
        #expect(!OnboardingPage.permissions.continueIsPrimary(pending: pending))
        #expect(OnboardingPage.permissions.continueIsPrimary(pending: []))
        #expect(OnboardingPage.welcome.continueIsPrimary(pending: pending))
        #expect(OnboardingPage.tryIt.continueIsPrimary(pending: pending))
    }
}
