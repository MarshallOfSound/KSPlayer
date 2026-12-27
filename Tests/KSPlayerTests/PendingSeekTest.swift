import AVFoundation
@testable import KSPlayer
import XCTest

final class PendingSeekTest: XCTestCase {
    private let item = AVPlayerItem(asset: AVMutableComposition())

    @MainActor
    private func makeSeek() -> (seek: PendingSeek, results: () -> [Bool]) {
        final class Box { var results = [Bool]() }
        let box = Box()
        return (PendingSeek { _, finished in box.results.append(finished) }, { box.results })
    }

    @MainActor
    private func postJump(_ item: AVPlayerItem) {
        NotificationCenter.default.post(name: .AVPlayerItemTimeJumped, object: item)
    }

    @MainActor
    private func settle(_ seconds: TimeInterval = 0.05) async throws {
        try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
    }

    /// The receiver landed, but AVPlayer never called back.
    @MainActor
    func testAReceiverLandingEndsTheSeek() async throws {
        let (seek, results) = makeSeek()
        seek.watchReceiver(item: item)
        postJump(item)
        try await settle()
        XCTAssertEqual(results(), [true])
    }

    @MainActor
    func testItReportsOnlyOnce() async throws {
        let (seek, results) = makeSeek()
        seek.watchReceiver(item: item, deadline: 0.05)
        seek.finish(false)
        postJump(item)
        seek.finish(true)
        try await settle(0.2)
        XCTAssertEqual(results(), [false])
    }

    @MainActor
    func testTheDeadlineEndsTheSeek() async throws {
        let (seek, results) = makeSeek()
        seek.watchReceiver(item: item, deadline: 0.05)
        XCTAssertEqual(results(), [])
        try await settle(0.3)
        XCTAssertEqual(results(), [true])
    }

    @MainActor
    func testOnlyItsOwnItemCounts() async throws {
        let (seek, results) = makeSeek()
        seek.watchReceiver(item: item)
        postJump(AVPlayerItem(asset: AVMutableComposition()))
        try await settle()
        XCTAssertEqual(results(), [])
    }

    @MainActor
    func testWithoutAReceiverOnlyThePlayerEndsIt() async throws {
        let (seek, results) = makeSeek()
        postJump(item)
        try await settle()
        XCTAssertEqual(results(), [])
        seek.finish(true)
        XCTAssertEqual(results(), [true])
    }

    @MainActor
    func testWatchingAfterItEndedDoesNothing() async throws {
        let (seek, results) = makeSeek()
        seek.finish(true)
        seek.watchReceiver(item: item, deadline: 0.05)
        try await settle(0.2)
        XCTAssertEqual(results(), [true])
    }
}
