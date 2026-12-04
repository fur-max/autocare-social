/**
 * SYNTHETIC DEMO DATA — written by the project team for presentations and development.
 * None of these users, vehicles, maintenance records, posts or replies are real, and none of
 * the "solutions" are verified workshop data. Every seeded post and reply is flagged
 * `isDemo: true` and the app shows a "demo content" badge on them.
 *
 * Dates are expressed as "days before the seeding moment" so reminders always look current.
 */
import type { FuelType, Transmission } from '../types/models';

export const DEMO_PASSWORD = 'AutoCare-Demo-2026';

export interface DemoUser {
  uid: string;
  email: string;
  firstName: string;
  lastName: string;
  username: string;
  role: 'user' | 'moderator' | 'admin';
  bio: string | null;
}

export const DEMO_USERS: DemoUser[] = [
  { uid: 'demo-user-ece', email: 'ece@demo.autocare.dev', firstName: 'Ece', lastName: 'Aydın', username: 'ece.aydin', role: 'user', bio: 'Golf 7 ile şehir içi ve hafta sonu Ege yolları.' },
  { uid: 'demo-user-mert', email: 'mert@demo.autocare.dev', firstName: 'Mert', lastName: 'Kaya', username: 'mertkaya', role: 'user', bio: 'Clio sahibi, bakımlarımı kendim takip ederim.' },
  { uid: 'demo-user-selin', email: 'selin@demo.autocare.dev', firstName: 'Selin', lastName: 'Demir', username: 'selin_d', role: 'user', bio: null },
  { uid: 'demo-user-burak', email: 'burak@demo.autocare.dev', firstName: 'Burak', lastName: 'Şahin', username: 'buraksahin', role: 'user', bio: 'C200 ve uzun yol.' },
  { uid: 'demo-user-zeynep', email: 'zeynep@demo.autocare.dev', firstName: 'Zeynep', lastName: 'Çelik', username: 'zeynepc', role: 'user', bio: 'Corolla hibrit, düşük tüketim meraklısı.' },
  { uid: 'demo-user-can', email: 'can@demo.autocare.dev', firstName: 'Can', lastName: 'Yıldız', username: 'canyildiz', role: 'user', bio: null },
  { uid: 'demo-user-deniz', email: 'deniz@demo.autocare.dev', firstName: 'Deniz', lastName: 'Arslan', username: 'deniz.arslan', role: 'user', bio: 'Civic FC5, ilk arabam.' },
  { uid: 'demo-mod', email: 'moderator@demo.autocare.dev', firstName: 'Ayşe', lastName: 'Moderatör', username: 'ayse_mod', role: 'moderator', bio: 'Topluluk moderatörü (demo hesap).' },
  { uid: 'demo-admin', email: 'admin@demo.autocare.dev', firstName: 'Admin', lastName: 'Demo', username: 'autocare_admin', role: 'admin', bio: 'Yönetici (demo hesap).' },
];

export interface DemoRecord {
  category: string;
  daysAgo: number;
  mileage: number;
  service: string | null;
  cost: number | null;
  notes?: string;
}

export interface DemoPlan {
  category: string;
  intervalKm: number | null;
  intervalMonths: number | null;
}

export interface DemoVehicle {
  key: string;
  ownerUid: string;
  make: string;
  model: string;
  year: number;
  trim: string | null;
  engine: string;
  fuelType: FuelType;
  transmission: Transmission;
  color: string;
  mileage: number;
  mileageDaysAgo: number;
  plate: string | null;
  mileageHistory: Array<[daysAgo: number, mileage: number]>;
  records: DemoRecord[];
  plans: DemoPlan[];
}

const commonPlans: DemoPlan[] = [
  { category: 'engine_oil', intervalKm: 10_000, intervalMonths: 12 },
  { category: 'oil_filter', intervalKm: 10_000, intervalMonths: 12 },
  { category: 'air_filter', intervalKm: 20_000, intervalMonths: 24 },
  { category: 'cabin_filter', intervalKm: 15_000, intervalMonths: 12 },
  { category: 'brake_fluid', intervalKm: null, intervalMonths: 24 },
  { category: 'inspection', intervalKm: null, intervalMonths: 24 },
];

