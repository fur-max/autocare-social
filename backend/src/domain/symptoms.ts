/**
 * Structured symptom vocabulary (seed data for the `issue_tags` collection).
 *
 * Each tag is a canonical concept. Synonyms (Turkish and English, informal phrasing included)
 * let the matching engine detect the same concept in free text, so a post that says
 * "fren yaparken direksiyon sallanıyor" shares the `vibration` concept with one tagged
 * "Titreşim". This vocabulary is hand-curated by the project team; it is not an exhaustive
 * automotive ontology.
 */

export type SymptomCategory =
  | 'brakes'
  | 'engine'
  | 'electrical'
  | 'climate'
  | 'steering_suspension'
  | 'transmission'
  | 'fuel'
  | 'tires'
  | 'exhaust'
  | 'other';

export interface SymptomTag {
  id: string;
  category: SymptomCategory;
  label: { tr: string; en: string };
  synonyms: string[];
}

export interface IssueCondition {
  id: string;
  label: { tr: string; en: string };
  synonyms: string[];
}

export const SYMPTOM_CATEGORIES: Array<{ id: SymptomCategory; label: { tr: string; en: string } }> = [
  { id: 'brakes', label: { tr: 'Fren sistemi', en: 'Brakes' } },
  { id: 'engine', label: { tr: 'Motor', en: 'Engine' } },
  { id: 'electrical', label: { tr: 'Elektrik ve akü', en: 'Electrical & battery' } },
  { id: 'climate', label: { tr: 'Klima ve ısıtma', en: 'Climate control' } },
  { id: 'steering_suspension', label: { tr: 'Direksiyon ve süspansiyon', en: 'Steering & suspension' } },
  { id: 'transmission', label: { tr: 'Şanzıman ve debriyaj', en: 'Transmission & clutch' } },
  { id: 'fuel', label: { tr: 'Yakıt sistemi', en: 'Fuel system' } },
  { id: 'tires', label: { tr: 'Lastik ve jant', en: 'Tires & wheels' } },
  { id: 'exhaust', label: { tr: 'Egzoz ve emisyon', en: 'Exhaust & emissions' } },
  { id: 'other', label: { tr: 'Diğer', en: 'Other' } },
];

