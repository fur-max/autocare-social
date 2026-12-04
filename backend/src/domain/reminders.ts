/**
 * Maintenance reminder engine (pure functions, no I/O).
 *
 *   nextDueMileage = lastServiceMileage + intervalKm
 *   remainingKm    = nextDueMileage − currentMileage
 *   nextDueDate    = lastServiceDate + intervalMonths
 *
 * Each dimension (distance, time) is classified independently; the overall status is the
 * most severe one and `triggeredBy` tells which dimension(s) caused it. Explicit "next due"
 * values written on a service record (e.g. a workshop sticker) take precedence over the
 * computed interval. Intervals are always user-defined or user-confirmed — the system never
 * claims to know a manufacturer schedule.
 */

export type ReminderStatus = 'ok' | 'upcoming' | 'due' | 'overdue' | 'insufficient_data';

export type ReminderWarning =
  | 'MILEAGE_MISSING'
  | 'MILEAGE_STALE'
  | 'LAST_SERVICE_MILEAGE_ABOVE_CURRENT'
  | 'NO_LAST_SERVICE'
  | 'NO_INTERVAL';

export interface ReminderConfig {
  /** Days before the due date at which a plan becomes "upcoming". */
  upcomingDays: number;
  /** Minimum km window for "upcoming"; the effective window is max(this, ratio·interval). */
  upcomingKmMin: number;
  upcomingKmRatio: number;
  /** After the due point, a plan stays "due" for this grace window before it is "overdue". */
  graceDays: number;
  graceKmMin: number;
  graceKmRatio: number;
  /** Mileage readings older than this are flagged as stale. */
  staleMileageDays: number;
}

export const DEFAULT_REMINDER_CONFIG: ReminderConfig = {
  upcomingDays: 30,
  upcomingKmMin: 1000,
  upcomingKmRatio: 0.1,
  graceDays: 14,
  graceKmMin: 500,
  graceKmRatio: 0.05,
  staleMileageDays: 30,
};

export interface PlanInput {
  intervalKm?: number | null;
  intervalMonths?: number | null;
}

export interface LastServiceInput {
  date?: Date | null;
  mileage?: number | null;
  /** Explicit next-due values recorded with the service (override the interval). */
  nextDueDate?: Date | null;
  nextDueMileage?: number | null;
}

export interface VehicleMileageInput {
  mileage?: number | null;
  mileageUpdatedAt?: Date | null;
}

export interface ReminderResult {
  status: ReminderStatus;
  triggeredBy: Array<'mileage' | 'date'>;
  nextDueMileage: number | null;
  remainingKm: number | null;
  nextDueDate: string | null;
  remainingDays: number | null;
  /** Share of the interval already used (0 = just serviced, ≥1 = due). Max of both dimensions. */
  progress: number | null;
  mileageStatus: ReminderStatus;
  dateStatus: ReminderStatus;
  mileageStale: boolean;
  warnings: ReminderWarning[];
}

const DAY_MS = 86_400_000;
const SEVERITY: Record<ReminderStatus, number> = { insufficient_data: -1, ok: 0, upcoming: 1, due: 2, overdue: 3 };

/** Adds calendar months, clamping to the last day of the target month (31 Jan + 1 month = 28/29 Feb). */
export function addMonths(date: Date, months: number): Date {
  const d = new Date(Date.UTC(date.getUTCFullYear(), date.getUTCMonth(), 1, date.getUTCHours(), date.getUTCMinutes()));
  d.setUTCMonth(d.getUTCMonth() + months);
  const lastDay = new Date(Date.UTC(d.getUTCFullYear(), d.getUTCMonth() + 1, 0)).getUTCDate();
  d.setUTCDate(Math.min(date.getUTCDate(), lastDay));
  return d;
}

/** Whole calendar days from `from` to `to` (UTC date parts), negative when `to` is in the past. */
export function daysBetween(from: Date, to: Date): number {
  const a = Date.UTC(from.getUTCFullYear(), from.getUTCMonth(), from.getUTCDate());
  const b = Date.UTC(to.getUTCFullYear(), to.getUTCMonth(), to.getUTCDate());
  return Math.round((b - a) / DAY_MS);
}

