/**
 * Turkish-aware text normalisation used by search and by the similar-issue engine.
 *
 * Pipeline: Turkish lower-casing (İ→i, I→ı) → diacritic folding (ç ğ ı ö ş ü → c g i o s u)
 * → punctuation removal → tokenisation → stop-word removal → prefix stemming.
 *
 * Prefix stemming keeps the first N characters of a token. For an agglutinative language such
 * as Turkish, truncating to the first 5 characters is a well-known, dictionary-free baseline
 * that groups most inflected forms ("titreşim", "titreşimi", "titreşimler" → "titre").
 */

const FOLD: Record<string, string> = {
  ç: 'c',
  ğ: 'g',
  ı: 'i',
  ö: 'o',
  ş: 's',
  ü: 'u',
  â: 'a',
  î: 'i',
  û: 'u',
};

export const STEM_LENGTH = 5;

const STOP_WORDS_RAW = [
  // Turkish
  've', 'veya', 'ile', 'bir', 'bu', 'su', 'o', 'da', 'de', 'ki', 'mi', 'mu', 'icin', 'gibi', 'cok',
  'daha', 'en', 'ama', 'fakat', 'ancak', 'sonra', 'once', 'olan', 'oldu', 'olarak', 'var', 'yok',
  'ben', 'sen', 'biz', 'siz', 'onlar', 'benim', 'aracim', 'arac', 'araba', 'arabam', 'ne', 'nasil',
  'neden', 'her', 'hic', 'bazen', 'sadece', 'kadar', 'diye', 'ise', 'yani', 'hem', 'ya', 'sey',
  'geliyor', 'yapiyor', 'oluyor', 'var', 'merhaba', 'arkadaslar', 'tesekkurler', 'km',
  // English
  'the', 'a', 'an', 'and', 'or', 'of', 'to', 'in', 'on', 'my', 'is', 'it', 'when', 'with', 'for',
  'at', 'car', 'from', 'this', 'that', 'there', 'after', 'before', 'very', 'some',
];

/** Lower-cases with Turkish rules and folds diacritics. */
export function foldTurkish(input: string): string {
  const lowered = input.replace(/İ/g, 'i').replace(/I/g, 'ı').toLocaleLowerCase('tr-TR');
  let out = '';
  for (const ch of lowered.normalize('NFC')) out += FOLD[ch] ?? ch;
  // Strip any remaining combining marks (e.g. from decomposed input).
  return out.normalize('NFD').replace(/[̀-ͯ]/g, '');
}

export const STOP_WORDS = new Set(STOP_WORDS_RAW.map(foldTurkish));

export function normalizeText(input: string): string {
  return foldTurkish(input)
    .replace(/[^a-z0-9\s]/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

export function tokenize(input: string): string[] {
  const norm = normalizeText(input);
  if (!norm) return [];
  return norm.split(' ').filter((t) => t.length >= 2 && !STOP_WORDS.has(t) && !/^\d+$/.test(t));
}

export function stem(token: string, length = STEM_LENGTH): string {
  return token.length <= length ? token : token.slice(0, length);
}

/** Set of stems for a piece of text. */
export function stemSet(input: string): Set<string> {
  return new Set(tokenize(input).map((t) => stem(t)));
}

/** Search tokens stored on documents for cheap array-contains-any queries. */
export function searchTokens(...parts: Array<string | undefined | null>): string[] {
  const set = new Set<string>();
  for (const p of parts) if (p) for (const t of tokenize(p)) set.add(stem(t));
  return [...set].slice(0, 60);
}

export function jaccard<T>(a: Set<T>, b: Set<T>): number {
  if (a.size === 0 && b.size === 0) return 0;
  let inter = 0;
  for (const x of a) if (b.has(x)) inter++;
  return inter / (a.size + b.size - inter);
}

/** Otsuka–Ochiai (binary cosine) coefficient: |A∩B| / sqrt(|A|·|B|). */
export function ochiai<T>(a: Set<T>, b: Set<T>): number {
  if (a.size === 0 || b.size === 0) return 0;
  let inter = 0;
  for (const x of a) if (b.has(x)) inter++;
  return inter / Math.sqrt(a.size * b.size);
}

export function intersection<T>(a: Set<T>, b: Set<T>): T[] {
  const out: T[] = [];
  for (const x of a) if (b.has(x)) out.push(x);
  return out;
}

/** Normalised key for make/model comparisons ("Mercedes-Benz" → "mercedesbenz"). */
export function keyOf(value: string | undefined | null): string {
  return value ? normalizeText(value).replace(/\s+/g, '') : '';
}
