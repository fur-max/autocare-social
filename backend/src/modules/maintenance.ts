import type { RequestHandler } from 'express';
import multer from 'multer';
import type { AppContext } from '../config/context';
import { requireProfile } from '../middleware/auth';
import { C } from '../repositories/collections';
import { SYSTEM_CATEGORIES } from '../domain/maintenance-categories';
import { daysBetween } from '../domain/reminders';
import type { MaintenanceCategoryDoc, MaintenancePlanDoc, MaintenanceRecordDoc, VehicleDoc } from '../types/models';
import type { WithId } from '../store/types';
import { ApiRouter, IdParams } from '../utils/api-router';
import { AppError } from '../utils/errors';
import { newId } from '../utils/ids';
import { z } from '../utils/openapi';
import { created, noContent, ok } from '../utils/response';
import { MAX_MILEAGE, getOwnedVehicle, recordMileage } from '../services/mileage';
import { categoriesFor, computeVehicleReminders } from '../services/reminders';

const IsoDate = z
  .string()
  .regex(/^\d{4}-\d{2}-\d{2}(T.*)?$/, 'Use ISO date (YYYY-MM-DD)')
  .refine((s) => !Number.isNaN(Date.parse(s)), 'Invalid date');
const toDayIso = (s: string) => `${s.slice(0, 10)}T00:00:00.000Z`;
const optText = (max: number) => z.string().trim().max(max).nullable().optional().transform((v) => (v === '' ? null : v ?? null));

const RecordFields = {
  vehicleId: z.string().min(1).max(128),
  categoryId: z.string().min(1).max(128),
  date: IsoDate,
  mileage: z.number().int().min(0).max(MAX_MILEAGE),
  serviceName: optText(80),
  cost: z.number().min(0).max(10_000_000).nullable().optional(),
  currency: z.string().length(3).toUpperCase().default('TRY'),
  notes: optText(1000),
  documentUrl: z.string().url().max(1024).nullable().optional(),
  nextDueDate: IsoDate.nullable().optional(),
  nextDueMileage: z.number().int().min(1).max(MAX_MILEAGE).nullable().optional(),
};

export const CreateRecordBody = z
  .object({ ...RecordFields, force: z.boolean().default(false) })
  .strict()
  .refine((b) => !b.nextDueMileage || b.nextDueMileage > b.mileage, { message: 'Next due mileage must be greater than the service mileage', path: ['nextDueMileage'] })
  .refine((b) => !b.nextDueDate || b.nextDueDate.slice(0, 10) > b.date.slice(0, 10), { message: 'Next due date must be after the service date', path: ['nextDueDate'] });

const UpdateRecordBody = z
  .object({
    categoryId: RecordFields.categoryId.optional(),
    date: IsoDate.optional(),
    mileage: RecordFields.mileage.optional(),
    serviceName: RecordFields.serviceName,
    cost: RecordFields.cost,
    currency: z.string().length(3).toUpperCase().optional(),
    notes: RecordFields.notes,
    documentUrl: RecordFields.documentUrl,
    nextDueDate: RecordFields.nextDueDate,
    nextDueMileage: RecordFields.nextDueMileage,
  })
  .strict();

const ListQuery = z.object({
  vehicleId: z.string().max(128).optional(),
  categoryId: z.string().max(128).optional(),
  from: IsoDate.optional(),
  to: IsoDate.optional(),
  minMileage: z.coerce.number().int().min(0).optional(),
  maxMileage: z.coerce.number().int().min(0).optional(),
  limit: z.coerce.number().int().min(1).max(100).default(30),
  cursor: z.string().max(1024).optional(),
});

function serializeRecord(r: WithId<MaintenanceRecordDoc>) {
  const { ownerId: _o, ...rest } = r;
  return rest;
}

type Warning = 'MILEAGE_ORDER_INCONSISTENT' | 'VEHICLE_MILEAGE_UPDATED';

