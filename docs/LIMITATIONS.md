# Sınırlamalar

| Alan | Sınırlama |
|---|---|
| Anlık bildirim (FCM) | Backend FCM gönderimini (`FcmPushSender`, geçersiz token temizliği) içerir. Mobil tarafta `firebase_messaging` entegrasyonu gerçek bir Firebase projesi ve `google-services.json` gerektirdiğinden bu derlemede yoktur; bildirimler uygulama içinde görünür, cihaz token kayıt API'si hazırdır. Gerçek push teslimi **doğrulanmadı**. |
| iOS | Kaynak kodu ve izin metinleri hazır; Windows ortamında iOS derlemesi/imzalama yapılamadığı için iOS derleme başarısı **iddia edilmez**. |
| Google/Apple ile giriş | Harici yapılandırma gerektirdiği için eklenmedi; arayüzde de gösterilmiyor. |
| Firestore indeksleri | Emülatör bileşik indeks zorunluluğunu uygulamaz; `firestore.indexes.json` sorgulardan elle türetildi, gerçek projede eksik indeks çıkabilir. |
| Arama | Kök dizisi + `array-contains-any`; tam metin arama motoru (Algolia/Typesense) değil; sıralama basit eşleşme sayısıyla. |
| Eşleştirme | Kural tabanlı; eşanlamlı sözlük elle hazırlandı ve kapsamı sınırlı; değerlendirme sentetik veride, gerçek kullanıcı verisinde ölçüm yok. Aday havuzu son 250/400 gönderiyle sınırlı. |
| Araç kataloğu | ~45 model içeren başlangıç listesi; doğrulanmış üretici verisi değil. |
| Bakım aralıkları | Kategori önerileri genel değerlerdir; üretici bakım programı içermez. |
| Kilometre | Otomatik okunmaz (OBD entegrasyonu yok). |
| Denormalizasyon | Kullanıcı adı/fotoğraf değişince eski gönderilerdeki anlık görüntü güncellenmez. |
| Rate limiter | Bellek içi; yatay ölçeklemede ortak depo gerekir. |
| Dosya güvenliği | İmza tabanlı tür denetimi var; antivirüs taraması yok. |
| Çevrimdışı yazma | Çevrimdışı yazma kuyruğu yok; yazma işlemleri bağlantı ister ve hata açıkça gösterilir. |
| Performans ölçümü | 60 FPS hedefi için cihaz üzerinde profil ölçümü bu ortamda yapılamadı (emülatör/cihaz yok). |
| Hukuki | KVKK uyumu ve sözleşme metinleri hukuken incelenmedi. |
| APK imzası | Release APK Flutter şablonundaki debug anahtarıyla imzalanır; mağaza için keystore gerekir. |
