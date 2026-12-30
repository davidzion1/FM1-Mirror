// SPDX-License-Identifier: MPL-2.0
// The session, on FM1MirrorKit's MirrorLink (the Core MIDI side, the same code mirrorcli proves against an FM-1 from
// a Mac): the FM-1 found among the endpoints, the mirror asked for (cmd 0x50: 2 refresh at the start, 1 every 2 s;
// the device gives up after 6 s without one), refreshed when a frame is missed, off (0) when the app goes to the
// background or the user disconnects. The screen is MirrorScreen's; the picture is drawn 30 times a second at most.
import Combine
import FM1MirrorKit
import Foundation
import UIKit

typealias MIDIDevice = MirrorEndpoint

@MainActor
final class MirrorController: ObservableObject {
    enum State: Equatable { case idle, connecting, mirroring, demo, failed(String) }

    @Published private(set) var devices: [MIDIDevice] = []
    @Published private(set) var state: State = .idle {
        didSet {
            // The screen stays on while there is a picture to watch (mirroring, connecting, the demo), and dims as
            // usual otherwise (in the background too: pauseForBackground sets .idle).
            let keepAwake: Bool
            switch state {
            case .connecting, .mirroring, .demo: keepAwake = true
            case .idle, .failed: keepAwake = false
            }
            if UIApplication.shared.isIdleTimerDisabled != keepAwake { UIApplication.shared.isIdleTimerDisabled = keepAwake }
        }
    }
    @Published private(set) var image: CGImage?
    @Published private(set) var stats = MirrorStats()
    @Published private(set) var hello: MirrorHello?
    @Published private(set) var input: MirrorInput?
    @Published private(set) var wire = MirrorLink.Wire()
    @Published private(set) var mirrorFrames = 0
    @Published var selected: MIDIDevice?
    /// Which screen protocol the firmware answered in: fm1-base's (LOOM-8 …) or FM-1 Big Screen's (Skiff + Big Screen,
    /// SLOOP, Melodee, M-VAVE's Open firmware + Big Screen, which also answers over Bluetooth).
    @Published private(set) var proto: ScreenProtocol = .unknown
    /// The sound playing, as Big Screen firmwares report it.
    @Published private(set) var soundName = ""
    @Published var look: ScreenLook = ScreenLook(rawValue: UserDefaults.standard.string(forKey: "look") ?? "") ?? .color {
        didSet { UserDefaults.standard.set(look.rawValue, forKey: "look"); lastGeneration = -1; redrawIfChanged() }
    }

    enum ScreenProtocol: Equatable { case unknown, base, bigScreen }

    let screen = MirrorScreen()
    private var link: MirrorLink?
    private var keepAlive: Timer?
    private var redraw: Timer?
    private var lastGeneration = -1
    private var lastRefreshAsk = Date.distantPast
    private var connectedAt = Date.distantPast
    private var ticks = 0
    /// Mirror messages since connecting; `mirrorFrames` follows it at the redraw rate.
    private var framesSeen = 0
    /// A demo being recorded (long press on the status line): when it began, and the stream so far.
    @Published private(set) var recordingSince: Date?
    private var recorder = Recording.Recorder()
    /// Mirror by itself when an FM-1 turns up (paired over Bluetooth, plugged in, the app opened), not after Stopp.
    private var userStopped = false
    private var knownDevices: Set<MIDIDevice.ID> = []
    private var demoTask: Task<Void, Never>?
    /// How much slower than recorded the demo plays: each pause is stretched by this. (The bundled recording changes
    /// pages quickly; at 1 it is hard to follow.)
    private static let demoSlowdown = 2.0
    private var lifecycle: [AnyCancellable] = []

