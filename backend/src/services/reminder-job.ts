import type { AppContext } from '../config/context';
import { C } from '../repositories/collections';
import { daysBetween } from '../domain/reminders';
import type { NotificationType, VehicleDoc } from '../types/models';
import { computeVehicleReminders } from './reminders';
import { notify, type NotifyOutcome } from './notifications';

const TYPE_FOR_STATUS: Partial<Record<string, NotificationType>> = {
  upcoming: 'maintenance_upcoming',
  due: 'maintenance_due',
  overdue: 'maintenance_overdue',
};

export interface ReminderJobReport {
  vehiclesScanned: number;
  outcomes: Record<NotifyOutcome, number>;
}

/**
 * Scans every vehicle, computes reminders and emits notifications for upcoming / due /
 * overdue plans and for stale mileage. Safe to run as often as desired: dedupe keys include
 * the status and the service-cycle anchor, so each state of each cycle notifies once.
 * A new service record starts a new cycle (new anchor) and can notify again later.
 */
export async function runReminderJob(ctx: AppContext): Promise<ReminderJobReport> {
  const report: ReminderJobReport = { vehiclesScanned: 0, outcomes: { created: 0, duplicate: 0, disabled: 0, no_user: 0 } };
  let cursor: string | null = null;
  do {
    const page: { items: Array<VehicleDoc & { id: string }>; nextCursor: string | null } = await ctx.store.query<VehicleDoc>(C.vehicles, {
      orderBy: [['createdAt', 'asc']],
      limit: 100,
      cursor,
    });
    for (const vehicle of page.items) {
      report.vehiclesScanned++;
      const summary = await computeVehicleReminders(ctx, vehicle);
      const label = `${vehicle.make} ${vehicle.model}`;
      for (const r of summary.reminders) {
        const type = TYPE_FOR_STATUS[r.result.status];
        if (!type) continue;
        const anchor = r.lastService?.recordId ?? `${r.result.nextDueDate ?? ''}|${r.result.nextDueMileage ?? ''}`;
        const outcome = await notify(ctx, {
          userId: vehicle.ownerId,
          type,
          params: {
            vehicle: label,
            vehicleId: vehicle.id,
            categoryId: r.categoryId,
            categoryTr: r.category.label.tr,
            categoryEn: r.category.label.en,
            remainingKm: r.result.remainingKm,
            remainingDays: r.result.remainingDays,
          },
          link: `/garage/${vehicle.id}/reminders`,
          dedupeKey: `maint:${vehicle.id}:${r.categoryId}:${r.result.status}:${anchor}`,
        });
        report.outcomes[outcome]++;
      }
      const staleDays = daysBetween(new Date(vehicle.mileageUpdatedAt), ctx.clock.now());
      if (staleDays > ctx.reminders.staleMileageDays) {
        const outcome = await notify(ctx, {
          userId: vehicle.ownerId,
          type: 'mileage_reminder',
          params: { vehicle: label, vehicleId: vehicle.id, days: staleDays },
          link: `/garage/${vehicle.id}`,
          // One reminder per 30-day period of staleness.
          dedupeKey: `mileage:${vehicle.id}:${vehicle.mileageUpdatedAt}:${Math.floor(staleDays / 30)}`,
        });
        report.outcomes[outcome]++;
      }
    }
    cursor = page.nextCursor;
  } while (cursor);
  ctx.logger.info({ job: 'reminders', ...report }, 'reminder job finished');
  return report;
}
