import Foundation
import Testing

@testable import OdockuCore

@Suite("FolderReadResult")
struct FolderReadResultTests {
    @Test func detectsCocoaNoPermissionError() {
        #expect(FolderReadResult.isPermissionDenied(domain: NSCocoaErrorDomain, code: NSFileReadNoPermissionError))
        let error = NSError(domain: NSCocoaErrorDomain, code: NSFileReadNoPermissionError)
        #expect(FolderReadResult.isPermissionDenied(error))
    }

    @Test func detectsPOSIXPermissionErrors() {
        #expect(
            FolderReadResult.isPermissionDenied(domain: NSPOSIXErrorDomain, code: Int(POSIXErrorCode.EPERM.rawValue)))
        #expect(
            FolderReadResult.isPermissionDenied(domain: NSPOSIXErrorDomain, code: Int(POSIXErrorCode.EACCES.rawValue)))
        let eperm = NSError(domain: NSPOSIXErrorDomain, code: Int(POSIXErrorCode.EPERM.rawValue))
        let eacces = NSError(domain: NSPOSIXErrorDomain, code: Int(POSIXErrorCode.EACCES.rawValue))
        #expect(FolderReadResult.isPermissionDenied(eperm))
        #expect(FolderReadResult.isPermissionDenied(eacces))
    }

    @Test func detectsUnderlyingPOSIXPermissionError() {
        let underlying = NSError(domain: NSPOSIXErrorDomain, code: Int(POSIXErrorCode.EPERM.rawValue))
        let wrapped = NSError(
            domain: NSCocoaErrorDomain, code: NSFileReadUnknownError, userInfo: [NSUnderlyingErrorKey: underlying])
        #expect(FolderReadResult.isPermissionDenied(wrapped))
    }

    @Test func ignoresNonPermissionErrors() {
        #expect(!FolderReadResult.isPermissionDenied(domain: NSCocoaErrorDomain, code: NSFileReadNoSuchFileError))
        #expect(
            !FolderReadResult.isPermissionDenied(domain: NSPOSIXErrorDomain, code: Int(POSIXErrorCode.ENOENT.rawValue)))
        #expect(!FolderReadResult.isPermissionDenied(domain: "custom.domain", code: NSFileReadNoPermissionError))
        let missing = NSError(domain: NSCocoaErrorDomain, code: NSFileReadNoSuchFileError)
        let enoent = NSError(domain: NSPOSIXErrorDomain, code: Int(POSIXErrorCode.ENOENT.rawValue))
        #expect(!FolderReadResult.isPermissionDenied(missing))
        #expect(!FolderReadResult.isPermissionDenied(enoent))
    }

    @Test func privacySettingsURLPointsToFilesAndFolders() {
        #expect(
            FolderReadResult.privacySettingsURL.absoluteString
                == "x-apple.systempreferences:com.apple.preference.security?Privacy_FilesAndFolders")
    }
}
