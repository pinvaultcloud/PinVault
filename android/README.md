# PinVault Cloud sample for Android

A small app in Kotlin that starts PinVault, sends a pinned request, checks for a newer pin list and reads a file from
your vault. The calls are in [`app/src/main/java/com/pinvaultcloud/sample`](app/src/main/java/com/pinvaultcloud/sample).

**Needs:** Android Studio, JDK 17, Android SDK 35, and a phone or emulator with Android 7.0 (API 24) or later.

## Run it

First get `pinvault_security.json` from your panel: [Get your security file](../README.md#1-get-your-security-file). To try
the vault file too, upload one under **Vault** with public access and no encryption, and tick it when you generate the
security file. The file belongs to your server and your app, so this repository ignores it.

1. Create `app/src/main/assets/` and put `pinvault_security.json` in it.
2. Set `REQUEST_URL` in [`SampleConfig.kt`](app/src/main/java/com/pinvaultcloud/sample/SampleConfig.kt)
   to the address you pinned. For the vault file, write its name in `VAULT_FILE` as well: while it is empty, the app does
   not show the vault part.
3. Open this folder in Android Studio and run it, or:

```bash
./gradlew installDebug
```

This installs on every phone and emulator that is connected. For one of them, take its name from `adb devices`:

```bash
ANDROID_SERIAL=emulator-5554 ./gradlew installDebug
```

## Retrofit, Ktor, Coil, Glide, Apollo, Volley

[`network-libraries`](network-libraries/src/main/java/com/pinvaultcloud/sample/networklibraries) has one file for each: copy
the one you need into your app. The app above does not use them. To see each library reach a pinned server and refuse
another one, run their test on an emulator. It needs neither a PinVault server nor a security file:

```bash
ANDROID_SERIAL=emulator-5554 ./gradlew :network-libraries:connectedDebugAndroidTest
```

## Next

- [PinVault in your own Android app](../docs/android.md)
- [Which networking libraries are pinned](../docs/android.md#networking-libraries)
- [When something does not work](../docs/android.md#when-something-does-not-work)
