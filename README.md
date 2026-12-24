# PinVault Cloud samples

[![Android](https://img.shields.io/maven-central/v/com.pinvaultcloud/pinvault?label=Android&logo=android&logoColor=white&color=0a6372)](https://central.sonatype.com/artifact/com.pinvaultcloud/pinvault)
[![iOS](https://img.shields.io/github/v/tag/pinvaultcloud/PinVault?label=iOS&logo=swift&logoColor=white&color=0a6372)](https://github.com/pinvaultcloud/PinVault/releases)
[![React Native](https://img.shields.io/npm/v/@pinvaultcloud/react-native-pinvault?label=React%20Native&logo=react&logoColor=white&color=0a6372)](https://www.npmjs.com/package/@pinvaultcloud/react-native-pinvault)
[![Flutter](https://img.shields.io/pub/v/pinvault_cloud?label=Flutter&logo=flutter&logoColor=white&color=0a6372)](https://pub.dev/packages/pinvault_cloud)

[Türkçe](README.tr.md)

[PinVault Cloud](https://pinvaultcloud.com) keeps the certificate pins of your mobile app on a server of
your own. Your app accepts only the server keys you listed, and when a certificate changes you update the
list in your panel instead of shipping a new version of the app.

This repository holds four small apps that show it at work. Copy whatever you need into your own app.

| Folder | App | Needs |
|---|---|---|
| [`android`](android) | Kotlin | Android Studio, JDK 17, Android 7.0 (API 24) or later |
| [`ios`](ios) | Swift, SwiftUI | Xcode 27 or later, iOS 16 or later |
| [`react-native`](react-native) | TypeScript | Node 22.11 or later, React Native 0.87 |
| [`flutter`](flutter) | Dart | Flutter 3.44 or later |

All four have the same screen. It starts PinVault, sends a request to an address you pinned, asks the
server for a newer list, and reads a file from your vault.

![The Android, iOS, React Native and Flutter samples side by side](screenshot.png)

## Before you start

You need a PinVault Cloud server ([sign up](https://pinvaultcloud.com/signup)). In its panel:

1. Open **Protected addresses** and pin the address your app talks to.
2. If you want to try a vault file, upload one under **Vault** with public access and no encryption.
3. Open **Add to your app** in the menu. Under **App file**, tick the vault file if you have one and press **Generate and download**.

You now have `pinvault_security.json`. It tells the app where your server is and which keys to trust. It
holds public keys and no secret, but it belongs to your server and your app, so this repository ignores it.

## Android

1. Create `android/app/src/main/assets/` and put `pinvault_security.json` in it.
2. Set `REQUEST_URL` in [`SampleConfig.kt`](android/app/src/main/java/com/pinvaultcloud/sample/SampleConfig.kt)
   to the address you pinned.
3. Open `android` in Android Studio and run it, or:

```bash
cd android
./gradlew installDebug
```

## iOS

1. Put `pinvault_security.json` into `ios/PinVaultSample/`. Xcode adds it to the app by itself.
2. Set `requestURL` in [`SampleConfig.swift`](ios/PinVaultSample/SampleConfig.swift) to the address you pinned.
3. In [`Info.plist`](ios/Info.plist), replace `YOUR-SERVER.pinvaultcloud.com` with the host in the security
   file's `url`.
4. Open `ios/PinVaultSample.xcodeproj`, choose your team under Signing & Capabilities and run.

## React Native

1. Put `pinvault_security.json` into both `react-native/android/app/src/main/assets/` (create the folder) and
   `react-native/ios/PinVaultSample/`. The iOS build stops until the file is there.
2. In [`SampleConfig.ts`](react-native/SampleConfig.ts), copy `id` and `url` from the security file and set
   `requestUrl`.
3. For iOS, replace `YOUR-SERVER.pinvaultcloud.com` in
   [`Info.plist`](react-native/ios/PinVaultSample/Info.plist) as well.

```bash
cd react-native
npm install
npm run android
```

For iOS:

```bash
cd react-native/ios && pod install && cd .. && npm run ios
```

## Flutter

1. Put `pinvault_security.json` into both `flutter/android/app/src/main/assets/` (create the folder) and
   `flutter/ios/Runner/`. The iOS build stops until the file is there.
2. In [`sample_config.dart`](flutter/lib/sample_config.dart), copy `id` and `url` from the security file and
   set `requestUrl`.
3. For iOS, replace `YOUR-SERVER.pinvaultcloud.com` in [`Info.plist`](flutter/ios/Runner/Info.plist) as well.

```bash
cd flutter
flutter run
```

## See a refusal

Change the pins of your address in the panel to another key, press **Check for updates** in the app, then
**Send a pinned request**. The request is refused, because the server's key is no longer on the list. Put
the right pin back and check for updates again: the same app connects.

## Use it in your own app

Three things: the library ([how to add it](GUIDE.md#install)), the security file from your panel, and a few lines
that start PinVault.

### The security file

`pinvault_security.json` looks like this. The keys are shortened here: always use the file your panel makes, unchanged.

```json
{
  "configApis": [
    {
      "id": "default-tls",
      "url": "https://YOUR-SERVER.pinvaultcloud.com:7101/",
      "bootstrapPins": [
        {
          "hostname": "YOUR-SERVER.pinvaultcloud.com",
          "sha256": ["47DEQpj8HBSa…", "n4bQgYhMfWWa…"]
        }
      ],
      "signaturePublicKeys": ["MFkwEwYHKoZIzj0C…"],
      "recoveryPublicKeys": ["MFkwEwYHKoZIzj0C…"],
      "serverScope": "default-tls"
    }
  ]
}
```

| Field | What it says |
|---|---|
| `id`, `url` | Your PinVault server, where the app gets its pin list |
| `bootstrapPins` | The keys of that server: the one in use and a backup. The app takes its list from no other server |
| `signaturePublicKeys` | Who signs your pin list. A list signed by anyone else is refused |
| `recoveryPublicKeys` | Lets you replace a lost signing key without an app update |
| `serverScope` | Which list the app accepts, the same as `id` |

The addresses you pin are not in the file. The app downloads them from your server, so you can change them without a
new release. Your file can have more fields, for example for vault files or device checks.

### The start-up code

Run it once, when the app starts, and wait for the result before your first request. `showError` is yours: when the
start fails, send nothing.

**Android**, in the `onCreate` of your `Application` class:

```kotlin
import com.pinvaultcloud.pinvault.PinVault
import com.pinvaultcloud.pinvault.config.SecurityFileOptions
import com.pinvaultcloud.pinvault.model.InitResult

val options = SecurityFileOptions.Builder().updateIntervalHours(4).build()
PinVault.init(this, options) { result ->
    when (result) {
        is InitResult.Ready -> PinVault.schedulePeriodicUpdates()
        is InitResult.Failed -> showError(result.reason)
    }
}
```

**iOS**

```swift
import PinVault

switch await PinVault.shared.start(options: SecurityFileOptions(updateIntervalHours: 4)) {
case .ready: PinVault.shared.schedulePeriodicUpdates()
case .failed(let reason, _): showError(reason)
}
```

**React Native**, with `id` and `url` exactly as in the file:

```ts
import PinVault from '@pinvaultcloud/react-native-pinvault';

const result = await PinVault.start({
  configApis: [{ id: 'default-tls', url: 'https://YOUR-SERVER.pinvaultcloud.com:7101/' }],
  updateIntervalHours: 4,
});
if (result.type === 'ready') await PinVault.schedulePeriodicUpdates();
else showError(result.reason);
```

**Flutter**, with `id` and `url` exactly as in the file:

```dart
import 'package:pinvault_cloud/pinvault_cloud.dart';

final result = await PinVault.start(const PinVaultConfig(
  configApis: [ConfigApiBlock(id: 'default-tls', url: 'https://YOUR-SERVER.pinvaultcloud.com:7101/')],
  updateIntervalHours: 4,
));
switch (result) {
  case InitResultReady():
    await PinVault.schedulePeriodicUpdates();
  case InitResultFailed(:final reason):
    showError(reason);
}
```

Next, send your requests [through PinVault](GUIDE.md#pinned-requests). [GUIDE.md](GUIDE.md) also covers vault files,
client certificates (mTLS) and device checks. [`backend`](backend) holds the matching check for your own API, in
Node.js.

## Let your coding agent do it

Every PinVault Cloud server speaks MCP. Claude Code, or another agent that does, can read what your app needs while
it adds the library: your pinned addresses, when their certificates end, `pinvault_security.json` and the start-up
code for your platform. It cannot change your pins or settings.

1. On [pinvaultcloud.com](https://pinvaultcloud.com), open the account menu at the top right, then **Security**. Under **MCP for coding agents** press **Turn on the MCP**. Only the owner of the account can do this.
2. The page now shows your server's MCP address and the command for Claude Code. Run it on your computer:

   ```bash
   claude mcp add --transport http pinvault https://panel.<your-server>.pinvaultcloud.com/mcp
   ```

3. In Claude Code type `/mcp`, choose **pinvault** and sign in. Your browser opens PinVault Cloud, which asks whether the agent may read your server.
4. Ask for what you want, for example: "Add PinVault to this app. Use the pinvault MCP server."

Other agents take the same address. You can end an agent's access on the same page. In your panel, **Server settings** and
then **Server activity** has the full record of what each agent read and when.

## License

The code and texts in this repository are under the [MIT license](LICENSE). The PinVault library that the
samples download is a separate product under the [PinVault Cloud SDK License](SDK-LICENSE.md).

Questions: open a request from the Support page of your account, or write an issue here if it is about a sample.
Never put a token, a private key or your security file in an issue.
