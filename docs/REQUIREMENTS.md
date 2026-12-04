# Gereksinimler

## İşlevsel gereksinimler ve karşılanma durumu

| # | Gereksinim | Durum | Kanıt |
|---|---|---|---|
| F1 | Kayıt, giriş, şifre sıfırlama, e-posta doğrulama, sözleşme/gizlilik onayı | Karşılandı | auth ekranları; emülatör e2e |
| F2 | Profil görüntüleme/düzenleme, profil fotoğrafı, herkese açık profil | Karşılandı | profile ekranları; `public profile hides private data` |
| F3 | Çoklu araç, sihirbazla ekleme, düzenleme, silme, aktif araç | Karşılandı | garage ekranları; vehicles testleri |
| F4 | Kilometre güncelleme, geçmiş, düşük değer düzeltmesi | Karşılandı | `rejects lower mileage…` |
| F5 | Bakım kaydı CRUD, kategoriler, belge, filtreleme, zaman çizelgesi | Karşılandı | maintenance testleri |
| F6 | Zaman + kilometre hatırlatma, 5 durum, özel durumlar | Karşılandı | 21 birim testi + entegrasyon |
| F7 | Bakım takvimi, plan (aralık) yönetimi | Karşılandı | reminders ekranı |
| F8 | Ana sayfa kontrol merkezi | Karşılandı | `/dashboard`; widget testi |
| F9 | Topluluk akışı, filtreler, arama, kaydedilenler | Karşılandı | community testleri |
| F10 | Yapılandırılmış gönderi oluşturma, fotoğraf | Karşılandı | compose ekranı |
| F11 | Yanıt, faydalı, kaydet, bildir, çözüldü | Karşılandı | community testleri |
| F12 | Açıklanabilir benzer sorun eşleştirme + değerlendirme | Karşılandı | matching testleri, evaluate:matching |
| F13 | Bildirim geçmişi, okundu, tercihler, tekrarsızlık | Karşılandı (uygulama içi). Push teslimi gerçek Firebase projesi gerektirir | notification testleri |
| F14 | Moderasyon: bildirilenler, kaldırma, kısıtlama, günlük, istatistik, etiket | Karşılandı | moderation testleri |
| F15 | Tema (açık/koyu/sistem), TR/EN | Karşılandı | `dark theme preference…` |
| F16 | Hesap silme | Karşılandı | `account deletion` (entegrasyon + emülatör) |

## İşlevsel olmayan gereksinimler
- **Güvenlik:** token doğrulama, IDOR koruması, doğrulama, rate limit, güvenli yükleme, log maskeleme (SECURITY.md).
- **Gizlilik:** veri minimizasyonu, özel alanlar, PII maskeleme.
- **Performans:** sayfalama, tembel listeler, görsel önbellek ve boyutlandırma, arama gecikmesi (debounce), yinelenen GET birleştirme, istemci tarafı yeniden boyutlandırma/sıkıştırma.
- **Çevrimdışı:** son başarılı GET yanıtları kullanıcıya özel dosya önbelleğinden gösterilir; başarısız işlemler başarılı gösterilmez (iyimser güncellemeler hata durumunda geri alınır).
- **Erişilebilirlik:** azaltılmış hareket tercihine saygı, semantik etiketler, yüksek kontrast token'lar, dokunma alanları ≥ 44 dp.
- **Taşınabilirlik:** Android derlendi; iOS kaynak düzeyinde hazır (Windows'ta derlenemez).