export function maintenanceRouter(ctx: AppContext, auth: RequestHandler) {
  const api = new ApiRouter('Maintenance', auth);
  const upload = multer({ storage: multer.memoryStorage(), limits: { fileSize: ctx.env.MAX_UPLOAD_BYTES, files: 1 } });

  async function assertCategory(ownerId: string, categoryId: string) {
    if (SYSTEM_CATEGORIES.some((c) => c.id === categoryId)) return;
    const c = await ctx.store.get<MaintenanceCategoryDoc>(C.maintenanceCategories, categoryId);
    if (!c || c.ownerId !== ownerId) throw AppError.validation('Unknown maintenance category', [{ field: 'body.categoryId', message: 'unknown' }]);
  }

  async function getOwnedRecord(ownerId: string, id: string) {
    const r = await ctx.store.get<MaintenanceRecordDoc>(C.maintenanceRecords, id);
    if (!r || r.ownerId !== ownerId) throw AppError.notFound('Maintenance record');
    return r;
  }

  /** Validates the record against the vehicle's odometer and other records. */
  async function checkConsistency(
    vehicle: WithId<VehicleDoc>,
    rec: { date: string; mileage: number; categoryId: string },
    opts: { excludeId?: string; force?: boolean },
  ): Promise<{ warnings: Warning[]; bumpVehicle: boolean }> {
    const now = ctx.clock.now();
    if (daysBetween(now, new Date(rec.date)) > 1) {
      throw AppError.validation('Maintenance date cannot be in the future', [{ field: 'body.date', message: 'FUTURE_DATE' }]);
    }
    const warnings: Warning[] = [];
    let bumpVehicle = false;
    if (rec.mileage > vehicle.mileage) {
      // A record newer than the last odometer update proves a higher mileage → update the car.
      if (rec.date.slice(0, 10) >= vehicle.mileageUpdatedAt.slice(0, 10)) bumpVehicle = true;
      else {
        throw AppError.validation('Service mileage is higher than the vehicle mileage recorded after that date', [
          { field: 'body.mileage', message: `MILEAGE_INCONSISTENT:${vehicle.mileage}` },
        ]);
      }
    }
    const { items } = await ctx.store.query<MaintenanceRecordDoc>(C.maintenanceRecords, {
      where: [
        ['ownerId', '==', vehicle.ownerId],
        ['vehicleId', '==', vehicle.id],
      ],
      limit: 1000,
    });
    const others = items.filter((r) => r.id !== opts.excludeId);
    const day = rec.date.slice(0, 10);
    if (!opts.force && others.some((r) => r.categoryId === rec.categoryId && r.date.slice(0, 10) === day && r.mileage === rec.mileage)) {
      throw new AppError('CONFLICT', 'An identical maintenance record already exists', [{ field: 'body', message: 'DUPLICATE_RECORD' }]);
    }
    const inconsistent = others.some(
      (r) => (r.date.slice(0, 10) < day && r.mileage > rec.mileage) || (r.date.slice(0, 10) > day && r.mileage < rec.mileage),
    );
    if (inconsistent) warnings.push('MILEAGE_ORDER_INCONSISTENT');
    if (bumpVehicle) warnings.push('VEHICLE_MILEAGE_UPDATED');
    return { warnings, bumpVehicle };
  }

  // ---------------- categories ----------------
  api.add({
    method: 'get',
    path: '/maintenance/categories',
    summary: 'System and custom maintenance categories (suggested intervals are general guidance, not manufacturer data)',
    handler: async (req, res) => {
      const user = requireProfile(req);
      ok(res, (await categoriesFor(ctx, user.id)).map(({ ownerId: _o, ...c }) => c));
    },
  });

  api.add({
    method: 'post',
    path: '/maintenance/categories',
    summary: 'Create a custom maintenance category',
    body: z
      .object({
        label: z.string().trim().min(2).max(40),
        suggestedIntervalKm: z.number().int().min(100).max(500_000).nullable().optional(),
        suggestedIntervalMonths: z.number().int().min(1).max(240).nullable().optional(),
      })
      .strict(),
    handler: async (req, res) => {
      const user = requireProfile(req);
      const count = await ctx.store.count(C.maintenanceCategories, [['ownerId', '==', user.id]]);
      if (count >= 30) throw AppError.validation('At most 30 custom categories');
      const id = `usr_${newId()}`;
      const doc: MaintenanceCategoryDoc = {
        key: 'custom',
        label: { tr: req.body.label, en: req.body.label },
        icon: 'custom',
        system: false,
        ownerId: user.id,
        suggestedIntervalKm: req.body.suggestedIntervalKm ?? null,
        suggestedIntervalMonths: req.body.suggestedIntervalMonths ?? null,
        createdAt: ctx.clock.now().toISOString(),
      };
      await ctx.store.create(C.maintenanceCategories, id, doc);
      const { ownerId: _o, ...rest } = doc;
      created(res, { id, ...rest });
    },
  });

  api.add({
    method: 'delete',
    path: '/maintenance/categories/:id',
    summary: 'Delete an unused custom category',
    params: IdParams,
    status: 204,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const c = await ctx.store.get<MaintenanceCategoryDoc>(C.maintenanceCategories, req.params.id);
      if (!c || c.ownerId !== user.id) throw AppError.notFound('Category');
      const used = await ctx.store.count(C.maintenanceRecords, [
        ['ownerId', '==', user.id],
        ['categoryId', '==', c.id],
      ]);
      if (used > 0) throw AppError.conflict('Category is used by maintenance records');
      await ctx.store.deleteWhere(C.maintenancePlans, [
        ['ownerId', '==', user.id],
        ['categoryId', '==', c.id],
      ]);
      await ctx.store.delete(C.maintenanceCategories, c.id);
      noContent(res);
    },
  });

  // ---------------- records ----------------
  api.add({
    method: 'get',
    path: '/maintenance',
    summary: 'Maintenance history with filters (vehicle, category, date range, mileage range)',
    query: ListQuery,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const q = req.query;
      const where: Array<[string, '==' | '>=' | '<=', unknown]> = [['ownerId', '==', user.id]];
      if (q.vehicleId) where.push(['vehicleId', '==', q.vehicleId]);
      if (q.categoryId) where.push(['categoryId', '==', q.categoryId]);
      if (q.from) where.push(['date', '>=', toDayIso(q.from)]);
      if (q.to) where.push(['date', '<=', `${q.to.slice(0, 10)}T23:59:59.999Z`]);
      const page = await ctx.store.query<MaintenanceRecordDoc>(C.maintenanceRecords, {
        where,
        orderBy: [['date', 'desc']],
        limit: q.limit,
        cursor: q.cursor,
      });
      // Mileage range is applied in memory: Firestore allows range filters on one field per query.
      const items = page.items.filter(
        (r) => (q.minMileage === undefined || r.mileage >= q.minMileage) && (q.maxMileage === undefined || r.mileage <= q.maxMileage),
      );
      ok(res, items.map(serializeRecord), { nextCursor: page.nextCursor });
    },
  });

  api.add({
    method: 'post',
    path: '/maintenance',
    summary: 'Add a maintenance record',
    description:
      'Rejects future dates, duplicates (same vehicle, category, day and mileage — override with force=true) and mileages that contradict a later odometer reading. ' +
      'A record newer than the last odometer reading with a higher mileage updates the vehicle mileage.',
    body: CreateRecordBody,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const b = req.body;
      const vehicle = await getOwnedVehicle(ctx, user.id, b.vehicleId);
      await assertCategory(user.id, b.categoryId);
      const date = toDayIso(b.date);
      const { warnings, bumpVehicle } = await checkConsistency(vehicle, { date, mileage: b.mileage, categoryId: b.categoryId }, { force: b.force });
      const now = ctx.clock.now().toISOString();
      const id = newId();
      const doc: MaintenanceRecordDoc = {
        ownerId: user.id,
        vehicleId: vehicle.id,
        categoryId: b.categoryId,
        date,
        mileage: b.mileage,
        serviceName: b.serviceName ?? null,
        cost: b.cost ?? null,
        currency: b.currency,
        notes: b.notes ?? null,
        documentUrl: b.documentUrl ?? null,
        nextDueDate: b.nextDueDate ? toDayIso(b.nextDueDate) : null,
        nextDueMileage: b.nextDueMileage ?? null,
        source: 'manual',
        createdAt: now,
        updatedAt: now,
      };
      await ctx.store.create(C.maintenanceRecords, id, doc);
      if (bumpVehicle) await recordMileage(ctx, vehicle, b.mileage, { source: 'maintenance' });
      created(res, { ...serializeRecord({ ...doc, id }), warnings });
    },
  });

  api.add({
    method: 'get',
    path: '/maintenance/stats',
    summary: 'Cost totals (overall, per category, per month) for records that have a cost',
    query: z.object({ vehicleId: z.string().max(128).optional(), months: z.coerce.number().int().min(1).max(60).default(12) }),
    handler: async (req, res) => {
      const user = requireProfile(req);
      const where: Array<[string, '==', unknown]> = [['ownerId', '==', user.id]];
      if (req.query.vehicleId) where.push(['vehicleId', '==', req.query.vehicleId]);
      const { items } = await ctx.store.query<MaintenanceRecordDoc>(C.maintenanceRecords, { where, limit: 2000 });
      const now = ctx.clock.now();
      const byCategory: Record<string, number> = {};
      const byMonth: Record<string, number> = {};
      for (let i = req.query.months - 1; i >= 0; i--) {
        const d = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth() - i, 1));
        byMonth[d.toISOString().slice(0, 7)] = 0;
      }
      let total = 0;
      let withCost = 0;
      const currencies = new Set<string>();
      for (const r of items) {
        if (r.cost === null) continue;
        withCost++;
        total += r.cost;
        currencies.add(r.currency);
        byCategory[r.categoryId] = (byCategory[r.categoryId] ?? 0) + r.cost;
        const m = r.date.slice(0, 7);
        if (m in byMonth) byMonth[m]! += r.cost;
      }
      ok(res, {
        total: Math.round(total * 100) / 100,
        recordCount: items.length,
        recordsWithCost: withCost,
        currencies: [...currencies],
        byCategory,
        byMonth: Object.entries(byMonth).map(([month, amount]) => ({ month, amount: Math.round(amount * 100) / 100 })),
      });
    },
  });

  api.add({
    method: 'get',
    path: '/maintenance/:id',
    summary: 'Maintenance record detail',
    params: IdParams,
    handler: async (req, res) => {
      const user = requireProfile(req);
      ok(res, serializeRecord(await getOwnedRecord(user.id, req.params.id)));
    },
  });

  api.add({
    method: 'patch',
    path: '/maintenance/:id',
    summary: 'Edit a maintenance record',
    params: IdParams,
    body: UpdateRecordBody,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const cur = await getOwnedRecord(user.id, req.params.id);
      const b = req.body;
      if (b.categoryId) await assertCategory(user.id, b.categoryId);
      const merged = {
        date: b.date ? toDayIso(b.date) : cur.date,
        mileage: b.mileage ?? cur.mileage,
        categoryId: b.categoryId ?? cur.categoryId,
      };
      const nextDueMileage = b.nextDueMileage !== undefined ? b.nextDueMileage : cur.nextDueMileage;
      const nextDueDate = b.nextDueDate !== undefined ? (b.nextDueDate ? toDayIso(b.nextDueDate) : null) : cur.nextDueDate;
      if (nextDueMileage && nextDueMileage <= merged.mileage) throw AppError.validation('Next due mileage must be greater than the service mileage', [{ field: 'body.nextDueMileage', message: 'invalid' }]);
      if (nextDueDate && nextDueDate.slice(0, 10) <= merged.date.slice(0, 10)) throw AppError.validation('Next due date must be after the service date', [{ field: 'body.nextDueDate', message: 'invalid' }]);
      const vehicle = await getOwnedVehicle(ctx, user.id, cur.vehicleId);
      const { warnings, bumpVehicle } = await checkConsistency(vehicle, merged, { excludeId: cur.id });
      const patch: Record<string, unknown> = { ...merged, nextDueMileage, nextDueDate, updatedAt: ctx.clock.now().toISOString() };
      for (const k of ['serviceName', 'cost', 'currency', 'notes', 'documentUrl'] as const) if (b[k] !== undefined) patch[k] = b[k];
      await ctx.store.update(C.maintenanceRecords, cur.id, patch);
      if (bumpVehicle) await recordMileage(ctx, vehicle, merged.mileage, { source: 'maintenance' });
      const fresh = (await ctx.store.get<MaintenanceRecordDoc>(C.maintenanceRecords, cur.id))!;
      ok(res, { ...serializeRecord(fresh), warnings });
    },
  });

  api.add({
    method: 'delete',
    path: '/maintenance/:id',
    summary: 'Delete a maintenance record (reminders are recomputed from the remaining records)',
    params: IdParams,
    status: 204,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const r = await getOwnedRecord(user.id, req.params.id);
      await ctx.store.delete(C.maintenanceRecords, r.id);
      noContent(res);
    },
  });

  api.add({
    method: 'post',
    path: '/maintenance/documents',
    summary: 'Upload an invoice or document (JPEG/PNG/WebP/PDF); returns a URL to store on a record',
    multipart: true,
    middleware: [upload.single('file')],
    handler: async (req, res) => {
      const user = requireProfile(req);
      if (!req.file) throw AppError.validation('File is required', [{ field: 'file', message: 'required' }]);
      const stored = await ctx.files.save(user.id, 'document', req.file.buffer, req.file.mimetype);
      created(res, { url: stored.url, contentType: stored.contentType, size: stored.size });
    },
  });

  // ---------------- plans & reminders ----------------
  api.add({
    method: 'get',
    path: '/vehicles/:id/plans',
    summary: 'Maintenance plans (user-defined intervals) of a vehicle',
    params: IdParams,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const v = await getOwnedVehicle(ctx, user.id, req.params.id);
      const { items } = await ctx.store.query<MaintenancePlanDoc>(C.maintenancePlans, {
        where: [
          ['ownerId', '==', user.id],
          ['vehicleId', '==', v.id],
        ],
      });
      ok(res, items.map(({ ownerId: _o, ...p }) => p));
    },
  });

  api.add({
    method: 'put',
    path: '/vehicles/:id/plans/:categoryId',
    summary: 'Create or change the interval of a maintenance plan',
    params: z.object({ id: z.string().min(1).max(128), categoryId: z.string().min(1).max(128) }),
    body: z
      .object({
        intervalKm: z.number().int().min(100).max(500_000).nullable(),
        intervalMonths: z.number().int().min(1).max(240).nullable(),
        enabled: z.boolean().default(true),
      })
      .strict()
      .refine((b) => b.intervalKm !== null || b.intervalMonths !== null, { message: 'Set a distance or a time interval', path: ['intervalKm'] }),
    handler: async (req, res) => {
      const user = requireProfile(req);
      const v = await getOwnedVehicle(ctx, user.id, req.params.id);
      await assertCategory(user.id, req.params.categoryId);
      const id = `${v.id}_${req.params.categoryId}`;
      const now = ctx.clock.now().toISOString();
      const existing = await ctx.store.get<MaintenancePlanDoc>(C.maintenancePlans, id);
      const doc: MaintenancePlanDoc = {
        ownerId: user.id,
        vehicleId: v.id,
        categoryId: req.params.categoryId,
        intervalKm: req.body.intervalKm,
        intervalMonths: req.body.intervalMonths,
        enabled: req.body.enabled,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      };
      await ctx.store.set(C.maintenancePlans, id, doc);
      const { ownerId: _o, ...rest } = doc;
      ok(res, { id, ...rest }, undefined, existing ? 200 : 201);
    },
  });

  api.add({
    method: 'delete',
    path: '/vehicles/:id/plans/:categoryId',
    summary: 'Remove a maintenance plan',
    params: z.object({ id: z.string().min(1).max(128), categoryId: z.string().min(1).max(128) }),
    status: 204,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const v = await getOwnedVehicle(ctx, user.id, req.params.id);
      await ctx.store.delete(C.maintenancePlans, `${v.id}_${req.params.categoryId}`);
      noContent(res);
    },
  });

  api.add({
    method: 'get',
    path: '/reminders',
    summary: 'Computed maintenance reminders with status, remaining km/days and the tracking score',
    description: 'The tracking score reflects how up to date recorded maintenance plans are. It is not a mechanical health or failure-probability score.',
    query: z.object({ vehicleId: z.string().max(128).optional() }),
    handler: async (req, res) => {
      const user = requireProfile(req);
      const vehicleId = req.query.vehicleId ?? user.activeVehicleId;
      if (!vehicleId) return ok(res, null);
      const v = await getOwnedVehicle(ctx, user.id, vehicleId);
      ok(res, await computeVehicleReminders(ctx, v));
    },
  });

  return api.router;
}
