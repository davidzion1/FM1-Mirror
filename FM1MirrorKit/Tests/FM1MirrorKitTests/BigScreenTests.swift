// SPDX-License-Identifier: MPL-2.0
import XCTest
@testable import FM1MirrorKit

/// The Big Screen protocol, encoded here as the firmware's sm_rows (screen_mirror.c) does.
final class BigScreenTests: XCTestCase {
    static func encodeRow(y: Int, x0: Int, _ px: [UInt16], maxMessage: Int = 64) -> [[UInt8]] {
        var out: [[UInt8]] = []
        var i = 0
        while i < px.count {
            let x = x0 + i
            var m: [UInt8] = [0xF0, 0x7D, 0x46, 0x53, 0x01, UInt8(y & 127), UInt8(y >> 7), UInt8(x & 127), UInt8(x >> 7)]
            var k = 10
            while i < px.count && k + 5 <= maxMessage {
                var run = 1
                let c = px[i]
                while i + run < px.count && run < 127 && px[i + run] == c { run += 1 }
                m += [UInt8(run), UInt8(c & 127), UInt8(c >> 7 & 127), UInt8(c >> 14)]
                i += run
                k += 4
            }
            m.append(0xF7)
            out.append(m)
        }
        return out
    }

    func testRowsRoundTrip() {
        let s = MirrorScreen()
        var want = [UInt16](repeating: 0, count: 240 * 240)
        for y in [0, 1, 127, 128, 239] {
            let row = (0 ..< 240).map { UInt16(truncatingIfNeeded: ($0 / 7) &* 2654 &+ y &* 31) }
            for (x, c) in row.enumerated() { want[y * 240 + x] = c }
            for m in Self.encodeRow(y: y, x0: 0, row) { XCTAssertEqual(s.feedBigScreen(message: m), .row) }
        }
        XCTAssertEqual(s.pixels, want)
        XCTAssertEqual(s.stats.bad, 0)
    }

    func testPartialRowAndExtremes() {
        let s = MirrorScreen()
        let row: [UInt16] = [0xFFFF, 0xFFFF, 0xF800, 0x07E0, 0x001F]
        for m in Self.encodeRow(y: 200, x0: 230, row) { s.feedBigScreen(message: m) }
        XCTAssertEqual(Array(s.pixels[200 * 240 + 230 ..< 200 * 240 + 235]), row)
        XCTAssertEqual(s.pixels[200 * 240 + 229], 0)
    }

    func testNameTempoAndOthers() {
        let s = MirrorScreen()
        XCTAssertEqual(s.feedBigScreen(message: [0xF0, 0x7D, 0x46, 0x53, 0x02] + Array("Warm Pad".utf8) + [0xF7]), .name("Warm Pad"))
        XCTAssertEqual(s.feedBigScreen(message: [0xF0, 0x7D, 0x46, 0x53, 0x03, 120 & 127, 0, 0xF7]), .tempo(120))
        XCTAssertNil(s.feedBigScreen(message: MirrorScreen.request(1)))       // fm1-base's mirror is not this
        XCTAssertNil(MirrorFrame.parse(BigScreen.hello))                      // and this is not fm1-base's
        XCTAssertEqual(s.feedBigScreen(message: [0xF0, 0x7D, 0x46, 0x53, 0x01, 0x7F, 0x7F, 0, 0, 1, 0, 0, 0, 0xF7]), .other) // row out of range
    }

    func testLooks() {
        XCTAssertTrue(ScreenLook.color.paint(0xFFFF) == (255, 255, 255))
        XCTAssertTrue(ScreenLook.yellow.paint(0) == (0, 0, 0))
        XCTAssertTrue(ScreenLook.inverted.paint(0) == (255, 255, 255))
        let purple = ScreenLook.bright.paint(0x4010)                          // a dark purple gets readable
        XCTAssertGreaterThan(0.299 * Double(purple.0) + 0.587 * Double(purple.1) + 0.114 * Double(purple.2), 180)
    }
}
