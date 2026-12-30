<!-- What stands between "same" marks is the same on android.md, ios.md, react-native.md and flutter.md: change all four. -->
# PinVault on Flutter

What your own Flutter app needs, in Dart. The shortest working app is the [sample](../flutter#readme). Other platforms:
[Android](android.md) · [iOS](ios.md) · [React Native](react-native.md). The server side: [your backend](backend.md).

<!-- same:contents -->

On this page: [Install](#install) · [Security file](#security-file) · [Start](#start) · [Updates](#updates) ·
[Pinned requests](#pinned-requests) · [Vault files](#vault-files) · [Client certificates](#client-certificates) ·
[Device checks](#device-checks) · [Reports](#reports) ·
[What your app has to do itself](#what-your-app-has-to-do-itself) ·
[When something does not work](#when-something-does-not-work)

Every type and function is in the [SDK reference](https://pinvaultcloud.com/docs/sdk). For a value you do not have yet,
[where it comes from](https://pinvaultcloud.com/docs/where) names the page in the panel or the request that gives it.

In the code, `showError`, `show`, `log` and the like are yours. Replace `YOUR-SERVER` with your server's name and
`api.example.com` with your own address.

<!-- /same -->

## Install

```yaml
# pubspec.yaml
dependencies:
  pinvault_cloud: ^3.3.0
```

Or run `flutter pub add pinvault_cloud`. The package needs Flutter 3.44 or later, Android 7.0 (API 24) and iOS 15. It
brings the Android and the iOS library with it.

## Security file

<!-- same:security-file -->

Open your panel, then **Add to your app**. Under **App file**, choose the environments and the vault files your app uses
and press **Generate and download**. The file you get, `pinvault_security.json`, says where your server is, which keys to
trust and which vault files the app may read.

A new server first asks you for an offline backup: a key that never sits on the server and keeps your installed apps
working if the server's own key is ever lost or stolen. Press **Add an offline backup (Bootstrap pins)**, or type the sentence shown there
to go on without one. Adding it after your first release takes an update of your app.

Put the file into the app unchanged:

<!-- /same -->

- Android: `android/app/src/main/assets/pinvault_security.json`
- iOS: open `ios/Runner.xcworkspace` in Xcode, drag the file in and tick **Runner** under **Targets**

<!-- same:security-file-later -->

There is no secret in the file, but it belongs to your server and your app: keep it out of a public repository. It is
part of your app, so a new one reaches phones with your next release. Download it again when the panel says it is out of
date, and when you add an environment or a vault file. Pins you change in the panel need no release.

<!-- /same -->

One more thing for iOS: name your server's host in `ios/Runner/Info.plist`. Its certificate is checked by its pins, and iOS
allows that only with this entry. PinVault refuses plain `http` to it all the same. The host is the one in the file's
`url`:

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSExceptionDomains</key>
    <dict>
        <key>YOUR-SERVER.pinvaultcloud.com</key>
        <dict>
            <key>NSExceptionAllowsInsecureHTTPLoads</key>
            <true/>
        </dict>
    </dict>
</dict>
```

## Start

<!-- same:start -->

Start PinVault once, when the app starts, and wait for the result before your first request. When the start fails, send
nothing: show the reason and let the user try again.

<!-- /same -->

```dart
import 'package:pinvault_cloud/pinvault_cloud.dart';

const config = PinVaultConfig(
  // "id" and "url" exactly as in pinvault_security.json
  configApis: [ConfigApiBlock(id: 'default-tls', url: 'https://YOUR-SERVER.pinvaultcloud.com:7101/')],
  updateIntervalHours: 4,
);

Future<void> startPinVault() async {
  try {
    switch (await PinVault.start(config)) {
      case InitResultReady():
        await PinVault.schedulePeriodicUpdates();
      case InitResultFailed(:final reason):
        showError(reason);
    }
  } on PinVaultError catch (error) {
    showError(error.message); // the config does not fit the security file
  }
}
```

The keys and the pins stay in the security file. Name every environment the file has, except one marked optional: a release
build does not start without them.

<!-- same:start-offline -->

The first start needs a connection to your server. Later the app also starts with the list it has stored, until that list
ends. Your account says when that is, under **Server settings**, **How long your apps keep working without the server**.

<!-- /same -->

What else you can say in the config:

| Parameter | What it does |
|---|---|
| `updateIntervalHours: 4` | How often the app asks for a newer list, 1 to 720 hours. We recommend 4; without it, it is 12 |
| `maxRetryCount: 3` | How many times a start asks your server before it gives up, 1 to 10 |
| `deviceAlias: 'Till 4'` | A name for this phone, shown in your panel |
| `vaultFiles: [ … ]` | The vault files your app reads: see [Vault files](#vault-files) |
| A second entry in `configApis` | An environment the file marks optional: see [Client certificates](#client-certificates) |

## Updates

<!-- same:updates -->

`schedulePeriodicUpdates` asks the server for a newer list of pins at the interval you gave. A pin you change in the panel
reaches your users' phones that way, without a new release. To ask right now:

<!-- /same -->

```dart
switch (await PinVault.updateNow()) {
  case UpdateResultUpdated(:final newVersion):
    show('Pin list $newVersion');
  case UpdateResultAlreadyCurrent():
    show('Up to date');
  case UpdateResultFailed(:final reason):
    showError(reason);
}
```

The update also runs while your app is in the background, as long as the phone keeps the app in memory. After that, the next
start asks first. For the background iOS needs two things more, and it decides itself when to run the update:

1. In `Info.plist`, add `com.pinvaultcloud.pinvault.refresh` to `BGTaskSchedulerPermittedIdentifiers` and `fetch` to
   `UIBackgroundModes`.
2. Register the task before the app finishes launching, in `AppDelegate.swift`:

```swift
import pinvault_cloud

// in application(_:didFinishLaunchingWithOptions:)
SwiftPinVaultFlutterPlugin.registerBackgroundTask()
```

## Pinned requests

```dart
final response = await PinVault.fetch(
  'https://api.example.com/v1/me',
  const PinVaultRequestInit(headers: {'Accept': 'application/json'}),
);
if (response.ok) show(response.body); // the body is text
```

`PinVaultWebSocket.connect('wss://api.example.com/live')` opens a pinned WebSocket.

<!-- same:requests -->

A server whose key is not on the list is refused, and so is an address that has no pins at all. The call then fails like
any connection error. A request over plain `http` is refused before it is sent. When your server's certificate has changed
and the phone still has the old list, the library fetches the new list and sends the request once more.

<!-- /same -->

### Certificates of your own authority

<!-- same:own-roots -->

Servers inside a company often have a certificate of the company's own certificate authority. Pins work with such a
certificate as with any other, and need no root certificate.

Your app needs the authority's root certificate for an address in the field **Hosts the phone's own CAs must vouch for too**, in
**Add to your app**. A phone does not know your authority by itself, so requests to that address are refused until your app
brings the root. Paste it under **Your organisation's root certificates** when you generate the security file. It needs version
3.3.0 of the library: an app with an older one does not start with such a file.

The root is part of your app from then on. To change it, first release your app with the old root and the new one, then move
your servers.

<!-- /same -->

On iPhone the system checks such a certificate as well and does not know your authority, also when a pin is all you ask for.
Every address that has one needs an entry of its own in `Info.plist`, like the one for your PinVault server under
[Security file](#security-file). We have not tried this on a real iPhone yet, so try it on yours before you rely on it.

### Networking libraries

PinVault checks the requests that go through `PinVault.fetch` and `PinVaultWebSocket`. Dart's own networking is **not**
pinned, and nothing warns you unless you ask for it.

| | Libraries |
|---|---|
| Copy a file into your app | Dio, `package:http`: [the package's page](https://pub.dev/packages/pinvault_cloud#which-networking-libraries-are-pinned) says where they are |
| Not pinned | `HttpClient` of `dart:io`, `Image.network`, `cached_network_image`, `web_socket_channel`, `webview_flutter` |

```dart
// After PinVault.start answered InitResultReady.

// Dio, with pinvault_dio_adapter.dart in your app
final dio = Dio()..httpClientAdapter = PinVaultDioAdapter();
final me = await dio.get<Map<String, dynamic>>('https://api.example.com/v1/me');

// package:http, with pinvault_http_client.dart in your app
final client = PinVaultHttpClient();
final answer = await client.get(Uri.parse('https://api.example.com/v1/me'));
```

To find a forgotten connection, let Dart's own ones fail. Call this first in `main`:

```dart
void main() {
  PinVault.guardDartNetworking(allowedHosts: {'fonts.gstatic.com'}); // hosts Dart may reach without pins
  runApp(const MyApp());
}
```

It covers what `dart:io` opens. A plugin with networking of its own, such as `webview_flutter`, stays outside.

## Vault files

<!-- same:vault -->

A vault file is a file you change in the panel and your app downloads: settings, a price list, a model. The app can read
only the files its security file names, so tick them when you generate it. The name in the app is the name in the panel.
The phone keeps a copy, so the app can read the file offline too. A new version of the file comes with the next
`fetchFile`: call it when your app needs the newest content. The periodic update brings pins, not files.

In the panel you choose two things for each file:

| Who may download | What your app does |
|---|---|
| **Anyone** | Nothing more. Whoever knows your server's address can download the file |
| **Devices you give a token (recommended)** | Gives the library [the file's access token](#a-file-with-an-access-token) |
| **Devices with a token and a client certificate** | The same, and the phone has to be [enrolled](#client-certificates). Only in an mTLS environment |
| **Admins only (with a key)** | An app cannot download it. Never put an admin key into an app |

| Encryption | What your app does |
|---|---|
| **None**, **Encrypted on the server's disk** | Nothing more |
| **Separate for each device** | Nothing more: see [A file encrypted for each phone](#a-file-encrypted-for-each-phone) |
| **Opens with the screen lock** | Asks the user: see [A file behind the screen lock](#a-file-behind-the-screen-lock) |

<!-- /same -->

### Download and read a file

Name the file in the config as well, with the values from the security file:

```dart
const config = PinVaultConfig(
  configApis: [ConfigApiBlock(id: 'default-tls', url: 'https://YOUR-SERVER.pinvaultcloud.com:7101/')],
  updateIntervalHours: 4,
  vaultFiles: [
    VaultFileConfig(
      key: 'prices.json',
      endpoint: 'api/v1/vault/prices.json',
      configApi: 'default-tls',
      accessPolicy: VaultFileAccessPolicy.public,
    ),
    VaultFileConfig(
      key: 'members.json',
      endpoint: 'api/v1/vault/members.json',
      configApi: 'default-tls',
      accessPolicy: VaultFileAccessPolicy.token,
    ),
  ],
);
```

```dart
final result = await PinVault.fetchFile('prices.json'); // downloads it if there is a newer version
if (result is VaultFileFailed) log(result.code); // see "When a download is refused"
final text = await PinVault.loadFile('prices.json'); // the copy on the phone, also offline; null when there is none
```

To let the periodic update download a file too, add `updateWithPins: true` to its entry. With
`encoding: ContentEncoding.base64` you get the bytes. When there is nothing to read, `await PinVault.fileStatus('prices.json')`
says why.

### Settings with defaults of your own

<!-- same:vault-settings -->

When a vault file is a JSON file with settings, `vaultConfig` reads single values out of it. You name a value by its path,
with dots between the names, and give your app's own defaults: they count while nothing is stored yet, and for a value that is
missing or of another type. It reads the copy on the phone and asks no server, so download the file first with `fetchFile`.
The file has to be named in your security file: for a name that is not there you always get your defaults. The same goes for a
file that opens with the screen lock. `vaultConfig` needs version 3.3.0 of the library.

<!-- /same -->

```dart
final settings = PinVault.vaultConfig('settings.json', defaults: {
  'checkout': {'enabled': false, 'retries': 3},
});
final now = await settings.snapshot();
if (now.getBoolean('checkout.enabled')) showCheckout(retries: now.getInt('checkout.retries'));
```

<!-- same:vault-settings-rule -->

Take one snapshot for values that belong together: they then come from one version of the file. `source` in it says whether they
came from the file or why your defaults were read. One thing is not covered by defaults: a stored copy whose signature is not
right. Then `snapshot` ends with an error, until `fetchFile` has brought a good copy.

<!-- /same -->

The error is `VaultConfigIntegrityException`. The other readers are `getString`, `getStringList`, `getDouble` and `getLong`.

### A file with an access token

<!-- same:vault-token -->

The access token opens one file for one phone. Your server makes it, your backend asks for it after the user signed in,
and your app gets it over your own API: [your backend](backend.md#a-vault-files-access-token) has that side. It goes on
working until you revoke it, make a new one for the same phone and file, or revoke the phone's client certificate.

To try it without a backend, make one by hand: open the file in the panel, and under **Tokens given for this file** enter
the phone's device id and press **Make a token**. The token is shown once.

<!-- /same -->

The library keeps the token in memory only: it is gone when the app ends, and after `unenroll`. So give it the stored token
at every start, before `PinVault.start`:

```dart
final stored = await tokenStore.read('members.json'); // null until you have one
if (stored != null) await PinVault.setVaultToken('members.json', stored);
await startPinVault();
```

After the user signed in, send the phone's device id to your backend and store what comes back:

```dart
/// The token for this phone, or null while a second administrator has to approve it: ask again later.
Future<String?> tokenFor(String path, String session) async {
  final response = await PinVault.fetch(
    'https://api.example.com$path', // your own backend, one of your pinned addresses
    PinVaultRequestInit(
      method: HttpMethod.post,
      headers: {
        'Authorization': 'Bearer $session', // however your API knows who signed in
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'deviceId': await PinVault.deviceId()}),
    ),
  );
  if (response.status == 202) return null;
  if (!response.ok) throw Exception('HTTP ${response.status}');
  return (jsonDecode(response.body) as Map<String, dynamic>)['token'] as String;
}
```

```dart
final token = await tokenFor('/vault-token', session);
if (token != null) {
  await tokenStore.save('members.json', token);
  await PinVault.fetchFile('members.json', token: token);
}
```

<!-- same:vault-token-keep -->

Keep the token as you keep your app's own session: in the phone's encrypted storage, never in the code, a log or the
clipboard.

<!-- /same -->

A debug build and a release build of your app have different device ids on the same Android phone, because Android ties the
id to the signing key.

### A file encrypted for each phone

<!-- same:vault-each-phone -->

With the encryption **Separate for each device**, your server encrypts the file for the key of the phone that asks. A copy
taken on the way or from another phone does not open. You write no code for it: the library makes the key in the phone's
key store and gives the server its public half. Your server still knows the content, and the encryption does not decide
who may download: choose that separately.

After the app was installed again or its data was cleared, the phone has a new key. The library offers it at every start,
and your server takes it only together with the file's access token. So store the token first: the download works from the
app's next start on, and fails with `decrypt_failed` until then. For a file without a token, an administrator
[frees the old key's place](backend.md#when-a-phone-has-a-new-key).

<!-- /same -->

### A file behind the screen lock

<!-- same:vault-lock -->

With the encryption **Opens with the screen lock**, your server locks the file to the phone's own key. The file stays
locked on the phone, and its content appears only after the user passes the screen lock: PIN, pattern, password or
fingerprint.

What it needs:

- **A real Android phone.** The phone has to prove that its key was made in secure hardware. An emulator cannot, and the
  download fails with `attestation_invalid`, in an environment of the type Test too. iPhones cannot receive such a file
  on PinVault Cloud yet.
- **A screen lock on the phone.** Without one nothing is stored, and the download fails with "needs a screen lock". Send
  the user to the phone's security settings.
- **An app your server accepts.** It gives the file to no other. A debug build is signed with another key, so it is not your
  released app: see [Which app your server accepts](#which-app-your-server-accepts).

`fetchFile` downloads the file as usual and asks the user nothing. The calls that read a stored file do not open it: use
`unlockFile`, which shows the phone's own prompt.

<!-- /same -->

The prompt needs another base class on Android. In `MainActivity.kt`:

```kotlin
import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity : FlutterFragmentActivity()
```

On iOS, add `NSFaceIDUsageDescription` to `Info.plist` for the day iPhones can receive such a file: without it the Face ID
prompt ends the app.

```dart
final fetched = await PinVault.fetchFile('statement.json');
if (fetched is VaultFileFailed) log(fetched.code); // offline, for example: the copy on the phone still opens

const prompt = VaultFileUnlockPrompt(title: 'Open your statement');
switch (await PinVault.unlockFile('statement.json', prompt)) {
  case VaultFileUnlocked(:final content):
    show(content);
  case VaultFileUnlockCancelled():
    break; // the user closed the prompt
  case VaultFileUnlockFailed(:final reason):
    showError(reason);
  default:
    await PinVault.fetchFile('statement.json'); // no copy that opens: download it, then ask again
}
```

### When a download is refused

<!-- same:vault-refused -->

A failed download changes nothing on the phone: the copy it has stays. The result carries a short `code`:

| Code | What it means | Do |
|---|---|---|
| `http_401` | The access token is missing, revoked, replaced, or for another phone or file. Revoking the phone ends its tokens too. A file your server does not have gets the same answer | Get a new token; compare the name with the panel |
| `http_403` | The environment's vault is off, an administrator blocked this phone, or the phone was revoked and has not enrolled again. In an mTLS environment also: its app is not [one your server accepts](#which-app-your-server-accepts) | Look at the phone under **Devices** in the panel |
| `decrypt_failed`, `http_412` | The file is encrypted for another key than this phone's, or your server has no key of the phone | See [A file encrypted for each phone](#a-file-encrypted-for-each-phone) |
| `http_429` | Too many downloads at once | Try again later, not in a loop |
| `signature_invalid` | The file is not signed with a key the app knows, or the app uses another name for it than the panel | Compare the name; generate the security file again |
| `encryption_mismatch` | The file's encryption was changed after the security file was made | Generate the security file again |
| `version_rejected` | Your server offered an older version than the phone has | To go back to an earlier content, upload it as a new version |
| `screen_lock_required` | The phone has no screen lock | The user sets one, then the app downloads the file again |
| `network_error` | The server was not reached | Try again when there is a connection |

<!-- /same -->

## Client certificates

<!-- same:mtls -->

With client certificates (mTLS) your server also checks the phone: only enrolled phones connect. Each phone makes its own
key, which never leaves it, and trades a one-time token, or a code, for a certificate.

**Test this on a real Android phone.** A PinVault Cloud server gives a certificate only to a phone that proves its key was
made in secure hardware. An emulator cannot, and gets `attestationFailed`, in an environment of the type Test too.
iPhones cannot enroll on PinVault Cloud yet.

<!-- /same -->

### Prepare your app

<!-- same:mtls-prepare -->

1. In the panel, open **Add to your app** and generate the security file with two environments: one without client
   certificates, such as `default-tls`, and the mTLS one. Tick **optional** for the mTLS environment: a new phone has no
   certificate yet, and a start that requires one fails with "Client certificate required".
2. Look whether both environments accept your Android app: your server gives certificates to no other. A debug build is
   signed with another key, so it is not your released app: see
   [Which app your server accepts](#which-app-your-server-accepts).
3. Start the mTLS environment only when the phone is enrolled:

<!-- /same -->

```dart
const mtls = ConfigApiBlock(id: 'default-mtls', url: 'https://YOUR-SERVER.pinvaultcloud.com:7102/'); // as in the security file
const mtlsFiles = [ // the vault files of that environment, if it has any
  VaultFileConfig(
    key: 'contracts.json',
    endpoint: 'api/v1/vault/contracts.json',
    configApi: 'default-mtls',
    accessPolicy: VaultFileAccessPolicy.tokenMtls,
  ),
];

/// What to start now. In `startPinVault` above, write `PinVault.start(await configNow())`.
Future<PinVaultConfig> configNow() async {
  final enrolled = await PinVault.isEnrolled();
  return PinVaultConfig(
    configApis: [...?config.configApis, if (enrolled) mtls],
    vaultFiles: [...?config.vaultFiles, if (enrolled) ...mtlsFiles],
    updateIntervalHours: config.updateIntervalHours,
  );
}
```

After the phone enrolled, call `startPinVault` once more: the new config takes the place of the first one, and your user
does not have to reopen the app.

**Vault files of the mTLS environment.** Name them only together with it, as above. A config that names a vault file of an
environment it does not start is refused, and then PinVault does not start at all.

<!-- same:mtls-addresses -->

**Add every address in both environments.** Your app uses the addresses of one environment only: of those it starts, the
one that comes first under `configApis` in the security file. A new file from the panel has the environment without client
certificates first; in an older one the mTLS environment can be first, and then a phone changes to its addresses the next time
PinVault starts after the phone enrolled. An address that is missing in the environment that counts is refused with "No pin
entry for hostname". So before you release, add every address your app connects to in both environments.

<!-- /same -->

### Enroll with a token

<!-- same:mtls-token -->

A token enrolls one phone, once, within 24 hours. Your backend asks for it after the user signed in:
[your backend](backend.md#an-enrollment-token) has that side. Never build a token into the app.

To try it without a backend, pick the mTLS environment in the panel and open **Settings**, then **Client certificates**.
Under **Enrollment token**, give a client id and press **Generate token**. The token is shown once. With the phone's
device id filled in, no other phone can use it.

<!-- /same -->

`tokenFor` is the function [above](#a-file-with-an-access-token). Enroll after PinVault has started:

```dart
Future<void> enroll(String tokenOrCode) async {
  switch (await PinVault.enrollForResult(tokenOrCode)) {
    case EnrollmentEnrolled():
      await startPinVault(); // once more, now with the mTLS environment
    case EnrollmentPending(:final verificationCode):
      showCode(verificationCode); // an administrator approves it
    case EnrollmentRefused(:final reason):
      showError(reason.name); // see "A phone does not enroll"
    case EnrollmentFailed(:final message):
      showError(message); // no answer: try again
  }
}
```

```dart
final token = await tokenFor('/enrollment-token', session);
if (token != null) await enroll(token);
```

### Enroll with a code

<!-- same:mtls-code -->

A code enrolls many phones: tills, tablets, a team. In the same place, under **Enrollment policies**, give a name, **Max
devices** and **Valid for (days)**, choose whether to **Approve each device**, and press **Create policy**. The code is
shown once, with a QR code. The user types it in or your app scans it. The call that enrolls is the same; let the library
read the text first:

<!-- /same -->

```dart
final link = await EnrollmentLink.parse(scannedText); // null for anything that is not an enrollment code
if (link != null) await enroll(link.value);
```

### Wait for an approval

<!-- same:mtls-wait -->

With **Approve each device**, the answer is "pending": an administrator has to let the phone in. Show the verification
code, 16 characters such as `4F7K-2QXM-9D3T-H6WP`. The administrator finds the same code beside the request, under
**Devices awaiting approval**, compares all of it and approves.

The library asks again by itself at every start and with the periodic update. While your waiting screen is open, ask
yourself, not more often than the server says. A request nobody decides ends after 24 hours; then enroll again.

<!-- /same -->

```dart
while (true) {
  final result = await PinVault.checkPendingEnrollment();
  if (result is! EnrollmentPending) {
    finish(result); // enrolled, refused or failed, as above
    break;
  }
  showCode(result.verificationCode);
  await Future<void>.delayed(Duration(seconds: result.retryAfterSeconds ?? 15));
}
```

`await PinVault.isEnrollmentPending()` says at the start of the app whether to show that screen.

### Renewal

<!-- same:mtls-renew -->

A certificate lives 90 days. The library renews it by itself when less than a third of that is left, at the start and with
the periodic update. A phone that was switched off for longer renews the expired certificate the same way, so your users
notice nothing. The server refuses only a phone you revoked.

<!-- /same -->

There is no call to make. To hear when the server refuses one:

```dart
PinVault.addConnectionListener((event) {
  if (event is ClientCertRenewalEvent && event.status == 'REENROLL_REQUIRED') showError('This phone was revoked');
});
```

### After you revoke a phone

<!-- same:mtls-revoke -->

Revoke a phone in the panel, under **Client certificates** of the environment. It takes effect at once, without a second
person. It also ends the phone's access tokens for vault files and removes its vault keys, in every environment.

The phone keeps its old certificate, so `isEnrolled` stays true and enrolling answers that it is already enrolled. To let
the phone in again:

1. Remove the old certificate in the app, as below.
2. Press **Forget identity** on the old client id, which stays revoked until then, and enroll with a new token for the same
   client id. The [example for your backend](backend.md#an-enrollment-token) always gives a phone the same one.
3. Get a new access token for each of its vault files.

Your server then knows the phone's new key in every environment. If you enroll it with another client id instead, it gets no
`PinVault-Token` in an environment without client certificates until you open that environment's **Devices** page, open the
phone under **Attested devices** and forget its key.

<!-- /same -->

```dart
await PinVault.unenroll();
await enroll(newToken);
```

## Device checks

<!-- same:checks -->

The security file from your panel also turns on device checks. While it runs, the app reports what it finds on the phone:
root or jailbreak, an emulator, a debugger, hooking tools, a repackaged copy of your app. Your server decides, not the
app. The environment's type (Test, Pilot, Production or one you make) says, for each finding, whether it rejects the
phone, only warns or is ignored. To read the rules or make a type of your own, open **Server settings** in the panel, then
**Environment types**. A rejected phone gets no `PinVault-Token`, so your own API can turn it away
([below](#protect-your-own-api)). Your pins still reach it.

**Your environments start with the type Production.** It rejects a rooted phone, an emulator and a changed copy of your app
from the first day. To see first what your users' phones report, make a type of your own from **Test** that only warns, and
choose it in the environment's **Settings** before your first release. **Pilot** is in between: it lets emulators and
debuggers pass with a warning, and still rejects root and a changed app. An Android emulator without Google Play counts as
rooted. Once phones use an environment, a change to a less strict type takes 24 hours.

To show your user why a request was refused, ask for the last answer:

<!-- /same -->

```dart
final status = await PinVault.attestationStatus();
if (status.result == AttestationResult.reject) show('This phone was refused. Code: ${status.arc}');
```

<!-- same:checks-result -->

The result is `pass`, `reject`, `failed`, `notAttested` or `unsupported`. With `reject` comes `arc`, a short
code: show it to the user, and look it up in the panel when they write to you. The app learns the findings themselves
(`rejectionReasons`) only if you allow it in the rules, because they also tell an attacker what gave them away.

<!-- /same -->

<!-- same:checks-iphone -->

**iPhones in Production.** An environment of the type Production registers a phone only with a proof from its hardware,
and iPhones cannot give that on PinVault Cloud yet. There an iPhone gets no `PinVault-Token`, and the result is
`failed`. Its pins still reach it. Until that changes, use an environment of the type Pilot for your iPhone app, or let
your backend accept iPhones without the token.

<!-- /same -->

### Which app your server accepts

<!-- same:accepted-app -->

Your server knows your Android app by its package name and the SHA-256 of the certificate it is signed with. Only that app
gets a client certificate, a file behind the screen lock and, in an environment of the type Production or Pilot, a
`PinVault-Token`. It is the app you named in your account. An environment can have a list of its own: open its **Settings**,
and under **Android app** choose **An app for this environment only**.

An iPhone app is known by its bundle id, and only from your account: enter it under **iPhone app** in your account's settings,
unless it is the same as your Android package name. It needs no signing certificate.

Before you save a list for one environment:

- **It replaces what counted before.** The form is empty the first time, so enter your released app too, not only the one
  you want to add. An app that is not on the list is refused as soon as the list counts.
- **A list that lets in something new waits 24 hours** when phones use the environment, also when you only put an app back.
  Until then the old list counts. A list that only takes something away counts at once, and an environment of the type Test
  never waits.

So keep debug builds, which are signed with another key, out of the environments your released app uses. Give them an
environment of the type **Test**: name the debug certificate there, and generate a security file of its own for your debug
builds. To test client certificates you need two, one of each kind. The plans Trial and Starter have room for one more
environment only; two need Growth or a larger plan.

<!-- /same -->

### Protect your own API

<!-- same:checks-api -->

A check inside an app can be removed by someone who changes the app, so let your backend ask for the proof:

1. Pin your API's host, and name it under **API hosts that get the PinVault-Token** when you generate the security file.
2. The app's pinned requests to that host then carry two headers, and you write no code for it in the app.
   `PinVault-Token` is what your PinVault server gave the phone after the checks; it lives a few minutes.
   `PinVault-Proof` is the phone's own signature for this one request, so a stolen token is of no use elsewhere.
3. Your backend refuses every request that does not pass both: [check the two headers](backend.md#let-only-your-own-app-in).
   When it answers as described there, the app asks for a new token and tries once more by itself.

A phone's key stays with its installation. When someone removes your app and installs it again on Android, the phone comes
with a new key and gets no token until you let it: in the panel, on the environment's **Devices** page, open the phone
under **Attested devices** and forget its key.

<!-- /same -->

### A second opinion

Optional, on Android: Play Integrity adds Google's own verdict to the report. Link a Google Cloud project to your app in the
Play Console, and write that project's number into `android/gradle.properties`:

```properties
pinvault.playIntegrityProjectNumber=123456789012
```

<!-- same:checks-play -->

**Release the app first, enter the keys afterwards.** From the moment the keys are in your account, your server expects
Google's verdict from every Android phone, except in an environment that accepts only other apps. An environment of the type
Production then rejects a phone that sends none, and a phone Google does not trust.

1. Release your app with the change above, and wait until your users have that version.
2. Open the Play Console, take the two response keys of your app, and enter them in your account's settings, under **Google
   Play Integrity**.

Rejected from then on: older versions of your app, copies that are not the version Google Play gives out, and phones without
Google Play. With the type Pilot or Test a missing verdict only warns, so you can look there first.

Google answers 10,000 requests a day for one app. The library asks once in six hours, for each environment your app starts,
so count up to four a day for every phone that is in use and every environment. A phone your server refuses asks once more each
time your app starts. If there are more in a day, ask Google for a higher limit in the Play Console before you enter the keys.

<!-- /same -->

## Reports

<!-- same:reports -->

The library tells your app about every pinned connection: whether the server's key was on the list, and whether an update
worked. It sends that to nobody by itself. Downloads of vault files and device checks need nothing from you: they are in
the panel already.

<!-- /same -->

```dart
final subscription = PinVault.addConnectionListener((event) {
  if (event is ConnectionEvent && !event.success) log('${event.hostname}: the key is not on the list');
  if (event is ConfigUpdateEvent && event.status == 'FAILED') log(event.failureReason ?? '');
});
// later: subscription.cancel()
```

Send what you want to keep to your own monitoring.

### When PinVault itself has trouble

<!-- same:diagnostics -->

On some phones the phone's own key storage does not work, or the app is ended in the middle of PinVault's start. PinVault tells
that to your app and sends it to nobody.

<!-- /same -->

In Flutter you hear of it from `start`: the result is `InitResultFailed`, with a `reason`. Hand that text to the crash
reports you already use, with the version of your app and of the library, and send it along when you ask us for help. The
listener that names each trouble with a code of its own is only in the libraries for native Android and iOS.

## What your app has to do itself

<!-- same:own-work -->

PinVault is a library: your screens, your project files and your releases stay yours.

- **People paste an enrollment token.** Take it off the clipboard afterwards. Better: your own sign-in answer, or a QR
  code.
- **An old version of your app must stop being used.** Refuse it in your backend. The panel's list of **Released versions**
  does not do that by itself: a version that is not on it only gets a warning. If you make a type that rejects unknown
  versions, list every version your users still have before you do: from the first one you list, all others are unknown.

<!-- /same -->

- **A screen shows an unlocked vault file.** Keep it out of screenshots and the recent-apps picture: `FLAG_SECURE` on
  Android, a cover view in the background on iOS.
- **Your Android app has backup rules of its own** (`tools:replace` in the manifest). Copy the `<exclude>` lines of
  PinVault's `pinvault_backup_rules.xml` and `pinvault_data_extraction_rules.xml` into yours.

## When something does not work

### The app does not start

<!-- same:problems-start -->

| You see | Do |
|---|---|
| `pinvault_security.json` is not found, or `signaturePublicKey is required` | The file is not in the app: check [its place](#security-file) and build again |
| `Config must contain at least one pin entry` | Your server answered, but the environment has no address yet. Add one under **Protected addresses** |
| `Client certificate required` | The mTLS environment is not marked optional in the file, or was started before the phone enrolled: see [Client certificates](#client-certificates) |
| A certificate or signature is refused | The file is from another server, or out of date. Generate it again |
| It cannot reach the server | The first start needs a connection. Let the user try again |
| `PinVault was not started: the last 2 starts on this device ended in the middle of the set-up` | The app was ended twice while PinVault started. It waits five minutes before the next try, so that your app opens. Offer a button that calls `reset()` and starts again; do not do that by yourself in a loop |

<!-- /same -->

In Flutter a second `start` in the same run of the app ends that wait of five minutes too: do not repeat a failed `start` by yourself.

And on Flutter:

| You see | Do |
|---|---|
| A value differs from the security file | Copy `id` and `url` from the file again |
| iOS: error `-1200` or `-9802` for your server | The host in `Info.plist` is not the one in the security file's `url`, or an address with a certificate of [your own authority](#certificates-of-your-own-authority) has no entry there |
| iOS simulator: a Keychain error (`-34018`) | The app must be signed. "Sign to Run Locally" is enough; do not build with `CODE_SIGNING_ALLOWED=NO` |

### A request is refused

<!-- same:problems-request -->

| You see | Do |
|---|---|
| `No pin entry for hostname` | The environment whose addresses the app uses does not have this one. Add it under **Protected addresses**, in every environment your app starts: see [Client certificates](#client-certificates) |
| The pins do not match | The server shows a key that is not on your list. Open the address in the panel and read the certificate again: it was changed before its new pin was added, or somebody is in between |
| `HTTP 403` from `updateNow` | On an mTLS environment: the phone was revoked, or its app is not [one your server accepts](#which-app-your-server-accepts). See [After you revoke a phone](#after-you-revoke-a-phone) |
| `401` from your own API | The device check did not pass, or ended with an error: see [Device checks](#device-checks) |

<!-- /same -->

### A vault file does not arrive

See [When a download is refused](#when-a-download-is-refused).

### A phone does not enroll

<!-- same:problems-enroll -->

| Reason | What it means | Do |
|---|---|---|
| `invalidToken` | The token is unknown, was used, or is older than 24 hours. Or the code was stopped or has ended | Ask for a new one |
| `deviceAlreadyEnrolled` | The phone is enrolled under another client id. A code gives a phone a new one each time, so this also comes when the app was installed again and enrolls with a code | Revoke the old client id in the panel. The token was not used up and works then. A token for the client id the phone already has needs no revoking |
| `revoked` | The client id was revoked | Use a new client id, or press **Forget identity** |
| `rejected` | An administrator turned the phone away | Enrolling again starts a new request |
| `limitReached` | As many phones as the code allows have enrolled | Make a new code |
| `expired` | Nobody decided within 24 hours | Enroll again |
| `attestationFailed` | The phone could not prove a hardware key, or your app is not [one your server accepts](#which-app-your-server-accepts) | Use a real Android phone; look at the list |
| `other` with `device_uid_mismatch` | The token was made for another phone's device id | Ask for one for this phone |

<!-- /same -->

Debug builds can print what the library does: call `PinVault.enableDebugLogging()` before the start. A release build
ignores it.