function classify(remaining: number, upcomingWindow: number, graceWindow: number): ReminderStatus {
  if (remaining > upcomingWindow) return 'ok';
  if (remaining > 0) return 'upcoming';
  if (remaining > -graceWindow) return 'due';
  return 'overdue';
}

export function isMileageStale(vehicle: VehicleMileageInput, now: Date, config: ReminderConfig = DEFAULT_REMINDER_CONFIG): boolean {
  if (vehicle.mileage === null || vehicle.mileage === undefined) return false;
  if (!vehicle.mileageUpdatedAt) return true;
  return daysBetween(vehicle.mileageUpdatedAt, now) > config.staleMileageDays;
}

export function computeReminder(
  plan: PlanInput,
  last: LastServiceInput | null,
  vehicle: VehicleMileageInput,
  now: Date,
  config: ReminderConfig = DEFAULT_REMINDER_CONFIG,
): ReminderResult {
  const warnings: ReminderWarning[] = [];
  const intervalKm = plan.intervalKm && plan.intervalKm > 0 ? plan.intervalKm : null;
  const intervalMonths = plan.intervalMonths && plan.intervalMonths > 0 ? plan.intervalMonths : null;

  const hasExplicitNext = !!(last?.nextDueDate || (last?.nextDueMileage ?? 0) > 0);
  if (!intervalKm && !intervalMonths && !hasExplicitNext) warnings.push('NO_INTERVAL');
  if (!last || (!last.date && (last.mileage === null || last.mileage === undefined))) {
    if (!hasExplicitNext) warnings.push('NO_LAST_SERVICE');
  }

  const rawCurrent = vehicle.mileage !== null && vehicle.mileage !== undefined && vehicle.mileage >= 0 ? vehicle.mileage : null;
  if (rawCurrent === null) warnings.push('MILEAGE_MISSING');
  const stale = isMileageStale(vehicle, now, config);
  if (stale) warnings.push('MILEAGE_STALE');

  let current = rawCurrent;
  const lastMileage = last?.mileage !== null && last?.mileage !== undefined && last.mileage >= 0 ? last.mileage : null;
  if (current !== null && lastMileage !== null && lastMileage > current) {
    // The service record proves the car has driven at least this far.
    warnings.push('LAST_SERVICE_MILEAGE_ABOVE_CURRENT');
    current = lastMileage;
  }

  // --- distance dimension -------------------------------------------------
  let nextDueMileage: number | null = null;
  if (last?.nextDueMileage && last.nextDueMileage > 0) nextDueMileage = last.nextDueMileage;
  else if (intervalKm !== null && lastMileage !== null) nextDueMileage = lastMileage + intervalKm;

  let remainingKm: number | null = null;
  let mileageStatus: ReminderStatus = 'insufficient_data';
  let kmProgress: number | null = null;
  if (nextDueMileage !== null && current !== null) {
    remainingKm = nextDueMileage - current;
    const span = intervalKm ?? (lastMileage !== null ? nextDueMileage - lastMileage : null);
    const ref = span && span > 0 ? span : 10_000;
    const upcoming = Math.max(config.upcomingKmMin, ref * config.upcomingKmRatio);
    const grace = Math.max(config.graceKmMin, ref * config.graceKmRatio);
    mileageStatus = classify(remainingKm, upcoming, grace);
    if (span && span > 0) kmProgress = (span - remainingKm) / span;
  }

  // --- time dimension -----------------------------------------------------
  let nextDueDate: Date | null = null;
  if (last?.nextDueDate) nextDueDate = last.nextDueDate;
  else if (intervalMonths !== null && last?.date) nextDueDate = addMonths(last.date, intervalMonths);

  let remainingDays: number | null = null;
  let dateStatus: ReminderStatus = 'insufficient_data';
  let dayProgress: number | null = null;
  if (nextDueDate !== null) {
    remainingDays = daysBetween(now, nextDueDate);
    dateStatus = classify(remainingDays, config.upcomingDays, config.graceDays);
    if (last?.date) {
      const span = daysBetween(last.date, nextDueDate);
      if (span > 0) dayProgress = (span - remainingDays) / span;
    }
  }

  // --- combine ------------------------------------------------------------
  let status: ReminderStatus = 'insufficient_data';
  const triggeredBy: Array<'mileage' | 'date'> = [];
  const worst = Math.max(SEVERITY[mileageStatus], SEVERITY[dateStatus]);
  if (worst >= 0) {
    status = (Object.keys(SEVERITY) as ReminderStatus[]).find((s) => SEVERITY[s] === worst)!;
    if (worst > 0) {
      if (SEVERITY[mileageStatus] === worst) triggeredBy.push('mileage');
      if (SEVERITY[dateStatus] === worst) triggeredBy.push('date');
    }
  }

  const progresses = [kmProgress, dayProgress].filter((p): p is number => p !== null);
  const progress = progresses.length ? Math.max(0, Math.round(Math.max(...progresses) * 1000) / 1000) : null;

  return {
    status,
    triggeredBy,
    nextDueMileage,
    remainingKm,
    nextDueDate: nextDueDate ? nextDueDate.toISOString() : null,
    remainingDays,
    progress,
    mileageStatus,
    dateStatus,
    mileageStale: stale,
    warnings,
  };
}