export const DEMO_VEHICLES: DemoVehicle[] = [
  {
    key: 'golf', ownerUid: 'demo-user-ece', make: 'Volkswagen', model: 'Golf', year: 2018, trim: 'Highline', engine: '1.4 TSI', fuelType: 'gasoline', transmission: 'dct', color: 'Lapiz mavi',
    mileage: 96_400, mileageDaysAgo: 4, plate: '35 ECE 018',
    mileageHistory: [[400, 78_200], [300, 83_900], [200, 88_600], [120, 92_100], [60, 94_300], [4, 96_400]],
    records: [
      { category: 'periodic', daysAgo: 330, mileage: 85_100, service: 'Yetkili servis — İzmir', cost: 7_850, notes: '85.000 km periyodik bakım, yağ + filtreler.' },
      { category: 'engine_oil', daysAgo: 330, mileage: 85_100, service: 'Yetkili servis — İzmir', cost: null, notes: '5W-30 VW 504.00' },
      { category: 'oil_filter', daysAgo: 330, mileage: 85_100, service: 'Yetkili servis — İzmir', cost: null },
      { category: 'air_filter', daysAgo: 330, mileage: 85_100, service: 'Yetkili servis — İzmir', cost: 650 },
      { category: 'cabin_filter', daysAgo: 330, mileage: 85_100, service: 'Yetkili servis — İzmir', cost: 480 },
      { category: 'brake_pads', daysAgo: 150, mileage: 91_200, service: 'Özel servis — Bornova', cost: 3_400, notes: 'Ön balatalar. Diskler ölçüldü, sınırda.' },
      { category: 'tires', daysAgo: 40, mileage: 95_000, service: 'Lastikçi', cost: 9_600, notes: '4 adet yaz lastiği 225/45 R17' },
      { category: 'alignment', daysAgo: 40, mileage: 95_000, service: 'Lastikçi', cost: 900 },
      { category: 'brake_fluid', daysAgo: 760, mileage: 72_300, service: 'Yetkili servis — İzmir', cost: 950 },
      { category: 'inspection', daysAgo: 700, mileage: 74_000, service: 'TÜVTÜRK', cost: 1_300 },
      { category: 'battery', daysAgo: 520, mileage: 79_800, service: 'Akücü', cost: 3_900, notes: '60 Ah start-stop uyumlu' },
    ],
    plans: [...commonPlans, { category: 'brake_pads', intervalKm: 30_000, intervalMonths: null }, { category: 'tires', intervalKm: 40_000, intervalMonths: 60 }, { category: 'alignment', intervalKm: 15_000, intervalMonths: 12 }, { category: 'battery', intervalKm: null, intervalMonths: 48 }, { category: 'transmission', intervalKm: 60_000, intervalMonths: 60 }],
  },
  {
    key: 'clio', ownerUid: 'demo-user-mert', make: 'Renault', model: 'Clio', year: 2019, trim: 'Touch', engine: '1.5 dCi', fuelType: 'diesel', transmission: 'manual', color: 'Beyaz',
    mileage: 128_900, mileageDaysAgo: 45, plate: '34 MRT 19',
    mileageHistory: [[380, 104_000], [250, 113_500], [130, 121_800], [45, 128_900]],
    records: [
      { category: 'periodic', daysAgo: 240, mileage: 115_600, service: 'Özel servis — Kartal', cost: 5_200 },
      { category: 'engine_oil', daysAgo: 240, mileage: 115_600, service: 'Özel servis — Kartal', cost: null },
      { category: 'oil_filter', daysAgo: 240, mileage: 115_600, service: 'Özel servis — Kartal', cost: null },
      { category: 'fuel_filter', daysAgo: 240, mileage: 115_600, service: 'Özel servis — Kartal', cost: 850 },
      { category: 'timing_belt', daysAgo: 600, mileage: 92_000, service: 'Özel servis — Kartal', cost: 8_900, notes: 'Triger seti + devirdaim' },
      { category: 'battery', daysAgo: 1_300, mileage: 40_000, service: null, cost: 2_100 },
      { category: 'inspection', daysAgo: 720, mileage: 88_000, service: 'TÜVTÜRK', cost: 1_100 },
    ],
    plans: [...commonPlans, { category: 'fuel_filter', intervalKm: 40_000, intervalMonths: 48 }, { category: 'timing_belt', intervalKm: 90_000, intervalMonths: 60 }, { category: 'battery', intervalKm: null, intervalMonths: 48 }],
  },
  {
    key: 'bmw', ownerUid: 'demo-user-selin', make: 'BMW', model: '3 Serisi (320i)', year: 2016, trim: 'Sport Line', engine: '320i 1.6', fuelType: 'gasoline', transmission: 'automatic', color: 'Siyah',
    mileage: 142_300, mileageDaysAgo: 10, plate: null,
    mileageHistory: [[300, 131_000], [150, 137_200], [10, 142_300]],
    records: [
      { category: 'engine_oil', daysAgo: 200, mileage: 134_900, service: 'BMW uzmanı — Ataşehir', cost: 4_300 },
      { category: 'oil_filter', daysAgo: 200, mileage: 134_900, service: 'BMW uzmanı — Ataşehir', cost: null },
      { category: 'spark_plugs', daysAgo: 420, mileage: 126_000, service: 'BMW uzmanı — Ataşehir', cost: 3_200 },
      { category: 'coolant', daysAgo: 900, mileage: 105_000, service: null, cost: 1_400 },
      { category: 'transmission', daysAgo: 500, mileage: 122_000, service: 'Şanzıman servisi', cost: 9_800, notes: 'ZF 8HP yağ ve karter değişimi' },
    ],
    plans: [...commonPlans, { category: 'spark_plugs', intervalKm: 40_000, intervalMonths: 48 }, { category: 'coolant', intervalKm: 60_000, intervalMonths: 48 }, { category: 'transmission', intervalKm: 60_000, intervalMonths: 60 }],
  },
  {
    key: 'c200', ownerUid: 'demo-user-burak', make: 'Mercedes-Benz', model: 'C 200', year: 2017, trim: 'AMG', engine: 'C 200 2.0', fuelType: 'gasoline', transmission: 'automatic', color: 'Gri',
    mileage: 118_700, mileageDaysAgo: 2, plate: null,
    mileageHistory: [[250, 101_000], [120, 110_500], [2, 118_700]],
    records: [
      { category: 'periodic', daysAgo: 160, mileage: 109_800, service: 'Yetkili servis — Ankara', cost: 11_400, notes: 'B servisi' },
      { category: 'engine_oil', daysAgo: 160, mileage: 109_800, service: 'Yetkili servis — Ankara', cost: null },
      { category: 'brake_discs', daysAgo: 60, mileage: 115_900, service: 'Özel servis', cost: 12_500, notes: 'Ön disk + balata' },
      { category: 'brake_pads', daysAgo: 60, mileage: 115_900, service: 'Özel servis', cost: null },
      { category: 'ac_service', daysAgo: 400, mileage: 96_000, service: 'Klima servisi', cost: 1_800 },
    ],
    plans: [...commonPlans, { category: 'ac_service', intervalKm: null, intervalMonths: 24 }, { category: 'brake_pads', intervalKm: 35_000, intervalMonths: null }],
  },
  {
    key: 'corolla', ownerUid: 'demo-user-zeynep', make: 'Toyota', model: 'Corolla', year: 2021, trim: 'Flame X-Pack', engine: '1.8 Hybrid', fuelType: 'hybrid', transmission: 'cvt', color: 'Kırmızı',
    mileage: 61_200, mileageDaysAgo: 20, plate: null,
    mileageHistory: [[360, 44_000], [180, 52_800], [20, 61_200]],
    records: [
      { category: 'periodic', daysAgo: 190, mileage: 50_000, service: 'Yetkili servis — Bursa', cost: 6_100 },
      { category: 'engine_oil', daysAgo: 190, mileage: 50_000, service: 'Yetkili servis — Bursa', cost: null },
      { category: 'cabin_filter', daysAgo: 190, mileage: 50_000, service: 'Yetkili servis — Bursa', cost: null },
    ],
    plans: [{ category: 'engine_oil', intervalKm: 15_000, intervalMonths: 12 }, { category: 'periodic', intervalKm: 15_000, intervalMonths: 12 }, { category: 'cabin_filter', intervalKm: 15_000, intervalMonths: 12 }],
  },
  {
    key: 'i20', ownerUid: 'demo-user-can', make: 'Hyundai', model: 'i20', year: 2020, trim: 'Style', engine: '1.4 MPI', fuelType: 'gasoline', transmission: 'automatic', color: 'Gümüş',
    mileage: 54_800, mileageDaysAgo: 75, plate: null,
    mileageHistory: [[400, 41_000], [75, 54_800]],
    records: [
      { category: 'engine_oil', daysAgo: 420, mileage: 40_500, service: 'Yetkili servis', cost: 3_300 },
      { category: 'battery', daysAgo: 30, mileage: 54_800, service: 'Akücü', cost: 3_100, notes: 'Akü uyarısı sonrası değişim' },
    ],
    plans: [{ category: 'engine_oil', intervalKm: 10_000, intervalMonths: 12 }, { category: 'inspection', intervalKm: null, intervalMonths: 24 }],
  },
  {
    key: 'civic', ownerUid: 'demo-user-deniz', make: 'Honda', model: 'Civic', year: 2017, trim: 'Executive', engine: '1.6 i-VTEC', fuelType: 'lpg', transmission: 'cvt', color: 'Beyaz',
    mileage: 133_000, mileageDaysAgo: 8, plate: null,
    mileageHistory: [[260, 118_000], [100, 127_500], [8, 133_000]],
    records: [
      { category: 'engine_oil', daysAgo: 110, mileage: 127_000, service: 'Özel servis', cost: 2_900 },
      { category: 'spark_plugs', daysAgo: 300, mileage: 117_000, service: 'LPG servisi', cost: 1_900, notes: 'LPG kullanımı nedeniyle daha sık buji kontrolü' },
      { category: 'transmission', daysAgo: 700, mileage: 98_000, service: 'Yetkili servis', cost: 4_800 },
    ],
    plans: [{ category: 'engine_oil', intervalKm: 10_000, intervalMonths: 12 }, { category: 'spark_plugs', intervalKm: 20_000, intervalMonths: 24 }, { category: 'transmission', intervalKm: 40_000, intervalMonths: 48 }],
  },
  {
    key: 'golf2', ownerUid: 'demo-user-burak', make: 'Volkswagen', model: 'Golf', year: 2016, trim: 'Comfortline', engine: '1.6 TDI', fuelType: 'diesel', transmission: 'dct', color: 'Gri',
    mileage: 171_000, mileageDaysAgo: 12, plate: null,
    mileageHistory: [[200, 160_000], [12, 171_000]],
    records: [{ category: 'engine_oil', daysAgo: 150, mileage: 163_000, service: 'Özel servis', cost: 3_100 }],
    plans: [{ category: 'engine_oil', intervalKm: 10_000, intervalMonths: 12 }],
  },
];

