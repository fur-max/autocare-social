import { describe, expect, it } from 'vitest';
import { evaluateAll, generateDataset, ndcgAtK, precisionAtK, recallAtK, reciprocalRank } from '../../domain/evaluation';

describe('ranking metrics', () => {
  const rel = new Set(['a', 'c']);
  it('precision@k / recall@k', () => {
    expect(precisionAtK(['a', 'b', 'c', 'd', 'e'], rel, 5)).toBeCloseTo(0.4);
    expect(precisionAtK(['a'], rel, 5)).toBeCloseTo(0.2); // missing slots count as non-relevant
    expect(recallAtK(['x', 'a'], rel, 10)).toBeCloseTo(0.5);
  });
  it('reciprocal rank', () => {
    expect(reciprocalRank(['x', 'y', 'c'], rel)).toBeCloseTo(1 / 3);
    expect(reciprocalRank(['x'], rel)).toBe(0);
  });
  it('nDCG@k', () => {
    const gains = new Map([['a', 2], ['b', 1]]);
    expect(ndcgAtK(['a', 'b'], gains, 5)).toBeCloseTo(1);
    expect(ndcgAtK(['b', 'a'], gains, 5)).toBeLessThan(1);
    expect(ndcgAtK(['z'], gains, 5)).toBe(0);
  });
});

describe('synthetic evaluation', () => {
  it('is deterministic and produces bounded metrics for every configuration', () => {
    const d1 = generateDataset(7), d2 = generateDataset(7);
    expect(d1).toEqual(d2);
    expect(d1.corpus).toHaveLength(12 * 12);
    const results = evaluateAll(d1);
    expect(results.map((r) => r.name)).toContain('text_only_baseline');
    for (const r of results) {
      for (const v of [r.precisionAt5, r.recallAt10, r.mrr, r.ndcgAt5]) {
        expect(v).toBeGreaterThanOrEqual(0);
        expect(v).toBeLessThanOrEqual(1);
      }
    }
  });
});
