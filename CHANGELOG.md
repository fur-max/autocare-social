# Changelog

## 1.0.0 — 2026-12-04

### Ortam
- Flutter 3.50.1, Temurin JDK 17/21, Android SDK (platform 35/36, build-tools 35, emülatör imajı), Firebase CLI kuruldu; dengesiz ağ için `curl -C -` ve Gradle yeniden deneme ayarları.

### Backend (Node.js · Express · TypeScript)
- Ortam doğrulaması ve üretim güvenlik kilidi (emülatör/demo ayarlarıyla üretimde başlamayı reddeder).
- `DocumentStore` soyutlaması: Firestore ve bellek içi uygulamalar (aynı sorgu semantiği, imleç sayfalama, işlemler, artırma).
- Modüller: kullanıcılar, araçlar + katalog, kilometre, bakım kayıtları/kategorileri/planları, hatırlatmalar, topluluk (gönderi, yanıt, tepki, kaydetme, bildirme, çözüldü, benzer sorunlar), bildirimler (tercihler, cihaz token), moderasyon, ana sayfa.
- Alan katmanı: bakım hatırlatma algoritması, açıklanabilir eşleştirme motoru, Türkçe metin işleme, PII maskeleme, sentetik değerlendirme.
- Tekrarsız bildirim servisi (deterministik kimlik, tercihler, sessiz saatler, FCM/log taşıyıcı, geçersiz token temizliği) ve periyodik hatırlatma işi.
- Güvenli dosya yükleme (imza tabanlı tür tespiti, boyut sınırı), rate limiting, helmet, log maskeleme, OpenAPI/Swagger.
- Hesap silme (kademeli silme + anonimleştirme + Auth hesabı).
- Sentetik demo seed (9 hesap, 8 araç, 37 bakım kaydı, 20 gönderi, 20 yanıt).
- Firestore/Storage kuralları (istemci erişimi kapalı) ve bileşik indeksler.

### Mobil (Flutter)
- Özgün tasarım sistemi: token'lar, açık/koyu tema, Manrope değişken font, kodla çizilmiş logo ve araç illüstrasyonu, animasyon bileşenleri (azaltılmış hareket desteği).
- Splash, onboarding, kayıt/giriş/şifre sıfırlama/e-posta doğrulama/profil tamamlama, yasal metinler.
- Ana sayfa kontrol merkezi, garaj, 5 adımlı araç sihirbazı, araç detayı (gider grafiği, kilometre geçmişi), bakım zaman çizelgesi + filtreler, bakım formu/detayı, bakım takvimi + plan düzenleyici.
- Topluluk akışı, 3 adımlı yapılandırılmış paylaşım + benzer sorun önizlemesi, gönderi detayı, açıklanabilir benzer sorunlar ekranı.
- Bildirimler, profil, herkese açık profil, ayarlar (tema, dil, bildirim tercihleri, gizlilik, şifre, hesap silme, yardım, hakkında), moderasyon paneli.
- Türkçe/İngilizce yerelleştirme, çevrimdışı önbellek, iyimser güncellemeler, güvenli oturum saklama, Firebase Auth REST istemcisi.
- Flutter 3.50 için `material_ui`/`cupertino_ui` paketlerine geçiş.

### Düzeltilen hatalar (testlerle bulunan)
- `ApiClient`: yinelenen GET birleştirmede `whenComplete` geri çağrısının kendi Future'ını döndürmesi tüm GET isteklerini kilitliyordu.
- Dar ekranlarda giriş/kayıt alt satırı, onboarding illüstrasyonu ve uzun durum etiketleri taşıyordu.
