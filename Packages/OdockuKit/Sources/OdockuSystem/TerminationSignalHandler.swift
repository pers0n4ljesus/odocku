import Dispatch
import Foundation

/// Turns SIGTERM (e.g. `killall Odocku`) into a normal app termination so cleanup still runs.
@MainActor
public final class TerminationSignalHandler {
    private var source: DispatchSourceSignal?

    public init() {}

    public func start(_ onTerminate: @escaping @MainActor () -> Void) {
        guard source == nil else { return }
        signal(SIGTERM, SIG_IGN)
        let source = DispatchSource.makeSignalSource(signal: SIGTERM, queue: .main)
        source.setEventHandler { MainActor.assumeIsolated { onTerminate() } }
        source.resume()
        self.source = source
    }
}
