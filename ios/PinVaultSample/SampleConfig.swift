import Foundation

/// What to change before the first run, besides `pinvault_security.json` (from your panel, into
/// this folder) and your server's address in `Info.plist`.
enum SampleConfig {
    /// An address you pinned in the panel (Protected addresses).
    static let requestURL = URL(string: "https://api.example.com/")!

    /// Optional: the name of a vault file the security file declares. Empty hides the vault part.
    static let vaultFile = ""
}
