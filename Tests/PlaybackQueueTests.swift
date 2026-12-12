import XCTest
#if SWIFT_PACKAGE
@testable import PlaybackCore
#else
@testable import WalkoutDJ
#endif

final class PlaybackQueueTests: XCTestCase {
    func testEmptyQueueNeverSelectsATrack() {
        var queue = PlaybackQueue(count: 0)
        XCTAssertNil(queue.currentIndex)
        XCTAssertNil(queue.advance(repeating: true))
        XCTAssertNil(queue.previous(elapsed: 10))
    }

    func testAdvanceStopsAtEndWithoutRepeat() {
        var queue = PlaybackQueue(count: 2)
        XCTAssertEqual(queue.currentIndex, 0)
        XCTAssertEqual(queue.advance(repeating: false), 1)
        XCTAssertNil(queue.advance(repeating: false))
        XCTAssertNil(queue.advance(repeating: false))
        XCTAssertEqual(queue.previous(elapsed: 0), 1)
    }

    func testRepeatWrapsAndSingleTrackRepeats() {
        var queue = PlaybackQueue(count: 2)
        XCTAssertEqual(queue.advance(repeating: true), 1)
        XCTAssertEqual(queue.advance(repeating: true), 0)
        var single = PlaybackQueue(count: 1)
        XCTAssertEqual(single.advance(repeating: true), 0)
    }

    func testPreviousRestartsAfterThresholdOrMovesBack() {
        var queue = PlaybackQueue(count: 3)
        queue.advance(repeating: false)
        XCTAssertEqual(queue.previous(elapsed: 3.1), 1)
        XCTAssertEqual(queue.previous(elapsed: 3), 0)
        XCTAssertEqual(queue.previous(elapsed: 0), 0)
    }

    func testPreviousUsesClipElapsedTimeInsteadOfFileOffset() {
        var queue = PlaybackQueue(count: 2)
        queue.advance(repeating: false)
        let start = queue.startTime(for: 1, in: [0, 30])
        XCTAssertEqual(queue.previous(elapsed: 31 - start), 0)
    }

    func testShuffledOrderVisitsEachTrackOnce() {
        var queue = PlaybackQueue(order: [2, 0, 3, 1])
        var visited: [Int] = []
        while let index = queue.currentIndex {
            visited.append(index)
            queue.advance(repeating: false)
        }
        XCTAssertEqual(visited, [2, 0, 3, 1])
    }

    func testTogglingShufflePreservesThePlayingTrack() {
        var queue = PlaybackQueue(count: 3)
        queue.advance(repeating: false)
        XCTAssertTrue(queue.setOrder([2, 0, 1]))
        XCTAssertEqual(queue.currentIndex, 1)
        XCTAssertTrue(queue.setOrder([0, 1, 2]))
        XCTAssertEqual(queue.currentIndex, 1)
        XCTAssertEqual(queue.advance(repeating: false), 2)
    }

    func testInvalidOrdersDoNotCorruptQueue() {
        var queue = PlaybackQueue(count: 3)
        for order in [[0, 0, 1], [0, 1], [0, 1, 3]] {
            XCTAssertFalse(queue.setOrder(order))
            XCTAssertEqual(queue.order, [0, 1, 2])
        }
    }

    func testMissingOrInvalidClipOffsetsDefaultToZero() {
        let queue = PlaybackQueue(count: 3)
        XCTAssertEqual(queue.startTime(for: 0, in: [12]), 12)
        XCTAssertEqual(queue.startTime(for: 2, in: [12]), 0)
        XCTAssertEqual(queue.startTime(for: -1, in: [12]), 0)
        XCTAssertEqual(queue.startTime(for: 0, in: [-3]), 0)
        XCTAssertEqual(queue.startTime(for: 0, in: [.nan]), 0)
    }
}
