import Foundation
import PinVault

@MainActor
final class SampleModel: ObservableObject {
    enum Start: Equatable {
        case starting
        case ready(version: Int)
        case failed(String)
    }

    @Published private(set) var start: Start = .starting
    @Published private(set) var request = ""
    @Published private(set) var update = ""
    @Published private(set) var file = ""

    /// The server's address, its pins and its signing keys come from `pinvault_security.json` in the app.
    func start() async {
        start = .starting
        switch await PinVault.shared.start(options: SecurityFileOptions(updateIntervalHours: 4)) {
        case .ready(let version):
            // Without this call the update interval above never runs.
            PinVault.shared.schedulePeriodicUpdates()
            start = .ready(version: version)
        case .failed(let reason, _):
            // Fail closed: send no request until PinVault is ready.
            start = .failed(reason)
        }
    }

    /// A request through the pinned session. A server with another key is refused here.
    func sendRequest() async {
        do {
            let (_, response) = try await PinVault.shared.session().data(from: SampleConfig.requestURL)
            request = "HTTP \((response as? HTTPURLResponse)?.statusCode ?? 0)"
        } catch {
            request = "Refused: \(error.localizedDescription)"
        }
    }

    /// Asks the server now. The library also asks every few hours by itself.
    func checkForUpdates() async {
        switch await PinVault.shared.updateNow() {
        case .updated(let version): update = "Updated to version \(version)."
        case .alreadyCurrent: update = "Up to date (version \(PinVault.shared.currentVersion()))."
        case .failed(let reason, _): update = reason
        }
    }

    /// Downloads the file if there is a newer one, then reads the copy stored on the phone.
    func readFile() async {
        let key = SampleConfig.vaultFile
        let result = await PinVault.shared.fetchFile(key)
        if let text = PinVault.shared.loadFileAsString(key) {
            file = "Version \(PinVault.shared.fileVersion(key)):\n\(text)"
        } else if case .failed(_, let reason, _, _) = result {
            file = reason
        } else {
            file = "\(PinVault.shared.fileStatus(key))"
        }
    }
}
