// SPDX-License-Identifier: MPL-2.0
import Foundation
import XCTest
@testable import FM1MirrorKit

final class RecordingTests: XCTestCase {
    func testPauseRoundTrip() {
        for ms in [0, 1, 127, 128, 1000, 60_000, (1 << 21) - 1] {
            XCTAssertEqual(Recording.pauseMs(Recording.pause(ms: ms)), ms)
        }
        XCTAssertEqual(Recording.pauseMs(Recording.pause(ms: 1 << 22)), (1 << 21) - 1)   // clamped
        XCTAssertNil(Recording.pauseMs(BigScreen.hello))
    }

    func testRecorderKeepsOrderAndPauses() {
        var r = Recording.Recorder()
        let t0 = Date(timeIntervalSince1970: 1000)
        let a: [UInt8] = [0xF0, 0x7D, 0x46, 0x53, 0x02, 0x41, 0xF7]
        let b: [UInt8] = [0xF0, 0x7D, 0x46, 0x53, 0x03, 0x10, 0x01, 0xF7]
        r.add(a, at: t0)
        r.add(b, at: t0.addingTimeInterval(0.005))      // under the minimum: no marker
        r.add(a, at: t0.addingTimeInterval(0.505))      // 500 ms later: a marker
        var split = SysExSplitter()
        let msgs = split.feed([UInt8](r.data))
        XCTAssertEqual(msgs.count, 4)
        XCTAssertEqual(msgs[0], a)
        XCTAssertEqual(msgs[1], b)
        XCTAssertEqual(Recording.pauseMs(msgs[2]), 500)
        XCTAssertEqual(msgs[3], a)
    }
}
