# Güvenlik ve gizlilik

Her madde için uygulandığı yer ve doğrulayan test belirtilmiştir.

| Konu | Uygulama | Doğrulama |
|---|---|---|
| **Kimlik doğrulama** | Her `/api/v1` isteğinde (health hariç) `Authorization: Bearer <Firebase ID token>`; `verifyIdToken(token, checkRevoked=true)` (`middleware/auth.ts`, `services/identity.ts`). Geliştirme modunda da atlama yok: token Auth emülatöründen gelir | Entegrasyon: token yok/geçersiz → 401. Emülatör: sahte JWT → 401 |
| **Üretim/geliştirme ayrımı** | `assertProductionSafety`: `NODE_ENV=production` iken emülatör adresi, bellek içi depo, yerel dosya depolama, log push, `demo-` proje veya demo seed varsa sunucu **başlamaz**. Mobilde `AppConfig.validate()` üretimde emülatör ve HTTP'yi reddeder | `auth-users.test.ts › environment safety` |
| **Yetkilendirme / roller** | Rol sunucudaki `users` belgesinden okunur; istemci yazamaz (Firestore kuralları kapalı, API gövdeleri `.strict()` → `role` alanı 400). `requireRole('moderator','admin')`; personel kısıtlama ve rol değiştirme yalnızca admin | `community.test.ts › moderation & roles`; `rejects mass assignment of role` |
| **IDOR/BOLA** | Tüm özel kaynaklar `ownerId` ile yüklenir; başka kullanıcıya ait kaynak **404** döner (var olup olmadığı sızdırılmaz) — araç, bakım, plan, hatırlatma, bildirim, aktif araç atama | `hides other users’ vehicles (BOLA/IDOR)`, `owner-only access to records`, emülatör `blocks access to another user’s private records` |
| **Girdi doğrulama** | Merkezi zod doğrulaması (gövde/sorgu/parametre), uzunluk ve aralık sınırları, bilinmeyen alanlar reddedilir; JSON gövdesi 200 KB sınırı | Çok sayıda 400 testi |
| **Rate limiting** | IP başına genel sınır (300/dk) + kullanıcı başına yazma sınırı (60/dk), `RATE_LIMITED` yanıtı | Yapılandırma ile; testlerde yüksek sınır |
| **Güvenli dosya yükleme** | `multer` bellek depolama, boyut sınırı (5 MB, `MAX_UPLOAD_BYTES`), **içerik imzası (magic bytes) ile tür tespiti** — istemcinin bildirdiği MIME/uzantı yok sayılır; JPEG/PNG/WebP/HEIC (+PDF belgeler); dosya adları rastgele UUID; yerel depolamada yol geçişi koruması; gönderi fotoğraflarının yalnızca kullanıcının kendi yüklemeleri olması zorunlu | `accepts a real image and rejects a disguised file`, `enforces the size limit`, `foreign photo URL` |
| **Zararlı/uygunsuz içerik** | Bildirme (kullanıcı başına hedef başına tek), moderatör kaldırma/geri alma, kullanıcı kısıtlama (oturumlar iptal edilir), işlem günlüğü | `moderator removes a reported post…` |
| **Kişisel veri maskeleme** | Gönderi/yanıt/çözüm metinlerinde e-posta, telefon, TR plaka ve şasi no (VIN) otomatik maskelenir (`domain/pii.ts`); kullanıcıya bildirilir | `pii.test.ts`, `masks personal data` |
| **Veri minimizasyonu (KVKK)** | E-posta/şifre uygulama veritabanında yok (Firebase Auth); toplulukta yalnızca marka/model/yıl/motor/yakıt/şanzıman; plaka ve not yalnızca sahibine; topluluk adı "Ad S." biçiminde; kilometre gizlenebilir | `never stores the e-mail in the profile`, `public profile hides private data`, `hides mileage when the author disabled it` |
| **Loglarda maskeleme** | pino `redact`: authorization, cookie, password, token, email, plate, phone alanları `[redacted]`; istek logları yalnızca method+url+status | `utils/logger.ts` |
| **Token saklama (mobil)** | Firebase oturumu Android Keystore destekli şifreli depoda / iOS Keychain'de (`flutter_secure_storage`); tercihler (tema/dil) ayrı. Çıkışta oturum ve kullanıcı önbelleği silinir | `core/security/secure_session_store.dart` |
| **Ağ** | Üretimde yalnızca HTTPS; Android `network_security_config.xml` düz HTTP'ye yalnızca `10.0.2.2/localhost/127.0.0.1` (geliştirme) için izin verir; `allowBackup=false` | manifest |
| **Hesap silme** | `DELETE /users/me` + `{"confirm":"DELETE"}`: özel veriler, kendi gönderiler, dosyalar silinir; başkalarının gönderilerindeki yanıtlar anonimleşir; Firebase Auth hesabı silinir; tekrar çağrılabilir (kısmi hata sonrası) | `account deletion` (entegrasyon + emülatör) |
| **Verilere erişim hakkı** | Kullanıcı tüm araç/bakım/kilometre/bildirim verisini uygulamada görür ve düzenler | — |
| **Firestore kuralları** | Tüm istemci erişimi kapalı (`firebase/firestore.rules`); Storage kuralları da kapalı | Emülatör: istemci token'ıyla okuma ve `role: admin` yazma denemesi → 403 |
| **API anahtarları** | Kaynak kodda gizli anahtar yok; `.env` ve servis hesabı dosyaları `.gitignore`'da; mobil Firebase Web API anahtarı `--dart-define` ile verilir (gizli değildir ama koda gömülmez) | `.gitignore` |
| **Bağımlılık güvenliği** | `npm run audit` (prod bağımlılıkları); `flutter pub outdated` | Bu ortamda `npm audit` uç noktası ağ hatası verdi — TEST_RESULTS.md |
| **Güvenli hata yanıtları** | Beklenmeyen hatalarda yığın izi dönmez (`INTERNAL`), istek kimliği döner; mobilde ham hata metni gösterilmez (`describeError`) | `unit_test.dart › describeError never leaks raw text` |

## Kritik güvenlik konularında kullanıcı uyarıları

Fren, direksiyon ve lastik kategorilerindeki gönderilerde, topluluk akışında ve gönderi oluşturma ekranında "topluluk deneyimleri profesyonel servis teşhisinin yerine geçmez" uyarısı gösterilir. Benzer sorun puanı her yerde "teşhis değildir" notuyla sunulur.

## Bilinen sınırlamalar

- PII maskeleme düzenli ifadelere dayanır; her biçimi yakalayamaz (moderasyon ikinci savunma hattıdır).
- Rate limiter bellek içidir; birden çok sunucu örneğinde ortak depo (Redis vb.) gerekir.
- Sunucu tarafı virüs taraması yoktur; yalnızca imza tabanlı tür denetimi vardır.
- KVKK açısından hukuki uygunluk denetimi yapılmamıştır; aydınlatma metinleri taslaktır.
