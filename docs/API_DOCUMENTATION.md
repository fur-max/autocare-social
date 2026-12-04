# API dokümantasyonu

- Temel adres: `/api/v1` · Etkileşimli belge: `http://localhost:8081/docs` (Swagger UI, üretimde kapalı) · Makine okunur: `GET /api/v1/openapi.json` ve dışa aktarılmış kopya `docs/openapi.json` (`npm run openapi`, 47 yol).
- Kimlik: `Authorization: Bearer <Firebase ID token>` (health hariç tüm uçlar).
- Başarılı yanıt: `{ "data": …, "meta"?: { "nextCursor": … } }` · Hata: `{ "error": { "code", "message", "details"?: [{ "field", "message" }], "requestId" } }`.
- Hata kodları: `VALIDATION_FAILED 400`, `UNAUTHENTICATED 401`, `FORBIDDEN / ACCOUNT_RESTRICTED 403`, `NOT_FOUND 404` (başkasına ait kaynaklar dahil), `CONFLICT / PROFILE_REQUIRED 409`, `PAYLOAD_TOO_LARGE 413`, `UNSUPPORTED_MEDIA_TYPE 415`, `RATE_LIMITED 429`, `INTERNAL 500`.
- Sayfalama: imleç tabanlı, `?limit=&cursor=`; yanıt `meta.nextCursor`.
- Makine-okunur ayrıntı kodları `details[].message` içinde: `MILEAGE_DECREASE:<km>`, `MILEAGE_INCONSISTENT:<km>`, `DUPLICATE_RECORD`, `FUTURE_DATE`.

## Uç noktalar

| Yöntem | Yol | Açıklama |
|---|---|---|
| GET | `/health` | Sağlık, depo türü (public) |
| POST | `/users/me` | Kayıt sonrası profil oluşturma (onaylar zorunlu, kullanıcı adı benzersiz) |
| GET / PATCH / DELETE | `/users/me` | Profil; güncelleme (ad, kullanıcı adı, bio, dil, saat dilimi, aktif araç, gizlilik); hesap silme (`{"confirm":"DELETE"}`) |
| POST | `/users/me/photo` | Profil fotoğrafı (multipart `file`) |
| GET | `/users/username-available?username=` | Kullanıcı adı uygunluğu |
| GET | `/users/:id/profile` | Herkese açık profil (özel veri yok) |
| GET | `/catalog/makes`, `/catalog/models?make=&q=` | Başlangıç araç kataloğu (+ kapsam notu) |
| GET / POST | `/vehicles` | Araç listesi / ekleme |
| GET / PATCH / DELETE | `/vehicles/:id` | Detay / düzenleme / kademeli silme |
| POST / GET | `/vehicles/:id/mileage` | Kilometre kaydı (`correction` bayrağı) / geçmiş |
| POST | `/vehicles/:id/photo`, `/vehicles/:id/activate` | Fotoğraf / aktif araç |
| GET | `/vehicles/:id/plans` | Bakım planları |
| PUT / DELETE | `/vehicles/:id/plans/:categoryId` | Plan oluştur/değiştir/kaldır |
| GET / POST | `/maintenance/categories` · DELETE `/maintenance/categories/:id` | Sistem + özel kategoriler |
| GET / POST | `/maintenance` | Filtreli geçmiş (araç, kategori, tarih, km) / kayıt ekleme |
| GET / PATCH / DELETE | `/maintenance/:id` | Kayıt detayı / düzenleme / silme |
| GET | `/maintenance/stats` | Gider toplamları (kategori, aylık) |
| POST | `/maintenance/documents` | Fatura/belge yükleme |
| GET | `/reminders?vehicleId=` | Hesaplanan hatırlatmalar + takip puanı |
| GET | `/dashboard` | Ana sayfa toplu verisi |
| GET | `/tags` | Belirti kategorileri, etiketler, koşullar |
| GET / POST | `/posts` | Akış (kapsam, durum, tür, marka, model, kategori, etiket, arama, sıralama) / paylaşım |
| POST | `/posts/photos` | Gönderi fotoğrafı yükleme |
| POST | `/posts/similar/preview` | Taslak için benzer sorunlar |
| GET / PATCH / DELETE | `/posts/:id` | Detay / düzenleme / silme (yazar) |
| POST | `/posts/:id/solve`, `/posts/:id/reopen` | Çözüldü işaretleme / yeniden açma |
| GET / POST | `/posts/:id/replies` · DELETE `/posts/:id/replies/:replyId` | Yanıtlar |
| POST | `/posts/:id/reactions` | Faydalı (gönderi veya yanıt; `active` true/false) |
| POST / DELETE | `/posts/:id/save` | Kaydet / kaldır |
| POST | `/posts/:id/report` | Bildir (kullanıcı başına tek) |
| GET | `/posts/:id/similar?k=` | Açıklanabilir benzer sorunlar |
| GET | `/notifications`, `/notifications/unread-count` | Geçmiş / okunmamış sayısı |
| PATCH | `/notifications/:id/read` · POST `/notifications/read-all` · DELETE `/notifications/:id` | Okundu / tümü / silme |
| GET / PUT | `/notifications/preferences` | Tür bazında tercihler, push, sessiz saatler |
| POST / DELETE | `/devices` | FCM cihaz token kaydı / silme |
| GET | `/admin/reports` | Bildirilen içerikler (moderatör) |
| POST / GET | `/admin/moderation-actions` | Kaldır/geri al/kısıtla/reddet + günlük |
| GET | `/admin/stats` | Sistem istatistikleri |
| PUT | `/admin/tags/:id` | Etiket yönetimi |
| PATCH | `/admin/users/:id/role` | Rol değiştirme (yalnızca admin) |
| POST | `/admin/jobs/reminders` | Hatırlatma işini elle çalıştırma (admin) |

## Örnek

```http
POST /api/v1/maintenance
Authorization: Bearer eyJ...
Content-Type: application/json

{ "vehicleId": "demo_vehicle_golf", "categoryId": "sys_engine_oil", "date": "2026-06-14", "mileage": 96400, "cost": 2900 }
```

```json
{ "data": { "id": "k2…", "vehicleId": "demo_vehicle_golf", "categoryId": "sys_engine_oil", "date": "2026-06-14T00:00:00.000Z", "mileage": 96400, "cost": 2900, "currency": "TRY", "source": "manual", "warnings": [] } }
```
