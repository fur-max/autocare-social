# Veritabanı şeması (Cloud Firestore)

Tüm koleksiyonlar yalnızca backend (Admin SDK) tarafından okunur/yazılır; istemci erişimi kurallarla kapalıdır. Zaman damgaları ISO-8601 UTC metinleridir. Kaynak tipler: `backend/src/types/models.ts`.

## 1. İlişkiler

```mermaid
erDiagram
  users ||--o{ vehicles : "ownerId"
  users ||--|| usernames : "benzersizlik"
  users ||--|| notification_preferences : "doc id = uid"
  users ||--o{ device_tokens : "userId"
  users ||--o{ notifications : "userId"
  vehicles ||--o{ maintenance_records : "vehicleId"
  vehicles ||--o{ maintenance_plans : "vehicleId"
  vehicles ||--o{ mileage_history : "vehicleId"
  maintenance_categories ||--o{ maintenance_records : "categoryId"
  maintenance_categories ||--o{ maintenance_plans : "categoryId"
  vehicle_catalog ||--o{ vehicles : "catalogModelId (opsiyonel)"
  users ||--o{ issue_posts : "authorId"
  vehicles ||--o{ issue_posts : "vehicleId + kamuya açık anlık görüntü"
  issue_posts ||--o{ issue_replies : "postId"
  issue_posts ||--o{ post_reactions : "postId"
  issue_posts ||--o{ saved_posts : "postId"
  issue_posts ||--o{ reports : "postId"
  reports ||--o{ moderation_actions : "reportId"
  issue_tags ||..o{ issue_posts : "tags[] (kimlik)"
```

## 2. Koleksiyonlar

| Koleksiyon | Belge kimliği | Önemli alanlar | Sahiplik / erişim |
|---|---|---|---|
| `users` | Firebase uid | firstName, lastName, username, usernameLower, bio, photoUrl, **role** (user/moderator/admin), status, restrictedUntil, activeVehicleId, locale, timezone, privacy{showVehiclesOnProfile, showMileageInPosts}, stats{posts, solved, replies, helpfulReceived}, kabul edilen sözleşme sürümleri | Sahibi profilini günceller; `role` yalnızca admin API'si ile değişir. **E-posta ve şifre saklanmaz** (Firebase Auth'ta) |
| `usernames` | küçük harfli kullanıcı adı | uid | Benzersizlik işlem (transaction) içinde |
| `vehicles` | otomatik | ownerId, make/model (+ makeKey/modelKey normalize), year, trim, engine, fuelType, transmission, color, mileage, mileageUpdatedAt, photoUrl, **plate** (özel), **notes** (özel) | Yalnızca sahibi; başkalarına 404 |
| `vehicle_catalog` | `makeKey_modelKey` | make, model, yearFrom/To, engines[], fuelTypes[], transmissions[], bodyType | Başlangıç kataloğu (doğrulanmış üretici verisi değil) |
| `maintenance_categories` | `sys_*` / `usr_*` | key, label{tr,en}, icon, system, ownerId, suggestedIntervalKm/Months | Sistem kategorileri kodda; özel kategoriler sahibine ait |
| `maintenance_records` | otomatik | ownerId, vehicleId, categoryId, date, mileage, serviceName, cost, currency, notes, documentUrl, nextDueDate, nextDueMileage, source (manual/demo/import), createdAt/updatedAt | Yalnızca sahibi |
| `maintenance_plans` | `vehicleId_categoryId` | intervalKm, intervalMonths, enabled | Yalnızca sahibi; kullanıcı tanımlı aralık |
| `mileage_history` | otomatik | vehicleId, mileage, recordedAt, source (manual/maintenance/correction/initial/demo) | Yalnızca sahibi; denetlenebilir düzeltmeler |
| `issue_posts` | otomatik | authorId, author{anlık görüntü}, vehicleId, vehicle{make, model, year, engine, fuelType, transmission}, makeKey, modelKey, type, title, body, symptomCategory, tags[], conditions[], mileage, mileagePublic, serviceAction, outcome, photos[], status, solution, acceptedReplyId, counts{replies, helpful, saves}, searchTokens[], visibility, reportCount, isDemo, lastActivityAt | Herkese görünür (visibility=visible); düzenleme/silme yalnızca yazar; kaldırma moderatör |
| `issue_replies` | otomatik | postId, authorId, author, body, helpfulCount, visibility, isDemo | Silme yalnızca yazar |
| `issue_tags` | etiket kimliği | label{tr,en}, category, synonyms[], active, kind | Moderatör günceller |
| `post_reactions` | `{post|reply}_{hedefId}_{uid}` | targetType, targetId, postId, kind=helpful | Kişi başı tek tepki (kimlik tasarımı) |
| `saved_posts` | `{uid}_{postId}` | userId, postId | Sahibi |
| `notifications` | SHA-256(uid + dedupeKey) | type, params, link, dedupeKey, read, readAt, pushed | Sahibi; tekrar önleme kimlikle |
| `notification_preferences` | uid | maintenance, mileageReminder, replies, savedPosts, security, pushEnabled, quietHoursStart/End | Sahibi |
| `reports` | `{uid}_{targetType}_{targetId}` | reason, details, status, resolvedBy | Kullanıcı başına hedef başına tek bildirim |
| `moderation_actions` | otomatik | moderatorId, action, targetType, targetId, reason, reportId, metadata | Yalnızca moderatör/yönetici okur; değiştirilemez günlük |
| `device_tokens` | SHA-256(token) | userId, token, platform, locale | Sahibi; FCM geçersiz dediğinde silinir |

