# Test sonuçları (gerçekten çalıştırılanlar)

Ortam: Windows 11 (10.0.26200), Node.js 24.19.0, Flutter 3.50.1 / Dart 3.14.0, Temurin JDK 21.0.13, Firebase CLI (firebase-tools) Emulator Suite. Tarih: 2026-12-04.

## Backend

| Komut | Sonuç |
|---|---|
| `npm run typecheck` (`tsc --noEmit`, strict) | ✅ hata yok |
| `npm run lint` (ESLint 9 + typescript-eslint) | ✅ hata/uyarı yok |
| `npm run build` | ✅ `dist/` üretildi |
| `npm test` (unit + integration) | ✅ **8 dosya, 93 test geçti** (~4 sn) |
| `npm run test:emulator` (gerçek Auth + Firestore emülatörü) | ✅ **1 dosya, 9 test geçti** (~10 sn) |
| `npm run evaluate:matching` | ✅ çalıştı; metrikler aşağıda |
| `npm run openapi` | ✅ `docs/openapi.json`, 47 yol |
| `npm audit --omit=dev` | ⚠️ **çalıştırılamadı**: npm audit uç noktası bu ağda hata döndürdü ("audit endpoint returned an error"). Bağımlılık güvenlik denetimi bağlantı düzgün bir ortamda tekrarlanmalıdır |

Dosya bazında: `reminders.test.ts` 21 · `matching.test.ts` 13 · `text.test.ts` 7 · `pii.test.ts` 3 · `evaluation.test.ts` 4 · `auth-users.test.ts` 11 · `garage-maintenance.test.ts` 15 · `community.test.ts` 19 · `e2e.emulator.test.ts` 9.

Emülatör testinin doğruladıkları: sahte JWT reddi (gerçek imza doğrulaması), 12 adımlı kritik senaryo, başka kullanıcının özel verisine erişimin 404 ile engellenmesi, Firestore'da gerçek sorgular, hatırlatma işinin iki çalıştırmada tek bildirim üretmesi, istemci token'ıyla Firestore'a doğrudan okuma/yazmanın **güvenlik kurallarınca 403 ile reddedilmesi**, hesap silmenin Firebase Auth hesabını da silmesi.

Canlı kontrol: demo verisi emülatöre yüklendi, API çalıştırıldı, demo hesabı Auth emülatöründen gerçek token aldı ve `/dashboard` doğru veriyi döndürdü (Golf 96.400 km, takip puanı 68, gecikmiş: fren hidroliği/motor yağı/yağ filtresi, yaklaşan: muayene).

## Mobil

| Komut | Sonuç |
|---|---|
| `flutter doctor -v` | ✅ Flutter, Android toolchain (SDK 35/36, build-tools 35, JDK 21, lisanslar kabul) · ✗ Visual Studio (yalnızca Windows masaüstü için gerekli; bu proje için önemsiz) |
| `flutter analyze` | ✅ **No issues found** |
| `flutter test` | ✅ **25 test geçti** (unit 14, widget/akış 11 — kayıt → e-posta doğrulama akışı dahil) |
| `flutter test tool/render_brand_assets_test.dart` | ✅ uygulama ikonları üretildi |
| `flutter test integration_test/app_test.dart` | ⏸️ **çalıştırılmadı** — bağlı Android cihazı/emülatörü yok (bkz. aşağı) |
| `flutter build apk --release` | bkz. PROJECT_STATUS.md (bu belge yazılırken derleme sürüyordu) |

Testlerin yakaladığı ve düzeltilen gerçek hatalar:
1. `ApiClient.get`: `whenComplete(() => _inFlight.remove(key))` geri çağrısı kendi Future'ını döndürdüğü için tüm GET istekleri kilitleniyordu.
2. Giriş/kayıt alt satırı dar ekranda taşıyordu (Wrap ile düzeltildi).
3. Onboarding illüstrasyonu kısa ekranlarda taşıyordu (FittedBox ile ölçekleniyor).
4. Uzun durum etiketleri (`Pill`) taşıyordu (esnek metin + kısaltma).

## Eşleştirme motoru (sentetik veri, 5 tohum)

| Yapılandırma | P@5 | Recall@10 | MRR | nDCG@5 |
|---|---|---|---|---|
| default | 0,755 ± 0,022 | 0,598 ± 0,009 | 0,892 ± 0,033 | 0,788 ± 0,017 |
| no_symptom_gate | 0,433 ± 0,036 | 0,288 ± 0,013 | 0,769 ± 0,035 | 0,568 ± 0,027 |
| symptom_only | 0,909 ± 0,017 | 0,663 ± 0,020 | 0,997 ± 0,007 | 0,682 ± 0,017 |
| uniform | 0,712 ± 0,017 | 0,576 ± 0,003 | 0,841 ± 0,027 | 0,760 ± 0,015 |
| vehicle_heavy | 0,663 ± 0,013 | 0,542 ± 0,008 | 0,811 ± 0,021 | 0,724 ± 0,011 |
| tags_only_no_text_concepts | 0,849 ± 0,040 | 0,561 ± 0,014 | 0,950 ± 0,015 | 0,781 ± 0,013 |
| text_only_baseline | 0,774 ± 0,044 | 0,445 ± 0,047 | 0,984 ± 0,024 | 0,610 ± 0,032 |

Yorum ve geçerlilik tehditleri: MATCHING_ALGORITHM.md §4. Bu değerler gerçek kullanıcı verisinde ölçülmüş başarı oranları değildir.

## Çalıştırılamayanlar / doğrulanamayanlar

| Konu | Neden |
|---|---|
| Cihaz üzerinde entegrasyon testi, ekran görüntüleri, 60 FPS profil ölçümü | Bu oturum boyunca bağlı Android cihaz yok; emülatör imajı ağ sorunları nedeniyle geç kuruldu, hızlandırma (WHPX) yönetici izni gerektirebilir |
| Gerçek FCM push teslimi | Gerçek Firebase projesi ve mobil `firebase_messaging` yapılandırması yok |
| iOS derlemesi | Windows'ta mümkün değil |
| npm audit | Ağ/uç nokta hatası |
| Gerçek Firestore'da bileşik indeks doğrulaması | Emülatör indeks zorunluluğu uygulamaz |
