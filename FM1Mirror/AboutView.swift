// SPDX-License-Identifier: MPL-2.0
import SwiftUI

/// About: version, credits and licence.
struct AboutSheet: View {
    var done: () -> Void

    private var version: String {
        let info = Bundle.main.infoDictionary
        let v = info?["CFBundleShortVersionString"] as? String ?? "?"
        let b = info?["CFBundleVersion"] as? String ?? "?"
        return "\(v) (\(b))"
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(verbatim: "FM-1 Display").font(.title2.bold())
                        Text("Version \(version)").font(.footnote).foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                    Text("Shows the screen of the M-VAVE FM-1 large on iPhone and iPad.")
                    Text("Works with M-VAVE's Open firmware with Big Screen (USB-C and Bluetooth) and with many firmwares that send their screen by themselves (USB-C). The tested ones are listed in the setup guide.")
                        .font(.footnote).foregroundStyle(.secondary)
                }

                Section("Credits") {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Big Screen protocol and decoding by Patrick F. Kellogg")
                        Link(destination: URL(string: "https://aikellogg.com")!) { Text(verbatim: "aikellogg.com") }
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Based on FM1Mirror by David Ryan")
                        Link(destination: URL(string: "https://github.com/davidpryan/FM1Mirror")!) {
                            Text(verbatim: "github.com/davidpryan/FM1Mirror")
                        }
                    }
                    Text("Mirror format after fm1-base by Charles Vestal")
                    Text("Big Screen support, Bluetooth, German translation and iPhone Duo layouts by David Zion")
                }

                Section("Licence") {
                    Text("Open source under the Mozilla Public License 2.0.")
                    Link(destination: URL(string: "https://github.com/davidzion1/FM1-Mirror")!) {
                        Text("Source code and setup guide")
                    }
                    Text("M-VAVE and FM-1 are names of their owner. This app is not a product of M-VAVE.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done", action: done) } }
        }
    }
}
