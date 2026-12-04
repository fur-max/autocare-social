# Proje özeti

**AutoCare Social**, araç sahiplerinin (1) bakım geçmişini dijital bir garajda tutmasını, (2) yaklaşan bakımları hem kilometre hem tarih üzerinden takip etmesini ve (3) yaşadığı sorunları yapılandırılmış biçimde paylaşıp benzer araç sahiplerinin deneyimlerinden **açıklanabilir** bir eşleştirme motoru aracılığıyla yararlanmasını sağlayan bir mobil platformdur.

## Problem
Bakım bilgileri faturalar, servis defterleri ve hafızada dağınık durur; bakım aralıkları kaçırılır. Araç sorunları forumlarda yapılandırılmamış metinler hâlinde kaybolur; "benim arabamdaki bu sorunu yaşayan oldu mu?" sorusunun cevabı zor bulunur.

## Çözüm bileşenleri
| Bileşen | Özet |
|---|---|
| Dijital garaj | Çoklu araç, katalogdan veya elle ekleme (5 adımlı sihirbaz), fotoğraf, özel plaka/not |
| Bakım yönetimi | 18 sistem kategorisi + özel kategoriler, zaman çizelgesi, filtreleme, belge, gider istatistiği |
| Hatırlatma algoritması | Kilometre + zaman, 5 durum, 11 özel durum kuralı, takip puanı, tekrarsız bildirimler |
| Topluluk | 4 gönderi türü, belirti kategorisi/etiketleri/koşulları, yanıt, faydalı, kaydet, bildir, çözüldü |
| Eşleştirme motoru | Marka/model/kilometre/belirti ağırlıklı, Türkçe metin işleme, kavram tespiti, kapsam genişletme, gerekçe açıklaması, sentetik veri üzerinde ölçülmüş metrikler |
| Bildirimler | Tercihler, sessiz saatler, cihaz token yönetimi, FCM altyapısı |
| Moderasyon | Kullanıcı/moderatör/yönetici rolleri, sunucu tarafında yetki, işlem günlüğü |

## Teknoloji
Flutter 3.50 (Riverpod, GoRouter, Dio, material_ui), Node.js + Express + TypeScript, Firebase Authentication, Cloud Firestore, Firebase Storage, FCM, Firebase Emulator Suite. Bkz. [ARCHITECTURE.md](ARCHITECTURE.md).

## Ekip
Furkan Doğan, Sercan Gönlüşen, Cihat Bartık — Danışman: Fuat Candan · İstanbul Beykent Üniversitesi Bilgisayar Mühendisliği.
