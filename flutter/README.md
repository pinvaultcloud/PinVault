# PinVault Cloud sample for Flutter

A small app in Dart that starts PinVault, sends a pinned request, checks for a newer pin list and reads a file from
your vault. The calls are in [`lib`](lib).

**Needs:** Flutter 3.44 or later, and the Android or iOS tools.

## Run it

First get `pinvault_security.json` from your panel: [Get your security file](../README.md#1-get-your-security-file). To try
the vault file too, upload one under **Vault** with public access and no encryption, and tick it when you generate the
security file. The file belongs to your server and your app, so this repository ignores it.

1. Put `pinvault_security.json` into both `android/app/src/main/assets/` (create the folder) and
   `ios/Runner/`. The iOS build stops until the file is there.
2. In [`sample_config.dart`](lib/sample_config.dart), copy `id` and `url` from the security file and
   set `requestUrl`. For the vault file, write its name in `vaultFile` as well: while it is empty, the app does not show
   the vault part.
3. For iOS, replace `YOUR-SERVER.pinvaultcloud.com` in [`Info.plist`](ios/Runner/Info.plist) as well. For a real iPhone, open
   `ios/Runner.xcworkspace` in Xcode once and choose your team under Signing & Capabilities.

```bash
flutter run
```

With more than one device connected, pick one from `flutter devices`: `flutter run -d emulator-5554`.

## Next

- [PinVault in your own Flutter app](../docs/flutter.md)
- [When something does not work](../docs/flutter.md#when-something-does-not-work)
