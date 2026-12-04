/**
 * Similar-issue matching engine (rule-based, explainable).
 *
 *   score = Σ wᵢ · sᵢ / Σ wᵢ      over components i ∈ {make, model, mileage, symptom, year, engine}
 *
 * - make / model: exact match of normalised keys (model only counts when the make also matches).
 * - mileage: continuous decay  s = exp(−|Δkm| / τ). Missing mileage on either side scores
 *   `missingMileageScore` (default 0) — unknown is never treated as a perfect match.
 * - symptom: weighted mix of
 *     · concept Jaccard   (explicit tags ∪ concepts detected from free text through synonyms)
 *     · condition Jaccard (when / under which conditions the problem happens)
 *     · text Ochiai       (binary cosine over stemmed, stop-word-filtered tokens)
 *   Terms where both sides carry no information are dropped and the rest renormalised.
 * - year: linear decay over `yearWindow` years. engine: same engine 1, same fuel type 0.5.
 *
 * A candidate must reach `minSymptomScore`, otherwise "same car, unrelated problem" posts
 * would outrank genuinely similar problems on other cars. The final list keeps candidates
 * with score ≥ `minScore`. The score is a ranking signal only — never a diagnosis or a
 * probability that a solution will work.
 */
import { SYMPTOM_TAGS, ISSUE_CONDITIONS } from './symptoms';
import { jaccard, keyOf, ochiai, stem, stemSet, tokenize, intersection } from './text';

export interface MatchingWeights {
  make: number;
  model: number;
  mileage: number;
  symptom: number;
  year: number;
  engine: number;
}

export interface SymptomWeights {
  concepts: number;
  conditions: number;
  text: number;
}

export interface MatchingConfig {
  weights: MatchingWeights;
  symptomWeights: SymptomWeights;
  /** τ in km for exp(−Δ/τ). */
  mileageScaleKm: number;
  /** Δkm below which the "similar mileage" reason is shown. */
  mileageCloseKm: number;
  missingMileageScore: number;
  yearWindow: number;
  minSymptomScore: number;
  minScore: number;
  /** Use explicit tags only, without detecting concepts in text (ablation switch). */
  detectConceptsInText: boolean;
}

export const DEFAULT_MATCHING_CONFIG: MatchingConfig = {
  weights: { make: 0.15, model: 0.25, mileage: 0.2, symptom: 0.4, year: 0, engine: 0 },
  symptomWeights: { concepts: 0.6, conditions: 0.15, text: 0.25 },
  mileageScaleKm: 40_000,
  mileageCloseKm: 25_000,
  missingMileageScore: 0,
  yearWindow: 6,
  minSymptomScore: 0.12,
  minScore: 0.3,
  detectConceptsInText: true,
};

export function mergeMatchingConfig(override: Partial<MatchingConfig> = {}): MatchingConfig {
  return {
    ...DEFAULT_MATCHING_CONFIG,
    ...override,
    weights: { ...DEFAULT_MATCHING_CONFIG.weights, ...(override.weights ?? {}) },
    symptomWeights: { ...DEFAULT_MATCHING_CONFIG.symptomWeights, ...(override.symptomWeights ?? {}) },
  };
}

export interface MatchableIssue {
  id: string;
  make: string;
  model: string;
  year?: number | null;
  engine?: string | null;
  fuelType?: string | null;
  mileage?: number | null;
  tags: string[];
  conditions: string[];
  title: string;
  body: string;
  status?: 'open' | 'solved';
}

export type MatchReason =
  | { code: 'same_make_model' }
  | { code: 'same_make' }
  | { code: 'mileage_close'; deltaKm: number }
  | { code: 'mileage_unknown' }
  | { code: 'shared_symptoms'; tags: string[] }
  | { code: 'shared_conditions'; conditions: string[] }
  | { code: 'similar_description' }
  | { code: 'same_engine' }
  | { code: 'similar_year'; deltaYears: number };

export interface MatchResult {
  postId: string;
  score: number;
  components: Record<keyof MatchingWeights, number>;
  details: {
    mileageDeltaKm: number | null;
    sharedTags: string[];
    sharedConditions: string[];
    conceptSimilarity: number;
    conditionSimilarity: number;
    textSimilarity: number;
  };
  reasons: MatchReason[];
}

// ---------------------------------------------------------------------------
// Concept detection
// ---------------------------------------------------------------------------

interface Lexeme {
  id: string;
  stems: string[];
}

