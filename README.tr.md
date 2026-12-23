# PinVault Cloud örnekleri

[![Android](https://img.shields.io/maven-central/v/com.pinvaultcloud/pinvault?label=Android&logo=android&logoColor=white&color=0a6372)](https://central.sonatype.com/artifact/com.pinvaultcloud/pinvault)
[![iOS](https://img.shields.io/github/v/tag/pinvaultcloud/PinVault?label=iOS&logo=swift&logoColor=white&color=0a6372)](https://github.com/pinvaultcloud/PinVault/releases)
[![React Native](https://img.shields.io/npm/v/@pinvaultcloud/react-native-pinvault?label=React%20Native&logo=react&logoColor=white&color=0a6372)](https://www.npmjs.com/package/@pinvaultcloud/react-native-pinvault)
[![Flutter](https://img.shields.io/pub/v/pinvault_cloud?label=Flutter&logo=flutter&logoColor=white&color=0a6372)](https://pub.dev/packages/pinvault_cloud)

[English](README.md)

[PinVault Cloud](https://pinvaultcloud.com), mobil uygulamanızın sertifika pinlerini size ait bir sunucuda
tutar. Uygulamanız yalnızca listeye yazdığınız sunucu anahtarlarını kabul eder. Sertifika değiştiğinde
yeni uygulama sürümü çıkarmak yerine listeyi panelinizden güncellersiniz.

Bu depoda bunu çalışırken gösteren dört küçük uygulama var. İşinize yarayan kodu kendi uygulamanıza
kopyalayabilirsiniz.

| Klasör | Uygulama | Gerekenler |
|---|---|---|
| [`android`](android) | Kotlin | Android Studio, JDK 17, Android 7.0 (API 24) veya üstü |
| [`ios`](ios) | Swift, SwiftUI | Xcode 27 veya üstü, iOS 16 veya üstü |
| [`react-native`](react-native) | TypeScript | Node 22.11 veya üstü, React Native 0.87 |
| [`flutter`](flutter) | Dart | Flutter 3.44 veya üstü |

Dördünün de ekranı aynı: PinVault'u başlatır, pinlediğiniz bir adrese istek gönderir, sunucuda daha yeni
liste var mı diye sorar ve kasanızdan bir dosya okur.

![Android, iOS, React Native ve Flutter örnekleri yan yana](screenshot.png)

## Başlamadan önce

Bir PinVault Cloud sunucunuz olmalı ([üye olun](https://pinvaultcloud.com/signup)). Panelinizde:

1. **Korunan adresler**'i açın ve uygulamanızın bağlandığı adresi pinleyin.
2. Kasa dosyasını denemek isterseniz **Kasa** sayfasından, herkese açık ve şifresiz bir dosya yükleyin.
3. **Sunucu ayarları**'nda **Kurulum sihirbazı**'nı, sonra **4 · Kod** adımını açın. **Uygulama dosyası** altında, varsa kasa
   dosyanızı işaretleyin ve **Dosyayı üret ve indir**'e basın.

Elinizde artık `pinvault_security.json` var. Bu dosya uygulamaya sunucunuzun yerini ve hangi anahtarlara
güveneceğini söyler. İçinde açık anahtarlar bulunur, gizli bilgi yoktur. Yine de sizin sunucunuza ve
uygulamanıza özeldir, bu yüzden depo onu yok sayar.

## Android

1. `android/app/src/main/assets/` klasörünü açın ve `pinvault_security.json` dosyasını içine koyun.
2. [`SampleConfig.kt`](android/app/src/main/java/com/pinvaultcloud/sample/SampleConfig.kt) içindeki
   `REQUEST_URL` değerine pinlediğiniz adresi yazın.
3. `android` klasörünü Android Studio'da açıp çalıştırın, ya da:

```bash
cd android
./gradlew installDebug
```

## iOS

1. `pinvault_security.json` dosyasını `ios/PinVaultSample/` içine koyun. Xcode dosyayı uygulamaya kendisi ekler.
2. [`SampleConfig.swift`](ios/PinVaultSample/SampleConfig.swift) içindeki `requestURL` değerine pinlediğiniz
   adresi yazın.
3. [`Info.plist`](ios/Info.plist) içindeki `YOUR-SERVER.pinvaultcloud.com` yerine, güvenlik dosyasındaki
   `url` değerinin sunucu adını yazın.
4. `ios/PinVaultSample.xcodeproj` dosyasını açın, Signing & Capabilities altında takımınızı seçip çalıştırın.

## React Native

1. `pinvault_security.json` dosyasını hem `react-native/android/app/src/main/assets/` (klasörü siz açın) hem de
   `react-native/ios/PinVaultSample/` içine koyun. Dosya yerinde değilse iOS derlemesi durur.
2. [`SampleConfig.ts`](react-native/SampleConfig.ts) içine güvenlik dosyasındaki `id` ve `url` değerlerini
   kopyalayın, `requestUrl` değerini yazın.
3. iOS için [`Info.plist`](react-native/ios/PinVaultSample/Info.plist) içindeki
   `YOUR-SERVER.pinvaultcloud.com` değerini de değiştirin.

```bash
cd react-native
npm install
npm run android
```

iOS için:

```bash
cd react-native/ios && pod install && cd .. && npm run ios
```

## Flutter

1. `pinvault_security.json` dosyasını hem `flutter/android/app/src/main/assets/` (klasörü siz açın) hem de
   `flutter/ios/Runner/` içine koyun. Dosya yerinde değilse iOS derlemesi durur.
2. [`sample_config.dart`](flutter/lib/sample_config.dart) içine güvenlik dosyasındaki `id` ve `url`
   değerlerini kopyalayın, `requestUrl` değerini yazın.
3. iOS için [`Info.plist`](flutter/ios/Runner/Info.plist) içindeki `YOUR-SERVER.pinvaultcloud.com` değerini
   de değiştirin.

```bash
cd flutter
flutter run
```

## Reddedilen bir isteği görün

Panelde adresinizin pinlerini başka bir anahtarla değiştirin. Uygulamada **Check for updates**, sonra
**Send a pinned request** düğmesine basın. Sunucunun anahtarı artık listede olmadığı için istek reddedilir.
Doğru pini geri koyup güncellemeleri yeniden denetleyin: aynı uygulama bağlanır.

## Kendi uygulamanızda kullanın

Üç şey gerekir: kütüphane ([nasıl eklenir](GUIDE.md#install), İngilizce), panelinizden indirdiğiniz güvenlik dosyası
ve PinVault'u başlatan birkaç satır kod.

### Güvenlik dosyası

`pinvault_security.json` şöyle görünür. Anahtarlar burada kısaltıldı: her zaman panelinizin ürettiği dosyayı,
değiştirmeden kullanın.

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

| Alan | Ne söyler |
|---|---|
| `id`, `url` | PinVault sunucunuz; uygulama pin listesini buradan alır |
| `bootstrapPins` | O sunucunun anahtarları: kullanılan ve yedeği. Uygulama listeyi başka bir sunucudan almaz |
| `signaturePublicKeys` | Pin listenizi kimin imzaladığı. Başkasının imzaladığı liste reddedilir |
| `recoveryPublicKeys` | Kaybolan imza anahtarını uygulama güncellemesi olmadan değiştirmenizi sağlar |
| `serverScope` | Uygulamanın hangi listeyi kabul ettiği, `id` ile aynı |

Pinlediğiniz adresler dosyada yazmaz. Uygulama onları sunucunuzdan indirir, bu yüzden yeni sürüm yayınlamadan
değiştirebilirsiniz. Sizin dosyanızda başka alanlar da olabilir, örneğin kasa dosyaları ya da cihaz denetimleri için.

### Başlatma kodu

Uygulama açılırken bir kez çalıştırın ve ilk istekten önce sonucu bekleyin. `showError` sizin yazacağınız işlevdir:
başlatma başarısız olursa hiçbir istek göndermeyin.

**Android**, `Application` sınıfınızın `onCreate` işlevinde:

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

**React Native**, `id` ve `url` dosyadakiyle aynı olmalı:

```ts
import PinVault from '@pinvaultcloud/react-native-pinvault';

const result = await PinVault.start({
  configApis: [{ id: 'default-tls', url: 'https://YOUR-SERVER.pinvaultcloud.com:7101/' }],
  updateIntervalHours: 4,
});
if (result.type === 'ready') await PinVault.schedulePeriodicUpdates();
else showError(result.reason);
```

**Flutter**, `id` ve `url` dosyadakiyle aynı olmalı:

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

Sonra isteklerinizi [PinVault üzerinden](GUIDE.md#pinned-requests) gönderin. [GUIDE.md](GUIDE.md) (İngilizce) kasa
dosyalarını, istemci sertifikalarını (mTLS) ve cihaz denetimlerini de anlatır. [`backend`](backend) klasöründe, kendi
API'nizin yapacağı denetimin Node.js örneği var.

## Kodlama ajanınıza yaptırın

Her PinVault Cloud sunucusu MCP konuşur. Claude Code ya da MCP kullanan başka bir ajan, kütüphaneyi uygulamanıza
eklerken gerekeni sunucunuzdan okuyabilir: pinli adresleriniz, sertifikaların bitiş tarihleri, `pinvault_security.json`
ve platformunuzun başlangıç kodu. Pinlerinizi ve ayarlarınızı değiştiremez.

1. [pinvaultcloud.com](https://pinvaultcloud.com) adresinde sağ üstteki hesap menüsünden **Güvenlik** sayfasını açın. **Kodlama ajanları için MCP** bölümünde **MCP'yi aç** düğmesine basın. Bunu yalnızca hesabın sahibi yapabilir.
2. Sayfa artık sunucunuzun MCP adresini ve Claude Code komutunu gösterir. Komutu bilgisayarınızda çalıştırın:

   ```bash
   claude mcp add --transport http pinvault https://panel.<sunucunuz>.pinvaultcloud.com/mcp
   ```

3. Claude Code'da `/mcp` yazın, **pinvault**'u seçip giriş yapın. Tarayıcınızda PinVault Cloud açılır ve ajanın sunucunuzu okumasına izin verip vermediğinizi sorar.
4. Ne istediğinizi yazın, örneğin: "Bu uygulamaya PinVault'u ekle. pinvault MCP sunucusunu kullan."

Diğer ajanlar da aynı adresi kullanır. Bir ajanın erişimini aynı sayfadan bitirebilirsiniz. Hangi ajanın neyi ne
zaman okuduğunu panelinizin **Denetim kaydı** sayfası gösterir.

## Lisans

Bu depodaki kod ve metinler [MIT lisansı](LICENSE) altındadır. Örneklerin indirdiği PinVault kütüphanesi
ayrı bir üründür, [PinVault Cloud SDK lisansı](SDK-LICENSE.md) altındadır.

Sorularınız için hesabınızdaki Destek sayfasından yazın. Sorun bir örnekle ilgiliyse buradan kayıt da
açabilirsiniz. Kayda hiçbir zaman jeton, özel anahtar ya da güvenlik dosyanızı koymayın.
