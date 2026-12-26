# PinVault in your own app

The [samples](README.md) are the shortest working apps. This page has the same calls, ready to copy, and the
parts the samples leave out. A coding agent can do this work with your server's own values over MCP: see
[Let your coding agent do it](README.md#let-your-coding-agent-do-it).

## Install

| Platform | Add |
|---|---|
| Android | `implementation("com.pinvaultcloud:pinvault:3.2.0")` |
| iOS | Swift package `https://github.com/pinvaultcloud/PinVault`, version 3.2.0 or later |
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

### Which networking libraries are pinned

PinVault checks the requests that go through its own client. Another library is pinned only when you give it that client,
or put a small file between the two. A client your code makes elsewhere (`OkHttpClient()`, `URLSession.shared`) is **not**
pinned, and nothing warns you.

| Platform | Give it the pinned client | Copy a file into your app | Not pinned |
|---|---|---|---|
| Android | Retrofit, Ktor with the OkHttp engine, Coil, Glide, Apollo Kotlin: [one file each](android/network-libraries/src/main/java/com/pinvaultcloud/sample/networklibraries) | Volley: [`PinVaultStack.kt`](android/network-libraries/src/main/java/com/pinvaultcloud/sample/networklibraries/PinVaultStack.kt) | `HttpsURLConnection` (Volley's own stack uses it), `WebView`, Ktor's other engines, an `OkHttpClient()` of your own |
| iOS | Your own configuration: `PinVault.shared.applyTo(configuration)` returns a pinned session | Alamofire, Kingfisher: [`NetworkLibraries`](ios/NetworkLibraries#readme) | `URLSession.shared` or a session of your own, `AsyncImage`, `WKWebView`, SDWebImage |
| React Native | Nothing to do for `fetch`, axios, `XMLHttpRequest`, `<Image>`, `WebSocket` and Expo's `fetch`. On Android also `expo-image` and `react-native-fast-image` | | `react-native-webview`, `expo-file-system`. On iOS also `expo-image` and `react-native-fast-image` |
| Flutter | `PinVault.fetch`, `PinVaultWebSocket` | Dio, `package:http`: in the package, under `example/lib/network_libraries` | `HttpClient` of `dart:io`, `Image.network`, `cached_network_image`, `web_socket_channel`, `webview_flutter` |

Build these clients after PinVault answered that it is ready, and again after `reset()`: a client from before a reset
refuses every request.

The package pages say more about [React Native](https://www.npmjs.com/package/@pinvaultcloud/react-native-pinvault) and
[Flutter](https://pub.dev/packages/pinvault_cloud#which-networking-libraries-are-pinned). In Flutter,
`PinVault.guardDartNetworking()` makes the connections that Dart opens by itself fail, so a forgotten one cannot go out
unpinned.

<details>
<summary><b>Android</b></summary>

```kotlin
// After PinVault.init answered InitResult.Ready.

// Retrofit
Retrofit.Builder().baseUrl(baseUrl).client(PinVault.getClient())
    .addConverterFactory(ScalarsConverterFactory.create()).build()

// Ktor. It follows redirects itself and would send your own headers to the next host: leave that to your code.
HttpClient(OkHttp) { engine { preconfigured = PinVault.getClient() }; followRedirects = false }

// Coil 3, before the first image. The loader Coil makes by itself is not pinned.
SingletonImageLoader.setSafe { context ->
    ImageLoader.Builder(context)
        .components { add(OkHttpNetworkFetcherFactory(callFactory = { PinVault.getClient() })) }
        .build()
}

// Glide, before the first image
Glide.get(context).registry.replace(
    GlideUrl::class.java, InputStream::class.java, OkHttpUrlLoader.Factory(PinVault.getClient())
)

// Apollo Kotlin 4
ApolloClient.Builder().serverUrl(serverUrl).okHttpClient(PinVault.getClient()).build()

// Volley, with PinVaultStack.kt in your app
Volley.newRequestQueue(context, PinVaultStack())
```

These clients follow a new pin list by themselves, so you can keep one of each for the whole app. The files, with the
dependency each one needs, are in [`android/network-libraries`](android/network-libraries).

</details>

<details>
<summary><b>iOS</b></summary>

```swift
// After PinVault.shared.start answered .ready.

// Alamofire, with PinVaultAlamofire.swift and PinVaultRecoveryGate.swift in your app
let session = PinVaultAlamofire.makeSession()
let text = try await session.request("https://api.example.com/v1/me").serializingString().value

// Kingfisher, with PinVaultKingfisher.swift and PinVaultRecoveryGate.swift in your app
PinVaultKingfisher().install()   // KFImage, imageView.kf.setImage
```

Both check the pins of every new connection. They do less than `PinVault.shared.session()`: no client certificate, no
device check token, plain `http` is not refused, and a connection that is already open is not checked again. See
[what to know](ios/NetworkLibraries#what-to-know).

</details>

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

### Files that open with the screen lock

With the encryption **Opens with the screen lock** (`USER_AUTH`), your server locks the file to the phone's own key.
The file stays locked on the phone, and its content appears only after the user passes the screen lock: PIN, pattern,
password or fingerprint.

What it needs:

- **A real Android phone.** The phone has to prove that its key was made in secure hardware. An emulator cannot, and the
  download fails with `403 attestation_invalid`, also in an environment of the type Test. iPhones cannot receive such a
  file on PinVault Cloud yet.
- **A screen lock on the phone.** Without one nothing is stored, and the download fails with "needs a screen lock".
  Send the user to the phone's security settings.
- **Your app named in the panel.** Your server gives the file only to your app: enter its package name and the SHA-256
  of its signing certificate in the environment's **Settings**. A debug build is signed with another key, so add that
  one too while you test.

`fetchFile` downloads the file as usual and asks the user nothing. `loadFileAsString` does not open it and returns
null: use `unlockFile`, which shows the phone's own prompt.

**Android**

The prompt needs a `FragmentActivity`. `AppCompatActivity` is one; the `ComponentActivity` of a new Compose project is
not, so let your activity extend `FragmentActivity`. `show` and `showError` are yours.

```kotlin
import com.pinvaultcloud.pinvault.PinVault
import com.pinvaultcloud.pinvault.model.VaultFileResult
import com.pinvaultcloud.pinvault.model.VaultFileUnlockPrompt
import com.pinvaultcloud.pinvault.model.VaultFileUnlockResult

lifecycleScope.launch {   // in the activity
    val fetched = PinVault.fetchFile("statement.json")
    if (fetched is VaultFileResult.Failed) return@launch showError(fetched.reason)  // no screen lock, an emulator, no network

    val prompt = VaultFileUnlockPrompt(title = "Open your statement")
    when (val result = PinVault.unlockFile(this@MainActivity, "statement.json", prompt)) {
        is VaultFileUnlockResult.Unlocked -> show(result.bytes.decodeToString())
        is VaultFileUnlockResult.Cancelled -> Unit                  // the user closed the prompt
        is VaultFileUnlockResult.Failed -> showError(result.reason)
        else -> PinVault.fetchFile("statement.json")                // no copy that opens: download it, then ask again
    }
}
```

**React Native**

```ts
const result = await PinVault.unlockFile('statement.json', { title: 'Open your statement' });
if (result.type === 'unlocked') show(result.content);
```

**Flutter**

Let `MainActivity` extend `FlutterFragmentActivity` instead of `FlutterActivity`.

```dart
final result = await PinVault.unlockFile(
  'statement.json',
  const VaultFileUnlockPrompt(title: 'Open your statement'),
);
if (result is VaultFileUnlocked) show(result.content);
```

In React Native and Flutter, name the file in the start with `encryption` and `userAuth` too, as they stand in the
security file.

## Client certificates (mTLS)

With mTLS your server also checks the phone: only enrolled devices connect. Each phone makes its own key, which
never leaves it, and trades a one-time token for a certificate.

**Test this on a real Android phone.** A PinVault Cloud server gives a certificate only to a phone that proves its key
was made in secure hardware. An emulator cannot, and gets `ATTESTATION_FAILED`, in an environment of the type Test too.
iPhones cannot enroll on PinVault Cloud yet.

1. In the panel, open **Add to your app** and generate the security file with two environments: one without client
   certificates, such as `default-tls`, and the mTLS one. Tick **optional** for the mTLS environment: a new phone has no
   certificate yet, and a start that requires one fails with "Client certificate required".
2. In the panel, pick the mTLS environment and open **Settings**, then **Client certificates** under it. Under
   **Enrollment token**, give a client ID and press **Generate token**. The token is shown once and works once.
3. Give the token to that phone while the app runs: from your backend after sign-in, or as a QR code. Never
   build a token into the app.

**Android**

`enrollForResult` is a `suspend` function: call it from a coroutine, after PinVault has started. It makes a key in the
phone's hardware and asks your server, so keep it off the main thread. `askToReopen`, `showCode` and `showError` are yours.

```kotlin
import com.pinvaultcloud.pinvault.PinVault
import com.pinvaultcloud.pinvault.model.ClientCertEnrollmentResult
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

lifecycleScope.launch {   // androidx.lifecycle:lifecycle-runtime-ktx, or a scope of your own
    val result = withContext(Dispatchers.IO) { PinVault.enrollForResult(applicationContext, token) }
    when (result) {
        is ClientCertEnrollmentResult.Enrolled -> askToReopen()
        is ClientCertEnrollmentResult.Pending -> showCode(result.verificationCode)  // an administrator approves it
        is ClientCertEnrollmentResult.Refused -> showError(result.reason.name)
        is ClientCertEnrollmentResult.Failed -> showError(result.message)
    }
}
```

PinVault starts once per process, with the environments you named then. The mTLS environment therefore joins at the next
start of the app: ask your user to close and open it. In `Application.onCreate`, include it when the phone is enrolled:

```kotlin
val options = SecurityFileOptions.Builder().updateIntervalHours(4)
if (PinVault.isEnrolled(this)) options.includeOptional("default-mtls")
PinVault.init(this, options.build()) { result -> /* as under Start */ }
```

**iOS** (for when iPhones can enroll; the calls are the same)

```swift
let result = await PinVault.shared.enrollForResult(token: token)
```

```swift
let mtls = PinVault.shared.isEnrolled() ? ["default-mtls"] : []
let options = SecurityFileOptions(includeOptional: mtls, updateIntervalHours: 4)
```

React Native and Flutter have the same call, `PinVault.enrollForResult(token)`, and `PinVault.isEnrolled()`. Add
the mTLS block's `id` and `url` to `configApis` once the phone is enrolled.

**Which environment your addresses go in.** The app uses the addresses of the first environment in the file, here
`default-tls`. A request to an address that is only in the mTLS environment is refused with "No pin entry for hostname".
Add every address your app connects to in the first environment.

**Vault files of the mTLS environment.** With SDK 3.1.0 or older, do not put a vault file of an optional environment in
the security file: the app does not start until that environment is started too. A later SDK starts, and the file waits
for its environment.

**After you revoke a phone.** The phone keeps its old certificate, so `isEnrolled` stays true and `enrollForResult`
answers that it is already enrolled. To let the phone in again, remove the old certificate first, then enroll with a new
token from the panel:

```kotlin
withContext(Dispatchers.IO) {
    PinVault.unenroll(applicationContext)
    PinVault.enrollForResult(applicationContext, newToken)
}
```

```swift
PinVault.shared.unenroll()
let result = await PinVault.shared.enrollForResult(token: newToken)
```

In React Native and Flutter: `await PinVault.unenroll()`, then `await PinVault.enrollForResult(newToken)`.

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
| Android | the code below, with `implementation("com.pinvaultcloud:pinvault-play-integrity:3.2.0")` |
| React Native, Flutter | `pinvault.playIntegrityProjectNumber=123456789012` in `android/gradle.properties` |

```kotlin
val options = SecurityFileOptions.Builder()
    .updateIntervalHours(4)
    .integrityVerdictProvider(PlayIntegrityVerdictProvider(context, cloudProjectNumber = 123456789012L))
    .build()
```

## What your app has to do itself

PinVault is a library: your screens, your manifest and your releases stay yours.

| | Do |
|---|---|
| A screen shows an unlocked vault file | Keep it out of screenshots and the recent-apps picture: `FLAG_SECURE` on Android, a cover view in the background on iOS |
| People paste an enrollment token | Take it off the clipboard afterwards; prefer the QR code or your own sign-in answer |
| Your Android app has backup rules of its own (`tools:replace`) | Copy the `<exclude>` lines of PinVault's `pinvault_backup_rules.xml` and `pinvault_data_extraction_rules.xml` into yours |
| An old version of your app must stop being used | That is not `forceUpdate` (the pin list): refuse it in your backend, or list your released versions in the panel's device checks |

## When it does not start

| You see | Do |
|---|---|
| The security file is not in the app | Check the place in the table above and build again |
| iOS: error `-1200` or `-9802` for your server | The host in `Info.plist` is not the one in the security file's `url` |
| React Native, Flutter on Android: `signaturePublicKey is required` | `pinvault_security.json` is not in `android/app/src/main/assets/`. Put it there and build again |
| `Config must contain at least one pin entry` | Your server answered, but the environment has no address yet. Add one under **Protected addresses** |
| `Client certificate required` | The mTLS environment is not marked optional in the file, or was included before the phone enrolled: see [Client certificates](#client-certificates-mtls) |
| `No pin entry for hostname` | The address is not in the first environment of the security file. Add it there |
| `is optional and not started` | A vault file belongs to the mTLS environment: see [Client certificates](#client-certificates-mtls) |
| A revoked phone answers "already enrolled" | Call `unenroll` first, then enroll with a new token: see [Client certificates](#client-certificates-mtls) |
| Enrollment refused with `ATTESTATION_FAILED` | The phone could not prove a hardware key. Emulators cannot: use a real Android phone |
| `attestation_invalid` for a vault file | The file opens with the screen lock, and the phone could not prove a hardware key or your app is not named in the panel: see [Files that open with the screen lock](#files-that-open-with-the-screen-lock) |
| `needs a screen lock` | The phone has no PIN, pattern or password. The user sets one, then the app downloads the file again |
| `HTTP 403` from `updateNow` | On an mTLS environment: the phone's certificate was revoked. See [After you revoke a phone](#client-certificates-mtls) |
| A value differs from the security file | Copy `id` and `url` from the file again (React Native, Flutter) |
| A certificate or signature is refused | The file is from another server, or out of date. Generate it again |
| iOS simulator: a Keychain error (-34018) | The app must be signed. "Sign to Run Locally" is enough; do not build with `CODE_SIGNING_ALLOWED=NO` |
