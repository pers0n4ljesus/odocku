import CoreServices
import Foundation

/// Finder's Bin Apple events, built directly instead of compiling AppleScript source.
///
/// Compiling any AppleScript (`NSAppleScript`) makes macOS run an XProtect scan in-process, which builds a
/// YARA rules cache of ~12 MB that is never freed. Sending the same events as raw descriptors skips it.
/// Equivalent scripts: `count items of trash` and `empty trash`.
enum FinderTrashEvent {
    private static let finderID = "com.apple.finder"
    /// Finder's `trash` property and its `empty` command (Finder's scripting dictionary).
    private static let trashProperty = fourCharCode("trsh")
    private static let finderSuite = fourCharCode("fndr")
    private static let emptyCommand = fourCharCode("empt")

    /// `count items of trash`. Throws on an Apple event error (denied, timed out, Finder not running).
    static func countItems(timeout: TimeInterval) throws -> Int {
        let event = makeEvent(suite: AEEventClass(kAECoreSuite), id: AEEventID(kAECountElements))
        event.setParam(NSAppleEventDescriptor(typeCode: OSType(cObject)), forKeyword: AEKeyword(keyAEObjectClass))
        let reply = try event.sendEvent(options: [.waitForReply, .neverInteract], timeout: timeout)
        return Int(reply.paramDescriptor(forKeyword: keyDirectObject)?.int32Value ?? 0)
    }

    /// `empty trash`. May show the Automation consent prompt on first use.
    static func empty(timeout: TimeInterval) throws {
        let event = makeEvent(suite: finderSuite, id: emptyCommand)
        _ = try event.sendEvent(options: [.waitForReply, .canInteract], timeout: timeout)
    }

    /// An event to Finder whose direct object is `trash` (property `trsh` of the application).
    private static func makeEvent(suite: AEEventClass, id: AEEventID) -> NSAppleEventDescriptor {
        let event = NSAppleEventDescriptor.appleEvent(
            withEventClass: suite, eventID: id,
            targetDescriptor: NSAppleEventDescriptor(bundleIdentifier: finderID),
            returnID: AEReturnID(kAutoGenerateReturnID), transactionID: AETransactionID(kAnyTransactionID))
        event.setParam(trashSpecifier(), forKeyword: keyDirectObject)
        return event
    }

    private static func trashSpecifier() -> NSAppleEventDescriptor {
        let record = NSAppleEventDescriptor.record()
        record.setDescriptor(
            NSAppleEventDescriptor(typeCode: OSType(cProperty)), forKeyword: AEKeyword(keyAEDesiredClass))
        record.setDescriptor(
            NSAppleEventDescriptor(enumCode: OSType(formPropertyID)), forKeyword: AEKeyword(keyAEKeyForm))
        record.setDescriptor(NSAppleEventDescriptor(typeCode: trashProperty), forKeyword: AEKeyword(keyAEKeyData))
        record.setDescriptor(NSAppleEventDescriptor.null(), forKeyword: AEKeyword(keyAEContainer))
        return record.coerce(toDescriptorType: DescType(typeObjectSpecifier)) ?? record
    }

    private static func fourCharCode(_ code: String) -> FourCharCode {
        code.utf8.reduce(0) { $0 << 8 | FourCharCode($1) }
    }
}
