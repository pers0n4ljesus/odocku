import AppKit
import CoreServices
import Foundation
import os

public struct LiveTrashService: TrashService {
    private static let log = Logger(subsystem: "app.odocku", category: "bin")
    private static let finderID = "com.apple.finder"
    /// NSAppleScript blocks until the event is answered (up to the AE timeout), so it gets its own serial
    /// queue instead of a cooperative-pool thread.
    private static let scriptQueue = DispatchQueue(label: "app.odocku.bin.applescript", qos: .utility)
    private static let countInFlight = OSAllocatedUnfairLock(initialState: false)

    public init() {}

    private static var userTrash: URL? {
        try? FileManager.default.url(for: .trashDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
    }

    private static func entries(in directory: URL) -> Int? {
        guard let items = try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
        else { return nil }
        return items.filter { $0.lastPathComponent != ".DS_Store" }.count
    }

    public func itemCount() async -> Int? {
        let started = Self.countInFlight.withLock { busy -> Bool in
            if busy { return false }
            busy = true
            return true
        }
        guard started else { return nil }
        defer { Self.countInFlight.withLock { $0 = false } }

        // Full Disk Access: read the Trash folders directly (home plus each other volume's .Trashes/<uid>).
        if let home = Self.userTrash, var total = Self.entries(in: home) {
            let uid = String(getuid())
            let volumes =
                FileManager.default.mountedVolumeURLs(
                    includingResourceValuesForKeys: nil, options: [.skipHiddenVolumes]) ?? []
            for volume in volumes {
                total += Self.entries(in: volume.appending(path: ".Trashes/\(uid)")) ?? 0
            }
            return total
        }
        // No Full Disk Access: ask Finder, but only if that never prompts.
        guard Self.finderAutomationGranted,
            !NSRunningApplication.runningApplications(withBundleIdentifier: Self.finderID).isEmpty
        else { return nil }
        let source = "with timeout of 2 seconds\ntell application \"Finder\" to count items of trash\nend timeout"
        return await Self.runScript(source).map(Int.init)
    }

    public func empty() async -> Bool {
        let source = "with timeout of 600 seconds\ntell application \"Finder\" to empty trash\nend timeout"
        return await Self.runScript(source) != nil
    }

    @MainActor public func openInFinder() {
        guard let url = Self.userTrash else { return }
        NSWorkspace.shared.open(url)
    }

    public func moveToTrash(_ urls: [URL]) async {
        await withCheckedContinuation { continuation in
            NSWorkspace.shared.recycle(urls) { _, error in
                if let error { Self.log.error("Move to Bin failed: \(error.localizedDescription)") }
                continuation.resume()
            }
        }
    }

    /// Ejects like Finder and the Dock do: unmounts the disk's other partitions too, then ejects the device.
    public func unmount(_ volume: URL) async throws {
        try await FileManager.default.unmountVolume(at: volume, options: [.allPartitionsAndEjectDisk])
    }

    /// True when Odocku may already send Apple events to Finder; never prompts. May block, so call off main.
    private static var finderAutomationGranted: Bool {
        guard let desc = NSAppleEventDescriptor(bundleIdentifier: finderID).aeDesc else { return false }
        return AEDeterminePermissionToAutomateTarget(desc, typeWildCard, typeWildCard, false) == noErr
    }

    private static func runScript(_ source: String) async -> Int32? {
        await withCheckedContinuation { continuation in
            scriptQueue.async { continuation.resume(returning: runScriptSync(source)) }
        }
    }

    /// NSAppleScript isn't Sendable, so it is created and run inside this function and never leaves it.
    private static func runScriptSync(_ source: String) -> Int32? {
        guard let script = NSAppleScript(source: source) else { return nil }
        var error: NSDictionary?
        let result = script.executeAndReturnError(&error)
        if let error {
            log.error("AppleScript failed: \(error[NSAppleScript.errorNumber] as? Int ?? 0)")
            return nil
        }
        return result.int32Value
    }
}
