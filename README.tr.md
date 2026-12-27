<p align="center">
  <a href="https://pinvaultcloud.com"><img src=".github/assets/banner-tr.png" alt="PinVault Cloud: mağaza onayı beklemeden sertifika pinleme"></a>
</p>

# PinVault Cloud örnekleri

[![Android](https://img.shields.io/maven-central/v/com.pinvaultcloud/pinvault?label=Android&logo=android&logoColor=white&color=0a6372)](https://central.sonatype.com/artifact/com.pinvaultcloud/pinvault)
[![iOS](https://img.shields.io/github/v/tag/pinvaultcloud/PinVault?label=iOS&logo=swift&logoColor=white&color=0a6372)](https://github.com/pinvaultcloud/PinVault/releases)
[![React Native](https://img.shields.io/npm/v/@pinvaultcloud/react-native-pinvault?label=React%20Native&logo=react&logoColor=white&color=0a6372)](https://www.npmjs.com/package/@pinvaultcloud/react-native-pinvault)
[![Flutter](https://img.shields.io/pub/v/pinvault_cloud?label=Flutter&logo=flutter&logoColor=white&color=0a6372)](https://pub.dev/packages/pinvault_cloud)

[Site](https://pinvaultcloud.com) · [Hızlı başlangıç](#hızlı-başlangıç) · [Desteklenen sürümler](#desteklenen-sürümler) · [Örnekler](#örnekler) · [Rehber (İngilizce)](GUIDE.md) · [Sürümler](https://github.com/pinvaultcloud/PinVault/releases) · [English](README.md)

[PinVault Cloud](https://pinvaultcloud.com), mobil uygulamanızın sertifika pinlerini size ait bir sunucuda tutar. Uygulamanız yalnızca
listeye yazdığınız sunucu anahtarlarını kabul eder. Sertifika değiştiğinde yeni uygulama sürümü çıkarmak yerine listeyi
panelinizden güncellersiniz.

Bu depoda her platform için çalışan bir uygulama ve kütüphanenin, her platforma ayrı sayfası olan [rehberi](GUIDE.md) var.

## Nasıl çalışır

![Panelde bir pini değiştirirsiniz, PinVault sunucunuz yeni listeyi imzalar, uygulamanız imzayı denetler ve API'nizi yalnızca anahtarı listedeyse kabul eder](.github/assets/how-it-works-tr.png)

Uygulamanızın istekleri doğrudan kendi API'nize gider. PinVault Cloud yalnızca anahtar listesini ulaştırır, trafiğiniz
onun üzerinden geçmez. Süresi dolmuş, yeniden gönderilmiş ya da değiştirilmiş bir liste reddedilir. Geçerli bir liste
yoksa uygulama hiçbir istek göndermez.

## Desteklenen sürümler

Kütüphanenin kendi uygulamanızda istedikleri:

| Platform | Telefon | Projeniz |
|---|---|---|
| Android | Android 7.0 (API 24) veya üstü | Kotlin 1.9 veya üstü, `compileSdk` 35 veya üstü, JDK 17 |
| iOS | iOS 15 veya üstü | Xcode 27 veya üstü; daha eskisi denenmedi |
| React Native | Android 7.0 (API 24), iOS 15.1 veya üstü | React Native 0.81 veya üstü, New Architecture, Hermes |
| Flutter | Android 7.0 (API 24), iOS 15 veya üstü | Flutter 3.44 veya üstü |

[Örnekler](#örnekler) daha yeni araçlarla hazırlandı; bu yüzden bazıları daha yenisini ister.

## Örnekler

![Android, iOS, React Native ve Flutter örnekleri](.github/assets/samples.png)

| Örnek | Dil | Örneği çalıştırmak için |
|---|---|---|
| [Android](android) | Kotlin | Android Studio, JDK 17, Android 7.0 (API 24) veya üstü |
| [iOS](ios) | Swift, SwiftUI | Xcode 27 veya üstü, iOS 16 veya üstü |
| [React Native](react-native) | TypeScript | Node 22.11 veya üstü, React Native 0.87 |
| [Flutter](flutter) | Dart | Flutter 3.44 veya üstü |
| [Backend](backend) | JavaScript | Node.js 20 veya üstü, ek paket gerekmez |

Dört uygulamanın da ekranı aynı: PinVault'u başlatır, pinlediğiniz bir adrese istek gönderir, sunucuda daha yeni liste var
mı diye sorar ve kasanızdan bir dosya okur. Backend örneği, isteğin gerçekten sizin uygulamanızdan geldiğini
denetler ve uygulamanıza gereken token'ları PinVault sunucunuzdan alır.

### Bir örneği çalıştırın

Önce [güvenlik dosyanızı](#1-güvenlik-dosyanızı-alın) indirin. Kasa dosyasını da denemek isterseniz **Kasa** sayfasından
herkese açık ve şifresiz bir dosya yükleyin, güvenlik dosyasını üretirken onu da işaretleyin.

<details>
<summary><b>Android</b></summary>

1. `android/app/src/main/assets/` klasörünü açın ve `pinvault_security.json` dosyasını içine koyun.
2. [`SampleConfig.kt`](android/app/src/main/java/com/pinvaultcloud/sample/SampleConfig.kt) içindeki
   `REQUEST_URL` değerine pinlediğiniz adresi yazın. Kasa dosyasını denemek için
   dosyanın adını da `VAULT_FILE` değerine yazın; bu değer boşken uygulama kasa bölümünü göstermez.
3. `android` klasörünü Android Studio'da açıp çalıştırın, ya da:

```bash
cd android
./gradlew installDebug
```

Bu komut bağlı bütün telefon ve emülatörlere kurar. Yalnızca birine kurmak için adını `adb devices` listesinden alın:

```bash
ANDROID_SERIAL=emulator-5554 ./gradlew installDebug
```

</details>

<details>
<summary><b>iOS</b></summary>

1. `pinvault_security.json` dosyasını `ios/PinVaultSample/` içine koyun. Xcode dosyayı uygulamaya kendisi ekler.
2. [`SampleConfig.swift`](ios/PinVaultSample/SampleConfig.swift) içindeki `requestURL` değerine pinlediğiniz
   adresi yazın. Kasa dosyasını denemek için
   dosyanın adını da `vaultFile` değerine yazın; bu değer boşken uygulama kasa bölümünü göstermez.
3. [`Info.plist`](ios/Info.plist) içindeki `YOUR-SERVER.pinvaultcloud.com` yerine, güvenlik dosyasındaki
   `url` değerinin sunucu adını yazın.
4. `ios/PinVaultSample.xcodeproj` dosyasını açın, Signing & Capabilities altında takımınızı seçip çalıştırın.

Simülatör için komut satırından da derleyebilirsiniz. Simülatörünüzün adını `xcrun simctl list devices available` gösterir:

```bash
cd ios
xcodebuild -project PinVaultSample.xcodeproj -scheme PinVaultSample -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -derivedDataPath build build
```

İmzalamayı simülatörde de açık bırakın, "Sign to Run Locally" yeter. `CODE_SIGNING_ALLOWED=NO` ile derlenen uygulamanın
Keychain'i olmaz ve PinVault başlamaz (hata -34018).

</details>

<details>
<summary><b>React Native</b></summary>

1. `pinvault_security.json` dosyasını hem `react-native/android/app/src/main/assets/` (klasörü siz açın) hem de
   `react-native/ios/PinVaultSample/` içine koyun. Dosya yerinde değilse iOS derlemesi durur.
2. [`SampleConfig.ts`](react-native/SampleConfig.ts) içine güvenlik dosyasındaki `id` ve `url` değerlerini
   kopyalayın, `requestUrl` değerini yazın. Kasa dosyasını denemek için
   dosyanın adını da `vaultFile` değerine yazın; bu değer boşken uygulama kasa bölümünü göstermez.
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

React Native, `pod install` komutunun doğrudan çağrılmasının eskidiğini yazar; komut çalışmaya devam eder.

Android derlemesi JDK 17, Android SDK 37 (build tools 37.0.0) ve NDK 27.1.12297006 ister; lisanslarını kabul ettiyseniz
son üçünü Gradle kendisi indirir. Birden çok cihaz bağlıysa ya da 8081 portunu başka bir program kullanıyorsa:

```bash
npm start -- --port 8099
npm run android -- --port 8099 --device emulator-5554
npm run ios -- --port 8099 --simulator "iPhone 18 Pro"
```

</details>

<details>
<summary><b>Flutter</b></summary>

1. `pinvault_security.json` dosyasını hem `flutter/android/app/src/main/assets/` (klasörü siz açın) hem de
   `flutter/ios/Runner/` içine koyun. Dosya yerinde değilse iOS derlemesi durur.
2. [`sample_config.dart`](flutter/lib/sample_config.dart) içine güvenlik dosyasındaki `id` ve `url`
   değerlerini kopyalayın, `requestUrl` değerini yazın. Kasa dosyasını denemek için
   dosyanın adını da `vaultFile` değerine yazın; bu değer boşken uygulama kasa bölümünü göstermez.
3. iOS için [`Info.plist`](flutter/ios/Runner/Info.plist) içindeki `YOUR-SERVER.pinvaultcloud.com` değerini
   de değiştirin. Gerçek iPhone için `flutter/ios/Runner.xcworkspace` dosyasını Xcode'da bir kez açıp Signing &
   Capabilities altında takımınızı seçin.

```bash
cd flutter
flutter run
```

Birden çok cihaz bağlıysa `flutter devices` listesinden birini seçin: `flutter run -d emulator-5554`.

</details>

## Hızlı başlangıç

### 1. Güvenlik dosyanızı alın

Bir PinVault Cloud sunucunuz olmalı ([üye olun](https://pinvaultcloud.com/signup)). Panelinizde:

1. **Korunan adresler**'i açın ve uygulamanızın bağlandığı adresi pinleyin.
2. **Uygulamaya ekle**'yi açın. **Uygulama dosyası** altında **Dosyayı üret ve indir**'e basın. Yeni bir sunucu orada önce
   çevrimdışı bir yedek anahtar ister: [nedeni](docs/android.md#security-file) (İngilizce).

Elinizde artık `pinvault_security.json` var. Bu dosya uygulamaya sunucunuzun yerini ve hangi anahtarlara güveneceğini
söyler.

<details>
<summary><b>Dosyanın içinde ne var</b></summary>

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

</details>

### 2. Kütüphaneyi ekleyin

| Platform | Ekleyin | Güvenlik dosyasının yeri |
|---|---|---|
| Android | `implementation("com.pinvaultcloud:pinvault:3.2.0")` | `app/src/main/assets/` |
| iOS | Swift paketi `https://github.com/pinvaultcloud/PinVault` | uygulama hedefi (target) |
| React Native | `npm install @pinvaultcloud/react-native-pinvault` | yukarıdaki iki yer |
| Flutter | `flutter pub add pinvault_cloud` | yukarıdaki iki yer |

iOS'ta sunucunuzun adı `Info.plist` içine de yazılır: [iOS](docs/ios.md#security-file) (İngilizce).

### 3. PinVault'u başlatın

Uygulama açılırken bir kez çalıştırın ve ilk istekten önce sonucu bekleyin. `showError` sizin yazacağınız işlevdir:
başlatma başarısız olursa hiçbir istek göndermeyin.

<details>
<summary><b>Android</b></summary>

`Application` sınıfınızın `onCreate` işlevinde:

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

`id` ve `url` dosyadakiyle aynı olmalı:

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

`id` ve `url` dosyadakiyle aynı olmalı:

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

### 4. İsteklerinizi onun üzerinden gönderin

| Platform | Çağrı |
|---|---|
| Android | `PinVault.getClient()`, bir `OkHttpClient` |
| iOS | `PinVault.shared.session().data(for: request)` |
| React Native, Flutter | `PinVault.fetch(url, …)` |

Anahtarı listenizde olmayan sunucu reddedilir. Bunu görmek için bir örneği çalıştırın ve panelde adresinizin pinlerini
başka bir anahtarla değiştirin. Uygulamada **Check for updates**, sonra **Send a pinned request** düğmesine basın. Doğru
pini geri koyup güncellemeleri yeniden denetleyin: aynı uygulama bağlanır.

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
zaman okuduğunu panelinizde **Sunucu ayarları**'nın altındaki
**Sunucu etkinliği** sayfası gösterir.

## Belgeler

Rehber İngilizcedir.

Her platformun, kurulumdan hata mesajlarına kadar kendi sayfası var:

| Sayfa | İçinde ne var |
|---|---|
| [Android](docs/android.md) | Kotlin: OkHttp, Retrofit, Ktor, Coil, Glide, Apollo, Volley |
| [iOS](docs/ios.md) | Swift: `URLSession`, Alamofire, Kingfisher |
| [React Native](docs/react-native.md) | TypeScript, Android ve iOS için: `fetch`, axios, Expo |
| [Flutter](docs/flutter.md) | Dart, Android ve iOS için: Dio, `package:http` |
| [Backend'iniz](docs/backend.md) | Token'lar nereden alınır: kasa dosyasının erişim token'ı, kayıt token'ı ve iki kişi onaylıyorsa ne değişir |

Dört platform sayfasında aynı bölümler var:

| Konu | İçinde ne var |
|---|---|
| [Pinli istekler](GUIDE.md#pinned-requests) ve [ağ kütüphaneleri](GUIDE.md#which-networking-libraries-are-pinned) | Çağrılar, kendi HTTP istemciniz ve nelerin pinli olmadığı |
| [Kasa dosyaları](GUIDE.md#vault-files) | Uygulamanızın indirdiği ayarlar ve dosyalar: herkese açık, tek telefona özel ya da ekran kilidinin arkasında |
| [İstemci sertifikaları](GUIDE.md#client-certificates-mtls) | mTLS: yalnızca kayıtlı telefonlar bağlanır |
| [Cihaz denetimleri](GUIDE.md#device-checks) | Root, emülatör, hata ayıklayıcı, yeniden paketlenmiş uygulama |
| [Kendi API'nizi koruyun](GUIDE.md#protect-your-own-api) | Backend'iniz değiştirilmiş uygulamayı reddetsin |
| [Başlamıyorsa](GUIDE.md#when-it-does-not-start) | Mesajlar ve yapılacaklar |

## Destek

- Sunucunuz ya da hesabınızla ilgili sorular: [pinvaultcloud.com/support](https://pinvaultcloud.com/support)
- Bir örnek ya da rehberle ilgili sorunlar: [kayıt açın](https://github.com/pinvaultcloud/PinVault/issues/new/choose)
- Güvenlik açığı: security@pinvaultcloud.com adresine yazın, kayıt açmayın ([güvenlik politikası](.github/SECURITY.md), İngilizce)

Kayda hiçbir zaman token, özel anahtar ya da güvenlik dosyanızı koymayın.

## Lisans

Bu depodaki kod ve metinler [MIT lisansı](LICENSE) altındadır. Örneklerin indirdiği PinVault kütüphanesi ayrı bir
üründür, [PinVault Cloud SDK lisansı](SDK-LICENSE.md) altındadır.
