// SPDX-License-Identifier: MPL-2.0
// Bluetooth MIDI: Apple's own pairing list (CoreAudioKit) under the steps for the FM-1. Once the FM-1 is connected there
// it is a Core MIDI device like the USB one, so the mirror needs nothing else. Only firmware with Bluetooth MIDI shows
// up: M-VAVE's Open firmware + Big Screen, which calls itself "FM1 Community_BLE".
import CoreAudioKit
import SwiftUI

struct BluetoothSheet: View {
    var done: () -> Void

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("On the FM-1 (Open firmware + Big Screen):").font(.headline)
                    Text("1. Hold HOME and press GLO: the BLUETOOTH page.")
                    Text("2. Turn K1 BLUETOOTH to ON and K3 BLE ROLE to DEVICE.")
                    Text("3. Below, tap “FM1 Community_BLE” until it says “Connected”.")
                    Text("4. Tap “Done”: the app then mirrors by itself.")
                    Text("The FM-1 takes one Bluetooth connection at a time. Firmware without Bluetooth MIDI does not appear here.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                .font(.callout)
                .fixedSize(horizontal: false, vertical: true)
                .padding()
                BluetoothMIDIList()
            }
            .navigationTitle("Bluetooth MIDI")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done", action: done) } }
        }
    }
}

private struct BluetoothMIDIList: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> CABTMIDICentralViewController { CABTMIDICentralViewController() }
    func updateUIViewController(_ controller: CABTMIDICentralViewController, context: Context) {}
}
