/// Least-recently-used bookkeeping with a byte budget. Holds keys and costs only; the owner stores the values
/// and drops whatever `insert` reports as evicted. Pure, so the thumbnail cache's policy is testable.
public struct ByteBudgetLRU<Key: Hashable & Sendable>: Sendable {
    public let budget: Int
    private var costs: [Key: Int] = [:]
    /// Least recently used first.
    private var order: [Key] = []
    public private(set) var totalCost = 0

    public init(budget: Int) { self.budget = budget }

    public var count: Int { order.count }
    public func contains(_ key: Key) -> Bool { costs[key] != nil }

    public mutating func touch(_ key: Key) {
        guard costs[key] != nil else { return }
        order.removeAll { $0 == key }
        order.append(key)
    }

    /// Adds or replaces `key`, then evicts least-recently-used keys until the total fits the budget.
    /// The new key itself is never evicted, even if it alone exceeds the budget.
    public mutating func insert(_ key: Key, cost: Int) -> [Key] {
        remove(key)
        costs[key] = max(0, cost)
        order.append(key)
        totalCost += max(0, cost)
        var evicted: [Key] = []
        while totalCost > budget, let oldest = order.first, oldest != key {
            remove(oldest)
            evicted.append(oldest)
        }
        return evicted
    }

    public mutating func remove(_ key: Key) {
        guard let cost = costs.removeValue(forKey: key) else { return }
        order.removeAll { $0 == key }
        totalCost -= cost
    }

    public mutating func removeAll() {
        costs = [:]
        order = []
        totalCost = 0
    }
}
