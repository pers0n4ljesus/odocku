import Testing
@testable import OdockuCore

struct ByteBudgetLRUTests {
    @Test func evictsLeastRecentlyUsedUntilWithinBudget() {
        var lru = ByteBudgetLRU<Int>(budget: 100)
        #expect(lru.insert(1, cost: 40).isEmpty)
        #expect(lru.insert(2, cost: 40).isEmpty)
        #expect(lru.insert(3, cost: 40) == [1])
        #expect(lru.totalCost == 80)
    }

    @Test func touchProtectsFromEviction() {
        var lru = ByteBudgetLRU<Int>(budget: 100)
        _ = lru.insert(1, cost: 40)
        _ = lru.insert(2, cost: 40)
        lru.touch(1)
        #expect(lru.insert(3, cost: 40) == [2])
        #expect(lru.contains(1))
    }

    @Test func oversizedItemStaysAloneAndEvictsTheRest() {
        var lru = ByteBudgetLRU<Int>(budget: 100)
        _ = lru.insert(1, cost: 10)
        #expect(lru.insert(2, cost: 500) == [1])
        #expect(lru.count == 1 && lru.contains(2))
    }

    @Test func reinsertReplacesCost() {
        var lru = ByteBudgetLRU<Int>(budget: 100)
        _ = lru.insert(1, cost: 90)
        _ = lru.insert(1, cost: 20)
        #expect(lru.totalCost == 20 && lru.count == 1)
    }

    @Test func removeAllResets() {
        var lru = ByteBudgetLRU<Int>(budget: 100)
        _ = lru.insert(1, cost: 50)
        lru.removeAll()
        #expect(lru.count == 0 && lru.totalCost == 0)
    }
}
