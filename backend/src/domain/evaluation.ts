/**
 * Offline evaluation of the similar-issue engine on a SYNTHETIC labelled dataset.
 *
 * Every synthetic post is generated from a hidden "root cause" cluster (e.g. warped brake
 * discs). A candidate is relevant to a query when both come from the same cluster. The
 * engine never sees the cluster label — only make/model/mileage/tags/conditions/text.
 *
 * Several clusters are deliberately confusable (warped discs vs. wheel balance both cause
 * vibration; weak battery vs. alternator fault both light the battery warning) so the task
 * is not trivially separable. Limitations: the phrasing variants were written by the same
 * team that wrote the synonym vocabulary, so results are likely optimistic compared with
 * real user posts. Numbers produced here must be reported as results on synthetic data.
 */
import type { FuelType } from '../types/models';
import { mergeMatchingConfig, rankCandidates, type MatchableIssue, type MatchingConfig } from './matching';

// ---------------------------------------------------------------------------
// Metrics
// ---------------------------------------------------------------------------

export function precisionAtK(ranked: string[], relevant: Set<string>, k: number): number {
  if (k <= 0) return 0;
  const top = ranked.slice(0, k);
  return top.filter((id) => relevant.has(id)).length / k;
}

export function recallAtK(ranked: string[], relevant: Set<string>, k: number): number {
  if (relevant.size === 0) return 0;
  return ranked.slice(0, k).filter((id) => relevant.has(id)).length / relevant.size;
}

export function reciprocalRank(ranked: string[], relevant: Set<string>): number {
  const idx = ranked.findIndex((id) => relevant.has(id));
  return idx === -1 ? 0 : 1 / (idx + 1);
}

/** nDCG@k with graded gains (gain map: id → gain, absent = 0). */
export function ndcgAtK(ranked: string[], gains: Map<string, number>, k: number): number {
  const dcg = ranked.slice(0, k).reduce((s, id, i) => s + (2 ** (gains.get(id) ?? 0) - 1) / Math.log2(i + 2), 0);
  const ideal = [...gains.values()].sort((a, b) => b - a).slice(0, k);
  const idcg = ideal.reduce((s, g, i) => s + (2 ** g - 1) / Math.log2(i + 2), 0);
  return idcg === 0 ? 0 : dcg / idcg;
}

// ---------------------------------------------------------------------------
// Synthetic dataset
// ---------------------------------------------------------------------------

interface Variant {
  title: string;
  body: string;
  tags: string[];
  conditions: string[];
}

interface Cluster {
  id: string;
  mileage: [number, number];
  /** Vehicles this root cause is generated for (affinity, e.g. dual-clutch gearboxes). */
  vehicles: number[];
  variants: Variant[];
}

interface Vehicle {
  make: string;
  model: string;
  year: number;
  engine: string;
  fuelType: FuelType;
}

const VEHICLES: Vehicle[] = [
  { make: 'Volkswagen', model: 'Golf', year: 2017, engine: '1.4 TSI', fuelType: 'gasoline' }, // 0
  { make: 'Volkswagen', model: 'Passat', year: 2016, engine: '1.6 TDI', fuelType: 'diesel' }, // 1
  { make: 'Renault', model: 'Clio', year: 2019, engine: '1.5 dCi', fuelType: 'diesel' }, // 2
  { make: 'Renault', model: 'Megane', year: 2018, engine: '1.3 TCe', fuelType: 'gasoline' }, // 3
  { make: 'Fiat', model: 'Egea', year: 2020, engine: '1.3 MultiJet', fuelType: 'diesel' }, // 4
  { make: 'Toyota', model: 'Corolla', year: 2021, engine: '1.8 Hybrid', fuelType: 'hybrid' }, // 5
  { make: 'BMW', model: '3 Serisi (320i)', year: 2016, engine: '320i 1.6', fuelType: 'gasoline' }, // 6
  { make: 'Hyundai', model: 'i20', year: 2020, engine: '1.4 MPI', fuelType: 'gasoline' }, // 7
  { make: 'Skoda', model: 'Octavia', year: 2018, engine: '1.6 TDI', fuelType: 'diesel' }, // 8
  { make: 'Honda', model: 'Civic', year: 2017, engine: '1.6 i-VTEC', fuelType: 'lpg' }, // 9
];
const ALL = VEHICLES.map((_, i) => i);

