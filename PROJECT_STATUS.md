# AutoCare Social — Proje Durumu

_Son güncelleme: 2026-12-04_

## Özet
| Bileşen | Durum |
|---|---|
| Backend API (Node/Express/TS) | ✅ Tamam — 47 endpoint, OpenAPI, 93 test + 9 emülatör testi geçiyor, tsc/eslint/build temiz |
| Firebase (Auth/Firestore emülatörü, kurallar, indeksler) | ✅ Tamam — emülatör üzerinde uçtan uca doğrulandı |
| Algoritmalar (hatırlatma, eşleştirme, Türkçe metin, PII) | ✅ Tamam — birim testli, sentetik değerlendirme ölçüldü |
| Flutter uygulaması | ✅ Tüm ekranlar — `flutter analyze` temiz, 25 test geçiyor |
| Release APK | ⏳ Derleme ağ yavaşlığı nedeniyle sürüyor (bkz. "Açık işler") |
| Cihazda çalıştırma / ekran görüntüsü / entegrasyon testi | ⛔ Bağlı cihaz yok; emülatör imajı kuruluyor |
| Dokümantasyon | ✅ `docs/` altında 15 belge + değerlendirme çıktıları + openapi.json |

## Ortam (Faz 0)
| Araç | Durum |
|---|---|
| Git 2.55, Node 24.19, npm 11.17 | Önceden kuruluydu |
| Flutter 3.50.1 / Dart 3.14 | `C:\src\flutter` (kullanıcı PATH) |
| JDK | `C:\src\jdk21` (`JAVA_HOME`), `C:\src\jdk17` (yedek) |
| Android SDK | `%LOCALAPPDATA%\Android\Sdk` — platform 35/36, build-tools 35, lisanslar kabul |
| Firebase CLI | global npm; Firestore emülatör JAR elle indirildi |
| Sanallaştırma | Hipervizör aktif (VBS); emülatör hızlandırması için Windows Hypervisor Platform özelliği gerekebilir (yönetici izni) |
| Ağ | Sık bağlantı kopması; tüm büyük indirmeler `curl -C -` ile, Gradle için `~/.gradle/gradle.properties` yeniden deneme ayarları |

## Fazlar
- [x] Faz 0 — Ortam kontrolü, eksik araç kurulumu
- [x] Faz 1 — Monorepo, backend, Firebase emülatörü, yapılandırma, başlangıç testleri
- [x] Faz 2 — Tasarım sistemi (token'lar, tema, tipografi, logo, illüstrasyon, animasyonlar, navigasyon)
- [x] Faz 3 — Onboarding, üyelik, giriş, profil, oturum yönetimi
- [x] Faz 4 — Dijital garaj (katalog, sihirbaz, düzenleme, silme, aktif araç, kilometre)
- [x] Faz 5 — Bakım sistemi (kayıtlar, kategoriler, planlar, algoritma, takvim)
- [x] Faz 6 — Topluluk (gönderi, yanıt, filtre, arama, kaydetme, çözüldü, moderasyon)
- [x] Faz 7 — Eşleştirme motoru + akademik değerlendirme
- [x] Faz 8 — Bildirimler (tercihler, geçmiş, sunucu tetikleyicileri, FCM altyapısı)
- [~] Faz 9 — Görsel iyileştirme: widget testleriyle taşma sorunları düzeltildi; emülatör ekran görüntüsü incelemesi yapılamadı
- [x] Faz 10 — Güvenlik ve kalite (SECURITY.md)
- [~] Faz 11 — Dokümantasyon tamam; APK derlemesi sürüyor

## Açık işler
1. `flutter build apk --release` tamamlanması (Gradle bağımlılıkları + NDK indiriliyor). Komut: `cd mobile && flutter build apk --release` → `mobile/build/app/outputs/flutter-apk/app-release.apk`.
2. Emülatör/cihazda çalıştırma, `integration_test`, ekran görüntüleri.
3. Mobil FCM (`firebase_messaging`) — gerçek Firebase projesi gerektirir.
4. `npm audit` — ağ hatası nedeniyle tekrar çalıştırılmalı.

## Devam etmek için
```bash
firebase emulators:start --only auth,firestore --project demo-autocare
cd backend && npm run seed -- --reset && npm run dev
cd backend && npm test && npm run test:emulator   # test:emulator veriyi sıfırlar → ardından tekrar seed
cd mobile && flutter analyze && flutter test && flutter build apk --release
```
