# PinVault Cloud sample for iOS

A small app in Swift and SwiftUI that starts PinVault, sends a pinned request, checks for a newer pin list and reads a file from
your vault. The calls are in [`PinVaultSample`](PinVaultSample).

**Needs:** Xcode 27 or later, iOS 16 or later.

## Run it

First get `pinvault_security.json` from your panel: [Get your security file](../README.md#1-get-your-security-file). To try
the vault file too, upload one under **Vault** with public access and no encryption, and tick it when you generate the
security file. The file belongs to your server and your app, so this repository ignores it.

1. Put `pinvault_security.json` into `PinVaultSample/`. Xcode adds it to the app by itself.
2. Set `requestURL` in [`SampleConfig.swift`](PinVaultSample/SampleConfig.swift) to the address you pinned.
3. In [`Info.plist`](Info.plist), replace `YOUR-SERVER.pinvaultcloud.com` with the host in the security
   file's `url`.
4. Open `PinVaultSample.xcodeproj`, choose your team under Signing & Capabilities and run.

## Next

- [Use PinVault in your own app](../GUIDE.md)
- [When it does not start](../GUIDE.md#when-it-does-not-start)
