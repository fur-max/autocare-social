import { describe, expect, it } from 'vitest';
import {
  DEFAULT_MATCHING_CONFIG,
  detectConcepts,
  detectConditions,
  extractFeatures,
  findSimilarWithExpansion,
  mergeMatchingConfig,
  mileageSimilarity,
  rankCandidates,
  scorePair,
  type MatchableIssue,
} from '../../domain/matching';

const base: MatchableIssue = {
  id: 'q',
  make: 'Volkswagen',
  model: 'Golf',
  year: 2018,
  mileage: 90_000,
  tags: ['vibration'],
  conditions: ['braking'],
  title: 'Fren yaparken direksiyonda titreşim',
  body: 'Özellikle yüksek hızdan fren yaparken direksiyon titriyor.',
};

const mk = (o: Partial<MatchableIssue> & { id: string }): MatchableIssue => ({ ...base, ...o });

describe('concept detection', () => {
  it('detects concepts from Turkish free text with inflections', () => {
    expect(detectConcepts('Rölantide devir dalgalanıyor, arada tekliyor')).toEqual(new Set(['rough_idle', 'misfire']));
    expect(detectConcepts('Klima soğutmuyor, sıcak hava üflüyor').has('weak_ac')).toBe(true);
    expect(detectConditions('Sabah soğuk motorda ses geliyor').has('cold_start')).toBe(true);
  });
  it('requires every stem of a multi-word synonym', () => {
    expect(detectConcepts('fren pedalı sert').has('brake_pedal_soft')).toBe(false);
  });
});

describe('mileage similarity', () => {
  it('decays continuously and never treats missing data as a match', () => {
    const c = DEFAULT_MATCHING_CONFIG;
    expect(mileageSimilarity(50_000, 50_000, c)).toBe(1);
    expect(mileageSimilarity(50_000, 90_000, c)).toBeCloseTo(Math.exp(-1));
    expect(mileageSimilarity(null, 90_000, c)).toBeNull();
    expect(mileageSimilarity(-1, 90_000, c)).toBeNull();
  });
});

describe('scorePair', () => {
  it('gives a perfect score to an identical issue on the same car', () => {
    const r = scorePair(extractFeatures(base), extractFeatures(mk({ id: 'c' })));
    expect(r.score).toBe(1);
    expect(r.reasons.map((x) => x.code)).toEqual(
      expect.arrayContaining(['same_make_model', 'mileage_close', 'shared_symptoms', 'shared_conditions', 'similar_description']),
    );
  });

  it('only awards model similarity when the make matches too', () => {
    const r = scorePair(extractFeatures(base), extractFeatures(mk({ id: 'c', make: 'Seat' })));
    expect(r.components.make).toBe(0);
    expect(r.components.model).toBe(0);
  });

  it('missing mileage contributes 0 and is explained', () => {
    const r = scorePair(extractFeatures(base), extractFeatures(mk({ id: 'c', mileage: null })));
    expect(r.components.mileage).toBe(0);
    expect(r.reasons.some((x) => x.code === 'mileage_unknown')).toBe(true);
  });

  it('matches synonyms written differently ("sallanıyor" vs tag "vibration")', () => {
    const cand = mk({ id: 'c', tags: [], conditions: [], title: 'Frenlemede direksiyon sallanıyor', body: '' });
    const r = scorePair(extractFeatures(base), extractFeatures(cand));
    expect(r.details.sharedTags).toContain('vibration');
    expect(r.details.sharedConditions).toContain('braking');
  });

  it('weights are read from configuration', () => {
    const cfg = mergeMatchingConfig({ weights: { make: 0, model: 0, mileage: 0, symptom: 1, year: 0, engine: 0 } });
    const other = mk({ id: 'c', make: 'Toyota', model: 'Corolla', mileage: 10_000 });
    expect(scorePair(extractFeatures(base, cfg), extractFeatures(other, cfg), cfg).score).toBe(1);
  });
});

describe('rankCandidates', () => {
  const pool: MatchableIssue[] = [
    mk({ id: 'same-car-same-problem' }),
    mk({ id: 'same-problem-other-car', make: 'Renault', model: 'Clio', mileage: 60_000 }),
    mk({ id: 'same-car-other-problem', tags: ['weak_ac'], conditions: ['ac_on'], title: 'Klima soğutmuyor', body: 'Klima zayıf.' }),
    mk({ id: 'same-problem-far-mileage', mileage: 250_000 }),
  ];

  it('orders by score and filters unrelated problems through the symptom gate', () => {
    const ids = rankCandidates(base, pool).map((r) => r.postId);
    expect(ids[0]).toBe('same-car-same-problem');
    expect(ids).not.toContain('same-car-other-problem');
    expect(ids.indexOf('same-problem-far-mileage')).toBeLessThan(ids.length);
  });

  it('never returns the query itself and dedupes candidates', () => {
    const ids = rankCandidates(base, [base, pool[0]!, pool[0]!]).map((r) => r.postId);
    expect(ids).toEqual(['same-car-same-problem']);
  });

  it('is deterministic for equal scores', () => {
    const a = rankCandidates(base, [mk({ id: 'b' }), mk({ id: 'a' })]).map((r) => r.postId);
    expect(a).toEqual(['a', 'b']);
  });
});

describe('scope expansion', () => {
  it('widens from make_model to make to all only when needed', async () => {
    const calls: string[] = [];
    const out = await findSimilarWithExpansion(
      base,
      async (scope) => {
        calls.push(scope);
        if (scope === 'make_model') return [mk({ id: 'm1' })];
        if (scope === 'make') return [mk({ id: 'v1', model: 'Passat' })];
        return [mk({ id: 'a1', make: 'Fiat', model: 'Egea' }), mk({ id: 'a2', make: 'Kia', model: 'Ceed' })];
      },
      DEFAULT_MATCHING_CONFIG,
      3,
    );
    expect(calls).toEqual(['make_model', 'make', 'all']);
    expect(out.results).toHaveLength(3);
    expect(out.results[0]!.postId).toBe('m1');
  });

  it('stops early when the narrow scope already has k results', async () => {
    const out = await findSimilarWithExpansion(base, async () => [mk({ id: '1' }), mk({ id: '2' })], DEFAULT_MATCHING_CONFIG, 2);
    expect(out.scopesSearched).toEqual(['make_model']);
  });
});
