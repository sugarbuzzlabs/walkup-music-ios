import Foundation

/// Pure navigation logic shared by the audio service and offline tests.
struct PlaybackQueue {
    private(set) var order: [Int]
    private(set) var position = 0

    init(count: Int) { order = Array(0..<max(0, count)) }

    init(order: [Int]) {
        precondition(Set(order) == Set(0..<order.count), "Queue order must be a permutation")
        self.order = order
    }

    var currentIndex: Int? {
        order.indices.contains(position) ? order[position] : nil
    }

    @discardableResult
    mutating func advance(repeating: Bool) -> Int? {
        guard !order.isEmpty else { return nil }
        position = position + 1 < order.count ? position + 1 : (repeating ? 0 : order.count)
        return currentIndex
    }

    @discardableResult
    mutating func previous(elapsed: TimeInterval) -> Int? {
        guard !order.isEmpty else { return nil }
        // The caller supplies time within this clip, not the source file offset.
        if currentIndex != nil && elapsed > 3 { return currentIndex }
        position = max(0, min(position - 1, order.count - 1))
        return currentIndex
    }

    /// Changing shuffle order preserves the currently playing track.
    @discardableResult
    mutating func setOrder(_ newOrder: [Int]) -> Bool {
        guard newOrder.count == order.count,
              Set(newOrder) == Set(0..<order.count) else { return false }
        let current = currentIndex
        order = newOrder
        if let current, let newPosition = order.firstIndex(of: current) { position = newPosition }
        return true
    }

    func startTime(for index: Int, in startTimes: [TimeInterval]) -> TimeInterval {
        guard startTimes.indices.contains(index), startTimes[index].isFinite else { return 0 }
        return max(0, startTimes[index])
    }
}
