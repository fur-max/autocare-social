# AutoCare Social — Özellikler

## 1. Hesap ve giriş
- Açılış ekranı ve 3 adımlı tanıtım ekranları (bir kez gösterilir, atlanabilir)
- Kayıt: ad, soyad, kullanıcı adı (benzersiz), e-posta, şifre ve sözleşme/gizlilik onayı
- Giriş, şifremi unuttum, e-posta doğrulama
- Oturum telefonun güvenli deposunda saklanır ve otomatik yenilenir
- Şifre değiştirme, çıkış, kalıcı hesap silme

## 2. Ana sayfa (kontrol merkezi)
- İsme göre selamlama ve aktif aracın fotoğrafı veya çizimi
- Güncel kilometre ve son güncellenme tarihi
- Bakım takip puanı (0–100): dokununca nasıl hesaplandığı açıklanır; aracın sağlık puanı değildir
- Sıradaki bakım, kalan km/gün, gecikmiş bakım sayısı
- Kilometre bilgisi eskiyse uyarı
- Hızlı işlemler: kilometre güncelle, bakım ekle, sorun paylaş, takvim
- Son yapılan işlemler ve aynı model araç sahiplerinin gönderileri

## 3. Dijital garaj
- Birden fazla araç; aktif araç seçimi
- 5 adımlı araç ekleme sihirbazı: marka → model → yıl, motor, yakıt, şanzıman → kilometre → fotoğraf
- Aranabilir katalog (~45 model); listede olmayan araç elle girilebilir
- Plaka ve kişisel not yalnızca sahibine görünür
- Araç düzenleme, silme (bakım verileriyle birlikte), fotoğraf yükleme
- Kilometre geçmişi; yanlış girilen değer "düzeltme" olarak işaretlenebilir
- Gider özeti ve son 12 ayın grafiği

## 4. Bakım yönetimi
- 18 hazır kategori ve kişisel kategoriler
- Kayıt bilgileri: tarih, km, servis, ücret, açıklama, fatura/belge, sonraki bakım değerleri
- Yıllara göre gruplanmış zaman çizelgesi; kategori, tarih ve km aralığına göre filtreleme
- Kayıt ekleme, düzenleme, silme, detay görüntüleme
- Hatalı girişlere karşı kontroller: gelecek tarih, aynı kaydın tekrarı, tutarsız kilometre

## 5. Akıllı bakım hatırlatma
- Kilometre ve tarih birlikte izlenir
- 5 durum: Güncel, Yaklaşıyor, Zamanı geldi, Gecikmiş, Yetersiz veri
- Bakım aralıklarını kullanıcı belirler; uygulama genel öneriler sunar
- Hatırlatmayı hangi eşiğin (km mi, tarih mi) tetiklediği gösterilir
- Ortalama günlük km'den tahmini bakım tarihi; bakım takvimi ekranı

## 6. Topluluk
- 4 gönderi türü: arıza, çözüm, bakım deneyimi, genel soru
- 3 adımlı paylaşım: araç, belirti kategorisi/etiketleri, koşullar, km, yapılan işlem, sonuç, fotoğraf
- Akış görünümleri: Aracım için / Tümü / Kaydedilenler / Paylaşımlarım; çözülen ve cevap bekleyen; filtreler; arama
- Yanıt yazma, faydalı bulma, kaydetme, bildirme; "çözüldü" işaretleme
- Telefon, e-posta, plaka ve şasi numarası metinden otomatik gizlenir
- Güvenlik konularında "servis teşhisinin yerine geçmez" uyarısı

## 7. Benzer sorun eşleştirme motoru
- Marka, model, kilometre yakınlığı ve belirti benzerliğine göre puanlama
- Türkçe metin işleme; eşanlamlıları yakalar
- Neden önerildiğini açıklar; benzerlik yüzdesi ve bileşen çubukları; teşhis değildir notu
- Paylaşmadan önce benzer sorunları gösterir
- Akademik değerlendirme: sentetik veride P@5, Recall@10, MRR, nDCG@5

## 8. Bildirimler
- Bakım hatırlatmaları, kilometre hatırlatması, yanıtlar, kaydedilen sorunun çözülmesi, hesap güvenliği
- Tekrar bildirim engeli; tür bazında tercihler; sessiz saatler
- Okundu işaretleme, tümünü okundu yapma, kaydırarak silme

## 9. Profil ve ayarlar
- Profil fotoğrafı, biyografi, istatistikler; herkese açık profil
- Açık / koyu / sistem teması; Türkçe / İngilizce
- Gizlilik ayarları; yardım, hakkında, sözleşme ve gizlilik metinleri

## 10. Moderasyon
- Bildirilen içerikleri inceleme, kaldırma/geri alma, kullanıcı kısıtlama, bildirimi reddetme
- İşlem geçmişi, sistem istatistikleri, rol yönetimi (yönetici)
- Yetkiler sunucuda doğrulanır

## 11. Altyapı
- Sunucu tarafı güvenlik (token doğrulama, erişim kontrolü, rate limit, güvenli yükleme, log maskeleme)
- Çevrimdışı önbellek; Swagger API dokümantasyonu (47 endpoint)
- Otomatik testler: 93 backend, 9 Firebase emülatör, 25 Flutter testi
- Tek komutla yeniden yüklenebilen sentetik demo verisi
