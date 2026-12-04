/**
 * Masks personal data that users sometimes paste into public posts: e-mail addresses,
 * phone numbers, Turkish licence plates and VINs. This is a best-effort safety net with
 * regular expressions, not a guarantee; moderators can still remove content.
 */
export type PiiKind = 'email' | 'phone' | 'plate' | 'vin';

export const PII_MASK = '•••';

const PATTERNS: Array<{ kind: PiiKind; re: RegExp }> = [
  { kind: 'email', re: /[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}/g },
  // VIN: 17 chars, digits + letters except I, O, Q, must contain at least one digit and one letter.
  { kind: 'vin', re: /\b(?=[A-HJ-NPR-Z0-9]*\d)(?=[A-HJ-NPR-Z0-9]*[A-HJ-NPR-Z])[A-HJ-NPR-Z0-9]{17}\b/gi },
  // Turkish mobile/landline: +90 5xx xxx xx xx, 0 5xx..., 5xx xxx xx xx, (212) xxx xx xx
  { kind: 'phone', re: /(?:\+?90[\s.-]?)?\(?0?[2-5]\d{2}\)?[\s.-]?\d{3}[\s.-]?\d{2}[\s.-]?\d{2}\b/g },
  // Turkish plates: 01–81 province code, 1–3 letters, 2–4 digits (e.g. 34 ABC 123, 06 A 1234).
  { kind: 'plate', re: /\b(0[1-9]|[1-7]\d|8[01])\s?[A-PR-VYZ]{1,3}\s?\d{2,4}\b/g },
];

export function maskPii(text: string): { text: string; found: PiiKind[] } {
  const found = new Set<PiiKind>();
  let out = text;
  for (const { kind, re } of PATTERNS) {
    out = out.replace(re, () => {
      found.add(kind);
      return PII_MASK;
    });
  }
  return { text: out, found: [...found] };
}