const CLUSTERS: Cluster[] = [
  {
    id: 'warped_discs', mileage: [60_000, 160_000], vehicles: ALL,
    variants: [
      { title: 'Fren yaparken direksiyonda titreşim', body: 'Yüksek hızdan fren yapınca direksiyon titriyor.', tags: ['vibration'], conditions: ['braking'] },
      { title: 'Frenlemede direksiyon sallanıyor', body: 'Otoyolda frene basınca sarsıntı hissediliyor, şehir içinde yok.', tags: [], conditions: [] },
      { title: 'Fren pedalında ve direksiyonda vuruntu', body: 'Fren yaparken pedal titriyor gibi, direksiyon da sallanıyor.', tags: ['vibration'], conditions: ['braking', 'highway'] },
      { title: 'Steering wheel shakes when braking', body: 'Braking from highway speed makes the steering shudder.', tags: [], conditions: [] },
      { title: 'Frene basınca titreme', body: 'Balatalar yeni olmasına rağmen frenlemede titreme var.', tags: ['vibration'], conditions: [] },
    ],
  },
  {
    id: 'wheel_balance', mileage: [20_000, 150_000], vehicles: ALL,
    variants: [
      { title: 'Yüksek hızda direksiyon titremesi', body: '110 km/s üzerinde direksiyon titriyor, frenle ilgisi yok.', tags: ['vibration'], conditions: ['highway'] },
      { title: 'Otobanda direksiyon sallanıyor', body: 'Lastik değişiminden sonra yüksek hızda sallanma başladı.', tags: [], conditions: ['highway'] },
      { title: 'Vibration at highway speed', body: 'Steering vibration around 120 km/h after new tires.', tags: ['vibration'], conditions: [] },
      { title: '100 km üstünde titreşim', body: 'Hız arttıkça direksiyonda titreşim artıyor.', tags: ['vibration'], conditions: ['highway'] },
    ],
  },
  {
    id: 'ac_gas_leak', mileage: [40_000, 180_000], vehicles: ALL,
    variants: [
      { title: 'Klima soğutmuyor', body: 'Klima ılık hava üflüyor, özellikle trafikte.', tags: ['weak_ac'], conditions: ['ac_on'] },
      { title: 'Klima performansı düştü', body: 'Yazın klima yeterince serinletmiyor, gaz eksik olabilir mi?', tags: [], conditions: [] },
      { title: 'AC not cold enough', body: 'Air conditioning blows warm air at idle.', tags: ['weak_ac'], conditions: ['idle'] },
      { title: 'Klimadan sıcak hava geliyor', body: 'Klima açıkken bile içerisi soğumuyor.', tags: ['weak_ac'], conditions: ['ac_on'] },
    ],
  },
  {
    id: 'ac_evaporator_smell', mileage: [20_000, 150_000], vehicles: ALL,
    variants: [
      { title: 'Klima açınca kötü koku', body: 'Klimayı ilk açtığımda rutubet kokusu geliyor.', tags: ['ac_smell'], conditions: ['ac_on'] },
      { title: 'Havalandırmadan küf kokusu', body: 'Fan açılınca kötü koku yayılıyor.', tags: [], conditions: [] },
      { title: 'Bad smell from AC vents', body: 'Musty odor when the AC starts.', tags: ['ac_smell'], conditions: [] },
    ],
  },
  {
    id: 'weak_battery', mileage: [30_000, 140_000], vehicles: ALL,
    variants: [
      { title: 'Sabahları zor çalışıyor, akü uyarısı', body: 'Soğuk havada marş zor basıyor, ekranda akü uyarısı çıktı.', tags: ['battery_warning', 'hard_start'], conditions: ['cold_start'] },
      { title: 'Akü zayıf mı?', body: 'Araç birkaç gün durunca çalışmıyor, akü 5 yaşında.', tags: ['battery_drain'], conditions: [] },
      { title: 'Car struggles to start in the morning', body: 'Hard start on cold mornings, battery is old.', tags: ['hard_start'], conditions: ['cold_start'] },
      { title: 'Marş basmıyor, akü bitiyor', body: 'Sabah araç geç çalışıyor, akü boşalıyor.', tags: [], conditions: [] },
    ],
  },
  {
    id: 'alternator', mileage: [80_000, 220_000], vehicles: ALL,
    variants: [
      { title: 'Sürüşte şarj lambası yanıyor', body: 'Yolda giderken akü lambası yanıp sönüyor, farlar zayıflıyor.', tags: ['battery_warning'], conditions: ['constant'] },
      { title: 'Yeni aküye rağmen akü bitiyor', body: 'Akü değişti ama yine boşalıyor, şarj etmiyor olabilir.', tags: ['battery_drain', 'electrical_fault'], conditions: [] },
      { title: 'Battery light on while driving', body: 'Battery warning comes on at speed, voltage drops.', tags: ['battery_warning'], conditions: [] },
    ],
  },
  {
    id: 'ignition_coil', mileage: [60_000, 200_000], vehicles: [0, 3, 5, 6, 7, 9],
    variants: [
      { title: 'Rölantide tekleme ve sarsıntı', body: 'Işıkta beklerken motor tekliyor, devir oynuyor.', tags: ['rough_idle', 'misfire'], conditions: ['idle'] },
      { title: 'Motor arıza lambası ve tekleme', body: 'Arıza lambası yandı, hızlanırken tekliyor.', tags: ['check_engine', 'misfire'], conditions: ['acceleration'] },
      { title: 'Rough idle and misfire', body: 'Engine shakes at idle, check engine light flashing.', tags: [], conditions: [] },
      { title: 'Devir dalgalanıyor', body: 'Rölantide devir düşüp yükseliyor, motor titriyor.', tags: ['rough_idle'], conditions: ['idle'] },
    ],
  },
  {
    id: 'belt_tensioner', mileage: [70_000, 200_000], vehicles: ALL,
    variants: [
      { title: 'Soğuk motorda ses', body: 'Sabah ilk çalıştırmada motor önünden birkaç saniye ses geliyor.', tags: ['cold_start_noise'], conditions: ['cold_start'] },
      { title: 'İlk çalıştırmada cızırtı', body: 'Soğuk havada çalıştırınca kayış tarafından ses var, ısınınca geçiyor.', tags: [], conditions: ['cold_start'] },
      { title: 'Noise on cold start', body: 'Squeal from the engine for a few seconds on cold mornings.', tags: ['cold_start_noise'], conditions: [] },
    ],
  },
  {
    id: 'dual_clutch', mileage: [50_000, 180_000], vehicles: [0, 1, 8],
    variants: [
      { title: 'DSG vites geçişinde silkeleme', body: 'Kalkışta 1-2 geçişinde araç silkeleniyor.', tags: ['transmission_jerk'], conditions: ['acceleration'] },
      { title: 'Şanzıman sarsıntılı geçiş yapıyor', body: 'Trafikte vites geçişleri sert ve vuruntulu.', tags: [], conditions: [] },
      { title: 'Jerky gear changes in traffic', body: 'Dual clutch gearbox jerks between first and second gear.', tags: ['transmission_jerk'], conditions: [] },
    ],
  },
  {
    id: 'egr_dpf', mileage: [90_000, 250_000], vehicles: [1, 2, 4, 8],
    variants: [
      { title: 'Yakıt tüketimi arttı, çekiş düştü', body: 'Dizel araçta tüketim yükseldi ve güç kaybı var.', tags: ['high_fuel_consumption', 'power_loss'], conditions: [] },
      { title: 'Partikül filtresi uyarısı ve güç kaybı', body: 'DPF lambası yandı, araç çekmiyor.', tags: ['dpf_warning', 'power_loss'], conditions: [] },
      { title: 'Diesel uses more fuel and feels sluggish', body: 'Fuel consumption went up, loss of power on hills.', tags: [], conditions: [] },
      { title: 'Çok yakıyor, siyah duman', body: 'Gaza basınca siyah duman çıkıyor, tüketim fazla.', tags: ['exhaust_smoke', 'high_fuel_consumption'], conditions: ['acceleration'] },
    ],
  },
  {
    id: 'cooling', mileage: [60_000, 200_000], vehicles: ALL,
    variants: [
      { title: 'Trafikte hararet yapıyor', body: 'Uzun beklemede hararet göstergesi yükseliyor.', tags: ['overheating'], conditions: ['idle'] },
      { title: 'Antifriz eksiliyor', body: 'Soğutma suyu sürekli azalıyor, altta damla yok.', tags: ['coolant_loss'], conditions: [] },
      { title: 'Engine overheating in traffic', body: 'Temperature climbs and coolant level drops.', tags: ['overheating', 'coolant_loss'], conditions: [] },
    ],
  },
  {
    id: 'alignment', mileage: [10_000, 180_000], vehicles: ALL,
    variants: [
      { title: 'Araç sağa çekiyor', body: 'Düz yolda direksiyonu bırakınca araç sağa kayıyor.', tags: ['steering_pull'], conditions: [] },
      { title: 'Lastik iç taraftan yiyor', body: 'Ön lastikler düzensiz aşınıyor, rot bozuk olabilir.', tags: ['tire_wear'], conditions: [] },
      { title: 'Car pulls to the left', body: 'Vehicle pulls left and the tires wear unevenly.', tags: ['steering_pull', 'tire_wear'], conditions: [] },
    ],
  },
];

