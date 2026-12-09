// SPDX-License-Identifier: MPL-2.0
// A recorded mirror stream, as the app's demo plays it: the SysEx messages as they came, one after another, with a
// pause marker between them where the FM-1 was quiet, so the demo keeps the pace it was played at.
//
//   F0 7D 'T' 'M' ms0 ms1 ms2 F7   wait ms (7 bits a byte, low first; up to about 35 minutes) before the next message
//
// The marker is the app's own (7D: non-commercial) and never goes to a device. A file without markers (the first demo)
// plays at a fixed pace.
import Foundation

public enum Recording {
    /// The pause marker for `ms` milliseconds (clamped to what 21 bits hold).
    public static func pause(ms: Int) -> [UInt8] {
        let v = max(0, min(ms, (1 << 21) - 1))
        return [0xF0, 0x7D, 0x54, 0x4D, UInt8(v & 0x7F), UInt8((v >> 7) & 0x7F), UInt8((v >> 14) & 0x7F), 0xF7]
    }

    /// The milliseconds a pause marker asks for, or nil when the message is not one.
    public static func pauseMs(_ msg: [UInt8]) -> Int? {
        guard msg.count == 8, msg[0] == 0xF0, msg[1] == 0x7D, msg[2] == 0x54, msg[3] == 0x4D, msg[7] == 0xF7 else { return nil }
        return Int(msg[4]) | Int(msg[5]) << 7 | Int(msg[6]) << 14
    }

    /// Collects a session: `add` each message as it arrives, `data` at the end.
    public struct Recorder {
        private var bytes: [UInt8] = []
        private var last: Date?
        /// Pauses shorter than this are left out: the demo's own pace covers them.
        public var minPauseMs = 15

        public init() {}

        public var isEmpty: Bool { bytes.isEmpty }
        public var data: Data { Data(bytes) }

        public mutating func add(_ msg: [UInt8], at now: Date = Date()) {
            if let last {
                let ms = Int(now.timeIntervalSince(last) * 1000)
                if ms >= minPauseMs { bytes += Recording.pause(ms: ms) }
            }
            bytes += msg
            last = now
        }
    }
}
