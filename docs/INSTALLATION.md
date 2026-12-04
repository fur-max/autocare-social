# Kurulum

## 1. Araçlar

| Araç | Sürüm (doğrulanan) | Not |
|---|---|---|
| Node.js | 24.19 (≥ 20 yeterli) | Backend |
| JDK | Temurin 21 | `firebase-tools` ≥ 14 JDK 21 ister; Android Gradle de JDK 21 ile çalışır |
| Flutter | 3.50.1 stable (Dart 3.14) | `flutter doctor -v` ile doğrulayın |
| Android SDK | platform 35/36, build-tools 35 | `sdkmanager` ile |
| Firebase CLI | `npm i -g firebase-tools` | Emulator Suite |

Windows'ta bu projede kullanılan konumlar: Flutter `C:\src\flutter`, JDK `C:\src\jdk21`, Android SDK `%LOCALAPPDATA%\Android\Sdk`. `JAVA_HOME` ve `ANDROID_HOME` kullanıcı ortam değişkeni olarak ayarlanmıştır.

> Flutter 3.50'de `package:flutter/material.dart` kullanımdan kaldırıldı; uygulama `material_ui` ve `cupertino_ui` paketlerini kullanır.

## 2. Firebase Emulator Suite (yerel geliştirme)

```bash
firebase emulators:start --only auth,firestore --project demo-autocare
```

- `demo-` önekli proje kimliği hiçbir gerçek Firebase kaynağına bağlanmaz ve kimlik bilgisi gerektirmez.
- Emülatör arayüzü: http://127.0.0.1:4000 (e-posta doğrulama/şifre sıfırlama bağlantıları burada görünür).
- Bağlantı sorunlu ortamlarda Firestore emülatör JAR'ı `~/.cache/firebase/emulators/` altına elle indirilebilir.

## 3. Backend

```bash
cd backend
cp .env.example .env        # varsayılanlar emülatöre göre ayarlıdır
npm install
npm run seed -- --reset     # emülatöre sentetik demo verisi + Auth demo hesapları
npm run dev                 # API: http://localhost:8081/api/v1  ·  Swagger UI: /docs
```

Önemli ortam değişkenleri (`backend/.env.example`):

| Değişken | Geliştirme | Üretim |
|---|---|---|
| `NODE_ENV` | development | production |
| `FIREBASE_PROJECT_ID` | demo-autocare | gerçek proje kimliği |
| `FIRESTORE_EMULATOR_HOST`, `FIREBASE_AUTH_EMULATOR_HOST` | 127.0.0.1:8080 / :9099 | **tanımsız olmalı** |
| `DATA_STORE` | firestore (veya testlerde memory) | firestore |
| `FILE_STORAGE` | local | firebase |
| `PUSH_TRANSPORT` | log | fcm |
| `GOOGLE_APPLICATION_CREDENTIALS` | — | servis hesabı JSON yolu (repoya konmaz) |

Sunucu `NODE_ENV=production` iken emülatör, bellek içi depo, yerel dosya depolama, log push taşıyıcısı veya `demo-` proje kimliği görürse **başlamayı reddeder** (`src/config/env.ts`).

## 4. Mobil uygulama

```bash
cd mobile
flutter pub get
flutter run                               # Android emülatörü: API 10.0.2.2:8081, Auth 10.0.2.2:9099
```

Derleme zamanı yapılandırması (`--dart-define`):

| Anahtar | Varsayılan (geliştirme) | Üretim |
|---|---|---|
| `APP_ENV` | development | production |
| `API_BASE_URL` | http://10.0.2.2:8081/api/v1 | https://… (zorunlu HTTPS) |
| `AUTH_EMULATOR_HOST` | 10.0.2.2:9099 | boş |
| `FIREBASE_API_KEY` | demo-api-key | Firebase konsolundaki Web API anahtarı |

Fiziksel cihazda: `--dart-define=API_BASE_URL=http://<bilgisayar-ip>:8081/api/v1 --dart-define=AUTH_EMULATOR_HOST=<bilgisayar-ip>:9099` ve `network_security_config.xml`'e IP ekleyin (yalnızca geliştirme).

APK: `flutter build apk --release` → `mobile/build/app/outputs/flutter-apk/app-release.apk`. Not: bu APK debug anahtarıyla imzalanır (Flutter şablonu); mağaza dağıtımı için kendi keystore'unuzu `android/key.properties` ile tanımlayın.

## 5. Gerçek Firebase projesine geçiş

1. Firebase konsolunda proje oluşturun; Authentication → E-posta/Şifre sağlayıcısını açın; Firestore ve Storage'ı etkinleştirin.
2. `firebase use <proje-id>`; kuralları ve indeksleri yayınlayın: `firebase deploy --only firestore:rules,firestore:indexes,storage`.
3. Servis hesabı anahtarını güvenli bir yerde saklayın, `GOOGLE_APPLICATION_CREDENTIALS` ile gösterin (veya Cloud Run/Functions'ta workload identity kullanın).
4. Backend `.env`: emülatör değişkenlerini kaldırın, `NODE_ENV=production`, `FILE_STORAGE=firebase`, `PUSH_TRANSPORT=fcm`, `FIREBASE_STORAGE_BUCKET=<bucket>`.
5. Mobil: `--dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://api.ornek.com/api/v1 --dart-define=AUTH_EMULATOR_HOST= --dart-define=FIREBASE_API_KEY=<anahtar>`.
6. Anlık bildirim için mobil tarafa `firebase_messaging` eklenmeli ve `google-services.json` / `GoogleService-Info.plist` yapılandırılmalıdır (bkz. LIMITATIONS.md).
