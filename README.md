# FM-1 Display for iPhone and iPad

Formerly "FM-1 Mirror". Renamed in version 1.1, so it is not confused with FM-1 Big Screen, whose apps used that name
before.

The M-VAVE FM-1's screen, live and large on an iPhone or iPad: over a USB-C cable or over Bluetooth MIDI. Made for
anyone who finds the FM-1's 240 x 240 display too small. Optimised for the foldable iPhone Duo (closed, open and
tent mode). The app is in English and German and follows the device's language.

Also runs on Macs with Apple silicon (from the Mac App Store, listed as "Designed for iPad"): tested on an M2 Pro,
over USB and Bluetooth.

An independent app: not made by, endorsed by or affiliated with M-VAVE.

**Setting up the FM-1 and using the app:** [GUIDE.md](GUIDE.md) (English) · [ANLEITUNG.md](ANLEITUNG.md) (Deutsch)

**Privacy:** the app collects no data. [Privacy policy](docs/privacy.md)

**Questions and problems:** [open an issue](https://github.com/davidzion1/FM1-Mirror/issues)

## What it needs

- An FM-1 with a firmware that sends its screen. Two ways (the guide shows both):
  - **Over USB-C:** a firmware that sends its screen by itself. Tested in December 2026: Arctic Scream 2.2.1,
    Bass Something 2 0.9.6, DRONE 1.1, DUELL 1.5.6, ECHOFIELD 0.2.15, Faded Signal 3.7, FOMAJAM 0.1.12, FRASIL 3.5,
    JAMTRACK 0.2.3, LOAF BREAKER 0.9.130, Mutable Dreams 2.5, OberVave 3.8 and 4.0, OFFWORLD 0.7.0,
    Patchwerk 1.0.3, Polly 0.6.5, Shine On 3.5.2 and Skiff Atlatl 1.2.5. Firmwares built on
    [fm1-base](https://github.com/charlesvestal/fm1-base) send their screen only if built with its mirror on
    (`mirror = true` in `fm1.toml`); [LOOM-8](https://github.com/charlesvestal/fm1-loom) switched it off in 0.19.
  - **Over USB-C and Bluetooth:** M-VAVE's Open firmware with **Big Screen**.
- An iPhone or iPad with iOS 17 or later.

## What it does

- Mirrors the FM-1's screen, starting by itself when an FM-1 is plugged in or paired, also after the app was opened.
  Tap the picture for a clean full-screen view; tap again for the controls.
- Shows the sound playing, as Big Screen reports it, and five looks (colour, bright, yellow, white or inverted).
- Keeps the screen awake while mirroring.
- A chord guide beside or under the picture: a key and scale, the key's chords as roman numerals with inversions and
  7ths, and the FM-1 keys to hold.
- A demo (no FM-1 needed) that plays a recorded session.

Over Bluetooth the picture arrives about half a second late: Bluetooth MIDI carries picture data only slowly. Over
the cable there is no delay.

## Build

Xcode 26 or later. Open `FM1Mirror.xcodeproj`, set your team under Signing & Capabilities, pick your iPhone and run.
The project is a synchronized folder (`FM1Mirror/`) plus the local package `FM1MirrorKit/`.

- `FM1MirrorKit/` holds the wire formats and the decoders with no UI and no Core MIDI: `swift test` in that folder runs
  its tests on the Mac, among them a whole recorded stream decoded and compared pixel for pixel with fm1-base's Python
  decoder, and Big Screen rows encoded the way the firmware does.
- The simulator: `--demo` as a launch argument starts the demo at once (screenshots); Core MIDI in the simulator sees
  the Mac's MIDI devices, so an FM-1 plugged into the Mac can be mirrored there too.
- Recording a new demo: while mirroring, a long press on the status line starts recording ("REC"); another stops it and
  shares the file. Replace `FM1Mirror/demo.syx` with it. The file is the SysEx stream as it came, with pause markers
  (`F0 7D 54 4D ms0 ms1 ms2 F7`) so the demo plays at the pace it was recorded.

## The protocols, in short

- **Big Screen** (pfkellogg's, on M-VAVE's Open firmware and others): the host sends `F0 7D 46 53 00 F7` about once a
  second (`01` asks for the whole screen again); the FM-1 answers with screen rows
  (`F0 7D 'F' 'S' 01 row col {count colour}… F7`, 7-bit packed RGB565 runs), the sound name (`02`) and the tempo (`03`).
  It answers over USB and over Bluetooth MIDI. See `BigScreen.swift`.
- **fm1-base's mirror** (`device/mirror.c`): `F0 pack7(00 59 cmd len24 body ~sum8(body)) F7`. The host sends cmd 0x50
  with 2 (the whole screen), then 1 every 2 s as a keep-alive, and 0 to stop; the FM-1 answers with its hello,
  run-length coded rectangles and fills, and its panel. See `MirrorScreen.swift`.

Core MIDI delivers SysEx as Universal MIDI Packets (SysEx7), reassembled in `UMPSysEx.swift`.

## Credits and licence

MPL-2.0. This is a fork of [FM1Mirror](https://github.com/davidpryan/FM1Mirror), Copyright (C) 2026 David Ryan, whose
mirror format and reference decoder follow [fm1-base](https://github.com/charlesvestal/fm1-base) by Charles Vestal
(MPL-2.0). Big Screen support, Bluetooth, the German translation, the iPhone Duo layouts and the demo recorder:
Copyright (C) 2026 davidzion1, under the same licence. The bundled demo is a recording by
davidzion1 from 2026-12-13, played back with the pauses it was recorded with.

**Big Screen** is the original work of Patrick ([pfkellogg](https://github.com/pfkellogg)):
[FM-1 Big Screen](https://github.com/pfkellogg/fm1-mirror), the project that created the Big Screen protocol and its
apps for Mac, Windows, Linux, Android and iOS.

Note: parts of `FM1MirrorKit/Sources/FM1MirrorKit/BigScreen.swift` (the hello constants and the row decoding) match
`Sources/Codec.swift` of [pfkellogg/fm1-mirror-ios](https://github.com/pfkellogg/fm1-mirror-ios), Copyright (C) 2026
Patrick F. Kellogg, GPL-3.0-or-later. Patrick F. Kellogg has given permission to use those lines in this app under
MPL-2.0.

Big Screen protocol and decoding by Patrick F. Kellogg ([aikellogg.com](https://aikellogg.com)).

M-VAVE and FM-1 are names of their owner, used here only to say which device the app works with.