function buildLexicon(entries: Array<{ id: string; synonyms: string[]; label: { tr: string; en: string } }>): Lexeme[] {
  const out: Lexeme[] = [];
  for (const e of entries) {
    for (const phrase of [...e.synonyms, e.label.tr, e.label.en]) {
      const stems = tokenize(phrase).map((t) => stem(t)).filter((s) => s.length >= 3);
      if (stems.length > 0) out.push({ id: e.id, stems });
    }
  }
  return out;
}

const TAG_LEXICON = buildLexicon(SYMPTOM_TAGS);
const CONDITION_LEXICON = buildLexicon(ISSUE_CONDITIONS);

/** Concepts whose synonym phrase is fully contained (as stems) in the text. */
export function detectConcepts(text: string, lexicon: Lexeme[] = TAG_LEXICON): Set<string> {
  const stems = stemSet(text);
  const found = new Set<string>();
  for (const lex of lexicon) if (lex.stems.every((s) => stems.has(s))) found.add(lex.id);
  return found;
}

export function detectConditions(text: string): Set<string> {
  return detectConcepts(text, CONDITION_LEXICON);
}

/** Pre-computed features so a candidate pool can be scored without re-tokenising. */
export interface IssueFeatures {
  issue: MatchableIssue;
  makeKey: string;
  modelKey: string;
  engineKey: string;
  fuelKey: string;
  concepts: Set<string>;
  conditions: Set<string>;
  textStems: Set<string>;
}

export function extractFeatures(issue: MatchableIssue, config: MatchingConfig = DEFAULT_MATCHING_CONFIG): IssueFeatures {
  const text = `${issue.title} ${issue.body}`;
  const concepts = new Set(issue.tags);
  const conditions = new Set(issue.conditions);
  if (config.detectConceptsInText) {
    for (const c of detectConcepts(text)) concepts.add(c);
    for (const c of detectConditions(text)) conditions.add(c);
  }
  return {
    issue,
    makeKey: keyOf(issue.make),
    modelKey: keyOf(issue.model),
    engineKey: keyOf(issue.engine),
    fuelKey: keyOf(issue.fuelType),
    concepts,
    conditions,
    textStems: stemSet(text),
  };
}

// ---------------------------------------------------------------------------
// Scoring
// ---------------------------------------------------------------------------

export function mileageSimilarity(a: number | null | undefined, b: number | null | undefined, config: MatchingConfig): number | null {
  if (a === null || a === undefined || b === null || b === undefined || a < 0 || b < 0) return null;
  return Math.exp(-Math.abs(a - b) / config.mileageScaleKm);
}