export interface DemoReply {
  authorUid: string;
  body: string;
  daysAgo: number;
  helpfulFrom?: string[];
}

export interface DemoPost {
  key: string;
  authorUid: string;
  vehicleKey: string;
  type: 'issue' | 'solution' | 'maintenance' | 'question';
  title: string;
  body: string;
  category: string;
  tags: string[];
  conditions: string[];
  mileage: number;
  serviceAction?: string;
  outcome?: string;
  solution?: string;
  daysAgo: number;
  replies: DemoReply[];
  helpfulFrom?: string[];
  savedBy?: string[];
}

export const DEMO_POSTS: DemoPost[] = [
  {
    key: 'golf-brake-vibration', authorUid: 'demo-user-burak', vehicleKey: 'golf2', type: 'issue',
    title: 'Fren yaparken direksiyonda titreşim', category: 'brakes', tags: ['vibration'], conditions: ['braking', 'highway'], mileage: 168_500,
    body: 'Otoyolda 100 km/s üzerinden fren yaptığımda direksiyon belirgin şekilde titriyor. Şehir içinde düşük hızda pek hissetmiyorum. Balatalar 20 bin km önce değişti.',
    solution: 'Ön diskler ölçüldü, yüzeyde eğilme (salgı) vardı. Disk + balata takımı değişti, rot-balans yapıldı; titreşim tamamen geçti.',
    serviceAction: 'Disk salgı ölçümü, ön disk ve balata değişimi', outcome: 'Titreşim geçti', daysAgo: 95,
    replies: [
      { authorUid: 'demo-user-ece', body: 'Bizde de aynısı olmuştu, diskler eğilmişti. Sadece balata değişince geçmiyor, diskleri de ölçtürün.', daysAgo: 94, helpfulFrom: ['demo-user-burak', 'demo-user-can'] },
      { authorUid: 'demo-user-selin', body: 'Jant ve balans da kontrol edilsin; yüksek hızda direksiyon titremesi balanstan da olabiliyor.', daysAgo: 93 },
    ],
    helpfulFrom: ['demo-user-ece', 'demo-user-mert', 'demo-user-deniz'], savedBy: ['demo-user-ece'],
  },
  {
    key: 'golf-dsg-jerk', authorUid: 'demo-user-ece', vehicleKey: 'golf', type: 'issue',
    title: 'DSG şanzıman 1-2 geçişinde silkeleme', category: 'transmission', tags: ['transmission_jerk'], conditions: ['acceleration', 'cold_start'], mileage: 94_000,
    body: 'Sabah soğukken trafikte kalkışta 1’den 2’ye geçerken araç silkeleniyor. Motor ısınınca azalıyor ama tamamen geçmiyor. 7 ileri kuru kavramalı DSG.',
    daysAgo: 30,
    replies: [
      { authorUid: 'demo-user-burak', body: 'Bizim Golf’te mekatronik adaptasyonu sıfırlatınca belirgin şekilde düzeldi. Önce adaptasyon denensin derim.', daysAgo: 29, helpfulFrom: ['demo-user-ece'] },
      { authorUid: 'demo-user-mert', body: 'Kavrama seti aşınmış olabilir, test sürüşünde ölçüm değerlerine baktırın.', daysAgo: 27 },
    ],
    helpfulFrom: ['demo-user-burak'], savedBy: ['demo-user-burak', 'demo-user-selin'],
  },
  {
    key: 'clio-cold-noise', authorUid: 'demo-user-mert', vehicleKey: 'clio', type: 'issue',
    title: 'Soğuk motorda ilk çalıştırmada tıkırtı sesi', category: 'engine', tags: ['cold_start_noise', 'engine_knock'], conditions: ['cold_start'], mileage: 127_500,
    body: 'Kış aylarında sabah ilk çalıştırmada motordan 5-10 saniye süren tıkırtı geliyor, sonra kayboluyor. Yağ seviyesi normal. Triger 35 bin km önce değişti.',
    daysAgo: 52,
    replies: [
      { authorUid: 'demo-user-deniz', body: 'Hidrolik itecekler olabilir, doğru viskozitede yağ kullanıldığından emin olun.', daysAgo: 50, helpfulFrom: ['demo-user-mert'] },
      { authorUid: 'demo-user-can', body: 'Benzer ses bende gergi rulmanından geliyordu. Triger setinde gergi de değişti mi?', daysAgo: 48 },
    ],
  },
  {
    key: 'clio-cold-noise-solved', authorUid: 'demo-user-can', vehicleKey: 'i20', type: 'solution',
    title: 'Sabah soğuk çalıştırmada ses — çözüm: gergi rulmanı', category: 'engine', tags: ['cold_start_noise'], conditions: ['cold_start'], mileage: 52_000,
    body: 'Soğuk havada ilk çalıştırmada motor önünden gelen ses birkaç saniye sürüyordu. Servis kayış gergi rulmanını değiştirdi.',
    serviceAction: 'Alternatör kayışı gergi rulmanı değişimi', outcome: 'Ses tamamen kesildi', daysAgo: 140,
    replies: [{ authorUid: 'demo-user-mert', body: 'Teşekkürler, bende de bakılmasını isteyeceğim.', daysAgo: 51 }],
    helpfulFrom: ['demo-user-mert'],
  },
  {
    key: 'c200-ac-weak', authorUid: 'demo-user-burak', vehicleKey: 'c200', type: 'issue',
    title: 'Klima performansı düştü, yazın yeterince soğutmuyor', category: 'climate', tags: ['weak_ac'], conditions: ['ac_on', 'idle'], mileage: 117_000,
    body: 'Özellikle trafikte beklerken klima ılık hava üflemeye başlıyor. Yolda giderken biraz daha iyi. Son klima bakımı 1 yıldan uzun süre önce yapıldı.',
    solution: 'Gaz eksikti; kaçak testinde kondanser bağlantısında sızıntı bulundu. Conta değişip gaz dolumu yapıldı.',
    serviceAction: 'Kaçak testi, kondanser contası, gaz dolumu', outcome: 'Soğutma normale döndü', daysAgo: 70,
    replies: [{ authorUid: 'demo-user-zeynep', body: 'Kondanser fanı da çalışıyor mu kontrol edin, beklerken soğutmama genelde fanla ilgili oluyor.', daysAgo: 69, helpfulFrom: ['demo-user-burak'] }],
    helpfulFrom: ['demo-user-zeynep', 'demo-user-selin'],
  },
  {
    key: 'corolla-ac', authorUid: 'demo-user-zeynep', vehicleKey: 'corolla', type: 'question',
    title: 'Klima açınca kötü koku geliyor', category: 'climate', tags: ['ac_smell'], conditions: ['ac_on'], mileage: 60_500,
    body: 'Klimayı ilk açtığımda rutubet kokusu geliyor. Polen filtresi 10 bin km önce değişti. Evaporatör temizliği gerekir mi?',
    daysAgo: 12,
    replies: [{ authorUid: 'demo-user-burak', body: 'Park etmeden birkaç dakika önce klimayı kapatıp fanı açık bırakmak nemi azaltıyor. Koku geçmezse evaporatör temizliği yaptırın.', daysAgo: 11 }],
  },
  {
    key: 'i20-battery', authorUid: 'demo-user-can', vehicleKey: 'i20', type: 'issue',
    title: 'Gösterge panelinde akü uyarısı yanıyor', category: 'electrical', tags: ['battery_warning'], conditions: ['constant'], mileage: 54_600,
    body: 'Sürüş sırasında akü (şarj) lambası yanıp sönüyor. Araç zor çalışmaya başladı. Akü 4 yaşında.',
    solution: 'Akü testinde akü zayıf çıktı, şarj sistemi normaldi. Akü değişti, uyarı bir daha yanmadı.',
    serviceAction: 'Akü ve şarj testi, akü değişimi', outcome: 'Uyarı geçti', daysAgo: 33,
    replies: [{ authorUid: 'demo-user-deniz', body: 'Alternatör çıkış voltajını da ölçtürün; sadece akü değişip alternatör sorunluysa yeni akü de bitiyor.', daysAgo: 32, helpfulFrom: ['demo-user-can'] }],
    helpfulFrom: ['demo-user-deniz'],
  },
  {
    key: 'golf-battery', authorUid: 'demo-user-ece', vehicleKey: 'golf', type: 'issue',
    title: 'Start-stop çalışmıyor ve akü uyarısı veriyor', category: 'electrical', tags: ['battery_warning', 'battery_drain'], conditions: ['cold_start'], mileage: 81_000,
    body: 'Soğuk sabahlarda start-stop devre dışı kalıyor ve ekranda akü uyarısı çıkıyor. Akü 5 yaşındaydı.',
    solution: 'Start-stop uyumlu (EFB) akü takıldı ve akü kodlaması yapıldı. Kodlama yapılmayınca uyarı devam ediyormuş.',
    serviceAction: 'EFB akü değişimi ve kodlama', outcome: 'Uyarı ve start-stop sorunu çözüldü', daysAgo: 520,
    replies: [],
    helpfulFrom: ['demo-user-can'], savedBy: ['demo-user-can'],
  },
  {
    key: 'bmw-rough-idle', authorUid: 'demo-user-selin', vehicleKey: 'bmw', type: 'issue',
    title: 'Rölantide devir dalgalanıyor, arada tekliyor', category: 'engine', tags: ['rough_idle', 'misfire'], conditions: ['idle'], mileage: 141_000,
    body: 'Işıkta beklerken devir 600-900 arasında oynuyor ve araç hafifçe sarsılıyor. Bir kez motor arıza lambası yandı sonra söndü.',
    daysAgo: 9,
    replies: [
      { authorUid: 'demo-user-burak', body: 'N13 motorda ateşleme bobini ve buji kontrolü ilk bakılacak yer. Hata kodu okuttunuz mu?', daysAgo: 8, helpfulFrom: ['demo-user-selin'] },
      { authorUid: 'demo-user-deniz', body: 'Emme manifoldu vakum kaçağı da rölantiyi oynatabiliyor.', daysAgo: 7 },
    ],
    savedBy: ['demo-user-burak'],
  },
  {
    key: 'bmw-rough-idle-solved', authorUid: 'demo-user-burak', vehicleKey: 'c200', type: 'solution',
    title: 'Rölanti düzensizliği — ateşleme bobini değişimi ile çözüldü', category: 'engine', tags: ['rough_idle', 'misfire', 'check_engine'], conditions: ['idle'], mileage: 104_000,
    body: 'Rölantide sarsıntı ve tekleme vardı, motor arıza lambası yandı. Hata kodu 3. silindir ateşleme hatasını gösterdi.',
    serviceAction: '3. silindir ateşleme bobini ve bujiler değişti', outcome: 'Rölanti düzeldi, lamba sönmedi', daysAgo: 210,
    replies: [], helpfulFrom: ['demo-user-selin'],
  },
  {
    key: 'civic-idle-lpg', authorUid: 'demo-user-deniz', vehicleKey: 'civic', type: 'issue',
    title: 'LPG’de rölanti düzensiz, benzinde sorun yok', category: 'fuel', tags: ['rough_idle'], conditions: ['idle', 'hot_engine'], mileage: 132_500,
    body: 'Araç LPG’ye geçince rölantide devir düşüp yükseliyor, benzinde tamamen normal. LPG filtreleri ne zaman değişti hatırlamıyorum.',
    daysAgo: 6, replies: [{ authorUid: 'demo-user-mert', body: 'LPG gaz ve sıvı faz filtreleri ile enjektör ayarı kontrol edilsin, beyin ayarı da gerekebilir.', daysAgo: 5 }],
  },
  {
    key: 'civic-steering-vibration', authorUid: 'demo-user-deniz', vehicleKey: 'civic', type: 'issue',
    title: 'Yüksek hızda direksiyon titremesi', category: 'steering_suspension', tags: ['vibration'], conditions: ['highway'], mileage: 130_000,
    body: '110-120 km/s civarında direksiyonda titreşim başlıyor, frene basmadan da oluyor. Kış lastiklerini yeni taktırdım.',
    solution: 'Ön sol jantta balans ağırlığı düşmüş. Balans yeniden yapıldı, titreşim geçti.',
    serviceAction: 'Balans', outcome: 'Titreşim geçti', daysAgo: 60,
    replies: [{ authorUid: 'demo-user-burak', body: 'Lastik değişiminden sonra başladıysa büyük ihtimalle balans.', daysAgo: 59, helpfulFrom: ['demo-user-deniz'] }],
  },
  {
    key: 'clio-fuel', authorUid: 'demo-user-mert', vehicleKey: 'clio', type: 'issue',
    title: 'Yakıt tüketimi son aylarda belirgin arttı', category: 'fuel', tags: ['high_fuel_consumption', 'power_loss'], conditions: ['constant'], mileage: 126_000,
    body: 'Karma kullanımda 4.8 lt/100 km yakarken şu an 6 litreye çıktı. Çekişte de hafif düşüş var. Hava filtresi bir yıldır değişmedi.',
    daysAgo: 80,
    replies: [
      { authorUid: 'demo-user-selin', body: 'Lastik basınçları ve hava filtresi en ucuz kontroller, önce onlara bakın.', daysAgo: 79 },
      { authorUid: 'demo-user-burak', body: 'dCi’de EGR ve partikül tıkanıklığı tüketimi artırabiliyor, arıza tespit cihazına bağlatın.', daysAgo: 77, helpfulFrom: ['demo-user-mert'] },
    ],
  },
  {
    key: 'corolla-fuel', authorUid: 'demo-user-zeynep', vehicleKey: 'corolla', type: 'maintenance',
    title: 'Hibrit Corolla’da kışın yakıt tüketimi artışı normal mi?', category: 'fuel', tags: ['high_fuel_consumption'], conditions: ['cold_start'], mileage: 58_000,
    body: 'Yazın 4.2 lt civarı olan tüketim kışın 5.3’e çıkıyor. Motor ısınmak için daha çok çalışıyor sanırım. Bakımlar zamanında yapıldı.',
    daysAgo: 25, replies: [{ authorUid: 'demo-user-can', body: 'Hibritlerde kışın motorun ısınma için daha sık devreye girmesi normal; kısa mesafede fark daha çok hissediliyor.', daysAgo: 24 }],
  },
  {
    key: 'c200-brake-noise', authorUid: 'demo-user-burak', vehicleKey: 'c200', type: 'maintenance',
    title: 'Disk-balata değişimi sonrası ilk 300 km', category: 'brakes', tags: ['brake_noise'], conditions: ['braking'], mileage: 116_200,
    body: 'Ön disk ve balata değişiminden sonra ilk günlerde hafif gıcırtı oldu, alıştırma sürüşünden sonra geçti. Deneyim olarak paylaşıyorum.',
    daysAgo: 55, replies: [],
  },
  {
    key: 'golf-oil', authorUid: 'demo-user-ece', vehicleKey: 'golf', type: 'question',
    title: 'Golf 1.4 TSI yağ eksiltiyor mu? 5 bin km’de yarım litre', category: 'engine', tags: ['oil_consumption'], conditions: ['constant'], mileage: 90_000,
    body: '5000 km’de yaklaşık yarım litre yağ eksiltti. Kaçak görünmüyor. Bu değer normal sınırlar içinde mi?',
    daysAgo: 160,
    replies: [{ authorUid: 'demo-user-selin', body: 'Üretici kılavuzunda kabul edilen tüketim değerine bakın; yarım litre çoğu motor için kabul edilebilir aralıkta. Yine de takip edin.', daysAgo: 158 }],
  },
  {
    key: 'bmw-overheat', authorUid: 'demo-user-selin', vehicleKey: 'bmw', type: 'issue',
    title: 'Trafikte hararet uyarısı ve antifriz eksilmesi', category: 'engine', tags: ['overheating', 'coolant_loss'], conditions: ['idle', 'hot_engine'], mileage: 120_000,
    body: 'Yazın uzun trafikte hararet uyarısı geldi. Antifriz haznesi minimumun altındaydı. Altta damla izi görmedim.',
    solution: 'Elektrikli devirdaim pompası arızalıydı ve termostat yuvasından sızıntı vardı. İkisi de değişti.',
    serviceAction: 'Devirdaim pompası ve termostat değişimi', outcome: 'Hararet sorunu kalmadı', daysAgo: 520,
    replies: [{ authorUid: 'demo-user-burak', body: 'Hararet uyarısında aracı hemen güvenli yerde durdurun, devam etmek motora zarar verebilir.', daysAgo: 519, helpfulFrom: ['demo-user-selin', 'demo-user-zeynep'] }],
  },
  {
    key: 'clio-brake-squeal', authorUid: 'demo-user-mert', vehicleKey: 'clio', type: 'question',
    title: 'Fren yaparken gıcırtı — balata mı bitti?', category: 'brakes', tags: ['brake_noise'], conditions: ['braking', 'rain'], mileage: 128_500,
    body: 'Özellikle yağmurlu havalarda fren yaparken gıcırtı geliyor. Kuru havada daha az. Balatalar 40 bin km önce değişti.',
    daysAgo: 3, replies: [],
  },
  {
    key: 'i20-ac', authorUid: 'demo-user-can', vehicleKey: 'i20', type: 'issue',
    title: 'Klima ilk dakikalarda soğutmuyor', category: 'climate', tags: ['weak_ac'], conditions: ['ac_on', 'hot_engine'], mileage: 50_000,
    body: 'Güneşte kalmış araçta klima ilk 10 dakika neredeyse hiç soğutmuyor, sonra toparlıyor.',
    daysAgo: 150, replies: [{ authorUid: 'demo-user-zeynep', body: 'Gaz basıncını ölçtürün; düşükse kaçak testi yapılmadan sadece dolum yaptırmayın.', daysAgo: 149 }],
  },
  {
    key: 'corolla-steering', authorUid: 'demo-user-zeynep', vehicleKey: 'corolla', type: 'issue',
    title: 'Araç düz yolda sağa çekiyor', category: 'steering_suspension', tags: ['steering_pull', 'tire_wear'], conditions: ['highway'], mileage: 59_000,
    body: 'Direksiyonu bıraktığımda araç yavaşça sağa kayıyor. Sağ ön lastiğin iç tarafı daha çok aşınmış.',
    solution: 'Rot ayarı bozulmuştu. Rot ayarı yapıldı, sağ ön lastik arkaya alındı.',
    serviceAction: 'Rot ayarı', outcome: 'Çekme geçti', daysAgo: 100,
    replies: [],
  },
];
