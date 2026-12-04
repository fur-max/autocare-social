# Teze eklenebilecek teknik çıktılar

Diyagramlar Mermaid formatındadır (GitHub, VS Code ve mermaid.live ile görüntülenip PNG/SVG olarak dışa aktarılabilir). Sistem mimarisi ve navigasyon: [ARCHITECTURE.md](ARCHITECTURE.md) · Veri modeli: [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md) · Bakım algoritması: [MAINTENANCE_ALGORITHM.md](MAINTENANCE_ALGORITHM.md) · Eşleştirme algoritması: [MATCHING_ALGORITHM.md](MATCHING_ALGORITHM.md).

## 1. Kullanım durumu (use case) diyagramı

```mermaid
flowchart LR
  U((Araç sahibi))
  M((Moderatör))
  A((Yönetici))
  S((Zamanlanmış iş))
  subgraph System[AutoCare Social]
    UC1[Kayıt ol / giriş yap / şifre sıfırla]
    UC2[Profil yönet]
    UC3[Araç ekle / düzenle / sil]
    UC4[Kilometre güncelle]
    UC5[Bakım kaydı yönet]
    UC6[Bakım planı tanımla]
    UC7[Hatırlatmaları gör]
    UC8[Sorun paylaş]
    UC9[Benzer sorunları gör]
    UC10[Yanıtla / faydalı bul / kaydet / bildir]
    UC11[Çözüldü işaretle]
    UC12[Bildirimleri yönet]
    UC13[Hesabı sil]
    UC14[Bildirilenleri incele / içerik kaldır]
    UC15[Kullanıcı kısıtla]
    UC16[Rol değiştir]
    UC17[Hatırlatma bildirimi üret]
  end
  U --- UC1 & UC2 & UC3 & UC4 & UC5 & UC6 & UC7 & UC8 & UC9 & UC10 & UC11 & UC12 & UC13
  M --- UC14 & UC15
  A --- UC14 & UC15 & UC16
  S --- UC17
  UC8 -. include .-> UC9
```

## 2. Kullanıcı kayıt akışı

```mermaid
sequenceDiagram
  actor K as Kullanıcı
  participant App as Flutter uygulaması
  participant FA as Firebase Auth
  participant API as AutoCare API
  participant DB as Firestore
  K->>App: Ad, soyad, kullanıcı adı, e-posta, şifre, onaylar
  App->>App: İstemci doğrulaması (sunucu kurallarının aynısı)
  App->>FA: accounts:signUp (e-posta, şifre)
  FA-->>App: idToken + refreshToken
  App->>App: Oturumu Keystore/Keychain'e yaz
  App->>FA: sendOobCode VERIFY_EMAIL
  App->>API: POST /users/me (Bearer idToken)
  API->>FA: verifyIdToken(checkRevoked)
  API->>DB: transaction: usernames/{ad} + users/{uid} oluştur
  alt kullanıcı adı alınmış
    API-->>App: 409 CONFLICT (body.username)
  else başarılı
    API->>DB: notification_preferences/{uid}
    API-->>App: 201 profil
    App->>K: E-posta doğrulama ekranı
  end
```

## 3. Bildirim akışı

```mermaid
flowchart TD
  T1[Periyodik hatırlatma işi] --> R[Hatırlatma hesapla]
  T2[Yanıt yazıldı] --> N
  T3[Kaydedilen gönderi çözüldü] --> N
  T4[Moderasyon: hesap kısıtlandı] --> N
  R -->|yaklaşıyor / zamanı geldi / gecikmiş / km eski| N[notify]
  N --> P{Kullanıcının bu türdeki tercihi açık mı?}
  P -- hayır --> X[Atla]
  P -- evet --> C[notifications/SHA256-uid+dedupeKey create]
  C -->|belge zaten var| D[Tekrar — atla]
  C -->|oluşturuldu| Q{Push açık ve sessiz saatte değil mi?\n(kullanıcının saat dilimi)}
  Q -- hayır --> I[Yalnızca uygulama içi]
  Q -- evet --> F[FCM sendEachForMulticast]
  F --> G{Geçersiz token?}
  G -- evet --> H[device_tokens sil]
  F --> J[pushed = true]
```

## 4. Ekran görüntüleri

Uygulama Android emülatöründe veya cihazda demo hesabıyla (`ece@demo.autocare.dev`) çalıştırıldığında şu ekranlar teze eklenebilir: Splash, Onboarding (3), Giriş, Kayıt, Ana sayfa (araç kartı, takip puanı, sıradaki bakım), Puan açıklaması, Garaj, Araç detayı, Araç ekleme sihirbazı (5 adım), Bakım geçmişi (zaman çizelgesi), Bakım formu, Bakım takvimi, Plan düzenleyici, Topluluk akışı, Gönderi oluşturma (3 adım + benzer sorun önizlemesi), Gönderi detayı, Benzer sorunlar (bileşen çubukları), Bildirimler, Profil, Ayarlar (koyu/açık tema), Moderasyon paneli.

> Bu ortamda BIOS sanallaştırması kapalı göründüğü ve fiziksel cihaz bağlı olmadığı için ekran görüntüleri otomatik alınamadı; DEMO_GUIDE.md'deki adımlarla alınabilir.

## 5. Ölçülmüş sayısal çıktılar

- Backend testleri, Flutter testleri ve emülatör uçtan uca testleri: [TEST_RESULTS.md](TEST_RESULTS.md)
- Eşleştirme motoru metrikleri (sentetik veri, 5 tohum): [evaluation/matching-results.md](evaluation/matching-results.md)

## 6. Teknik kararların gerekçeleri

Bkz. ARCHITECTURE.md §2 (karar tablosu), SECURITY.md, MATCHING_ALGORITHM.md §4 (ağırlık seçimi ve yorum).
