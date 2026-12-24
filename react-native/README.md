# PinVault Cloud sample for React Native

A small app in TypeScript that starts PinVault, sends a pinned request, checks for a newer pin list and reads a file from
your vault. The calls are in [`App.tsx`](App.tsx).

**Needs:** Node 22.11 or later, React Native 0.87, and the Android or iOS tools.

## Run it

First get `pinvault_security.json` from your panel: [Get your security file](../README.md#1-get-your-security-file). To try
the vault file too, upload one under **Vault** with public access and no encryption, and tick it when you generate the
security file. The file belongs to your server and your app, so this repository ignores it.

1. Put `pinvault_security.json` into both `android/app/src/main/assets/` (create the folder) and
   `ios/PinVaultSample/`. The iOS build stops until the file is there.
2. In [`SampleConfig.ts`](SampleConfig.ts), copy `id` and `url` from the security file and set
   `requestUrl`.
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

## Next

- [Use PinVault in your own app](../GUIDE.md)
- [When it does not start](../GUIDE.md#when-it-does-not-start)
