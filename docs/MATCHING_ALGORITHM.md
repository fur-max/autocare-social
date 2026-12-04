# Benzer sorun eşleştirme motoru

Kaynak: `backend/src/domain/matching.ts`, `text.ts`, `symptoms.ts` · Testler: `matching.test.ts`, `text.test.ts`, `evaluation.test.ts` · Değerlendirme: `npm run evaluate:matching`.

Ücretli yapay zekâ API'si kullanılmaz; yöntem kural tabanlı, deterministik ve açıklanabilirdir.

## 1. Puan

```text
puan = Σ wᵢ · sᵢ / Σ wᵢ     i ∈ {marka, model, kilometre, belirti, yıl, motor}
varsayılan ağırlıklar: marka 0,15 · model 0,25 · kilometre 0,20 · belirti 0,40 · yıl 0 · motor 0
```

| Bileşen | Hesap |
|---|---|
| Marka | normalize anahtar eşitliği → 1 / 0 |
| Model | yalnızca marka da eşitse ve model anahtarı eşitse 1 |
| Kilometre | sürekli azalma `exp(−|Δkm| / 40.000)`; Δ=0 → 1, 20.000 → 0,61, 40.000 → 0,37. **Eksik kilometre 0 puan alır** (tam uyum sayılmaz) ve "kilometre bilinmiyor" diye açıklanır |
| Belirti | 0,60·kavram Jaccard + 0,15·koşul Jaccard + 0,25·metin Ochiai; iki tarafta da bilgi olmayan terim düşülür ve kalanlar yeniden normalize edilir |
| Yıl, motor | yapılandırmayla açılabilir (yıl: 6 yıllık doğrusal azalma; motor: aynı motor 1, aynı yakıt 0,5) |

Ağırlıklar ve tüm eşikler `MatchingConfig` ile merkezi olarak değiştirilebilir (`mergeMatchingConfig`).

**Belirti kapısı:** belirti bileşeni 0,12'nin altındaysa aday elenir. Bu olmadan "aynı araç, ilgisiz sorun" gönderileri (marka+model+km = 0,60) gerçekten benzer sorunların önüne geçer — değerlendirmede ölçüldü (aşağıda `no_symptom_gate`).

## 2. Türkçe metin işleme

1. Türkçe küçük harf (İ→i, I→ı) ve aksan katlama (ç ğ ı ö ş ü → c g i o s u)
2. Noktalama temizliği, belirteçlere ayırma, TR/EN durak kelimeleri ve salt sayılar çıkarılır
3. **5 karakterlik önek kökleme** ("titreşim", "titreşimi", "titreşimler" → "titre") — sözlük gerektirmeyen, Türkçe gibi bitişken dillerde bilinen bir temel yöntem
4. **Kavram tespiti:** 32 belirti etiketi ve 11 koşul için TR/EN eşanlamlılar (ör. titreşim · titreme · sallanma · vibrasyon · shudder). Bir eşanlamlı ifadesinin tüm kökleri metinde varsa kavram eklenir; böylece "frenlemede direksiyon sallanıyor" yazan gönderi, "Titreşim" etiketli gönderiyle `vibration` kavramını paylaşır.
5. Metin benzerliği: kök kümeleri üzerinde Otsuka–Ochiai (ikili kosinüs) `|A∩B| / √(|A|·|B|)`.

## 3. Kontrollü kapsam genişletme

```mermaid
flowchart TD
  Q[Sorgu gönderisi veya taslak] --> F[Özellik çıkarımı: normalize marka/model, kavramlar, koşullar, kökler]
  F --> S1[1. kapsam: aynı marka + model · son 250 gönderi]
  S1 --> R1{≥ k kabul edilebilir sonuç?}
  R1 -- evet --> OUT
  R1 -- hayır --> S2[2. kapsam: aynı marka]
  S2 --> R2{≥ k?}
  R2 -- evet --> OUT
  R2 -- hayır --> S3[3. kapsam: tüm araçlar · son 400]
  S3 --> OUT[Puanla → belirti kapısı → min puan 0,30 → sırala\n eşitlikte çözülmüş olan önce, sonra kimlik]
  OUT --> EXP[Gerekçe kodları: same_make_model, mileage_close Δkm, shared_symptoms, shared_conditions, similar_description]
```

Arayüz, gerekçe kodlarından şu cümleyi kurar: *"Bu gönderi aynı marka ve model, benzer kilometre (fark ~2.500 km) ve ortak belirtiler: Titreşim nedeniyle önerildi."* Kartta benzerlik yüzdesi, bileşen çubukları ve "teşhis değildir" uyarısı gösterilir. Yazar kilometresini gizlediyse Δkm 5.000'e yuvarlanır.

## 4. Akademik değerlendirme (sentetik veri)

