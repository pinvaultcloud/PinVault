import SwiftUI

struct ContentView: View {
    @ObservedObject var model: SampleModel

    var body: some View {
        NavigationStack {
            List {
                Section("PinVault") {
                    switch model.start {
                    case .starting:
                        ProgressView("Starting…")
                    case .ready(let version):
                        Text("Ready. Pin list version \(version).")
                    case .failed(let reason):
                        Text("PinVault did not start:\n\(reason)")
                        ActionButton(title: "Start again") { await model.start() }
                    }
                }
                if case .ready = model.start {
                    Section {
                        ActionButton(title: "Send a pinned request") { await model.sendRequest() }
                        if !model.request.isEmpty { Text(model.request) }
                    }
                    Section {
                        ActionButton(title: "Check for updates") { await model.checkForUpdates() }
                        if !model.update.isEmpty { Text(model.update) }
                    }
                    if !SampleConfig.vaultFile.isEmpty {
                        Section {
                            ActionButton(title: "Read the vault file") { await model.readFile() }
                            if !model.file.isEmpty { Text(model.file) }
                        }
                    }
                }
            }
            .navigationTitle("PinVault Sample")
        }
    }
}

/// A button that runs an async action and is disabled while it runs.
private struct ActionButton: View {
    let title: String
    let action: () async -> Void
    @State private var running = false

    var body: some View {
        Button(title) {
            running = true
            Task {
                await action()
                running = false
            }
        }
        .disabled(running)
    }
}
