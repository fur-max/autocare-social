import { describe, expect, it } from 'vitest';
import { foldTurkish, jaccard, keyOf, normalizeText, ochiai, searchTokens, stemSet, tokenize } from '../../domain/text';

describe('Turkish normalisation', () => {
  it('handles dotted/dotless i and diacritics', () => {
    expect(foldTurkish('İSTANBUL ışık ÇĞÖŞÜ')).toBe('istanbul isik cgosu');
    expect(foldTurkish('IŞIK')).toBe('isik');
  });
  it('removes punctuation and collapses whitespace', () => {
    expect(normalizeText('  Fren!!  yaparken,   TİTREŞİM...  ')).toBe('fren yaparken titresim');
  });
  it('drops stop words and pure numbers', () => {
    expect(tokenize('Aracım 120000 km ve fren sesi var')).toEqual(['fren', 'sesi']);
  });
  it('groups inflected forms through prefix stemming', () => {
    const a = stemSet('titreşim'), b = stemSet('titreşimler başladı');
    expect([...a][0]).toBe('titre');
    expect(b.has('titre')).toBe(true);
  });
  it('produces stable keys for make/model', () => {
    expect(keyOf('Mercedes-Benz')).toBe('mercedesbenz');
    expect(keyOf('C 200')).toBe('c200');
    expect(searchTokens('Rölanti düzensiz', 'rölantide')).toEqual(['rolan', 'duzen']);
  });
});

describe('set similarity', () => {
  it('jaccard', () => {
    expect(jaccard(new Set([1, 2, 3]), new Set([2, 3, 4]))).toBeCloseTo(0.5);
    expect(jaccard(new Set(), new Set())).toBe(0);
  });
  it('ochiai', () => {
    expect(ochiai(new Set([1, 2]), new Set([2, 3, 4, 5, 6, 7, 8, 9]))).toBeCloseTo(1 / 4);
    expect(ochiai(new Set(), new Set([1]))).toBe(0);
  });
});
