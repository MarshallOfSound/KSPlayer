import CoreMedia
@testable import KSPlayer
import XCTest

final class KSAVPlayerExternalPlaybackTest: XCTestCase {
    @MainActor
    func testOnlyAReceiverExcusesMissingTracks() {
        XCTAssertTrue(KSAVPlayer.mayLackVideoTracks(trackCount: 0, isExternalPlaybackActive: true))
        XCTAssertFalse(KSAVPlayer.mayLackVideoTracks(trackCount: 0, isExternalPlaybackActive: false))
    }

    @MainActor
    func testUnplayableTracksStillFailOnAReceiver() {
        XCTAssertFalse(KSAVPlayer.mayLackVideoTracks(trackCount: 1, isExternalPlaybackActive: true))
        XCTAssertFalse(KSAVPlayer.mayLackVideoTracks(trackCount: 2, isExternalPlaybackActive: false))
    }

    @MainActor
    func testTimesAreAlwaysSafeToConvertToInt() {
        for time in [CMTime.invalid, .indefinite, .positiveInfinity, .negativeInfinity,
                     CMTime(seconds: .nan, preferredTimescale: 600), CMTime(value: 1, timescale: 0)] {
            XCTAssertEqual(KSAVPlayer.finiteSeconds(time), 0)
        }
        XCTAssertEqual(KSAVPlayer.finiteSeconds(CMTime(value: 1500, timescale: 600)), 2.5)
        XCTAssertEqual(KSAVPlayer.finiteSeconds(.zero), 0)
    }
}