    init() {
        do {
            let l = try MirrorLink(name: "FM1Mirror")
            // (the main queue: cheaper than a Task per message, and strictly in order, row after row)
            l.onMessage = { [weak self] msg in DispatchQueue.main.async { MainActor.assumeIsolated { self?.handle(msg) } } }
            l.onSetupChanged = { [weak self] in Task { @MainActor in self?.rescan() } }
            link = l
        } catch {
            state = .failed(String(describing: error))
        }
        rescan()
        let nc = NotificationCenter.default
        nc.publisher(for: UIApplication.didEnterBackgroundNotification).sink { [weak self] _ in self?.pauseForBackground() }
            .store(in: &lifecycle)
        nc.publisher(for: UIApplication.willEnterForegroundNotification).sink { [weak self] _ in
            self?.knownDevices = []                   // (back in front: mirror again by itself)
            self?.rescan()
        }
            .store(in: &lifecycle)
    }

    func rescan() {
        guard let link else { return }
        let found = link.endpoints()
        devices = found
        if selected == nil || !found.contains(where: { $0.id == selected?.id }) {
            selected = found.first(where: { $0.looksLikeFM1 && $0.destination != nil }) ?? found.first(where: { $0.destination != nil })
        }
        if case .mirroring = state, link.isConnected, !found.contains(where: { $0.id == selected?.id }) {
            disconnect(note: String(localized: "The connection to the FM-1 is gone."))
        }
        let newFM1 = found.first { $0.looksLikeFM1 && $0.destination != nil && !knownDevices.contains($0.id) }
        knownDevices = Set(found.map(\.id))
        if let newFM1 {
            userStopped = false
            // An FM-1 plugged in or paired after the app started: take it, unless one is already being mirrored.
            // (Without an FM-1 at launch the menu falls back to any MIDI device, e.g. iOS's network session, and kept it.)
            switch state {
            case .mirroring, .connecting: break
            default: selected = newFM1
            }
        }
        if !userStopped, let s = selected, s.looksLikeFM1, s.destination != nil {
            switch state {
            case .idle, .failed: connect()
            default: break
            }
        }
    }

    /// Stopp in the toolbar: no mirroring by itself until the FM-1 comes again.
    func stopByUser() {
        userStopped = true
        disconnect()
    }

    // MARK: the session

