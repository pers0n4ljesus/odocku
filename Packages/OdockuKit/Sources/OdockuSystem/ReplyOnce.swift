/// Delivers the first of several racing outcomes (a reply or a deadline) and drops the rest.
@MainActor
final class ReplyOnce: Sendable {
    private var handler: (@MainActor (Bool) -> Void)?

    init(_ handler: @escaping @MainActor (Bool) -> Void) { self.handler = handler }

    func call(_ ok: Bool) {
        guard let handler else { return }
        self.handler = nil
        handler(ok)
    }
}
