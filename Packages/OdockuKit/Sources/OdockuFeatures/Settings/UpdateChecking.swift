/// What Settings needs from the updater. The app target implements it with Sparkle, so Features never imports it.
@MainActor
public protocol UpdateChecking: AnyObject {
    var automaticallyChecksForUpdates: Bool { get set }
    var canCheckForUpdates: Bool { get }
    func checkForUpdates()
}
