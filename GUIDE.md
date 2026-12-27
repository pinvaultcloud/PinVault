# PinVault in your own app

Each platform has a page of its own, with everything your app needs in that platform's code:

| Page | For |
|---|---|
| [Android](docs/android.md) | Kotlin |
| [iOS](docs/ios.md) | Swift |
| [React Native](docs/react-native.md) | TypeScript, Android and iOS |
| [Flutter](docs/flutter.md) | Dart, Android and iOS |
| [Your backend](docs/backend.md) | Access tokens for vault files, enrollment tokens, and the check that lets only your own app in |

The [samples](README.md) are the shortest working apps. A coding agent can do the work with your server's own values over
MCP: see [Let your coding agent do it](README.md#let-your-coding-agent-do-it).

The rest of this page says what each part is for and where it is on your platform's page.

## Install

| Platform | Add |
|---|---|
| [Android](docs/android.md#install) | `implementation("com.pinvaultcloud:pinvault:3.2.0")` |
| [iOS](docs/ios.md#install) | Swift package `https://github.com/pinvaultcloud/PinVault`, version 3.2.0 or later |
| [React Native](docs/react-native.md#install) | `npm install @pinvaultcloud/react-native-pinvault`, then `pod install` |
| [Flutter](docs/flutter.md#install) | `flutter pub add pinvault_cloud` |

Then put `pinvault_security.json` from your panel into the app:
[Android](docs/android.md#security-file) · [iOS](docs/ios.md#security-file) · [React Native](docs/react-native.md#security-file) · [Flutter](docs/flutter.md#security-file)

## Start

Start PinVault once, when the app starts, and wait for the result before your first request. When the start fails, send
nothing.

[Android](docs/android.md#start) · [iOS](docs/ios.md#start) · [React Native](docs/react-native.md#start) · [Flutter](docs/flutter.md#start)

### Updates

A pin you change in the panel reaches phones without a new release of your app.

[Android](docs/android.md#updates) · [iOS](docs/ios.md#updates) · [React Native](docs/react-native.md#updates) · [Flutter](docs/flutter.md#updates)

## Pinned requests

Requests through PinVault reach only servers whose key is on your list.

[Android](docs/android.md#pinned-requests) · [iOS](docs/ios.md#pinned-requests) · [React Native](docs/react-native.md#pinned-requests) · [Flutter](docs/flutter.md#pinned-requests)

### Which networking libraries are pinned

PinVault checks the requests that go through its own client. Most libraries need one line or a small file for that, and some
cannot be pinned.

[Android](docs/android.md#networking-libraries) · [iOS](docs/ios.md#networking-libraries) · [React Native](docs/react-native.md#networking-libraries) · [Flutter](docs/flutter.md#networking-libraries)

## Vault files

A vault file is a file you change in the panel and your app downloads: settings, a price list, a model.

[Android](docs/android.md#vault-files) · [iOS](docs/ios.md#vault-files) · [React Native](docs/react-native.md#vault-files) · [Flutter](docs/flutter.md#vault-files)

A file that is not for everybody needs an access token for each phone. Your backend gets it from your server:
[a vault file's access token](docs/backend.md#a-vault-files-access-token).

### Files that open with the screen lock

The content appears only after the user passes the phone's screen lock. It needs a real Android phone.

[Android](docs/android.md#a-file-behind-the-screen-lock) · [iOS](docs/ios.md#a-file-behind-the-screen-lock) · [React Native](docs/react-native.md#a-file-behind-the-screen-lock) · [Flutter](docs/flutter.md#a-file-behind-the-screen-lock)

## Client certificates (mTLS)

With mTLS your server also checks the phone: only enrolled phones connect. It needs a real Android phone; iPhones cannot
enroll on PinVault Cloud yet.

[Android](docs/android.md#client-certificates) · [iOS](docs/ios.md#client-certificates) · [React Native](docs/react-native.md#client-certificates) · [Flutter](docs/flutter.md#client-certificates)

A phone enrolls with a one-time token from your backend, or with a code for many phones:
[an enrollment token](docs/backend.md#an-enrollment-token).

## Device checks

The app reports what it finds on the phone: root or jailbreak, an emulator, a debugger, a repackaged copy. Your server
decides what that means.

[Android](docs/android.md#device-checks) · [iOS](docs/ios.md#device-checks) · [React Native](docs/react-native.md#device-checks) · [Flutter](docs/flutter.md#device-checks)

### Protect your own API

Your backend can refuse every request that does not come from your genuine app on a phone that passed the checks: name your
API in the security file, then check two headers. [Your backend](docs/backend.md#let-only-your-own-app-in) shows how.

## What your app has to do itself

PinVault is a library: your screens, your project files and your releases stay yours.

[Android](docs/android.md#what-your-app-has-to-do-itself) · [iOS](docs/ios.md#what-your-app-has-to-do-itself) · [React Native](docs/react-native.md#what-your-app-has-to-do-itself) · [Flutter](docs/flutter.md#what-your-app-has-to-do-itself)

## When it does not start

What you see, what it means and what to do, also for a refused request, a vault file or an enrollment.

[Android](docs/android.md#when-something-does-not-work) · [iOS](docs/ios.md#when-something-does-not-work) · [React Native](docs/react-native.md#when-something-does-not-work) · [Flutter](docs/flutter.md#when-something-does-not-work)