    func connect() {
        guard let link else { return }
        guard let dev = selected, dev.destination != nil else {
            state = .failed(String(localized: "No MIDI device with an input and an output. Connect the FM-1 by USB-C or pair it over Bluetooth."))
            return
        }
        stopDemo()
        do { try link.connect(dev) } catch { state = .failed("\(dev.label): \(error)"); return }
        screen.clear()
        screen.resync()
        mirrorFrames = 0
        framesSeen = 0
        hello = nil
        proto = .unknown
        soundName = ""
        state = .connecting
        connectedAt = Date()
        ticks = 0
        outbox.removeAll()
        enqueue([MirrorScreen.request(2), BigScreen.helloAll])   // both protocols asked: the firmware answers in the one it has
        wire = link.wire
        keepAlive?.invalidate()
        keepAlive = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self, let link = self.link else { return }
                self.ticks += 1
                let again: Bool
                if case .connecting = self.state, Date().timeIntervalSince(self.connectedAt) > 6, self.ticks % 6 == 0 {
                    again = true                          // (asked again: the first may have gone before the device was ready)
                } else { again = false }
                var out: [[UInt8]] = []
                if self.proto != .base { out.append(again ? BigScreen.helloAll : BigScreen.hello) }   // Big Screen: once a second
                if self.proto != .bigScreen, self.ticks % 2 == 0 { out.append(MirrorScreen.request(again ? 2 : 1)) } // fm1-base: every 2 s
                self.enqueue(out)
                if self.wire != link.wire { self.wire = link.wire }
            }
        }
        startRedraw()
    }

    func disconnect(note: String? = nil) {
        if recordingSince != nil { recordingSince = nil; recorder = Recording.Recorder() }   // (half a recording is no demo)
        keepAlive?.invalidate()
        keepAlive = nil
        outbox.removeAll()
        if let link, link.isConnected {
            if proto != .bigScreen { link.send(MirrorScreen.request(0)) }   // (Big Screen stops by itself without hellos)
            link.disconnect()
        }
        stopRedraw()
        state = note.map { .failed($0) } ?? .idle
    }

    func askRefresh() {
        guard let link, link.isConnected else { return }
        screen.resync()
        var out: [[UInt8]] = []
        if proto != .bigScreen { out.append(MirrorScreen.request(2)) }
        if proto != .base { out.append(BigScreen.helloAll) }
        enqueue(out)
    }

    /// Requests go out one at a time, 15 ms apart: some firmwares (ECHOFIELD, JAMTRACK) hold one incoming SysEx at a
    /// time, so a Big Screen hello right behind an fm1-base request pushed the request out, and the picture stayed
    /// empty until the FM-1 was restarted (their own companion app waits 12 ms after each message for the same reason).
    private var outbox: [[UInt8]] = []
    private var draining = false

    private func enqueue(_ messages: [[UInt8]]) {
        outbox += messages
        drain()
    }

    private func drain() {
        guard !draining, !outbox.isEmpty else { return }
        guard let link, link.isConnected else { outbox.removeAll(); return }
        draining = true
        link.send(outbox.removeFirst())
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(15))
            self?.draining = false
            self?.drain()
        }
    }

    private func handle(_ msg: [UInt8]) {
        if recordingSince != nil { recorder.add(msg) }
        // (counters published by the redraw tick, values only when they change: every @Published set redraws the
        //  whole view, and a full Big Screen picture is 240 row messages)
        if let b = screen.feedBigScreen(message: msg) {
            framesSeen += 1
            if proto != .bigScreen { proto = .bigScreen }
            switch b {
            case .row: if case .connecting = state { state = .mirroring }
            case .name(let n): if soundName != n { soundName = n }
            default: break
            }
            return
        }
        let r = screen.feed(message: msg)
        if r.cmd != nil {
            framesSeen += 1
            if proto != .base {
                proto = .base
                askRefresh()                              // (the whole screen, asked once more now that the protocol is known:
            }                                             //  a keep-alive alone switches the mirror on but sends only changes)
        }
        if r.cmd == MirrorCommand.request, let h = screen.hello {
            hello = h
            if h.on, case .connecting = state { state = .mirroring }
        }
        if r.cmd == MirrorCommand.input { input = screen.input }
        if r.wantsRefresh, Date().timeIntervalSince(lastRefreshAsk) > 0.5 {
            lastRefreshAsk = Date()
            askRefresh()
        }
        if case .connecting = state, r.cmd == MirrorCommand.rect || r.cmd == MirrorCommand.fill { state = .mirroring }
    }

    /// A hint for the status line only when the screen is overdue (4 s after connecting), else nil.
    var problemNote: String? {
        guard case .connecting = state, Date().timeIntervalSince(connectedAt) > 4 else { return nil }
        return wireNote
    }

    /// The status line's details: what the wire says while the screen is awaited, or after a failure.
    var wireNote: String {
        let w = link?.wire ?? wire
        if case .connecting = state, Date().timeIntervalSince(connectedAt) > 4 {
            if w.packets == 0 { return String(localized: "Nothing comes back from the FM-1. This firmware probably doesn't send its screen; the setup guide lists firmwares that do.") + " " + w.summary }
            if w.sysex == 0 { return String(localized: "MIDI comes in, but no SysEx: not a mirror.") + " " + w.summary }
            if mirrorFrames == 0 { return String(localized: "SysEx comes in, but not the mirror's: the firmware probably lacks it.") + " " + w.summary }
        }
        return w.summary + " / \(mirrorFrames) mirror"
    }

    // MARK: the picture

    private func startRedraw() {
        redraw?.invalidate()
        redraw = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.redrawIfChanged() }
        }
    }

    private func stopRedraw() {
        redraw?.invalidate()
        redraw = nil
    }

    private func redrawIfChanged() {
        if mirrorFrames != framesSeen { mirrorFrames = framesSeen }
        if stats != screen.stats { stats = screen.stats }
        guard screen.generation != lastGeneration else { return }
        lastGeneration = screen.generation
        image = Self.makeImage(screen.rgba(look: look))
    }

    static func makeImage(_ rgba: [UInt8]) -> CGImage? {
        let w = MirrorScreen.width, h = MirrorScreen.height
        guard let provider = CGDataProvider(data: Data(rgba) as CFData) else { return nil }
        return CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w * 4,
                       space: CGColorSpaceCreateDeviceRGB(),
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
                       provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    }

    // MARK: background

    private func pauseForBackground() {
        switch state {
        case .mirroring, .connecting: disconnect(); state = .idle
        default: break
        }
    }

    // MARK: recording a demo (for the app's own: the stream as it comes, with its pauses)

    /// Starts recording while mirroring; the whole screen is asked for first, so the recording opens on a full picture.
    func startRecording() {
        guard case .mirroring = state else { return }
        recorder = Recording.Recorder()
        recordingSince = Date()
        askRefresh()
    }

    /// Stops recording and writes the file (FM1-demo-<date>.syx in the temporary folder), or nil when nothing came.
    func stopRecording() -> URL? {
        guard recordingSince != nil else { return nil }
        recordingSince = nil
        guard !recorder.isEmpty else { return nil }
        let stamp = Date().formatted(.iso8601.year().month().day().time(includingFractionalSeconds: false))
            .replacingOccurrences(of: ":", with: "-")
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("FM1-demo-\(stamp).syx")
        do { try recorder.data.write(to: url) } catch { return nil }
        recorder = Recording.Recorder()
        return url
    }

    // MARK: the demo (a recorded stream, so the app shows a screen with no FM-1 around)

    func startDemo() {
        disconnect()
        guard let url = Bundle.main.url(forResource: "demo", withExtension: "syx"),
              let data = try? Data(contentsOf: url) else {
            state = .failed(String(localized: "No demo recording in the app."))
            return
        }
        var splitter = SysExSplitter()
        let messages = splitter.feed([UInt8](data))
        screen.clear()
        screen.resync()
        state = .demo
        startRedraw()
        demoTask?.cancel()
        soundName = ""
        let timed = messages.contains { Recording.pauseMs($0) != nil }
        demoTask = Task { [weak self] in
          repeat {                                       // (the demo plays over and over, as on a shelf)
            self?.screen.resync()
            for (k, msg) in messages.enumerated() {
                if Task.isCancelled { return }
                guard let self else { return }
                if let ms = Recording.pauseMs(msg) {      // a recording with its pauses: at its pace, slowed down
                    try? await Task.sleep(nanoseconds: UInt64(Double(ms) * Self.demoSlowdown * 1_000_000))
                    continue
                }
                if let b = self.screen.feedBigScreen(message: msg) {
                    if case .name(let n) = b, self.soundName != n { self.soundName = n }
                } else {
                    self.screen.feed(message: msg)
                }
                if timed {
                    if k % 40 == 0 { await Task.yield() }
                } else if k % 3 == 0 {                    // (the first demo, no pauses: about the pace it was made)
                    try? await Task.sleep(nanoseconds: 20_000_000)
                }
            }
            // The last screen stays a moment, then it starts again. (The first demo, with no pauses, is only a few
            // seconds long: played once it stood still on its last screen and looked broken.)
            try? await Task.sleep(nanoseconds: timed ? 1_000_000_000 : 3_000_000_000)
          } while !Task.isCancelled
        }
    }

    func stopDemo() {
        demoTask?.cancel()
        demoTask = nil
        if case .demo = state { state = .idle; stopRedraw() }
    }
}
