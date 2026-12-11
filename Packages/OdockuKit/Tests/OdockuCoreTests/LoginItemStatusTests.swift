import Testing

@testable import OdockuCore

struct LoginItemStatusTests {
    @Test func toggleIsOnOnlyWhenRegistered() {
        #expect(LoginItemStatus.enabled.isOn)
        #expect(LoginItemStatus.requiresApproval.isOn)
        #expect(!LoginItemStatus.notRegistered.isOn)
        #expect(!LoginItemStatus.notFound.isOn)
    }

    @Test func footerOnlyWhilePendingApproval() {
        #expect(LoginItemStatus.requiresApproval.footer?.contains("Login Items") == true)
        #expect(LoginItemStatus.enabled.footer == nil)
        #expect(LoginItemStatus.notRegistered.footer == nil)
        #expect(LoginItemStatus.notFound.footer == nil)
    }
}
