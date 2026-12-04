import type { AppContext } from '../config/context';
import { C } from '../repositories/collections';
import {
  averageDailyKm,
  computeReminder,
  reminderSortKey,
  trackingScore,
  type ReminderResult,
} from '../domain/reminders';
import { SYSTEM_CATEGORIES } from '../domain/maintenance-categories';
import type {
  MaintenanceCategoryDoc,
  MaintenancePlanDoc,
  MaintenanceRecordDoc,
  MileageEntryDoc,
  VehicleDoc,
} from '../types/models';
import type { WithId } from '../store/types';

export interface VehicleReminder {
  categoryId: string;
  category: { key: string; label: { tr: string; en: string }; icon: string };
  planId: string | null;
  intervalKm: number | null;
  intervalMonths: number | null;
  lastService: { recordId: string; date: string; mileage: number } | null;
  /** Estimated date the distance threshold is reached, from average daily km. Estimate only. */
  estimatedMileageDueDate: string | null;
  result: ReminderResult;
}

export interface VehicleReminderSummary {
  vehicleId: string;
  reminders: VehicleReminder[];
  score: ReturnType<typeof trackingScore>;
  mileageStale: boolean;
  averageDailyKm: number | null;
  computedAt: string;
}

export async function categoriesFor(ctx: AppContext, ownerId: string): Promise<Array<WithId<MaintenanceCategoryDoc>>> {
  const custom = await ctx.store.query<MaintenanceCategoryDoc>(C.maintenanceCategories, { where: [['ownerId', '==', ownerId]] });
  return [...SYSTEM_CATEGORIES, ...custom.items];
}

/** Latest record per category: newest date, then highest mileage. */
export function latestByCategory(records: Array<WithId<MaintenanceRecordDoc>>): Map<string, WithId<MaintenanceRecordDoc>> {
  const out = new Map<string, WithId<MaintenanceRecordDoc>>();
  for (const r of records) {
    const cur = out.get(r.categoryId);
    if (!cur || r.date > cur.date || (r.date === cur.date && r.mileage > cur.mileage)) out.set(r.categoryId, r);
  }
  return out;
}

/**
 * Builds the reminder list for one vehicle. Nothing is cached: due values are derived from
 * the current records, plans and mileage every time, so deleting a record or changing an
 * interval is reflected immediately.
 */
export async function computeVehicleReminders(ctx: AppContext, vehicle: WithId<VehicleDoc>): Promise<VehicleReminderSummary> {
  const scope: Array<[string, '==', string]> = [
    ['ownerId', '==', vehicle.ownerId],
    ['vehicleId', '==', vehicle.id],
  ];
  const [plans, records, history, categories] = await Promise.all([
    ctx.store.query<MaintenancePlanDoc>(C.maintenancePlans, { where: scope }),
    ctx.store.query<MaintenanceRecordDoc>(C.maintenanceRecords, { where: scope, limit: 1000 }),
    ctx.store.query<MileageEntryDoc>(C.mileageHistory, { where: scope, orderBy: [['recordedAt', 'desc']], limit: 60 }),
    categoriesFor(ctx, vehicle.ownerId),
  ]);
  const catById = new Map(categories.map((c) => [c.id, c]));
  const latest = latestByCategory(records.items);
  const now = ctx.clock.now();
  const avg = averageDailyKm(history.items.map((h) => ({ mileage: h.mileage, recordedAt: new Date(h.recordedAt) })));
  const vehicleMileage = { mileage: vehicle.mileage, mileageUpdatedAt: new Date(vehicle.mileageUpdatedAt) };

  const reminders: VehicleReminder[] = [];
  const planned = new Set<string>();
  const build = (categoryId: string, plan: WithId<MaintenancePlanDoc> | null) => {
    const cat = catById.get(categoryId);
    if (!cat) return;
    const last = latest.get(categoryId) ?? null;
    const result = computeReminder(
      { intervalKm: plan?.intervalKm, intervalMonths: plan?.intervalMonths },
      last
        ? {
            date: new Date(last.date),
            mileage: last.mileage,
            nextDueDate: last.nextDueDate ? new Date(last.nextDueDate) : null,
            nextDueMileage: last.nextDueMileage,
          }
        : null,
      vehicleMileage,
      now,
      ctx.reminders,
    );
    let estimatedMileageDueDate: string | null = null;
    if (avg && result.remainingKm !== null && result.remainingKm > 0) {
      estimatedMileageDueDate = new Date(now.getTime() + (result.remainingKm / avg) * 86_400_000).toISOString();
    }
    reminders.push({
      categoryId,
      category: { key: cat.key, label: cat.label, icon: cat.icon },
      planId: plan?.id ?? null,
      intervalKm: plan?.intervalKm ?? null,
      intervalMonths: plan?.intervalMonths ?? null,
      lastService: last ? { recordId: last.id, date: last.date, mileage: last.mileage } : null,
      estimatedMileageDueDate,
      result,
    });
  };

  for (const plan of plans.items) {
    if (!plan.enabled) continue;
    planned.add(plan.categoryId);
    build(plan.categoryId, plan);
  }
  // Records that carry explicit next-due values remind even without a plan.
  for (const [categoryId, rec] of latest) {
    if (planned.has(categoryId)) continue;
    if (rec.nextDueDate || rec.nextDueMileage) build(categoryId, null);
  }

  reminders.sort((a, b) => reminderSortKey(a.result) - reminderSortKey(b.result));
  return {
    vehicleId: vehicle.id,
    reminders,
    score: trackingScore(reminders.map((r) => r.result.status)),
    mileageStale: reminders.some((r) => r.result.mileageStale) || computeReminder({}, null, vehicleMileage, now, ctx.reminders).mileageStale,
    averageDailyKm: avg,
    computedAt: now.toISOString(),
  };
}
