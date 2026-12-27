# PinVault Cloud sample for iOS

A small app in Swift and SwiftUI that starts PinVault, sends a pinned request, checks for a newer pin list and reads a file from
your vault. The calls are in [`PinVaultSample`](PinVaultSample).

**Needs:** Xcode 27 or later, iOS 16 or later.

## Run it

First get `pinvault_security.json` from your panel: [Get your security file](../README.md#1-get-your-security-file). To try
the vault file too, upload one under **Vault** with public access and no encryption, and tick it when you generate the
security file. The file belongs to your server and your app, so this repository ignores it.

1. Put `pinvault_security.json` into `PinVaultSample/`. Xcode adds it to the app by itself.
2. Set `requestURL` in [`SampleConfig.swift`](PinVaultSample/SampleConfig.swift) to the address you pinned. For the
   vault file, write its name in `vaultFile` as well: while it is empty, the app does not show the vault part.
3. In [`Info.plist`](Info.plist), replace `YOUR-SERVER.pinvaultcloud.com` with the host in the security
   file's `url`.
4. Open `PinVaultSample.xcodeproj`, choose your team under Signing & Capabilities and run.

Or build for a simulator from the command line, with the name of one you have (`xcrun simctl list devices available`):

```bash
xcodebuild -project PinVaultSample.xcodeproj -scheme PinVaultSample -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -derivedDataPath build build
```

Leave signing on, for the simulator too: "Sign to Run Locally" is enough. An app built with `CODE_SIGNING_ALLOWED=NO` has
no Keychain, and PinVault does not start in it (error -34018).

## Alamofire, Kingfisher

[`NetworkLibraries`](NetworkLibraries#readme) has the files that put these two behind your pins. The app above does not use
them.

## Next

- [PinVault in your own iOS app](../docs/ios.md)
- [Which networking libraries are pinned](../docs/ios.md#networking-libraries)
- [When something does not work](../docs/ios.md#when-something-does-not-work)