/**
 * "Maintenance tracking score" (0–100). It reflects how up to date the user's *recorded*
 * maintenance plans are — not the mechanical health of the vehicle.
 * Plans with insufficient data are excluded from the average and reported separately.
 */
export const STATUS_SCORE_WEIGHT: Record<Exclude<ReminderStatus, 'insufficient_data'>, number> = {
  ok: 1,
  upcoming: 0.8,
  due: 0.4,
  overdue: 0,
};

export interface TrackingScore {
  score: number | null;
  counts: Record<ReminderStatus, number>;
  considered: number;
  weights: typeof STATUS_SCORE_WEIGHT;
}

export function trackingScore(statuses: ReminderStatus[]): TrackingScore {
  const counts: Record<ReminderStatus, number> = { ok: 0, upcoming: 0, due: 0, overdue: 0, insufficient_data: 0 };
  let sum = 0;
  let considered = 0;
  for (const s of statuses) {
    counts[s]++;
    if (s !== 'insufficient_data') {
      sum += STATUS_SCORE_WEIGHT[s];
      considered++;
    }
  }
  return {
    score: considered > 0 ? Math.round((sum / considered) * 100) : null,
    counts,
    considered,
    weights: STATUS_SCORE_WEIGHT,
  };
}

/**
 * Average daily distance from a mileage history (oldest→newest). Returns null when fewer
 * than two readings ≥ 7 days apart exist. Used only to *estimate* when a distance-based
 * reminder will be reached; always labelled as an estimate in the UI.
 */
export function averageDailyKm(history: Array<{ mileage: number; recordedAt: Date }>): number | null {
  if (history.length < 2) return null;
  const sorted = [...history].sort((a, b) => a.recordedAt.getTime() - b.recordedAt.getTime());
  const first = sorted[0]!;
  const last = sorted[sorted.length - 1]!;
  const days = daysBetween(first.recordedAt, last.recordedAt);
  if (days < 7 || last.mileage <= first.mileage) return null;
  return Math.round(((last.mileage - first.mileage) / days) * 10) / 10;
}

/** Severity order used to sort reminder lists (most urgent first). */
export function reminderSortKey(r: Pick<ReminderResult, 'status' | 'remainingDays' | 'remainingKm'>): number {
  const sev = SEVERITY[r.status];
  const d = r.remainingDays ?? 100_000;
  const k = r.remainingKm !== null ? r.remainingKm / 50 : 100_000; // ~50 km/day heuristic for ordering only
  return -sev * 1_000_000 + Math.min(d, k);
}
