import { describe, expect, it } from 'vitest';
import { maskPii, PII_MASK } from '../../domain/pii';

describe('maskPii', () => {
  it('masks e-mail, phone, plate and VIN', () => {
    const r = maskPii('Bana ali.veli@example.com ya da 0532 123 45 67 üzerinden ulaşın. Plaka 34 ABC 123, şasi WVWZZZ1KZAW123456.');
    expect(r.text).not.toMatch(/example\.com|0532|34 ABC 123|WVWZZZ/);
    expect(r.found.sort()).toEqual(['email', 'phone', 'plate', 'vin']);
    expect(r.text.split(PII_MASK).length - 1).toBe(4);
  });
  it('handles +90 numbers and compact plates', () => {
    expect(maskPii('+90 (532) 123-45-67').found).toEqual(['phone']);
    expect(maskPii('06A1234 plakalı').found).toEqual(['plate']);
  });
  it('leaves ordinary automotive text alone', () => {
    const t = 'Golf 1.4 TSI 2018, 95000 km, DSG 7 ileri. 320i F30 kasa. 15W40 yağ.';
    expect(maskPii(t)).toEqual({ text: t, found: [] });
  });
});
