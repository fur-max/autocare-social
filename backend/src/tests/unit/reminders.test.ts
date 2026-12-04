import { describe, expect, it } from 'vitest';
import {
  addMonths,
  averageDailyKm,
  computeReminder,
  daysBetween,
  isMileageStale,
  trackingScore,
} from '../../domain/reminders';

const NOW = new Date('2026-06-15T10:00:00Z');
const fresh = (mileage: number | null) => ({ mileage, mileageUpdatedAt: new Date('2026-06-10T00:00:00Z') });

describe('date helpers', () => {
  it('adds months and clamps to the end of shorter months', () => {
    expect(addMonths(new Date('2026-01-31T00:00:00Z'), 1).toISOString().slice(0, 10)).toBe('2026-02-28');
    expect(addMonths(new Date('2028-01-31T00:00:00Z'), 1).toISOString().slice(0, 10)).toBe('2028-02-29');
    expect(addMonths(new Date('2026-11-15T00:00:00Z'), 3).toISOString().slice(0, 10)).toBe('2027-02-15');
  });
  it('counts calendar days in both directions', () => {
    expect(daysBetween(new Date('2026-06-15T23:00:00Z'), new Date('2026-06-16T01:00:00Z'))).toBe(1);
    expect(daysBetween(new Date('2026-06-15T00:00:00Z'), new Date('2026-06-10T00:00:00Z'))).toBe(-5);
  });
});

describe('computeReminder — distance', () => {
  it('reproduces the specification example (20 000 + 10 000, current 28 500 → 1 500 km left)', () => {
    const r = computeReminder({ intervalKm: 10_000 }, { mileage: 20_000 }, fresh(28_500), NOW);
    expect(r.nextDueMileage).toBe(30_000);
    expect(r.remainingKm).toBe(1_500);
    expect(r.status).toBe('ok'); // window = max(1000, 10%·10 000) = 1000 km
    expect(r.progress).toBeCloseTo(0.85);
  });

  it('is upcoming inside the km window', () => {
    const r = computeReminder({ intervalKm: 10_000 }, { mileage: 20_000 }, fresh(29_200), NOW);
    expect(r.status).toBe('upcoming');
    expect(r.triggeredBy).toEqual(['mileage']);
  });

  it('is due at the threshold and overdue after the grace window', () => {
    expect(computeReminder({ intervalKm: 10_000 }, { mileage: 20_000 }, fresh(30_000), NOW).status).toBe('due');
    expect(computeReminder({ intervalKm: 10_000 }, { mileage: 20_000 }, fresh(30_400), NOW).status).toBe('due');
    const late = computeReminder({ intervalKm: 10_000 }, { mileage: 20_000 }, fresh(30_500), NOW);
    expect(late.status).toBe('overdue');
    expect(late.remainingKm).toBe(-500);
  });

  it('scales the upcoming window with long intervals (triger 90 000 km → 9 000 km window)', () => {
    const r = computeReminder({ intervalKm: 90_000 }, { mileage: 0 }, fresh(82_000), NOW);
    expect(r.status).toBe('upcoming');
  });

  it('uses the explicit next-due mileage written on the record', () => {
    const r = computeReminder({ intervalKm: 10_000 }, { mileage: 20_000, nextDueMileage: 35_000 }, fresh(28_500), NOW);
    expect(r.nextDueMileage).toBe(35_000);
    expect(r.remainingKm).toBe(6_500);
  });
});

describe('computeReminder — time', () => {
  it('computes next due date from the interval in months', () => {
    const r = computeReminder({ intervalMonths: 12 }, { date: new Date('2025-08-01T00:00:00Z') }, fresh(null), NOW);
    expect(r.nextDueDate?.slice(0, 10)).toBe('2026-08-01');
    expect(r.remainingDays).toBe(47);
    expect(r.status).toBe('ok');
  });

  it('becomes upcoming 30 days before, due on the day, overdue after 14 days', () => {
    const last = { date: new Date('2025-07-01T00:00:00Z') };
    expect(computeReminder({ intervalMonths: 12 }, last, fresh(null), NOW).status).toBe('upcoming'); // 16 days left
    expect(computeReminder({ intervalMonths: 12 }, last, fresh(null), new Date('2026-07-01T09:00:00Z')).status).toBe('due');
    expect(computeReminder({ intervalMonths: 12 }, last, fresh(null), new Date('2026-07-14T09:00:00Z')).status).toBe('due');
    expect(computeReminder({ intervalMonths: 12 }, last, fresh(null), new Date('2026-07-15T09:00:00Z')).status).toBe('overdue');
  });
});

