import Foundation

/// Watches `~/Library/Preferences/com.apple.dock.plist` with a vnode dispatch source (no timers).
/// cfprefsd replaces the file atomically, so a delete/rename re-arms the watch on the new file; while the file
/// is missing the Preferences directory is watched until it reappears.
@MainActor
public final class LiveDockPrefsWatcher: DockPrefsWatcher {
    private var source: DispatchSourceFileSystemObject?
    private var onChange: (@MainActor () -> Void)?
    private var pending = false

    private let directory: URL
    private var file: URL { directory.appending(path: "com.apple.dock.plist") }

    public init(preferencesDirectory: URL = FileManager.default.homeDirectoryForCurrentUser.appending(path: "Library/Preferences")) {
        directory = preferencesDirectory
    }

    public func start(onChange: @escaping @MainActor () -> Void) {
        stop()
        self.onChange = onChange
        arm()
    }

    public func stop() {
        source?.cancel() // the cancel handler closes the fd
        source = nil
        onChange = nil
        pending = false
    }

    private func arm() {
        source?.cancel()
        source = nil
        let fileFD = open(file.path, O_EVTONLY)
        let watchingFile = fileFD >= 0
        let fd = watchingFile ? fileFD : open(directory.path, O_EVTONLY)
        guard fd >= 0 else { return }
        let mask: DispatchSource.FileSystemEvent = watchingFile ? [.write, .delete, .rename, .extend, .attrib] : .write
        let src = DispatchSource.makeFileSystemObjectSource(fileDescriptor: fd, eventMask: mask, queue: .main)
        src.setEventHandler { [weak self] in
            MainActor.assumeIsolated { self?.handle(src.data, watchingFile: watchingFile) }
        }
        src.setCancelHandler { close(fd) }
        source = src
        src.resume()
    }

    private func handle(_ events: DispatchSource.FileSystemEvent, watchingFile: Bool) {
        if watchingFile {
            if !events.isDisjoint(with: [.delete, .rename]) { arm() } // file replaced: follow the new one
        } else if FileManager.default.fileExists(atPath: file.path) {
            arm() // the plist appeared: switch from the directory to the file
        } else {
            return
        }
        notify()
    }

    /// Coalesces a burst of events into one callback per main-queue turn.
    private func notify() {
        guard !pending else { return }
        pending = true
        DispatchQueue.main.async { [weak self] in
            MainActor.assumeIsolated {
                guard let self, self.pending else { return }
                self.pending = false
                self.onChange?()
            }
        }
    }
}
