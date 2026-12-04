# Demo rehberi (sunum senaryosu)

> Tüm demo kullanıcıları, araçlar, bakım kayıtları, gönderiler ve yanıtlar **sentetiktir**; gerçek kişi veya doğrulanmış servis verisi değildir. Uygulamada "Demo içerik" rozetiyle işaretlenir.

## Hazırlık (yaklaşık 2 dakika)
```bash
firebase emulators:start --only auth,firestore --project demo-autocare
cd backend && npm run seed -- --reset && npm run dev
cd mobile && flutter run      # veya app-release.apk'yı emülatöre kurun
```
Seed her çalıştırıldığında tarihler "bugüne" göre yeniden hesaplanır; böylece hatırlatma durumları her sunumda aynı görünür.

## Hesaplar (şifre: `AutoCare-Demo-2026`)
| E-posta | Rol | Araç | Sunumda gösterilecek |
|---|---|---|---|
| ece@demo.autocare.dev | kullanıcı | VW Golf 2018 1.4 TSI DSG | Zengin bakım geçmişi; gecikmiş yağ/filtre/fren hidroliği, yaklaşan muayene, güncel lastik/balata |
| mert@demo.autocare.dev | kullanıcı | Renault Clio 1.5 dCi | Kilometre 45 gündür güncellenmemiş → eskimiş kilometre uyarısı |
| burak@demo.autocare.dev | kullanıcı | Mercedes C 200 + Golf 1.6 TDI | Çoklu araç |
| selin@demo.autocare.dev | kullanıcı | BMW 320i | Rölanti sorunu (açık) |
| zeynep, can, deniz | kullanıcı | Corolla, i20, Civic | Diğer topluluk içerikleri |
| moderator@demo.autocare.dev | moderatör | — | Moderasyon paneli |
| admin@demo.autocare.dev | yönetici | — | Rol yönetimi, istatistikler |

## Senaryo
1. **Onboarding ve giriş** — 3 ekran, "Atla"; Ece ile giriş.
2. **Ana sayfa** — Golf kartı, 96.400 km, takip puanı halkası. Puana dokun → formül ve "mekanik sağlık değildir" açıklaması. Sıradaki bakım ve gecikmiş sayısı.
3. **Kilometre güncelleme** — 97.200 gir → hatırlatmalar yeniden hesaplanır. Düşük değer (90.000) dene → uyarı ve "düzeltme" seçeneği.
4. **Bakım takvimi** — Dikkat gerektirenler / yaklaşanlar / güncel grupları; bir öğeye dokun → eşik, son bakım, aralık, tahmini tarih.
5. **Yeni bakım** — Motor yağı, bugün, 97.200 km → kaydedince yağ hatırlatması "güncel"e döner. Aynı kaydı tekrar gir → "yinelenen kayıt" uyarısı.
6. **Garaj → yeni araç** — 5 adımlı sihirbaz (marka arama, model, motor çipleri, kilometre, fotoğraf/özet).
7. **Topluluk** — "Aracım için" filtresi Golf gönderilerini gösterir; "DSG silkeleme" gönderisi.
8. **Sorun paylaş** — Fren titreşimi taslağı → "Benzer sorunları gör": Burak'ın çözülmüş gönderisi yüksek benzerlikle ve gerekçe cümlesiyle gelir. Metne telefon numarası yaz → yayınlanınca maskelendiğini göster.
9. **Benzer sorunlar ekranı** — bileşen çubukları (marka/model/kilometre/belirti) ve "teşhis değildir" notu.
10. **Etkileşim** — Mert hesabından yanıt yaz → Ece'nin bildirimlerinde görünür.
11. **Moderasyon** — Bir gönderiyi bildir; moderatörle giriş → Profil → Moderasyon paneli → kaldır; işlem günlüğü.
12. **Ayarlar** — Koyu/açık tema, İngilizce, bildirim tercihleri, gizlilik (kilometreyi gizle).
13. **Hesap silme** (isteğe bağlı, yeni oluşturulan bir hesapla).

## Akademik değerlendirmeyi canlı çalıştırma
```bash
cd backend && npm run evaluate:matching
```