export const SYMPTOM_TAGS: SymptomTag[] = [
  { id: 'vibration', category: 'steering_suspension', label: { tr: 'Titreşim', en: 'Vibration' }, synonyms: ['titreşim', 'titreme', 'titriyor', 'sallanma', 'sallanıyor', 'vibrasyon', 'sarsıntı', 'vibration', 'shaking', 'shudder', 'wobble'] },
  { id: 'brake_noise', category: 'brakes', label: { tr: 'Fren sesi', en: 'Brake noise' }, synonyms: ['fren sesi', 'balata sesi', 'gıcırtı', 'cızırtı', 'ötme', 'squeal', 'squeak', 'brake noise'] },
  { id: 'brake_pedal_soft', category: 'brakes', label: { tr: 'Fren pedalı boşluk', en: 'Soft brake pedal' }, synonyms: ['pedal boşa', 'fren tutmuyor', 'süngerimsi', 'soft pedal', 'spongy'] },
  { id: 'abs_warning', category: 'brakes', label: { tr: 'ABS uyarısı', en: 'ABS warning' }, synonyms: ['abs lambası', 'abs ışığı', 'abs warning', 'abs light'] },
  { id: 'cold_start_noise', category: 'engine', label: { tr: 'Soğuk motor sesi', en: 'Cold start noise' }, synonyms: ['soğuk motor', 'ilk çalıştırma', 'sabah ses', 'cold start', 'cold engine'] },
  { id: 'engine_knock', category: 'engine', label: { tr: 'Vuruntu / tıkırtı', en: 'Knocking / ticking' }, synonyms: ['vuruntu', 'tıkırtı', 'tıkırdama', 'takırtı', 'knock', 'ticking', 'tapping'] },
  { id: 'rough_idle', category: 'engine', label: { tr: 'Rölanti düzensizliği', en: 'Rough idle' }, synonyms: ['rölanti', 'düzensiz rölanti', 'devir oynuyor', 'devir dalgalanıyor', 'rough idle', 'idle'] },
  { id: 'misfire', category: 'engine', label: { tr: 'Tekleme', en: 'Misfire' }, synonyms: ['tekleme', 'tekliyor', 'ateşleme', 'misfire', 'stumble'] },
  { id: 'stalling', category: 'engine', label: { tr: 'Stop etme', en: 'Stalling' }, synonyms: ['stop ediyor', 'motor duruyor', 'kapanıyor', 'stall', 'stalling'] },
  { id: 'hard_start', category: 'engine', label: { tr: 'Zor çalışma', en: 'Hard start' }, synonyms: ['geç çalışıyor', 'zor çalışıyor', 'marş', 'çalışmıyor', 'hard start', 'no start'] },
  { id: 'check_engine', category: 'engine', label: { tr: 'Motor arıza lambası', en: 'Check engine light' }, synonyms: ['motor arıza lambası', 'arıza lambası', 'motor ışığı', 'check engine', 'engine light'] },
  { id: 'power_loss', category: 'engine', label: { tr: 'Güç kaybı', en: 'Loss of power' }, synonyms: ['güç kaybı', 'çekiş yok', 'çekmiyor', 'performans düştü', 'power loss', 'sluggish'] },
  { id: 'overheating', category: 'engine', label: { tr: 'Hararet', en: 'Overheating' }, synonyms: ['hararet', 'ısınma', 'hararet yapıyor', 'overheat', 'overheating'] },
  { id: 'coolant_loss', category: 'engine', label: { tr: 'Antifriz eksilmesi', en: 'Coolant loss' }, synonyms: ['antifriz', 'soğutma suyu', 'su eksiltiyor', 'coolant'] },
  { id: 'oil_leak', category: 'engine', label: { tr: 'Yağ kaçağı', en: 'Oil leak' }, synonyms: ['yağ kaçağı', 'yağ sızıntısı', 'sızdırma', 'oil leak'] },
  { id: 'oil_consumption', category: 'engine', label: { tr: 'Yağ eksiltme', en: 'Oil consumption' }, synonyms: ['yağ eksiltiyor', 'yağ yakıyor', 'yağ tüketimi', 'oil consumption', 'burning oil'] },
  { id: 'battery_warning', category: 'electrical', label: { tr: 'Akü uyarısı', en: 'Battery warning' }, synonyms: ['akü uyarısı', 'akü lambası', 'şarj lambası', 'akü ışığı', 'battery warning', 'battery light'] },
  { id: 'battery_drain', category: 'electrical', label: { tr: 'Akü boşalması', en: 'Battery drain' }, synonyms: ['akü bitiyor', 'akü boşalıyor', 'akü zayıf', 'battery drain', 'dead battery'] },
  { id: 'electrical_fault', category: 'electrical', label: { tr: 'Elektrik arızası', en: 'Electrical fault' }, synonyms: ['elektrik arızası', 'sigorta', 'kısa devre', 'electrical fault', 'fuse'] },
  { id: 'weak_ac', category: 'climate', label: { tr: 'Klima zayıf soğutuyor', en: 'Weak air conditioning' }, synonyms: ['klima soğutmuyor', 'klima zayıf', 'klima performansı', 'sıcak hava', 'weak ac', 'ac not cold'] },
  { id: 'ac_smell', category: 'climate', label: { tr: 'Klima kokusu', en: 'AC odour' }, synonyms: ['klima kokusu', 'kötü koku', 'rutubet kokusu', 'ac smell', 'odor'] },
  { id: 'heater_weak', category: 'climate', label: { tr: 'Kalorifer ısıtmıyor', en: 'Weak heater' }, synonyms: ['kalorifer', 'ısıtmıyor', 'heater'] },
  { id: 'steering_pull', category: 'steering_suspension', label: { tr: 'Direksiyon çekme', en: 'Steering pull' }, synonyms: ['sağa çekiyor', 'sola çekiyor', 'direksiyon çekiyor', 'yol tutuş', 'pulls to', 'pulling'] },
  { id: 'suspension_noise', category: 'steering_suspension', label: { tr: 'Süspansiyon sesi', en: 'Suspension noise' }, synonyms: ['süspansiyon sesi', 'amortisör', 'tümsekte ses', 'çukurda ses', 'suspension noise', 'clunk'] },
  { id: 'hard_shift', category: 'transmission', label: { tr: 'Zor vites geçişi', en: 'Hard shifting' }, synonyms: ['vites geçmiyor', 'sert vites', 'vites zor', 'hard shift', 'grinding gears'] },
  { id: 'transmission_jerk', category: 'transmission', label: { tr: 'Vites geçişinde silkeleme', en: 'Jerky gear change' }, synonyms: ['silkeleme', 'vites vuruntusu', 'sarsıntılı geçiş', 'dsg', 'jerk', 'jerky'] },
  { id: 'clutch_slip', category: 'transmission', label: { tr: 'Debriyaj kaçırma', en: 'Clutch slipping' }, synonyms: ['debriyaj kaçırıyor', 'baskı balata', 'kavrama', 'clutch slip'] },
  { id: 'high_fuel_consumption', category: 'fuel', label: { tr: 'Yakıt tüketimi artışı', en: 'Higher fuel consumption' }, synonyms: ['yakıt tüketimi', 'fazla yakıyor', 'çok yakıyor', 'yakıt arttı', 'fuel consumption', 'mpg'] },
  { id: 'fuel_smell', category: 'fuel', label: { tr: 'Yakıt kokusu', en: 'Fuel smell' }, synonyms: ['benzin kokusu', 'mazot kokusu', 'yakıt kokusu', 'fuel smell'] },
  { id: 'tire_wear', category: 'tires', label: { tr: 'Düzensiz lastik aşınması', en: 'Uneven tire wear' }, synonyms: ['lastik aşınması', 'lastik yiyor', 'düzensiz aşınma', 'tire wear'] },
  { id: 'exhaust_smoke', category: 'exhaust', label: { tr: 'Egzoz dumanı', en: 'Exhaust smoke' }, synonyms: ['duman', 'egzoz dumanı', 'beyaz duman', 'siyah duman', 'smoke'] },
  { id: 'dpf_warning', category: 'exhaust', label: { tr: 'Partikül filtresi uyarısı', en: 'DPF warning' }, synonyms: ['partikül filtresi', 'dpf', 'rejenerasyon', 'particulate filter'] },
];

