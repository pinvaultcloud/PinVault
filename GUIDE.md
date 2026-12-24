# PinVault in your own app

The [samples](README.md) are the shortest working apps. This page has the same calls, ready to copy, and the
parts the samples leave out. A coding agent can do this work with your server's own values over MCP: see
[Let your coding agent do it](README.md#let-your-coding-agent-do-it).

## Install

| Platform | Add |
|---|---|
| Android | `implementation("com.pinvaultcloud:pinvault:3.1.0")` |
| iOS | Swift package `https://github.com/pinvaultcloud/PinVault`, version 3.1.0 or later |
| React Native | `npm install @pinvaultcloud/react-native-pinvault`, then `pod install` |
| Flutter | `flutter pub add pinvault_cloud` |

Download `pinvault_security.json` from your panel (**Add to your app**, **App file**) and put it here,
unchanged:

| Platform | Place |
|---|---|
| Android | `app/src/main/assets/` |
| iOS | in the app target, so that it is copied into the app |
| React Native | `android/app/src/main/assets/`, and the iOS app target |
| Flutter | `android/app/src/main/assets/`, and the `Runner` target |

Download it again when the panel says the file is out of date. The file is part of your app, so a changed one
reaches phones with your next release. Pins you change in the panel need no release.

On iOS, also add your server's host name to `NSAppTransportSecurity` as in the sample's
[`Info.plist`](ios/Info.plist). In a Flutter app, `MainActivity` extends `FlutterFragmentActivity`.

## Start

Start PinVault once, when the app starts, and wait for the result before your first request. When the start
fails, send nothing: show the reason and let the user try again.

**Android**

```kotlin
val options = SecurityFileOptions.Builder().updateIntervalHours(4).build()
PinVault.init(context, options) { result ->
    when (result) {
        is InitResult.Ready -> PinVault.schedulePeriodicUpdates()
        is InitResult.Failed -> showError(result.reason)
    }
}
```

**iOS**

```swift
switch await PinVault.shared.start(options: SecurityFileOptions(updateIntervalHours: 4)) {
case .ready: PinVault.shared.schedulePeriodicUpdates()
case .failed(let reason, _): showError(reason)
}
```

**React Native**

```ts
const result = await PinVault.start({
  // "id" and "url" exactly as in pinvault_security.json
  configApis: [{ id: 'default-tls', url: 'https://YOUR-SERVER.pinvaultcloud.com:7101/' }],
  updateIntervalHours: 4,
});
if (result.type === 'ready') await PinVault.schedulePeriodicUpdates();
else showError(result.reason);
```

**Flutter**

```dart
final result = await PinVault.start(const PinVaultConfig(
  // "id" and "url" exactly as in pinvault_security.json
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

### Updates

`schedulePeriodicUpdates` asks the server for a newer list of pins at the interval you gave. To ask right now, call
`PinVault.updateNow()` (iOS: `PinVault.shared.updateNow()`), as the samples do.

Android also runs the periodic update while the app is closed. iOS needs two things for that, and then decides
itself when to run it; without them the update runs only while the app is open:

1. In `Info.plist`, add `com.pinvaultcloud.pinvault.refresh` to `BGTaskSchedulerPermittedIdentifiers` and `fetch` to
   `UIBackgroundModes`.
2. Register the task before the app finishes launching, in `application(_:didFinishLaunchingWithOptions:)` or the
   initializer of your SwiftUI `App`:

   | Platform | Call |
   |---|---|
   | iOS | `PinVault.shared.registerBackgroundTask()` |
   | React Native | `import RNPinVault`, then `_ = PinVaultBridge.registerBackgroundTask()` |
   | Flutter | `import pinvault_cloud`, then `SwiftPinVaultFlutterPlugin.registerBackgroundTask()` |

## Pinned requests

| Platform | Call |
|---|---|
| Android | `PinVault.getClient()` is an `OkHttpClient`. For your own client, call `PinVault.applyTo(builder)` last on its builder |
| iOS | `PinVault.shared.session().data(for: request)` |
| React Native | `PinVault.fetch(url, { method, headers, body })` |
| Flutter | `PinVault.fetch(url, PinVaultRequestInit(...))` |

A server whose key is not on the list is refused, and so is an address that has no pins at all. The call then
fails like any connection error. A request over plain `http` is refused before it is sent.

## Vault files

A vault file is a file you change in the panel and your app downloads: settings, a price list, a model. The app
can read only the files its security file names, so tick them when you generate it.

**Android**

```kotlin
PinVault.fetchFile("prices.json")                    // downloads it if there is a newer version
val text = PinVault.loadFileAsString("prices.json")  // the copy on the phone, also offline
```

**iOS**

```swift
_ = await PinVault.shared.fetchFile("prices.json")
let text = PinVault.shared.loadFileAsString("prices.json")
```

In React Native and Flutter, name the file in the start as well, with the values from the security file:

```ts
vaultFiles: [{ key: 'prices.json', endpoint: 'api/v1/vault/prices.json', configApi: 'default-tls', accessPolicy: 'PUBLIC' }]
```

```ts
await PinVault.fetchFile('prices.json');
const text = await PinVault.loadFile('prices.json', 'utf8');
```

```dart
vaultFiles: [
  VaultFileConfig(
    key: 'prices.json',
    endpoint: 'api/v1/vault/prices.json',
    configApi: 'default-tls',
    accessPolicy: VaultFileAccessPolicy.public,
  ),
]
```

```dart
await PinVault.fetchFile('prices.json');
final text = await PinVault.loadFile('prices.json');
```

Public files can be downloaded by anyone who knows your server's address. For anything else, choose an access
rule and encryption in the panel.

## Client certificates (mTLS)

With mTLS your server also checks the phone: only enrolled devices connect. Each phone makes its own key, which
never leaves it, and trades a one-time token for a certificate.

1. In the panel, generate the security file with the mTLS environment as well. It is marked optional, because a
   new phone has no certificate yet.
2. In the panel, pick the mTLS environment and open **Settings**, then **Client certificates** under it. Under
   **Enrollment token**, give a client ID and press **Generate token**. The token is shown once and works once.
3. Give the token to that phone while the app runs: from your backend after sign-in, or as a QR code. Never
   build a token into the app.

**Android**

```kotlin
when (val result = PinVault.enrollForResult(context, token)) {
    is ClientCertEnrollmentResult.Enrolled -> restartWithMtls()
    is ClientCertEnrollmentResult.Pending -> showCode(result.verificationCode)  // an administrator approves it
    is ClientCertEnrollmentResult.Refused -> showError(result.reason.name)
    is ClientCertEnrollmentResult.Failed -> showError(result.message)
}
```

From the next start on, include the mTLS block when the phone is enrolled:

```kotlin
val options = SecurityFileOptions.Builder().updateIntervalHours(4)
if (PinVault.isEnrolled(context)) options.includeOptional("default-mtls")
```

**iOS**

```swift
let result = await PinVault.shared.enrollForResult(token: token)
```

```swift
let mtls = PinVault.shared.isEnrolled() ? ["default-mtls"] : []
let options = SecurityFileOptions(includeOptional: mtls, updateIntervalHours: 4)
```

React Native and Flutter have the same call, `PinVault.enrollForResult(token)`, and `PinVault.isEnrolled()`. Add
the mTLS block's `id` and `url` to `configApis` once the phone is enrolled.

## Device checks

The security file from your panel also turns on device checks. While it runs, the app reports what it finds on the
phone: root or jailbreak, an emulator, a debugger, hooking tools, a repackaged copy of your app. Your server decides,
not the app. The environment's type (Test, Pilot, Production or one you make) says, for each finding, whether it
rejects the phone, only warns or is ignored. To read the rules or make a type of your own, open **Server settings** in
the panel, then **Environment types**. A rejected phone gets no `PinVault-Token`, so your own API can turn it away
(below). Your pins still reach it.

Begin with warnings. Look at what your own users' phones report, then turn on the rejections you want.

To show your user why a request was refused, ask for the last answer:

| Platform | Call |
|---|---|
| Android | `PinVault.attestationStatus()` |
| iOS | `PinVault.shared.attestationStatus()` |
| React Native, Flutter | `await PinVault.attestationStatus()` |

`result` is `PASS`, `REJECT`, `FAILED`, `NOT_ATTESTED` or `UNSUPPORTED`. With a `REJECT` comes `arc`, a short code: show
it to the user, and look it up in the panel when they write to you. The app learns the findings themselves
(`rejectionReasons`) only if you allow it in the policy, because they also tell an attacker what gave them away.

### Protect your own API

A check inside an app can be removed by someone who changes the app, so let your backend ask for the proof:

1. Pin your API's host, and name it under **API hosts that get the PinVault-Token** when you generate the security
   file.
2. The app's pinned requests to that host then carry two headers, and you write no code for it in the app.
   `PinVault-Token` is what your PinVault server gave the phone after the checks; it lives a few minutes.
   `PinVault-Proof` is the phone's own signature for this one request, so a stolen token is of no use elsewhere.
3. Your backend refuses every request that does not pass both. [`backend/pinvault-token.mjs`](backend/pinvault-token.mjs)
   does it in Node.js without any package, and is short enough to read as the list of checks for another language. The
   token is a JWT signed with ES256, the proof a DPoP proof (RFC 9449), so a JWT library you already use helps too.

Answer a refusal with `401` and `WWW-Authenticate: PinVault-Token error="invalid_token"`. The app then asks for a new
token and tries once more by itself.

A phone's key stays with its installation. When someone removes your app and installs it again on Android, the phone
comes with a new key and gets no token until you let it: in the panel, on the environment's **Devices** page, open the
phone under **Attested devices** and forget its key.

### Google's opinion (optional, Android)

Play Integrity adds Google's own verdict to the report. Put the two response keys from the Play Console into your
account's settings, and give the app the number of the Google Cloud project linked in the Play Console:

| Platform | Where |
|---|---|
| Android | the code below, with `implementation("com.pinvaultcloud:pinvault-play-integrity:3.1.0")` |
| React Native, Flutter | `pinvault.playIntegrityProjectNumber=123456789012` in `android/gradle.properties` |

```kotlin
val options = SecurityFileOptions.Builder()
    .updateIntervalHours(4)
    .integrityVerdictProvider(PlayIntegrityVerdictProvider(context, cloudProjectNumber = 123456789012L))
    .build()
```

## When it does not start

| You see | Do |
|---|---|
| The security file is not in the app | Check the place in the table above and build again |
| iOS: error `-1200` or `-9802` for your server | The host in `Info.plist` is not the one in the security file's `url` |
| A value differs from the security file | Copy `id` and `url` from the file again (React Native, Flutter) |
| A certificate or signature is refused | The file is from another server, or out of date. Generate it again |
| iOS simulator: a Keychain error | The app must be signed. "Sign to Run Locally" is enough |
