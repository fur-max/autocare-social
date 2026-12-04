# Mimari

## 1. Sistem mimarisi

```mermaid
flowchart LR
  subgraph Mobile["Flutter uygulaması (Android / iOS)"]
    UI[Ekranlar + tasarım sistemi] --> ST[Riverpod durum yönetimi]
    ST --> REPO[Depolar]
    REPO --> API[ApiClient · Dio\nyeniden deneme · önbellek · hata eşleme]
    ST --> AUTH[AuthController\nFirebase Auth REST]
    AUTH --> SEC[(Keystore / Keychain\noturum)]
    API --> CACHE[(Dosya önbelleği\nçevrimdışı)]
  end

  AUTH -- "e-posta/şifre, token yenileme" --> FA[Firebase Authentication]
  API -- "HTTPS + Bearer ID token" --> EX

  subgraph Backend["Node.js · Express · TypeScript"]
    EX[Middleware: helmet · CORS · rate limit · istek kimliği · loglama] --> AU[authenticate\nverifyIdToken checkRevoked]
    AU --> VAL[zod doğrulama\n.strict gövdeler]
    VAL --> MOD[Modüller: users · vehicles · maintenance · posts · notifications · admin · dashboard]
    MOD --> DOM[Alan katmanı: reminders.ts · matching.ts · text.ts · pii.ts]
    MOD --> STORE[DocumentStore arayüzü]
    MOD --> PUSH[PushSender]
    MOD --> FILES[FileStorage]
    JOB[Hatırlatma işi\nperiyodik] --> MOD
  end

  STORE --> FS[(Cloud Firestore)]
  PUSH --> FCM[Firebase Cloud Messaging]
  FILES --> GCS[(Firebase Storage)]
  AU --> FA
```

**Temel karar:** Mobil istemci Firestore'a doğrudan erişmez. Tüm okuma/yazmalar REST API üzerinden geçer; Firestore kuralları tüm istemci erişimini reddeder (`allow read, write: if false`). Gerekçe: sahiplik, rol, doğrulama ve sayaç bütünlüğü tek yerde (sunucuda) uygulanır; istemci arayüzünü değiştirmek yetki kazandırmaz.

## 2. Katmanlar ve kararlar

| Karar | Gerekçe |
|---|---|
| **Express + TypeScript (strict)** | Tez mimarisi; tip güvenliği; geniş ekosistem |
| **zod + zod-to-openapi** | Doğrulama ve OpenAPI belgesi tek kaynaktan; `.strict()` ile toplu atama (mass assignment, ör. `role`) engellenir |
| **DocumentStore soyutlaması** | Aynı iş kodu Firestore (emülatör/üretim) ve bellek içi depo ile çalışır → hızlı entegrasyon testleri + gerçek emülatör testleri |
| **ISO-8601 metin zaman damgaları** | İki uygulamada aynı sıralama; JSON dostu; sözlük sırası = zaman sırası |
| **Hesaplanan (önbelleklenmeyen) hatırlatmalar** | Kayıt silme/aralık değiştirme anında yansır; tutarsız önbellek riski yok |
| **Deterministik bildirim kimliği (SHA-256(userId+dedupeKey))** | `create` çakışması = tekrar; yarış koşulunda bile çift bildirim olmaz |
| **Firebase Auth REST (mobil)** | Yerel Firebase SDK kurulumu olmadan aynı servis/emülatör; daha az yerel bağımlılık, daha hızlı derleme |
| **Riverpod (kod üretimsiz)** | Derleme adımı yok, test edilebilir sağlayıcı geçersiz kılma; `autoDispose` ile bellek sızıntısı riski azalır |
| **GoRouter StatefulShellRoute** | Her sekmenin navigasyon geçmişi korunur; yönlendirme kuralları (oturum, onboarding, profil) tek yerde |
| **Elle yazılmış değişmez modeller** | `freezed/json_serializable` kod üretimi olmadan JSON dönüşümü; daha az araç bağımlılığı |
| **Tasarım token'ları + ThemeExtension** | Renk/boşluk/yarıçap/animasyon değerleri merkezi; ekranlarda sabit renk kodu yok |

## 3. Mobil navigasyon

```mermaid
flowchart TD
  S[Splash] -->|oturum yok, ilk açılış| O[Onboarding]
  S -->|oturum yok| L[Giriş]
  O --> L
  L --> R[Kayıt] --> V[E-posta doğrulama]
  L --> F[Şifremi unuttum]
  S -->|profil eksik| P[Profil tamamla]
  S -->|oturum var| H

  subgraph Tabs["Alt navigasyon (her sekme kendi yığınını korur)"]
    H[Ana Sayfa]
    G[Garajım] --> GD[Araç detayı] --> MH[Bakım geçmişi]
    GD --> RM[Bakım takvimi]
    C[Topluluk] --> PD[Gönderi detayı] --> SIM[Benzer sorunlar]
    N[Bildirimler]
    PR[Profil] --> PE[Profil düzenle]
    PR --> SET[Ayarlar] --> NP[Bildirim tercihleri]
    SET --> PV[Gizlilik]
    SET --> PW[Şifre]
    SET --> DEL[Hesap silme]
    SET --> HLP[Yardım / Hakkında]
  end

  H -.-> WIZ[Araç ekleme sihirbazı]
  H -.-> MF[Bakım formu]
  H -.-> CMP[Sorun paylaş]
  MH -.-> MD[Bakım detayı] -.-> MF
  PR -.-> MOD[Moderasyon paneli · yalnızca moderatör/yönetici]
```

## 4. Klasör yapısı

```text
backend/src
  config/        env doğrulama + üretim güvenlik kilidi, AppContext, Firebase başlatma
  middleware/    authenticate, requireRole, requireCommunityWriter, validate, hata işleyici
  modules/       users, vehicles(+catalog), maintenance(+plans, reminders), posts(+similar), notifications, admin, dashboard
  services/      identity, push, storage, mileage, reminders, reminder-job, notifications, account-deletion, demo-seed
  domain/        reminders.ts, matching.ts, text.ts, pii.ts, symptoms.ts, catalog.ts, evaluation.ts (saf fonksiyonlar)
  store/         DocumentStore arayüzü, FirestoreStore, MemoryStore
  tests/         unit/, integration/ (bellek içi), emulator/ (Firebase emülatörleri)
mobile/lib
  app/           router, kabuk (alt navigasyon), sağlayıcılar, tercihler
  core/          config, theme (token'lar), networking, errors, security, localization (ARB), widgets, utils
  features/      authentication, onboarding, dashboard, garage, maintenance, reminders, community,
                 issue_matching, notifications, profile, settings, moderation
```