## 3. Denormalizasyon ve maliyet

- **Gönderide yazar ve araç anlık görüntüsü**: akış listesi tek sorguyla, ek `users`/`vehicles` okuması olmadan çizilir (N+1 yok). Bedeli: kullanıcı adı değişince eski gönderilerde eski ad kalabilir (bilinen sınırlama).
- **Sayaçlar (`counts`, `stats`)**: tepki/yanıt/kaydetme işlemlerinde işlem içinde artırılır; liste ekranlarında toplama sorgusu gerekmez.
- **searchTokens[]**: Türkçe normalize edilmiş 5 karakterlik kök dizisi → `array-contains-any` ile ucuz arama (tam metin arama motoru yok).
- **Görüntüleyici durumu**: akıştaki gönderiler için faydalı/kaydedildi bilgisi deterministik kimliklerle tek `getAll` çağrısıyla alınır.

## 4. Sorgular ve indeksler

Bileşik indeksler `firebase/firestore.indexes.json` dosyasındadır (örn. `issue_posts: visibility + makeKey + modelKey + createdAt desc`, `maintenance_records: ownerId + vehicleId + date desc`, `notifications: userId + read + createdAt desc`). Firestore emülatörü bileşik indeks zorunluluğunu uygulamadığından bu liste sorgular gözden geçirilerek hazırlanmıştır; gerçek projede eksik indeks hatası olursa Firestore'un önerdiği bağlantıyla eklenmelidir.

Firestore bir sorguda yalnızca bir dizi filtresine izin verir: akışta arama (`searchTokens`) ile etiket (`tags`) birlikte seçilirse etiket bellekte filtrelenir. Kilometre aralığı filtresi de (tek alan aralık kısıtı nedeniyle) bellekte uygulanır.

## 5. Silme ve güncelleme davranışları

| Olay | Davranış |
|---|---|
| Araç silme | Aracın bakım kayıtları, planları ve kilometre geçmişi silinir; fotoğraf dosyası silinir; aktif araç bir sonrakine geçer. Topluluk gönderileri **kalır** (yalnızca kamuya açık anlık görüntüyü içerir) |
| Bakım kaydı silme | Hatırlatmalar kalan kayıtlardan anında yeniden hesaplanır (önbellek yok) |
| Bakım aralığı değişimi | Aynı şekilde anında yansır |
| Gönderi silme (yazar) | Yanıtlar, tepkiler ve kayıtlar da silinir |
| Gönderi kaldırma (moderatör) | `visibility=removed` (geri alınabilir), açık bildirimler çözülür, işlem günlüğe yazılır |
| Hesap silme | Özel veriler, kendi gönderileri, dosyalar silinir; başkalarının gönderilerindeki yanıtlar anonimleşir; Firebase Auth hesabı silinir (`services/account-deletion.ts`) |
