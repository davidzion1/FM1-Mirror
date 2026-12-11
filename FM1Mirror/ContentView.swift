// SPDX-License-Identifier: MPL-2.0
import FM1MirrorKit
import SwiftUI

struct ContentView: View {
    @EnvironmentObject var mirror: MirrorController
    @StateObject private var guide = GuideSettings()
    @State private var chromeHidden = false
    @State private var bluetoothShown = false
    @State private var aboutShown = false
    @State private var showDetails = false
    @State private var recorded: RecordedFile?

    var body: some View {
        GeometryReader { geo in
            let landscape = geo.size.width > geo.size.height
            ZStack {
                Color.black.ignoresSafeArea()
                VStack(spacing: 6) {
                    if !chromeHidden { toolbar.padding(.horizontal, 10).padding(.top, 4) }
                    if guide.shown {
                        if landscape { landscapeBody(geo) } else { portraitBody(geo) }
                    } else {
                        Spacer(minLength: 0)
                        screen.frame(width: plainSide(geo), height: plainSide(geo))
                        Spacer(minLength: 0)
                    }
                    if !chromeHidden { status.padding(.horizontal, 10).padding(.bottom, 6) }
                }
            }
        }
        .sheet(isPresented: $bluetoothShown, onDismiss: { mirror.rescan() }) {
            BluetoothSheet { bluetoothShown = false }
        }
        .sheet(isPresented: $aboutShown) { AboutSheet { aboutShown = false } }
        .sheet(item: $recorded) { file in ShareSheet(items: [file.url]) }
        .statusBarHidden(chromeHidden)
        .persistentSystemOverlays(chromeHidden ? .hidden : .automatic)
        .onAppear {                                  // (--demo: the recording at once, for a look with no FM-1: simulators, screenshots)
            if CommandLine.arguments.contains("--demo") { mirror.startDemo() }
            if CommandLine.arguments.contains("--mirror") {            // (--mirror: connect at once; a simulator with the FM-1 on the Mac)
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { mirror.rescan(); mirror.connect() }
            }
        }
    }

    // MARK: layouts

    private func landscapeBody(_ geo: GeometryProxy) -> some View {
        // Both panes get the same width, at least minPane: on a small landscape window (the iPhone Duo's
        // outer screen) the FM-1's screen gives way rather than squeezing a pane into a sliver.
        let minPane: CGFloat = 150, gaps: CGFloat = 6 * 2 + 8 * 2
        let side = max(200, min(geo.size.height - (chromeHidden ? 20 : 110), geo.size.width - gaps - 2 * minPane))
        let pane = max(minPane, (geo.size.width - gaps - side) / 2)
        return HStack(alignment: .top, spacing: 6) {
            ChordPane(g: guide).frame(width: pane)
            VStack(spacing: 4) {
                Spacer(minLength: 0)
                screen.aspectRatio(1, contentMode: .fit)
                if guide.keyboard == .centre { KeyboardStrip(g: guide); legend }
                Spacer(minLength: 0)
            }
            .frame(width: side)
            KeyScalePane(g: guide).frame(width: pane)
        }
        .padding(.horizontal, 8)
    }

    private func portraitBody(_ geo: GeometryProxy) -> some View {
        VStack(spacing: 6) {
            // The FM-1's screen first: as wide as the window, up to 70 % of its height (the iPhone Duo's outer screen
            // is small), the guide scrolls in what is left.
            screen.aspectRatio(1, contentMode: .fit)
                .frame(maxWidth: .infinity)
                .frame(height: min(geo.size.width, geo.size.height * 0.7))
                .layoutPriority(1)
            if guide.keyboard == .centre { KeyboardStrip(g: guide).padding(.horizontal, 8); legend }
            // (each pane scrolls inside itself; wrapping them in another ScrollView cut them off at the bottom)
            HStack(alignment: .top, spacing: 6) {
                ChordPane(g: guide)
                KeyScalePane(g: guide)
            }
            .frame(maxHeight: .infinity)
            .padding(.horizontal, 8)
        }
    }

    private var legend: some View {
        HStack(spacing: 12) {
            Label { Text("in the scale") } icon: { RoundedRectangle(cornerRadius: 2).fill(GuideColor.scaleWhite).frame(width: 9, height: 9) }
            Label { Text("the chord") } icon: { RoundedRectangle(cornerRadius: 2).fill(GuideColor.on).frame(width: 9, height: 9) }
            Label { Text("root") } icon: { RoundedRectangle(cornerRadius: 2).stroke(GuideColor.root, lineWidth: 2).frame(width: 9, height: 9) }
        }
        .font(.system(size: 9)).foregroundStyle(GuideColor.dim)
    }

    private var screen: some View {
        ScreenView(image: mirror.image)
            .onTapGesture { withAnimation(.easeInOut(duration: 0.2)) { chromeHidden.toggle() } }
    }

    private func plainSide(_ geo: GeometryProxy) -> CGFloat {
        let reserve: CGFloat = chromeHidden ? 0 : 140
        return max(120, min(geo.size.width, geo.size.height - reserve))
    }

    // MARK: chrome

