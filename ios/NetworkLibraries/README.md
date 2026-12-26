# Alamofire and Kingfisher with PinVault

Both libraries open their own `URLSession`, so they cannot use `PinVault.shared.session()`. These files hand every new
connection to PinVault instead: a server whose key is not on your list is refused, and so is every server before PinVault
has started.

| You use | Copy into your app |
|---|---|
| Alamofire | [`PinVaultAlamofire.swift`](Sources/PinVaultAlamofire/PinVaultAlamofire.swift) and [`PinVaultRecoveryGate.swift`](Sources/PinVaultRecoveryGate/PinVaultRecoveryGate.swift) |
| Kingfisher | [`PinVaultKingfisher.swift`](Sources/PinVaultKingfisher/PinVaultKingfisher.swift) and [`PinVaultRecoveryGate.swift`](Sources/PinVaultRecoveryGate/PinVaultRecoveryGate.swift) |

`PinVaultRecoveryGate.swift` is needed once, also when you use both. After `PinVault.shared.start` answered `.ready`:

```swift
let session = PinVaultAlamofire.makeSession()
let text = try await session.request("https://api.example.com/v1/me").serializingString().value

PinVaultKingfisher().install()   // KFImage, imageView.kf.setImage
```

When your server's certificate changed, the refused request fetches the new pin list and is sent once more. The third
file limits how often that may happen.

## What to know

- **Client certificates:** none is sent. Use `PinVault.shared.session()` for an address that asks for one.
- **Device check token:** none is sent. If your API asks for it, add it in a `RequestAdapter` of your own.
- **Plain `http`:** not refused. Ask for `https` addresses only.
- **Open connections:** a connection that is already open is not checked again. Build a new session when the list changes:

  ```swift
  PinVault.shared.setOnUpdateListener { result in
      if case .updated = result { api.session = PinVaultAlamofire.makeSession() }
  }
  ```

  For Kingfisher, give the downloader a new `sessionConfiguration`.

`Package.swift` is here so that the files can be compiled as they are:

```bash
xcodebuild -scheme PinVaultAlamofire -destination 'generic/platform=iOS Simulator' build
```