function mulberry32(seed: number) {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = a;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

export interface LabelledIssue extends MatchableIssue {
  cluster: string;
}

export interface Dataset {
  corpus: LabelledIssue[];
  queries: LabelledIssue[];
}

/** Deterministic dataset: `perCluster` corpus posts and `queriesPerCluster` queries per cluster. */
export function generateDataset(seed = 2026, perCluster = 12, queriesPerCluster = 4): Dataset {
  const rnd = mulberry32(seed);
  const pick = <T,>(arr: T[]) => arr[Math.floor(rnd() * arr.length)]!;
  const make = (c: Cluster, id: string): LabelledIssue => {
    const v = VEHICLES[pick(c.vehicles)]!;
    const variant = pick(c.variants);
    const mileage = rnd() < 0.1 ? null : Math.round((c.mileage[0] + rnd() * (c.mileage[1] - c.mileage[0])) / 100) * 100;
    return { id, cluster: c.id, ...v, mileage, tags: variant.tags, conditions: variant.conditions, title: variant.title, body: variant.body, status: rnd() < 0.5 ? 'solved' : 'open' };
  };
  const corpus: LabelledIssue[] = [];
  const queries: LabelledIssue[] = [];
  for (const c of CLUSTERS) {
    for (let i = 0; i < perCluster; i++) corpus.push(make(c, `${c.id}_c${i}`));
    for (let i = 0; i < queriesPerCluster; i++) queries.push(make(c, `${c.id}_q${i}`));
  }
  return { corpus, queries };
}

// ---------------------------------------------------------------------------
// Configurations and evaluation
// ---------------------------------------------------------------------------

export const EVAL_CONFIGS: Record<string, { description: string; config: MatchingConfig }> = {
  default: { description: 'Default weights 0.15/0.25/0.20/0.40 with concept detection and symptom gate', config: mergeMatchingConfig({ minScore: 0 }) },
  no_symptom_gate: { description: 'Default weights without the minimum-symptom gate', config: mergeMatchingConfig({ minScore: 0, minSymptomScore: 0 }) },
  symptom_only: { description: 'Symptom component only (vehicle and mileage ignored)', config: mergeMatchingConfig({ minScore: 0, weights: { make: 0, model: 0, mileage: 0, symptom: 1, year: 0, engine: 0 } }) },
  uniform: { description: 'Equal weights 0.25 each', config: mergeMatchingConfig({ minScore: 0, weights: { make: 0.25, model: 0.25, mileage: 0.25, symptom: 0.25, year: 0, engine: 0 } }) },
  vehicle_heavy: { description: 'Vehicle-heavy 0.30/0.40/0.20/0.10', config: mergeMatchingConfig({ minScore: 0, weights: { make: 0.3, model: 0.4, mileage: 0.2, symptom: 0.1, year: 0, engine: 0 } }) },
  tags_only_no_text_concepts: { description: 'Explicit tags only, no concept detection in text', config: mergeMatchingConfig({ minScore: 0, detectConceptsInText: false }) },
  text_only_baseline: {
    description: 'Baseline: plain normalised text similarity (Ochiai) — a "simple text search"',
    config: mergeMatchingConfig({ minScore: 0, minSymptomScore: 0, detectConceptsInText: false, weights: { make: 0, model: 0, mileage: 0, symptom: 1, year: 0, engine: 0 }, symptomWeights: { concepts: 0, conditions: 0, text: 1 } }),
  },
};

export interface EvalResult {
  name: string;
  description: string;
  queries: number;
  precisionAt5: number;
  recallAt10: number;
  mrr: number;
  ndcgAt5: number;
  emptyResults: number;
}

export function evaluate(dataset: Dataset, name: string, config: MatchingConfig): EvalResult {
  let p5 = 0;
  let r10 = 0;
  let mrr = 0;
  let ndcg = 0;
  let empty = 0;
  for (const q of dataset.queries) {
    const relevant = new Set(dataset.corpus.filter((c) => c.cluster === q.cluster).map((c) => c.id));
    // Graded gain: same root cause = 1, same root cause on the same model = 2.
    const gains = new Map(
      dataset.corpus.filter((c) => c.cluster === q.cluster).map((c) => [c.id, c.make === q.make && c.model === q.model ? 2 : 1] as const),
    );
    const ranked = rankCandidates(q, dataset.corpus, config, 10).map((r) => r.postId);
    if (ranked.length === 0) empty++;
    p5 += precisionAtK(ranked, relevant, 5);
    r10 += recallAtK(ranked, relevant, 10);
    mrr += reciprocalRank(ranked, relevant);
    ndcg += ndcgAtK(ranked, gains, 5);
  }
  const n = dataset.queries.length;
  const r = (x: number) => Math.round((x / n) * 1000) / 1000;
  return { name, description: EVAL_CONFIGS[name]?.description ?? name, queries: n, precisionAt5: r(p5), recallAt10: r(r10), mrr: r(mrr), ndcgAt5: r(ndcg), emptyResults: empty };
}

export function evaluateAll(dataset: Dataset = generateDataset()): EvalResult[] {
  return Object.entries(EVAL_CONFIGS).map(([name, { config }]) => evaluate(dataset, name, config));
}
