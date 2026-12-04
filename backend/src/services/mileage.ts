import type { AppContext } from '../config/context';
import { C } from '../repositories/collections';
import type { MileageEntryDoc, MileageSource, VehicleDoc } from '../types/models';
import type { WithId } from '../store/types';
import { AppError } from '../utils/errors';
import { newId } from '../utils/ids';

export const MAX_MILEAGE = 2_000_000;

/**
 * Records a new odometer reading.
 * - Lower than the current value → rejected unless the user explicitly marks it as a correction
 *   (typo fix), in which case the history keeps an auditable `correction` entry.
 * - Equal value → refreshes `mileageUpdatedAt` ("still correct"), which clears staleness.
 * The app never reads the odometer by itself; every value is user-entered.
 */
export async function recordMileage(
  ctx: AppContext,
  vehicle: WithId<VehicleDoc>,
  mileage: number,
  opts: { source: MileageSource; correction?: boolean; recordedAt?: string },
): Promise<WithId<VehicleDoc>> {
  if (!Number.isInteger(mileage) || mileage < 0 || mileage > MAX_MILEAGE) {
    throw AppError.validation('Mileage must be a whole number between 0 and 2,000,000', [{ field: 'body.mileage', message: 'out_of_range' }]);
  }
  if (mileage < vehicle.mileage && !opts.correction) {
    throw new AppError('CONFLICT', 'New mileage is lower than the current mileage', [
      { field: 'body.mileage', message: `MILEAGE_DECREASE:${vehicle.mileage}` },
    ]);
  }
  const now = ctx.clock.now().toISOString();
  const entry: MileageEntryDoc = {
    ownerId: vehicle.ownerId,
    vehicleId: vehicle.id,
    mileage,
    recordedAt: opts.recordedAt ?? now,
    source: opts.correction && mileage < vehicle.mileage ? 'correction' : opts.source,
  };
  await ctx.store.runTransaction(async (tx) => {
    tx.update(C.vehicles, vehicle.id, { mileage, mileageUpdatedAt: now, updatedAt: now });
    tx.create(C.mileageHistory, newId(), entry);
  });
  return { ...vehicle, mileage, mileageUpdatedAt: now, updatedAt: now };
}

/** Loads a vehicle and enforces ownership. Foreign vehicles look exactly like missing ones. */
export async function getOwnedVehicle(ctx: AppContext, ownerId: string, vehicleId: string): Promise<WithId<VehicleDoc>> {
  const v = await ctx.store.get<VehicleDoc>(C.vehicles, vehicleId);
  if (!v || v.ownerId !== ownerId) throw AppError.notFound('Vehicle');
  return v;
}
