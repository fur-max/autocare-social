# AutoCare Social

Araç sahiplerinin bakım geçmişini yönettiği, yaklaşan bakımları kilometre **ve** tarihe göre takip ettiği, yaşadığı sorunları yapılandırılmış biçimde paylaştığı ve benzer araç sahiplerinin deneyimlerinden **açıklanabilir bir eşleştirme motoru** ile yararlandığı mobil platform.

> İstanbul Beykent Üniversitesi · Bilgisayar Mühendisliği lisans projesi
> Ekip: Furkan Doğan, Sercan Gönlüşen, Cihat Bartık · Danışman: Fuat Candan

## Bileşenler

| Klasör | İçerik |
|---|---|
| `mobile/` | Flutter 3.50 uygulaması (Android + iOS kaynak kodu), Riverpod, GoRouter, Dio, TR/EN |
| `backend/` | Node.js + Express + TypeScript REST API, Firebase Admin SDK, OpenAPI/Swagger |
| `firebase/` | Firestore/Storage güvenlik kuralları ve indeksler (`firebase.json` kökte) |
| `docs/` | Akademik ve teknik dokümantasyon, diyagramlar, test sonuçları |

## Hızlı başlangıç (yerel geliştirme / demo)

Gereksinimler: Node.js ≥ 20, JDK 21 (Firebase emülatörleri için), Flutter 3.50, Android SDK. Ayrıntılar: [docs/INSTALLATION.md](docs/INSTALLATION.md).

```bash
# 1) Firebase emülatörleri (Auth + Firestore) — kimlik bilgisi gerekmez (demo-autocare projesi)
npm i -g firebase-tools
firebase emulators:start --only auth,firestore --project demo-autocare

# 2) Backend
cd backend
cp .env.example .env
npm install
npm run seed -- --reset      # sentetik demo verisi + demo hesapları
npm run dev                  # http://localhost:8081 · Swagger: http://localhost:8081/docs

# 3) Mobil uygulama (Android emülatörü host makineye 10.0.2.2 üzerinden erişir)
cd mobile
flutter pub get
flutter run
```

Demo hesapları (tümünün şifresi `AutoCare-Demo-2026`, yalnızca emülatörde vardır):
`ece@demo.autocare.dev` (Golf sahibi, zengin bakım geçmişi), `moderator@demo.autocare.dev`, `admin@demo.autocare.dev` ve diğerleri — bkz. [docs/DEMO_GUIDE.md](docs/DEMO_GUIDE.md).

## Kalite komutları

```bash
cd backend && npm run typecheck && npm run lint && npm test && npm run build
cd backend && npm run test:emulator        # emülatörler açıkken
cd backend && npm run evaluate:matching    # eşleştirme motoru metrikleri (sentetik veri)
cd mobile  && flutter analyze && flutter test && flutter build apk --release
```

Gerçekten çalıştırılmış sonuçlar: [docs/TEST_RESULTS.md](docs/TEST_RESULTS.md). Güncel durum: [PROJECT_STATUS.md](PROJECT_STATUS.md).

## Önemli notlar

- Demo verileri (kullanıcılar, araçlar, bakım kayıtları, gönderiler) **tamamen sentetiktir**.
- Bakım takip puanı aracın mekanik sağlığını değil, kayıtlı bakım planlarının güncelliğini gösterir.
- Benzer sorun puanı bir sıralama sinyalidir; teşhis veya çözüm başarı olasılığı değildir.
- Topluluk deneyimleri profesyonel servis teşhisinin yerine geçmez.
- Uygulamanın KVKK'ya tam uyumu hukuki olarak denetlenmemiştir.
