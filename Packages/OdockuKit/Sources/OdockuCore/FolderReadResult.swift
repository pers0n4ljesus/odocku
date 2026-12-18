import Foundation

/// Outcome of reading a folder's contents for a stack, distinguishing a permission denial from an empty or missing folder.
public enum FolderReadResult: Equatable, Sendable {
    case entries([StackEntry])
    case permissionDenied

    /// Privacy & Security › Files and Folders pane in System Settings.
    public static let privacySettingsURL = URL(
        string: "x-apple.systempreferences:com.apple.preference.security?Privacy_FilesAndFolders")!

    /// True when the error domain and code indicate macOS denied permission to read the folder (TCC or POSIX).
    public static func isPermissionDenied(domain: String, code: Int) -> Bool {
        if domain == NSCocoaErrorDomain && code == NSFileReadNoPermissionError {
            return true
        }
        if domain == NSPOSIXErrorDomain
            && (code == Int(POSIXErrorCode.EPERM.rawValue) || code == Int(POSIXErrorCode.EACCES.rawValue))
        {
            return true
        }
        return false
    }

    /// True when `error` (or its underlying error) indicates permission to read the folder was denied.
    public static func isPermissionDenied(_ error: any Error) -> Bool {
        let nsError = error as NSError
        if isPermissionDenied(domain: nsError.domain, code: nsError.code) {
            return true
        }
        if let underlying = nsError.userInfo[NSUnderlyingErrorKey] as? NSError {
            return isPermissionDenied(domain: underlying.domain, code: underlying.code)
        }
        return false
    }
}