export const ISSUE_CONDITIONS: IssueCondition[] = [
  { id: 'braking', label: { tr: 'Fren yaparken', en: 'While braking' }, synonyms: ['fren yaparken', 'frenlemede', 'fren', 'braking'] },
  { id: 'cold_start', label: { tr: 'Soğuk çalıştırmada', en: 'On cold start' }, synonyms: ['soğuk', 'sabah', 'ilk çalıştırma', 'cold start'] },
  { id: 'hot_engine', label: { tr: 'Motor sıcakken', en: 'With hot engine' }, synonyms: ['sıcakken', 'motor ısınınca', 'hot engine'] },
  { id: 'idle', label: { tr: 'Rölantide', en: 'At idle' }, synonyms: ['rölantide', 'beklerken', 'ışıkta', 'idle'] },
  { id: 'acceleration', label: { tr: 'Hızlanırken', en: 'While accelerating' }, synonyms: ['hızlanırken', 'gaza basınca', 'accelerating'] },
  { id: 'highway', label: { tr: 'Yüksek hızda', en: 'At highway speed' }, synonyms: ['yüksek hız', 'otoyol', 'otobanda', 'highway'] },
  { id: 'turning', label: { tr: 'Dönüşlerde', en: 'When turning' }, synonyms: ['dönerken', 'viraj', 'manevra', 'turning'] },
  { id: 'ac_on', label: { tr: 'Klima açıkken', en: 'With AC on' }, synonyms: ['klima açıkken', 'ac on'] },
  { id: 'rain', label: { tr: 'Yağışlı havada', en: 'In wet weather' }, synonyms: ['yağmur', 'ıslak', 'nem', 'rain', 'wet'] },
  { id: 'rough_road', label: { tr: 'Bozuk yolda', en: 'On rough roads' }, synonyms: ['bozuk yol', 'tümsek', 'çukur', 'rough road', 'bumps'] },
  { id: 'constant', label: { tr: 'Sürekli', en: 'All the time' }, synonyms: ['sürekli', 'her zaman', 'always'] },
];

export const SYMPTOM_TAG_IDS = new Set(SYMPTOM_TAGS.map((t) => t.id));
export const CONDITION_IDS = new Set(ISSUE_CONDITIONS.map((c) => c.id));