    /// One row where it fits (landscape, iPad, the inner screen of an iPhone Duo), two rows on a narrow screen.
    private var toolbar: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 14) { devicePicker; tools; Spacer(minLength: 8); actions }
            VStack(spacing: 6) {
                HStack(spacing: 14) { devicePicker; Spacer(minLength: 8); tools }
                HStack(spacing: 12) { Spacer(minLength: 0); actions }
            }
        }
        .font(.callout)
        .lineLimit(1)
    }

    /// A menu with its own one-line label: a menu-style Picker wraps a long device name (such as
    /// "Network Session 1") onto two lines and pushes the icons off the trailing edge of a narrow screen.
    private var devicePicker: some View {
        Menu {
            Picker("Device", selection: $mirror.selected) {
                Text("No device").tag(MIDIDevice?.none)
                ForEach(mirror.devices) { d in
                    (d.destination == nil ? Text("\(d.label) (input only)") : Text(verbatim: d.label)).tag(MIDIDevice?.some(d))
                }
            }
            .pickerStyle(.inline)
        } label: {
            HStack(spacing: 5) {
                Group {
                    if let d = mirror.selected { Text(verbatim: d.label) } else { Text("No device") }
                }
                .lineLimit(1)
                .truncationMode(.tail)
                Image(systemName: "chevron.up.chevron.down").imageScale(.small)
            }
            .foregroundStyle(.white)
        }
        .accessibilityLabel(Text("Device"))
        .frame(maxWidth: 220, alignment: .leading)
    }

    /// Icons only, so they never crowd the row (VoiceOver reads the labels).
    private var tools: some View {
        HStack(spacing: 18) {
            Button { bluetoothShown = true } label: { Label("Bluetooth", systemImage: "dot.radiowaves.left.and.right") }
            Menu {
                Picker("Look", selection: $mirror.look) {
                    ForEach(ScreenLook.allCases) { Text(LocalizedStringKey($0.label)).tag($0) }
                }
            } label: { Label("Look", systemImage: "circle.lefthalf.filled") }
            Button { aboutShown = true } label: { Label("About", systemImage: "info.circle") }
            Button { withAnimation { guide.shown.toggle() } } label: {
                Label(guide.shown ? LocalizedStringKey("Hide chords") : LocalizedStringKey("Chords"),
                      systemImage: guide.shown ? "pianokeys.inverse" : "pianokeys")
            }
        }
        .labelStyle(.iconOnly)
        .imageScale(.large)
        .fixedSize()
    }

    @ViewBuilder private var actions: some View {
        switch mirror.state {
        case .mirroring, .connecting:
            Button("Refresh") { mirror.askRefresh() }.fixedSize()
            Button("Stop", role: .destructive) { mirror.stopByUser() }.fixedSize()
        case .demo:
            Button("Stop demo") { mirror.stopDemo() }.fixedSize()
        default:
            Button("Mirror") { mirror.connect() }.buttonStyle(.borderedProminent).fixedSize()
            Button("Demo") { mirror.startDemo() }.fixedSize()
        }
    }

    /// One short line: the dot, what is happening (or the sound playing), and a hint only when something is wrong.
    /// A tap shows the counters and what the wire says, for troubleshooting.
    private var status: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Circle().fill(dot).frame(width: 9, height: 9)
                if let since = mirror.recordingSince {
                    TimelineView(.periodic(from: since, by: 1)) { ctx in
                        let s = Int(ctx.date.timeIntervalSince(since))
                        Text(verbatim: "REC \(s / 60):" + String(format: "%02d", s % 60))
                            .font(.footnote.bold().monospacedDigit()).foregroundStyle(.red)
                    }
                }
                if case .mirroring = mirror.state, !mirror.soundName.isEmpty {
                    Text(verbatim: "♪ " + mirror.soundName).font(.footnote.bold()).lineLimit(1)
                } else {
                    Text(stateText).font(.footnote).lineLimit(1)
                }
                Spacer()
            }
            if let note = mirror.problemNote {
                Text(note).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
            }
            if showDetails {
                if mirror.stats.frames > 0 {
                    Text("\(mirror.stats.frames) frames · \(mirror.stats.gaps) gaps · \(mirror.stats.bad) bad")
                        .font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                }
                switch mirror.state {
                case .connecting, .mirroring, .failed:
                    Text(mirror.wireNote).font(.caption2.monospacedDigit()).foregroundStyle(.secondary).lineLimit(2)
                default:
                    EmptyView()
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { showDetails.toggle() }
        .onLongPressGesture {                        // (records a demo while mirroring; again: stop and share the file)
            if mirror.recordingSince != nil {
                if let url = mirror.stopRecording() { recorded = RecordedFile(url: url) }
            } else {
                mirror.startRecording()
            }
        }
        .accessibilityHint(Text("Shows or hides connection details"))
    }

    private var dot: Color {
        switch mirror.state {
        case .mirroring: return .green
        case .connecting, .demo: return .yellow
        case .failed: return .red
        case .idle: return .gray
        }
    }

    private var stateText: String {
        switch mirror.state {
        case .idle:
            return mirror.devices.isEmpty ? String(localized: "No FM-1: pair it over Bluetooth or connect it by USB-C") : String(localized: "Ready")
        case .connecting: return String(localized: "Asking for the screen…")
        case .mirroring:
            return String(localized: "Mirroring")
        case .demo: return String(localized: "Demo")
        case .failed(let why): return why
        }
    }
}

struct ScreenView: View {
    let image: CGImage?

    var body: some View {
        Group {
            if let image {
                Image(decorative: image, scale: 1)
                    .interpolation(.none)
                    .resizable()
                    .aspectRatio(1, contentMode: .fit)
            } else {
                ZStack {
                    Rectangle().fill(Color(white: 0.08)).aspectRatio(1, contentMode: .fit)
                    Text(verbatim: "240 × 240").foregroundStyle(.secondary).font(.caption)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

/// A recorded demo, ready to share (AirDrop to the Mac, Files …).
struct RecordedFile: Identifiable {
    let url: URL
    var id: URL { url }
}

/// The system share sheet for files.
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
