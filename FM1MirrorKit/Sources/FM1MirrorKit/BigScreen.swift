// SPDX-License-Identifier: MPL-2.0
// NOTE: the hello constants and the row decoding below match Sources/Codec.swift of pfkellogg/fm1-mirror-ios,
// Copyright (C) 2026 Patrick F. Kellogg (AIKellogg), GPL-3.0-or-later, used here under MPL-2.0 with
// the author's permission. Big Screen protocol and decoding by Patrick F. Kellogg (aikellogg.com).
// The second screen protocol: "FM-1 Big Screen" (pfkellogg/fm1_open screen_mirror, MIT), built into
// Skiff + Big Screen, SLOOP, Melodee, ChoralRoot, JIANT and M-VAVE's Open firmware + Big Screen. The latter answers
// over Bluetooth MIDI too.
//
//   host -> FM-1: F0 7D 'F' 'S' 00 F7  hello, about once a second (01: and send the whole screen again)
//   FM-1 -> host: F0 7D 'F' 'S' 01 row_lo row_hi col_lo col_hi {count c0-6 c7-13 c14-15}... F7   one painted row
//                 F0 7D 'F' 'S' 02 name... F7   the sound playing (ASCII)
//                 F0 7D 'F' 'S' 03 lo hi F7     the tempo (Skiff)

public enum BigScreen {
    public static let hello: [UInt8] = [0xF0, 0x7D, 0x46, 0x53, 0x00, 0xF7]
    /// Hello, and send the whole screen again.
    public static let helloAll: [UInt8] = [0xF0, 0x7D, 0x46, 0x53, 0x01, 0xF7]

    public enum Message: Equatable {
        case row
        case name(String)
        case tempo(Int)
        case other
    }

    static func isBigScreen(_ m: [UInt8]) -> Bool {
        m.count >= 6 && m[0] == 0xF0 && m[1] == 0x7D && m[2] == 0x46 && m[3] == 0x53 && m[m.count - 1] == 0xF7
    }
}

extension MirrorScreen {
    /// One whole F0 .. F7 message in the Big Screen protocol; nil if it is not one.
    @discardableResult
    public func feedBigScreen(message m: [UInt8]) -> BigScreen.Message? {
        guard BigScreen.isBigScreen(m) else { return nil }
        let n = m.count
        switch m[4] {
        case 0x01:
            guard n >= 10 else { noteBad(); return .other }
            let y = Int(m[5] & 127) | Int(m[6] & 127) << 7
            var x = Int(m[7] & 127) | Int(m[8] & 127) << 7
            guard y < MirrorScreen.height else { noteBad(); return .other }
            var row: [(Int, UInt16)] = []
            var i = 9
            while i + 4 <= n - 1 {
                let c = UInt32(m[i + 1] & 127) | UInt32(m[i + 2] & 127) << 7 | UInt32(m[i + 3] & 127) << 14
                let count = Int(m[i] & 127)
                for _ in 0 ..< count {
                    if x < MirrorScreen.width { row.append((x, UInt16(truncatingIfNeeded: c))) }
                    x += 1
                }
                i += 4
            }
            paintRow(y, row)
            return .row
        case 0x02:
            let bytes = m[5 ..< n - 1].filter { $0 >= 0x20 && $0 < 0x7F }
            return .name(String(decoding: bytes, as: UTF8.self))
        case 0x03:
            guard n >= 8 else { return .other }
            return .tempo(Int(m[5] & 127) | Int(m[6] & 127) << 7)
        default:
            return .other
        }
    }
}
