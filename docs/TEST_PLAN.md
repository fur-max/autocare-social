# Test planı

## Katmanlar

| Katman | Araç | Konum | Ortam |
|---|---|---|---|
| Algoritma birim testleri | Vitest | `backend/src/tests/unit` | Saf fonksiyonlar, deterministik saat |
| API entegrasyon testleri | Vitest + Supertest | `backend/src/tests/integration` | Tam Express uygulaması + bellek içi DocumentStore + sahte kimlik sağlayıcı + bellek içi push |
| Firebase emülatör uçtan uca | Vitest + Supertest | `backend/src/tests/emulator` | Gerçek Firebase Auth + Firestore emülatörleri (gerçek token doğrulaması, gerçek sorgular, güvenlik kuralları) |
| Flutter birim | flutter_test | `mobile/test/unit_test.dart` | Doğrulayıcılar, biçimlendirme, modeller, hata eşleme, ApiClient (sahte Dio adaptörü) |
| Flutter widget / akış | flutter_test | `mobile/test/widget_test.dart` | Tam uygulama, sağlayıcı geçersiz kılma, sahte HTTP adaptörü |
| Flutter entegrasyon | integration_test | `mobile/integration_test/app_test.dart` | Cihaz/emülatör + yerel backend + Firebase emülatörleri |
| Eşleştirme değerlendirmesi | tsx betiği | `backend/scripts/evaluate-matching.ts` | Sentetik etiketli veri, 5 tohum |

## Kapsam eşlemesi (istenen başlıklar)

| İstenen | Testler |
|---|---|
| Authentication | token yok/geçersiz/sahte JWT → 401; profil gerekli → 409; e-posta doğrulanmamış yazar → 403 |
| Authorization | rol kontrolleri, personel kısıtlama, rol değiştirme yalnızca admin, toplu atama (`role`) reddi |
| API validation | araç/bakım/gönderi/etiket doğrulamaları, sonraki bakım değerleri, bilinmeyen alanlar |
| Araç sahipliği (IDOR/BOLA) | başka kullanıcının aracı/kaydı/planı/hatırlatması/bildirimi → 404 (bellek içi ve emülatör) |
| Bakım işlemleri | CRUD, filtreler, sayfalama, istatistik, özel kategori, yinelenen kayıt, gelecek tarih, tutarsız km, otomatik km güncelleme |
| Tarih / kilometre hesapları | ay ekleme (ay sonu), gün farkı, tüm durum eşikleri, iki eşik birden, eksik/negatif/eski km, aralık değişimi, kayıt silme |
| Eşleştirme algoritması | Türkçe normalizasyon, kökleme, kavram tespiti, sürekli km benzerliği, eksik km, ağırlık yapılandırması, belirti kapısı, determinizm, kapsam genişletme, metrikler |
| Bildirim tekrar kontrolü | hatırlatma işi iki kez → tek bildirim; yeni durum → yeni bildirim; eski km 30 günde bir; tercih kapalı → yok; sessiz saat → push yok; geçersiz token silinir |
| Moderasyon yetkileri | kullanıcı → 403; moderatör kaldırır; kaldırılan içerik akıştan kaybolur; günlük |
| Hesap silme | kademeli silme, yanıt anonimleştirme, Auth hesabı silme, sonrasında 401 |
| Form validation (mobil) | giriş formu, doğrulayıcı birim testleri |
| Navigasyon (mobil) | onboarding → giriş, oturum → ana sayfa, profil eksik → profil tamamlama |
| Tema | koyu tema tercihi uygulanır ve kalıcıdır; tema token testleri |
| Durum yönetimi | AuthController oturum geri yükleme / profil gerekli; ApiClient çevrimdışı önbellek ve istek birleştirme |
| Loading / hata durumları | ErrorState yeniden deneme; ApiClient hata eşleme |
| Bakım ekranları | ReminderTile, ana sayfa durum bloğu, puan açıklaması |

## Kritik uçtan uca senaryo (12 adım)

`backend/src/tests/emulator/e2e.emulator.test.ts` adımları gerçek Firebase emülatörlerinde doğrular: (1–2) kayıt + giriş, (3) araç ekleme, (4) bakım kaydı, (5) kilometre güncelleme, (6) yaklaşan bakımı görme, (7) sorun paylaşma, (8) benzer sorun önerisi, (9) başka kullanıcının gönderisine yanıt, (10) bildirim yönetimi, (11) profil güncelleme, (12) hesap silme; ayrıca başka kullanıcının özel kayıtlarına erişimin engellenmesi ve Firestore kurallarının istemci erişimini reddetmesi.

Arayüz düzeyinde aynı akışın bir kısmı `mobile/integration_test/app_test.dart` ile cihazda çalıştırılır (cihaz/emülatör gerektirir).

## Çalıştırma

```bash
cd backend && npm test                      # unit + integration
cd backend && npm run test:emulator         # emülatörler açıkken (veriyi sıfırlar; sonra npm run seed)
cd backend && npm run evaluate:matching
cd mobile && flutter test
cd mobile && flutter test integration_test/app_test.dart   # cihaz + backend + emülatör
```
