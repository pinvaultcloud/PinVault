# PinVault Cloud sample for React Native

A small app in TypeScript that starts PinVault, sends a pinned request, checks for a newer pin list and reads a file from
your vault. The calls are in [`App.tsx`](App.tsx).

**Needs:** Node 22.11 or later, React Native 0.87, and the Android or iOS tools. For Android: JDK 17, Android
SDK 37 with build tools 37.0.0, and NDK 27.1.12297006 (Gradle downloads the last three once you have accepted their
licences). For iOS: Xcode 27 or later and CocoaPods.

## Run it

First get `pinvault_security.json` from your panel: [Get your security file](../README.md#1-get-your-security-file). To try
the vault file too, upload one under **Vault** with public access and no encryption, and tick it when you generate the
security file. The file belongs to your server and your app, so this repository ignores it.

1. Put `pinvault_security.json` into both `android/app/src/main/assets/` (create the folder) and
   `ios/PinVaultSample/`. The iOS build stops until the file is there.
2. In [`SampleConfig.ts`](SampleConfig.ts), copy `id` and `url` from the security file and set
   `requestUrl`. For the vault file, write its name in `vaultFile` as well: while it is empty, the app does not show the
   vault part.
3. For iOS, replace `YOUR-SERVER.pinvaultcloud.com` in
   [`Info.plist`](ios/PinVaultSample/Info.plist) as well.

```bash
npm install
npm run android
```

For iOS:

```bash
cd ios && pod install && cd .. && npm run ios
```

React Native prints that calling `pod install` directly is deprecated; it still works.

More than one device connected, or port 8081 in use by another program:

```bash
npm start -- --port 8099
npm run android -- --port 8099 --device emulator-5554
npm run ios -- --port 8099 --simulator "iPhone 18 Pro"
```

## Next

- [PinVault in your own React Native app](../docs/react-native.md)
- [When something does not work](../docs/react-native.md#when-something-does-not-work)
