# Pazarbaşılar Mobil — Zeytinyağı Üretim Yönetim Sistemi (Flutter)

> Bu, **Pazarbaşılar Backend** API'sini tüketen Flutter mobil istemcisidir. Aynı veriye masaüstü WPF uygulamasıyla birlikte erişir; sahadaki personelin (depo, üretim, yöneticiler) telefonundan barkod tarama, parti kayıt ve takip, ödeme ve raporlama yapmasını sağlar.

---

## İçindekiler

1. [Proje Hakkında](#1-proje-hakkında)
2. [Teknoloji Yığını](#2-teknoloji-yığını)
3. [Sistem Gereksinimleri](#3-sistem-gereksinimleri)
4. [Kurulum](#4-kurulum)
5. [API URL Yapılandırması](#5-api-url-yapılandırması)
6. [Çalıştırma](#6-çalıştırma)
7. [Uygulama Özellikleri](#7-uygulama-özellikleri)
8. [Mimari](#8-mimari)
9. [Build ve Release](#9-build-ve-release)
10. [Sorun Giderme](#10-sorun-giderme)
11. [English Summary](#english-summary)

---

## 1. Proje Hakkında

**Pazarbaşılar Mobil**, zeytin işleme tesisi personelinin günlük operasyonları telefon üzerinden yönetmesini sağlayan **Flutter 3** tabanlı bir uygulamadır.

### Kullanım senaryoları

| Rol | Tipik aksiyon |
|---|---|
| **Depo personeli** | Müşteri kaydı + yeni teslimat + barkod yazdırma |
| **Üretim personeli** | Bekleyen partileri görme + üretime alma + üretim tamamlama |
| **Yönetici / Admin** | Tüm raporlar + ödeme oluşturma + müşteri bazlı analiz |

### Backend bağlantısı

Mobil uygulama, aynı repodaki Backend'e (`../Pazarbasilar`) HTTP REST üzerinden bağlanır.

- **Geliştirme:** Android emülatörü → `http://10.0.2.2:5000`
- **Üretim:** Şirket sunucusu → `https://api.pazarbasilar.com` (örnek)

API URL **uygulama içinde** değiştirilebilir (Ayarlar → API URL).

---

## 2. Teknoloji Yığını

| Paket | Sürüm | Amaç |
|---|---|---|
| **Flutter SDK** | ^3.10.8 | Framework |
| **Dart** | ^3.10.8 | Dil |
| `provider` | ^6.1.1 | State management |
| `dio` | ^5.4.0 | HTTP client + interceptors |
| `go_router` | ^13.0.0 | Declarative routing |
| `flutter_secure_storage` | ^9.0.0 | JWT/refresh token storage (Android KeyStore / iOS Keychain) |
| `mobile_scanner` | ^4.0.0 | Barkod tarama (kamera) |
| `intl` | ^0.20.2 | Tarih/sayı formatlama (`tr_TR` locale) |
| `flutter_localizations` | sdk | Material widget Türkçe çevirisi (date picker vb.) |
| `flutter_spinkit` | ^5.2.0 | Loading indicator'lar |
| `path_provider` | ^2.1.4 | PDF/Excel indirme için geçici dosya konumu |
| `share_plus` | ^10.1.2 | Native share sheet (rapor paylaşımı) |
| `cupertino_icons` | ^1.0.8 | iOS-stili ikonlar |

---

## 3. Sistem Gereksinimleri

| Bileşen | Sürüm / Şart |
|---|---|
| **Flutter SDK** | 3.10.8 veya üzeri (Dart 3.x) |
| **Android Studio** | Hedgehog (2023.1) veya üzeri (Android build) |
| **Android SDK** | API 34 (compileSdk), API 21 minSdk |
| **Xcode** | 15+ (iOS build için, sadece macOS) |
| **VS Code** veya **Android Studio** | IDE — Flutter + Dart extension |
| **Java** | JDK 17 (Android Gradle Plugin 8.x için) |

Test cihazı:
- **Android emülatör** (önerilir): Pixel 6/7, API 34
- **iOS simulator** (sadece macOS)
- **Fiziksel cihaz** (USB debug açık)

---

## 4. Kurulum

### 4.1 Flutter SDK kur

#### Windows
```powershell
# 1. https://docs.flutter.dev/get-started/install/windows adresinden zip indir
# 2. C:\flutter olarak çıkar
# 3. PATH'e ekle: C:\flutter\bin
flutter --version
```

#### macOS
```bash
brew install --cask flutter
flutter --version
```

### 4.2 Doctor kontrolü

```powershell
flutter doctor
```

Beklenen çıktı:
```
[✓] Flutter (Channel stable, 3.x)
[✓] Android toolchain
[✓] Android Studio
[✓] VS Code (opsiyonel)
[✓] Connected device
```

Hata varsa `flutter doctor --android-licenses` ile lisansları kabul et.

### 4.3 Projeyi al

```powershell
cd pazar\pazarbasilar_mobil
flutter pub get
```

### 4.4 Android emülator hazırla

```powershell
# Mevcut emülatörleri listele
flutter emulators

# Yeni emülator yarat (yoksa) — Android Studio Device Manager kullan
# veya:
flutter emulators --create --name pixel_7

# Çalıştır
flutter emulators --launch pixel_7
```

---

## 5. API URL Yapılandırması

`lib/core/constants/api_constants.dart`'ta tanımlı default URL'ler:

| Hedef | URL |
|---|---|
| **Android emülator** | `http://10.0.2.2:5000` (host loopback gateway) |
| **iOS simulator** | `http://127.0.0.1:5000` |
| **Fiziksel cihaz** | `http://192.168.1.X:5000` (bilgisayarın LAN IP'si) + Windows Firewall'da 5000 portu açık |

Default değer **Android emülator** için ayarlı. Uygulama içinde değiştirmek için:
1. Login ekranında **"API URL"** (varsa) butonuna basılır.
2. Veya kod içinde: `AuthProvider.setApiUrl("http://...")` → `flutter_secure_storage`'a kalıcı kaydedilir.

### 5.1 Backend ayağa kalkmış mı?

Mobil çalıştırmadan önce backend (Docker compose veya WPF self-host) ayakta olmalı. Hızlı test:

```powershell
# Windows host'tan
curl http://localhost:5000/health/live
# Beklenen: 200 OK
```

---

## 6. Çalıştırma

### 6.1 Debug modda çalıştır

```powershell
# pazarbasilar_mobil/ dizininde
flutter run
```

Eğer birden fazla cihaz/emülator varsa:
```powershell
flutter devices
flutter run -d emulator-5554
```

### 6.2 Hot reload

`r` → hot reload, `R` → hot restart, `q` → çık.

### 6.3 Release modda

```powershell
flutter run --release
```

---

## 7. Uygulama Özellikleri

### 7.1 Login

- Kullanıcı adı + şifre
- Backend'den JWT access (15dk) + refresh (7gün) token alır
- Token'lar `flutter_secure_storage`'da saklanır (Android KeyStore)
- "Beni hatırla" — otomatik token validation/refresh

### 7.2 Dashboard (Ana sayfa)

- Toplam müşteri / bekleyen / üretimde / teslime hazır parti sayıları
- Günlük + aylık zeytin/yağ toplamları
- Bekleyen partiler önizlemesi
- Hızlı eylem kartları:
  - **Barkod Tara**
  - **Yeni Teslimat**
  - **Verim Analizi**
  - **Ödeme Özeti**

### 7.3 Müşteri yönetimi

| Ekran | Özellikler |
|---|---|
| **Müşteri Listesi** | Arama, sayfalama, kart görünüm |
| **Müşteri Detay** | TC + telefon + adres, toplam istatistikler, parti geçmişi |
| **Detaylı Rapor** | Tarih aralıklı: toplam parti / zeytin / yağ / verim / ödeme |
| **Yeni Müşteri** | T.C. checksum doğrulama, telefon + adres |

### 7.4 Parti yönetimi (Olive Batches)

| Ekran | Özellikler |
|---|---|
| **Parti Listesi** | Status filtre çipleri (Bekliyor / Üretimde / Tamamlandı / Teslim Edildi), search, **server-side pagination** (sonsuz kaydırma), refresh |
| **Parti Detay** | Müşteri bilgisi, ağırlık, durum geçmişi, barkod görüntü, **PDF kabul fişi indir** |
| **Yeni Teslimat** | Müşteri arama (autocomplete), ağırlık, notlar |
| **Status değiştirme** | Bekliyor → Üretimde → Tamamlandı → Teslim Edildi (rol bazlı) |

### 7.5 Üretim yönetimi

| Ekran | Özellikler |
|---|---|
| **Üretim Listesi** | Tarih aralığı + status filtre |
| **Üretim Detay** | Birleştirilmiş partiler, toplam zeytin/yağ, verim % |
| **Yeni Üretim** | Birden fazla parti seçimi (toplam ≥ 1000 kg) |
| **Üretim Tamamla** | Üretilen yağ litresi + parti başı dağılım |

### 7.6 Ödeme

- **Sadece Admin rolü** ödeme oluşturabilir
- Diğer rollerin görünümünde "Ödeme Yap" butonu gizlenir
- İki tip: **Nakit** (kg başına TL) veya **Yağ Payı** (max %10 tesis payı)
- Canlı tutar/dağılım hesabı

### 7.7 Barkod tarama

- Kamera izni alındıktan sonra `mobile_scanner` ile QR/Code128/EAN destek
- Barkod tarandığında parti detayı otomatik açılır
- Manuel parti numarası girişi de mevcut

### 7.8 Raporlar

| Rapor | Erişim | İndirme |
|---|---|---|
| **Verim Analizi** | Dashboard → Verim Analizi | Aylık PDF |
| **Müşteri Raporu** | Müşteri detayı → Detaylı Rapor | — |
| **Ödeme Özeti** | Dashboard → Ödeme Özeti | Günlük Excel |

Dışa aktarmada native **share sheet** açılır → Drive / WhatsApp / Mail vb.

### 7.9 Oturum yönetimi

- **Concurrent 401 handling:** N istek aynı anda 401 alırsa sadece ilk istek refresh tetikler, diğerleri sonucu bekler (Completer queue)
- **Logout-all** — Tüm cihazlardan çıkış (backend bulk revoke)
- **Şifre değiştir**

---

## 8. Mimari

### 8.1 Klasör yapısı

```
pazarbasilar_mobil/
├── lib/
│   ├── main.dart                  Entry: WidgetsFlutterBinding + initializeDateFormatting
│   ├── app.dart                   MaterialApp.router + LocalizationsDelegates
│   ├── core/
│   │   ├── constants/             ApiConstants, app constants
│   │   ├── router/                go_router yapılandırması + role guard
│   │   └── theme/                 Light/Dark tema
│   ├── data/
│   │   ├── models/                Backend DTO ayna sınıfları
│   │   └── services/              ApiService (Dio) + her endpoint için ayrı service
│   ├── providers/                 ChangeNotifier-tabanlı state
│   ├── screens/                   Her özellik için klasör (batches, customers, …)
│   └── widgets/                   Yeniden kullanılabilir UI bileşenleri
├── android/                       Android konfigürasyonu
├── ios/                           iOS konfigürasyonu (macOS gerek)
├── test/                          Unit/widget testleri (TODO)
├── pubspec.yaml                   Paket listesi
└── README.md                      (bu dosya)
```

### 8.2 State management — Provider

```dart
MultiProvider(
  providers: [
    Provider<ApiService>(...),
    ChangeNotifierProxyProvider<ApiService, AuthProvider>(...),
    ChangeNotifierProxyProvider<ApiService, CustomerProvider>(...),
    ChangeNotifierProxyProvider<ApiService, BatchProvider>(...),
    ChangeNotifierProxyProvider<ApiService, ProductionProvider>(...),
    ChangeNotifierProxyProvider<ApiService, PaymentProvider>(...),
  ],
  child: const App(),
)
```

ApiService (Dio + interceptor) **singleton**, her provider onu DI ile alır.

### 8.3 Routing — go_router

```dart
GoRouter(
  initialLocation: '/login',
  refreshListenable: authProvider,  // Auth durumu değiştiğinde rerefresh
  redirect: (context, state) {
    // Login redirect + role guard
  },
  routes: [
    GoRoute(path: '/login', ...),
    GoRoute(path: '/dashboard', ...),
    GoRoute(path: '/customers', routes: [GoRoute(path: ':id', ...)]),
    GoRoute(path: '/batches', routes: [GoRoute(path: ':id', ...), GoRoute(path: 'create', ...)]),
    GoRoute(path: '/reports/yield-analysis', ...),
    GoRoute(path: '/reports/customer/:id', ...),
    GoRoute(path: '/reports/payment-summary', ...),
    GoRoute(path: '/scanner', ...),
    // …
  ],
)
```

### 8.4 HTTP istemci — Dio + AuthInterceptor

```dart
class _AuthInterceptor extends Interceptor {
  Completer<bool>? _refreshCompleter;  // Concurrent 401 queue

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401 && !err.requestOptions.path.contains('/refresh')) {
      bool refreshSucceeded;
      if (_refreshCompleter == null) {
        // İlk 401 sahibi: refresh tetikle
        _refreshCompleter = Completer<bool>();
        try {
          refreshSucceeded = await _apiService.refreshAccessToken();
          _refreshCompleter!.complete(refreshSucceeded);
        } finally {
          _refreshCompleter = null;
        }
      } else {
        // Sonrakiler: kuyrukta bekle
        refreshSucceeded = await _refreshCompleter!.future;
      }
      if (refreshSucceeded) {
        // İsteği yeni token ile retry et
        ...
      }
    }
    handler.next(err);
  }
}
```

### 8.5 Backend ↔ Mobil DTO eşleşmesi

Mobil model sınıfları (`lib/data/models/*.dart`) backend DTO'larının (`Pazarbasilar.Core.DTOs.*`) birebir aynasıdır. JSON deserialization hem PascalCase (`Username`) hem camelCase (`username`) anahtarlarını kabul eder.

---

## 9. Build ve Release

### 9.1 Android APK

```powershell
flutter build apk --release
# Çıktı: build/app/outputs/flutter-apk/app-release.apk
```

### 9.2 Android App Bundle (Google Play)

```powershell
flutter build appbundle --release
```

### 9.3 iOS (macOS gerekir)

```bash
flutter build ipa --release
```

### 9.4 İmzalama

`android/app/build.gradle`'da `signingConfigs.release` ile keystore yapılandır. Keystore üretmek için:

```powershell
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

---

## 10. Sorun Giderme

| Problem | Çözüm |
|---|---|
| `Connection refused 10.0.2.2:5000` | Backend ayakta değil; `docker compose ps` veya `dotnet run` |
| Login 401 user_not_found | Backend admin'i seed etmemiş; backend container'ı volume ile reset et |
| `MissingPluginException` mobile_scanner | `flutter clean && flutter pub get` |
| Date picker 'tr_TR' patlıyor | `flutter_localizations` register edilmemiş — `lib/app.dart` kontrolü |
| Token sürekli yenileniyor | Saat senkronize değil; emülator saatini kontrol et (`adb shell date`) |
| Build `intl 0.19/0.20 conflict` | `pubspec.yaml`'da `intl: ^0.20.2`, sonra `flutter pub get` |
| Fiziksel cihazdan bağlanamıyor | LAN IP + Windows Firewall TCP 5000 inbound rule |

---

## English Summary

**Pazarbaşılar Mobile — Olive Oil Production Management System (Flutter)**

A Flutter 3 mobile client for the Pazarbaşılar olive oil production management system. Field workers (depot, production, admin) use the app on Android/iOS to scan barcodes, register batches, record payments, and view reports — all consuming the same backend API as the WPF desktop client.

### Quick start

```bash
# 1. Install Flutter SDK 3.10.8+
flutter --version

# 2. Get dependencies
flutter pub get

# 3. Ensure backend is running (../Pazarbasilar)
# Default URL: http://10.0.2.2:5000 (Android emulator host loopback)

# 4. Run
flutter run
```

### Default credentials (development)

- Username: `admin`
- Password: `123456`

### Tech stack

Flutter 3 · Dart 3 · `provider` · `dio` · `go_router` · `flutter_secure_storage` · `mobile_scanner` · `intl` 0.20 · `flutter_localizations` (tr_TR) · `path_provider` · `share_plus`

### Key features

- JWT login with concurrent-safe token refresh queue
- Role-based UI (payment buttons hidden for non-Admin)
- Server-side paginated batch list with infinite scroll
- Barcode scanning (Code128 / QR)
- Yield analysis · Customer report · Payment summary
- PDF / Excel report download with native share sheet
- Turkish localization (date pickers, currency)

### API URL configuration

Default base URL in `lib/core/constants/api_constants.dart`:

- Android emulator: `http://10.0.2.2:5000`
- iOS simulator: `http://127.0.0.1:5000`
- Physical device: `http://<your-LAN-IP>:5000` (allow TCP 5000 in your firewall)

Can be changed at runtime via `AuthProvider.setApiUrl(...)` (persisted in `flutter_secure_storage`).

### Build

```bash
flutter build apk --release        # Android APK
flutter build appbundle --release  # Google Play bundle
flutter build ipa --release        # iOS (macOS only)
```

### Folder layout

```
lib/
├── main.dart              Entry, intl init
├── app.dart               MaterialApp.router + tr_TR locale
├── core/                  constants, router (go_router), theme
├── data/                  models (DTO mirrors), services (Dio)
├── providers/             ChangeNotifier state (Auth, Customer, Batch, Production, Payment)
├── screens/               One folder per feature (auth, home, customers, batches, …)
└── widgets/               Reusable UI components
```

### Backend dependency

Requires the **Pazarbaşılar Backend** (see `../Pazarbasilar/README.md`) to be running. The mobile app does not include any business logic — it is a thin client over the REST API.

### License

This is a graduation project. See repository for licensing details.
