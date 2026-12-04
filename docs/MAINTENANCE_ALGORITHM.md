# Akıllı bakım hatırlatma algoritması

Kaynak: `backend/src/domain/reminders.ts` (saf fonksiyonlar, G/Ç yok) · Testler: `backend/src/tests/unit/reminders.test.ts` (21 test) ve entegrasyon testleri.

## 1. Formüller

```text
Sonraki bakım kilometresi = Son bakım kilometresi + Kilometre aralığı
Kalan kilometre           = Sonraki bakım kilometresi − Güncel kilometre
Sonraki bakım tarihi      = Son bakım tarihi + Zaman aralığı (takvim ayı; 31 Ocak + 1 ay = 28/29 Şubat)
Kalan gün                 = takvim günü farkı (bugün → sonraki tarih)
```

Kayıtta servisin bildirdiği açık bir "sonraki bakım" değeri (ör. etiket: 45.000 km) varsa aralık hesabının **yerine** o kullanılır. Aralıklar her zaman kullanıcı tanımlıdır; kategori önerileri yalnızca "genel başlangıç değeri" olarak gösterilir, üretici verisi olarak sunulmaz.

Örnek (tez metnindeki): son yağ bakımı 20.000 km, aralık 10.000 km, güncel 28.500 km → **1.500 km kaldı** (birim testiyle doğrulanır).

## 2. Durum sınıflandırması

Her boyut (kilometre, zaman) ayrı sınıflandırılır; genel durum **en ağır** olandır ve `triggeredBy` hangi boyut(lar)ın tetiklediğini söyler.

| Boyut | Güncel | Yaklaşıyor | Zamanı geldi | Gecikmiş |
|---|---|---|---|---|
| Kilometre | kalan > max(1.000, %10·aralık) | 0 < kalan ≤ pencere | −max(500, %5·aralık) < kalan ≤ 0 | daha fazla aşım |
| Zaman | kalan > 30 gün | 0 < kalan ≤ 30 | −14 < kalan ≤ 0 | 14 günden fazla aşım |

Pencerenin aralıkla ölçeklenmesi, 90.000 km'lik triger için 9.000 km önceden, 10.000 km'lik yağ için 1.000 km önceden uyarı verir. Tüm eşikler `DEFAULT_REMINDER_CONFIG` ile yapılandırılabilir.

```mermaid
flowchart TD
  A[Plan + son kayıt + araç kilometresi] --> B{Aralık veya açık 'sonraki' değer var mı?}
  B -- hayır --> X[Yetersiz veri · NO_INTERVAL]
  B -- evet --> C{Son bakım bilgisi var mı?}
  C -- hayır --> X2[Yetersiz veri · NO_LAST_SERVICE]
  C -- evet --> D[Kilometre boyutu]
  C -- evet --> E[Zaman boyutu]
  D --> D1{Güncel km var mı / ≥ 0?}
  D1 -- hayır --> D2[km: yetersiz · MILEAGE_MISSING]
  D1 -- evet --> D3{Son kayıt km > güncel km?}
  D3 -- evet --> D4[Güncel = kayıt km · uyarı]
  D3 -- hayır --> D5[kalan = sonraki − güncel → sınıflandır]
  D4 --> D5
  E --> E1[kalan gün → sınıflandır]
  D5 --> F[En ağır durum + triggeredBy]
  D2 --> F
  E1 --> F
  F --> G{Kilometre 30 günden eski mi?}
  G -- evet --> H[MILEAGE_STALE uyarısı]
  G -- hayır --> I[Sonuç]
  H --> I
```

## 3. Özel durumlar ve nasıl ele alındığı

| Durum | Davranış | Nerede |
|---|---|---|
| Eksik kilometre | Kilometre boyutu "yetersiz", zaman boyutu yine değerlendirilir | domain |
| Güncel olmayan kilometre (> 30 gün) | Durum hesaplanır, `MILEAGE_STALE` uyarısı + ana sayfa bandı + aylık hatırlatma bildirimi | domain, job |
| Negatif kilometre | API doğrulaması reddeder; alan katmanı da eksik sayar | zod + domain |
| Öncekinden düşük kilometre | 409 `MILEAGE_DECREASE:<mevcut>`; kullanıcı "düzeltme" işaretlerse kabul + geçmişte `correction` kaydı | services/mileage.ts |
| Yinelenen kayıt (aynı araç, kategori, gün, km) | 409 `DUPLICATE_RECORD`; kullanıcı "yine de kaydet" derse `force` | modules/maintenance.ts |
| Gelecek tarihli bakım | 400 `FUTURE_DATE` (saat dilimi için +1 gün tolerans) | modules/maintenance.ts |
| Geçmiş tarihli kayıtta daha yüksek km | Son kilometre okumasından sonra ise aracın kilometresi güncellenir; önceyse 400 `MILEAGE_INCONSISTENT` | modules/maintenance.ts |
| Tarih sırasına aykırı km | Kabul edilir, `MILEAGE_ORDER_INCONSISTENT` uyarısı | modules/maintenance.ts |
| Kayıt silme | Önbellek olmadığı için hatırlatma kalan kayıtlardan anında yeniden hesaplanır (entegrasyon testi var) | services/reminders.ts |
| Aralık değişimi | Anında yansır (birim + entegrasyon testi) | domain |
| İki eşiğin aynı anda aşılması | `triggeredBy = ['mileage','date']` (birim testi) | domain |

Uygulama kilometreyi kendiliğinden okumaz; tüm değerler kullanıcı girişidir (onboarding ve sihirbazda açıkça belirtilir).

## 4. Ek çıktılar

- **Bakım takip puanı (0–100)** = Σ ağırlık(durum) / plan sayısı × 100; ağırlıklar güncel 1, yaklaşıyor 0,8, zamanı geldi 0,4, gecikmiş 0. "Yetersiz veri" planları dışarıda bırakılır ve ayrıca gösterilir. Uygulamada puana dokununca formül ve sayılar açıklanır; **mekanik sağlık veya arıza olasılığı değildir**.
- **Ortalama günlük km** (≥ 7 gün arayla en az iki okuma): kilometre eşiğine ulaşılacak tarih *tahmini* olarak gösterilir ve öyle etiketlenir.

## 5. Bildirim üretimi (tekrarsız)

`services/reminder-job.ts` her araç için hatırlatmaları hesaplar; yaklaşıyor/zamanı geldi/gecikmiş durumları için `dedupeKey = maint:{araç}:{kategori}:{durum}:{döngü çapası}` ile bildirim oluşturur. Çapa son bakım kaydının kimliğidir; yeni bakım yeni döngü başlatır. Aynı durum aynı döngüde bir kez bildirilir (entegrasyon + emülatör testleri: iki kez çalıştırmada ikinci çalıştırma 0 yeni bildirim).