describe('computeReminder — combined and edge cases', () => {
  it('takes the most severe dimension and reports which one triggered', () => {
    const r = computeReminder(
      { intervalKm: 10_000, intervalMonths: 12 },
      { mileage: 20_000, date: new Date('2025-03-01T00:00:00Z') },
      fresh(22_000),
      NOW,
    );
    expect(r.mileageStatus).toBe('ok');
    expect(r.dateStatus).toBe('overdue');
    expect(r.status).toBe('overdue');
    expect(r.triggeredBy).toEqual(['date']);
  });

  it('reports both dimensions when both thresholds are exceeded at once', () => {
    const r = computeReminder(
      { intervalKm: 10_000, intervalMonths: 12 },
      { mileage: 20_000, date: new Date('2025-03-01T00:00:00Z') },
      fresh(40_000),
      NOW,
    );
    expect(r.status).toBe('overdue');
    expect(r.triggeredBy).toEqual(['mileage', 'date']);
  });

  it('returns insufficient_data without a last service', () => {
    const r = computeReminder({ intervalKm: 10_000, intervalMonths: 12 }, null, fresh(50_000), NOW);
    expect(r.status).toBe('insufficient_data');
    expect(r.warnings).toContain('NO_LAST_SERVICE');
  });

  it('returns insufficient_data without any interval', () => {
    const r = computeReminder({}, { mileage: 10_000, date: new Date('2026-01-01') }, fresh(12_000), NOW);
    expect(r.status).toBe('insufficient_data');
    expect(r.warnings).toContain('NO_INTERVAL');
  });

  it('cannot evaluate distance when current mileage is missing but still evaluates time', () => {
    const r = computeReminder(
      { intervalKm: 10_000, intervalMonths: 6 },
      { mileage: 20_000, date: new Date('2026-05-01T00:00:00Z') },
      { mileage: null },
      NOW,
    );
    expect(r.mileageStatus).toBe('insufficient_data');
    expect(r.dateStatus).toBe('ok');
    expect(r.status).toBe('ok');
    expect(r.warnings).toContain('MILEAGE_MISSING');
  });

  it('treats a negative current mileage as missing', () => {
    const r = computeReminder({ intervalKm: 10_000 }, { mileage: 20_000 }, { mileage: -5, mileageUpdatedAt: NOW }, NOW);
    expect(r.status).toBe('insufficient_data');
    expect(r.warnings).toContain('MILEAGE_MISSING');
  });

  it('flags stale mileage but still computes the status', () => {
    const r = computeReminder(
      { intervalKm: 10_000 },
      { mileage: 20_000 },
      { mileage: 25_000, mileageUpdatedAt: new Date('2026-03-01T00:00:00Z') },
      NOW,
    );
    expect(r.mileageStale).toBe(true);
    expect(r.warnings).toContain('MILEAGE_STALE');
    expect(r.status).toBe('ok');
  });

  it('uses the record mileage when it is above the stored current mileage', () => {
    const r = computeReminder({ intervalKm: 10_000 }, { mileage: 31_000 }, fresh(28_000), NOW);
    expect(r.warnings).toContain('LAST_SERVICE_MILEAGE_ABOVE_CURRENT');
    expect(r.remainingKm).toBe(10_000);
  });

  it('recomputes when the interval changes (no cached due values)', () => {
    const last = { mileage: 20_000 };
    expect(computeReminder({ intervalKm: 10_000 }, last, fresh(28_500), NOW).remainingKm).toBe(1_500);
    expect(computeReminder({ intervalKm: 15_000 }, last, fresh(28_500), NOW).remainingKm).toBe(6_500);
  });
});

describe('staleness, score and averages', () => {
  it('detects stale mileage at more than 30 days', () => {
    expect(isMileageStale({ mileage: 1, mileageUpdatedAt: new Date('2026-05-16T00:00:00Z') }, NOW)).toBe(false);
    expect(isMileageStale({ mileage: 1, mileageUpdatedAt: new Date('2026-05-15T00:00:00Z') }, NOW)).toBe(true);
    expect(isMileageStale({ mileage: 1 }, NOW)).toBe(true);
    expect(isMileageStale({ mileage: null }, NOW)).toBe(false);
  });

  it('computes the tracking score, excluding insufficient data', () => {
    const s = trackingScore(['ok', 'ok', 'upcoming', 'overdue', 'insufficient_data']);
    expect(s.considered).toBe(4);
    expect(s.score).toBe(70); // (1 + 1 + 0.8 + 0) / 4
    expect(s.counts.insufficient_data).toBe(1);
    expect(trackingScore(['insufficient_data']).score).toBeNull();
  });

  it('estimates average daily km only with enough history', () => {
    expect(averageDailyKm([{ mileage: 1000, recordedAt: new Date('2026-01-01') }])).toBeNull();
    expect(
      averageDailyKm([
        { mileage: 13_000, recordedAt: new Date('2026-01-31') },
        { mileage: 10_000, recordedAt: new Date('2026-01-01') },
      ]),
    ).toBe(100);
    expect(
      averageDailyKm([
        { mileage: 10_000, recordedAt: new Date('2026-01-01') },
        { mileage: 10_100, recordedAt: new Date('2026-01-03') },
      ]),
    ).toBeNull();
  });
});