**Veri seti:** `src/domain/evaluation.ts` deterministik olarak üretir. 12 gizli "kök neden" kümesi (eğilmiş disk, balans, klima gaz kaçağı, evaporatör kokusu, zayıf akü, alternatör, ateşleme bobini, gergi rulmanı, çift kavrama, EGR/DPF, soğutma, rot ayarı), küme başına 12 derlem gönderisi + 4 sorgu, 10 araç, kümeye özgü kilometre aralıkları, %10 eksik kilometre, TR ve EN farklı ifade varyantları. Bilinçli olarak karıştırılabilir kümeler var (disk ↔ balans: ikisi de titreşim; zayıf akü ↔ alternatör: ikisi de akü uyarısı). Motor küme etiketini görmez.

**Alaka:** aynı küme = alakalı. nDCG için kademeli kazanç: aynı küme + aynı model = 2, aynı küme = 1.

**Metrikler:** Precision@5, Recall@10, MRR, nDCG@5 (birim testleriyle doğrulanmış uygulama). 5 farklı tohum (2026, 7, 42, 1453, 1923) üzerinden ortalama ± standart sapma.

**Ölçülen sonuçlar** (`npm run evaluate:matching`, 2026-12-04; ham çıktı: `docs/evaluation/matching-results.json`):

| Yapılandırma | P@5 | Recall@10 | MRR | nDCG@5 |
|---|---|---|---|---|
| `default` (0,15/0,25/0,20/0,40, kavram tespiti, kapı) | 0,755 ± 0,022 | 0,598 ± 0,009 | 0,892 ± 0,033 | **0,788 ± 0,017** |
| `no_symptom_gate` | 0,433 ± 0,036 | 0,288 ± 0,013 | 0,769 ± 0,035 | 0,568 ± 0,027 |
| `symptom_only` (araç/km yok sayılır) | **0,909 ± 0,017** | **0,663 ± 0,020** | **0,997 ± 0,007** | 0,682 ± 0,017 |
| `uniform` (0,25 ×4) | 0,712 ± 0,017 | 0,576 ± 0,003 | 0,841 ± 0,027 | 0,760 ± 0,015 |
| `vehicle_heavy` (0,30/0,40/0,20/0,10) | 0,663 ± 0,013 | 0,542 ± 0,008 | 0,811 ± 0,021 | 0,724 ± 0,011 |
| `tags_only_no_text_concepts` | 0,849 ± 0,040 | 0,561 ± 0,014 | 0,950 ± 0,015 | 0,781 ± 0,013 |
| `text_only_baseline` (basit metin araması) | 0,774 ± 0,044 | 0,445 ± 0,047 | 0,984 ± 0,024 | 0,610 ± 0,032 |

### Yorum (güçlü ve zayıf yönler)

- **Belirti kapısı kritik:** kaldırıldığında P@5 0,755 → 0,433. Kapı, doğrusal ağırlıklandırmanın "aynı araç, ilgisiz sorun" zaafını gideriyor.
- **Varsayılan ağırlıklar, yalnızca "aynı kök neden" ölçülürken belirti-tek yapılandırmadan düşük P@5 veriyor.** Bunun nedeni etiket tanımı: sentetik veride kök neden araçtan büyük ölçüde bağımsız, bu yüzden araç ağırlığı farklı modeldeki aynı sorunu geriye itiyor. Aynı modeli ödüllendiren kademeli nDCG@5'te ise varsayılan yapılandırma en iyisi (0,788). Yani araç bileşeni "aynı arabadaki aynı sorun"u öne çıkarmak istendiğinde değerli; saf belirti eşleşmesi önemliyse belirti ağırlığı artırılmalı. Ağırlıklar bilinçli olarak ayarlanıp metrik şişirilmedi; tezde verilen başlangıç ağırlıkları korundu.
- **Kavram tespiti, P@5'te etiket-tek yapılandırmanın gerisinde (0,755'e karşı 0,849)** ama recall'ı artırıyor (0,598'e karşı 0,561). Eşanlamlı sözlüğün geniş ifadeleri ("fren", "ses") karıştırılabilir kümeler arasında gürültü yaratabiliyor; sözlüğün daraltılması gelecek çalışma.
- **Basit metin araması** MRR'de güçlü (ilk sonuç çoğunlukla doğru) ancak recall ve nDCG'de belirgin şekilde zayıf; farklı kelimelerle anlatılan aynı sorunları kaçırıyor.

### Geçerlilik tehditleri

- Veri **sentetiktir** ve ifade varyantlarını eşanlamlı sözlüğü yazan aynı ekip yazmıştır → sonuçlar gerçek kullanıcı gönderilerine göre muhtemelen iyimserdir.
- Derlem küçüktür (144 gönderi/tohum); gerçek ölçekte aday havuzu sınırlaması (250/400 son gönderi) recall'ı düşürebilir.
- Bu değerler gerçek kullanıcılar üzerinde ölçülmüş başarı oranları **değildir** ve öyle sunulmamalıdır.
