<p align="center">
  <a href="https://pinvaultcloud.com"><img src=".github/assets/banner-en.png" alt="PinVault Cloud: certificate pinning without waiting for the store"></a>
</p>

# PinVault Cloud samples

[![Android](https://img.shields.io/maven-central/v/com.pinvaultcloud/pinvault?label=Android&logo=android&logoColor=white&color=0a6372)](https://central.sonatype.com/artifact/com.pinvaultcloud/pinvault)
[![iOS](https://img.shields.io/github/v/tag/pinvaultcloud/PinVault?label=iOS&logo=swift&logoColor=white&color=0a6372)](https://github.com/pinvaultcloud/PinVault/releases)
[![React Native](https://img.shields.io/npm/v/@pinvaultcloud/react-native-pinvault?label=React%20Native&logo=react&logoColor=white&color=0a6372)](https://www.npmjs.com/package/@pinvaultcloud/react-native-pinvault)
[![Flutter](https://img.shields.io/pub/v/pinvault_cloud?label=Flutter&logo=flutter&logoColor=white&color=0a6372)](https://pub.dev/packages/pinvault_cloud)

[Website](https://pinvaultcloud.com) · [Quick start](#quick-start) · [Supported versions](#supported-versions) · [Samples](#samples) · [Guide](GUIDE.md) · [Releases](https://github.com/pinvaultcloud/PinVault/releases) · [Türkçe](README.tr.md)

[PinVault Cloud](https://pinvaultcloud.com) keeps the certificate pins of your mobile app on a server of your own. Your app accepts only
the server keys you listed. When a certificate changes, you update the list in your panel instead of shipping a new
version of the app.

This repository has four working apps, one for each platform, and the [guide](GUIDE.md) to the library, with
a page for each platform.

## How it works

![You change a pin in your panel, your PinVault server signs the new list, your app checks the signature and accepts your API only if its key is on the list](.github/assets/how-it-works-en.png)

Your app's requests go straight to your own API. PinVault Cloud delivers the list of keys; your traffic does not pass
through it. An expired, replayed or changed list is refused, and without a valid list the app sends nothing.

## Supported versions

What the library needs in your own app:

| Platform | Phones | Your project |
|---|---|---|
| Android | Android 7.0 (API 24) or later | Kotlin 1.9 or later, `compileSdk` 35 or later, JDK 17 |
| iOS | iOS 15 or later | Xcode 27 or later; older versions are not tested |
| React Native | Android 7.0 (API 24), iOS 15.1 or later | React Native 0.81 or later, New Architecture, Hermes |
| Flutter | Android 7.0 (API 24), iOS 15 or later | Flutter 3.44 or later |

The [samples](#samples) are made with newer tools, so some of them ask for more.

## Samples

![The Android, iOS, React Native and Flutter samples](.github/assets/samples.png)

| Sample | Language | To run the sample |
|---|---|---|
| [Android](android#readme) | Kotlin | Android Studio, JDK 17, Android 7.0 (API 24) or later |
| [iOS](ios#readme) | Swift, SwiftUI | Xcode 27 or later, iOS 16 or later |
| [React Native](react-native#readme) | TypeScript | Node 22.11 or later, React Native 0.87 |
| [Flutter](flutter#readme) | Dart | Flutter 3.44 or later |
| [Backend](backend#readme) | JavaScript | Node.js 20 or later, no packages |

The four apps have the same screen: it starts PinVault, sends a request to an address you pinned, asks the server for
a newer list, and reads a file from your vault. The backend sample checks that a request comes from your own app, and gets
the tokens your app needs from your PinVault server.

## Quick start

### 1. Get your security file

You need a PinVault Cloud server ([sign up](https://pinvaultcloud.com/signup)). In its panel:

1. Open **Protected addresses** and pin the address your app talks to.
2. Open **Add to your app**. Under **App file**, press **Generate and download**. A new server first asks you for an offline
   backup key there: [why](docs/android.md#security-file).

You now have `pinvault_security.json`. It tells the app where your server is and which keys to trust.

<details>
<summary><b>What is in the file</b></summary>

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

</details>

### 2. Add the library

| Platform | Add | Put the security file in |
|---|---|---|
| Android | `implementation("com.pinvaultcloud:pinvault:3.3.0")` | `app/src/main/assets/` |
| iOS | Swift package `https://github.com/pinvaultcloud/PinVault` | the app target |
| React Native | `npm install @pinvaultcloud/react-native-pinvault` | both of the places above |
| Flutter | `flutter pub add pinvault_cloud` | both of the places above |

On iOS your server's host name also goes into `Info.plist`: see [iOS](docs/ios.md#security-file).

### 3. Start PinVault

Run it once, when the app starts, and wait for the result before your first request. `showError` is yours: when the
start fails, send nothing.

<details>
<summary><b>Android</b></summary>

In the `onCreate` of your `Application` class:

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

</details>

<details>
<summary><b>iOS</b></summary>

```swift
import PinVault

switch await PinVault.shared.start(options: SecurityFileOptions(updateIntervalHours: 4)) {
case .ready: PinVault.shared.schedulePeriodicUpdates()
case .failed(let reason, _): showError(reason)
}
```

</details>

<details>
<summary><b>React Native</b></summary>

With `id` and `url` exactly as in the file:

```ts
import PinVault from '@pinvaultcloud/react-native-pinvault';

const result = await PinVault.start({
  configApis: [{ id: 'default-tls', url: 'https://YOUR-SERVER.pinvaultcloud.com:7101/' }],
  updateIntervalHours: 4,
});
if (result.type === 'ready') await PinVault.schedulePeriodicUpdates();
else showError(result.reason);
```

</details>

<details>
<summary><b>Flutter</b></summary>

With `id` and `url` exactly as in the file:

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

</details>

### 4. Send your requests through it

| Platform | Call |
|---|---|
| Android | `PinVault.getClient()`, an `OkHttpClient` |
| iOS | `PinVault.shared.session().data(for: request)` |
| React Native, Flutter | `PinVault.fetch(url, …)` |

A server whose key is not on your list is refused. To see it happen, run a sample, change the pins of your address in
the panel to another key, press **Check for updates** in the app, then **Send a pinned request**. Put the right pin back
and check for updates again: the same app connects.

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

## Documentation

Each platform has a page of its own, from the installation to the error messages:

| Page | What it covers |
|---|---|
| [Android](docs/android.md) | Kotlin: OkHttp, Retrofit, Ktor, Coil, Glide, Apollo, Volley |
| [iOS](docs/ios.md) | Swift: `URLSession`, Alamofire, Kingfisher |
| [React Native](docs/react-native.md) | TypeScript, for Android and iOS: `fetch`, axios, Expo |
| [Flutter](docs/flutter.md) | Dart, for Android and iOS: Dio, `package:http` |
| [Your backend](docs/backend.md) | Where the tokens come from: a vault file's access token, an enrollment token, and what changes when two people approve |

The four platform pages have the same parts:

| Topic | What it covers |
|---|---|
| [Pinned requests](GUIDE.md#pinned-requests) and [networking libraries](GUIDE.md#which-networking-libraries-are-pinned) | The calls, using your own HTTP client, and what is not pinned |
| [Vault files](GUIDE.md#vault-files) | Settings and files your app downloads, for everybody, for one phone, or behind the screen lock |
| [Client certificates](GUIDE.md#client-certificates-mtls) | mTLS: only enrolled phones connect |
| [Device checks](GUIDE.md#device-checks) | Root, emulators, debuggers, repackaged apps |
| [Protect your own API](GUIDE.md#protect-your-own-api) | Let your backend refuse a changed app |
| [When it does not start](GUIDE.md#when-it-does-not-start) | Messages and what to do |

## Support

- A question about your server or your account: [pinvaultcloud.com/support](https://pinvaultcloud.com/support)
- A problem with a sample or the guide: [open an issue](https://github.com/pinvaultcloud/PinVault/issues/new/choose)
- A security problem: write to security@pinvaultcloud.com, never in an issue ([security policy](.github/SECURITY.md))

Never put a token, a private key or your security file in an issue.

## License

The code and texts in this repository are under the [MIT license](LICENSE). The PinVault library that the samples
download is a separate product under the [PinVault Cloud SDK License](SDK-LICENSE.md).
