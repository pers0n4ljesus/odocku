import Testing
@testable import OdockuCore

@Test func permissionDisplayNames() {
    #expect(PermissionKind.accessibility.displayName == "Accessibility")
    #expect(PermissionKind.screenRecording.displayName == "Screen Recording")
}

@Test func permissionSettingsURLs() {
    #expect(PermissionKind.accessibility.settingsURL.absoluteString
        == "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
    #expect(PermissionKind.screenRecording.settingsURL.absoluteString
        == "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture")
}