export function scorePair(query: IssueFeatures, cand: IssueFeatures, config: MatchingConfig = DEFAULT_MATCHING_CONFIG): MatchResult {
  const sameMake = query.makeKey !== '' && query.makeKey === cand.makeKey;
  const sameModel = sameMake && query.modelKey !== '' && query.modelKey === cand.modelKey;

  const mSim = mileageSimilarity(query.issue.mileage, cand.issue.mileage, config);
  const mileageDelta =
    mSim === null ? null : Math.abs((query.issue.mileage ?? 0) - (cand.issue.mileage ?? 0));

  // Symptom component — drop terms where neither side has information.
  const sw = config.symptomWeights;
  const terms: Array<[number, number]> = [];
  const conceptSim = jaccard(query.concepts, cand.concepts);
  const conditionSim = jaccard(query.conditions, cand.conditions);
  const textSim = ochiai(query.textStems, cand.textStems);
  if (query.concepts.size > 0 || cand.concepts.size > 0) terms.push([sw.concepts, conceptSim]);
  if (query.conditions.size > 0 || cand.conditions.size > 0) terms.push([sw.conditions, conditionSim]);
  if (query.textStems.size > 0 || cand.textStems.size > 0) terms.push([sw.text, textSim]);
  const tw = terms.reduce((s, [w]) => s + w, 0);
  const symptom = tw > 0 ? terms.reduce((s, [w, v]) => s + w * v, 0) / tw : 0;

  let year = 0;
  let yearDelta: number | null = null;
  if (query.issue.year && cand.issue.year) {
    yearDelta = Math.abs(query.issue.year - cand.issue.year);
    year = Math.max(0, 1 - yearDelta / config.yearWindow);
  }
  let engine = 0;
  if (query.engineKey && query.engineKey === cand.engineKey) engine = 1;
  else if (query.fuelKey && query.fuelKey === cand.fuelKey) engine = 0.5;

  const components = {
    make: sameMake ? 1 : 0,
    model: sameModel ? 1 : 0,
    mileage: mSim ?? config.missingMileageScore,
    symptom,
    year,
    engine,
  };
  const w = config.weights;
  const wSum = w.make + w.model + w.mileage + w.symptom + w.year + w.engine;
  const raw =
    w.make * components.make +
    w.model * components.model +
    w.mileage * components.mileage +
    w.symptom * components.symptom +
    w.year * components.year +
    w.engine * components.engine;
  const score = wSum > 0 ? raw / wSum : 0;

  const sharedTags = intersection(query.concepts, cand.concepts).sort();
  const sharedConditions = intersection(query.conditions, cand.conditions).sort();

  const reasons: MatchReason[] = [];
  if (sameModel) reasons.push({ code: 'same_make_model' });
  else if (sameMake) reasons.push({ code: 'same_make' });
  if (mileageDelta !== null && mileageDelta <= config.mileageCloseKm) reasons.push({ code: 'mileage_close', deltaKm: Math.round(mileageDelta) });
  if (mileageDelta === null) reasons.push({ code: 'mileage_unknown' });
  if (sharedTags.length > 0) reasons.push({ code: 'shared_symptoms', tags: sharedTags });
  if (sharedConditions.length > 0) reasons.push({ code: 'shared_conditions', conditions: sharedConditions });
  if (textSim >= 0.25) reasons.push({ code: 'similar_description' });
  if (w.engine > 0 && engine === 1) reasons.push({ code: 'same_engine' });
  if (w.year > 0 && yearDelta !== null && yearDelta <= 2) reasons.push({ code: 'similar_year', deltaYears: yearDelta });

  return {
    postId: cand.issue.id,
    score: round(score),
    components: {
      make: components.make,
      model: components.model,
      mileage: round(components.mileage),
      symptom: round(components.symptom),
      year: round(components.year),
      engine: components.engine,
    },
    details: {
      mileageDeltaKm: mileageDelta === null ? null : Math.round(mileageDelta),
      sharedTags,
      sharedConditions,
      conceptSimilarity: round(conceptSim),
      conditionSimilarity: round(conditionSim),
      textSimilarity: round(textSim),
    },
    reasons,
  };
}

function round(n: number): number {
  return Math.round(n * 1000) / 1000;
}

/** Scores and ranks a candidate pool. Ties are broken by solved status, then id for determinism. */
export function rankCandidates(
  query: MatchableIssue,
  candidates: MatchableIssue[],
  config: MatchingConfig = DEFAULT_MATCHING_CONFIG,
  k = 10,
): MatchResult[] {
  const qf = extractFeatures(query, config);
  const seen = new Set<string>([query.id]);
  const results: Array<MatchResult & { solved: boolean }> = [];
  for (const c of candidates) {
    if (seen.has(c.id)) continue;
    seen.add(c.id);
    const r = scorePair(qf, extractFeatures(c, config), config);
    if (r.components.symptom < config.minSymptomScore || r.score < config.minScore) continue;
    results.push({ ...r, solved: c.status === 'solved' });
  }
  results.sort((a, b) => b.score - a.score || Number(b.solved) - Number(a.solved) || a.postId.localeCompare(b.postId));
  return results.slice(0, k).map(({ solved: _solved, ...r }) => r);
}

export type MatchScope = 'make_model' | 'make' | 'all';

/**
 * Controlled scope expansion: start with posts about the same make & model; only if that pool
 * yields fewer than `k` acceptable matches, widen to the same make, then to all vehicles.
 */
export async function findSimilarWithExpansion(
  query: MatchableIssue,
  fetchScope: (scope: MatchScope) => Promise<MatchableIssue[]>,
  config: MatchingConfig = DEFAULT_MATCHING_CONFIG,
  k = 5,
): Promise<{ results: MatchResult[]; scopesSearched: MatchScope[] }> {
  const pool = new Map<string, MatchableIssue>();
  const scopesSearched: MatchScope[] = [];
  let results: MatchResult[] = [];
  for (const scope of ['make_model', 'make', 'all'] as MatchScope[]) {
    scopesSearched.push(scope);
    for (const c of await fetchScope(scope)) pool.set(c.id, c);
    results = rankCandidates(query, [...pool.values()], config, k);
    if (results.length >= k) break;
  }
  return { results, scopesSearched };
}
