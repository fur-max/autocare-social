import type { RequestHandler } from 'express';
import multer from 'multer';
import type { AppContext } from '../config/context';
import { requireProfile } from '../middleware/auth';
import { C } from '../repositories/collections';
import { CATALOG_SCOPE_NOTE } from '../domain/catalog';
import { keyOf, normalizeText } from '../domain/text';
import type { CatalogModelDoc, MileageEntryDoc, UserDoc, VehicleDoc } from '../types/models';
import { ApiRouter, IdParams, PageQuery } from '../utils/api-router';
import { AppError } from '../utils/errors';
import { newId } from '../utils/ids';
import { z } from '../utils/openapi';
import { created, noContent, ok } from '../utils/response';
import { MAX_MILEAGE, getOwnedVehicle, recordMileage } from '../services/mileage';
import { ownerVehicle } from './serializers';

const FuelType = z.enum(['gasoline', 'diesel', 'lpg', 'hybrid', 'electric', 'other']);
const Transmission = z.enum(['manual', 'automatic', 'dct', 'cvt', 'other']);
const Mileage = z.number().int().min(0).max(MAX_MILEAGE);
const optText = (max: number) => z.string().trim().max(max).nullable().optional().transform((v) => (v === '' ? null : v));

export function createVehicleBody(currentYear: number) {
  return z
    .object({
      catalogModelId: z.string().max(128).nullable().optional(),
      make: z.string().trim().min(1).max(40),
      model: z.string().trim().min(1).max(60),
      year: z.number().int().min(1950).max(currentYear + 1),
      trim: optText(60),
      engine: optText(60),
      fuelType: FuelType,
      transmission: Transmission,
      color: optText(30),
      mileage: Mileage,
      plate: optText(16),
      notes: optText(500),
    })
    .strict();
}

const VehicleResponse = z.object({
  id: z.string(),
  make: z.string(),
  model: z.string(),
  year: z.number(),
  fuelType: FuelType,
  transmission: Transmission,
  mileage: z.number(),
  mileageUpdatedAt: z.string(),
  plate: z.string().nullable(),
});

export function vehiclesRouter(ctx: AppContext, auth: RequestHandler) {
  const api = new ApiRouter('Vehicles', auth);
  const upload = multer({ storage: multer.memoryStorage(), limits: { fileSize: ctx.env.MAX_UPLOAD_BYTES, files: 1 } });
  const CreateBody = createVehicleBody(ctx.clock.now().getUTCFullYear());
  const UpdateBody = CreateBody.omit({ mileage: true }).partial().strict();

  // ---------------- catalogue ----------------
  api.add({
    method: 'get',
    path: '/catalog/makes',
    summary: 'Makes in the starter vehicle catalogue',
    handler: async (_req, res) => {
      const { items } = await ctx.store.query<CatalogModelDoc>(C.vehicleCatalog, { orderBy: [['make', 'asc']] });
      const makes = new Map<string, { make: string; modelCount: number }>();
      for (const m of items) {
        const cur = makes.get(m.makeKey) ?? { make: m.make, modelCount: 0 };
        cur.modelCount++;
        makes.set(m.makeKey, cur);
      }
      ok(res, [...makes.values()], { scope: CATALOG_SCOPE_NOTE });
    },
  });

  api.add({
    method: 'get',
    path: '/catalog/models',
    summary: 'Models of a make, optionally filtered by a search text',
    query: z.object({ make: z.string().min(1).max(40), q: z.string().max(40).optional() }),
    handler: async (req, res) => {
      const { items } = await ctx.store.query<CatalogModelDoc>(C.vehicleCatalog, { where: [['makeKey', '==', keyOf(req.query.make)]] });
      const q = req.query.q ? normalizeText(req.query.q) : '';
      const filtered = items
        .filter((m) => !q || normalizeText(m.model).includes(q))
        .sort((a, b) => a.model.localeCompare(b.model, 'tr'));
      ok(res, filtered, { scope: CATALOG_SCOPE_NOTE });
    },
  });

  // ---------------- vehicles ----------------
  api.add({
    method: 'get',
    path: '/vehicles',
    summary: 'Vehicles of the signed-in user',
    response: z.array(VehicleResponse),
    handler: async (req, res) => {
      const user = requireProfile(req);
      const { items } = await ctx.store.query<VehicleDoc>(C.vehicles, { where: [['ownerId', '==', user.id]], orderBy: [['createdAt', 'asc']] });
      ok(res, items.map(ownerVehicle), { activeVehicleId: user.activeVehicleId });
    },
  });

  api.add({
    method: 'post',
    path: '/vehicles',
    summary: 'Add a vehicle to the garage',
    body: CreateBody,
    response: VehicleResponse,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const count = await ctx.store.count(C.vehicles, [['ownerId', '==', user.id]]);
      if (count >= 10) throw AppError.validation('A garage can hold at most 10 vehicles');
      const b = req.body;
      const now = ctx.clock.now().toISOString();
      const id = newId();
      const doc: VehicleDoc = {
        ownerId: user.id,
        catalogModelId: b.catalogModelId ?? null,
        make: b.make,
        model: b.model,
        makeKey: keyOf(b.make),
        modelKey: keyOf(b.model),
        year: b.year,
        trim: b.trim ?? null,
        engine: b.engine ?? null,
        fuelType: b.fuelType,
        transmission: b.transmission,
        color: b.color ?? null,
        mileage: b.mileage,
        mileageUpdatedAt: now,
        photoUrl: null,
        plate: b.plate ? b.plate.toUpperCase().replace(/\s+/g, ' ') : null,
        notes: b.notes ?? null,
        createdAt: now,
        updatedAt: now,
      };
      await ctx.store.runTransaction(async (tx) => {
        tx.create(C.vehicles, id, doc);
        tx.create(C.mileageHistory, newId(), { ownerId: user.id, vehicleId: id, mileage: b.mileage, recordedAt: now, source: 'initial' } satisfies MileageEntryDoc);
        if (!user.activeVehicleId) tx.update(C.users, user.id, { activeVehicleId: id, updatedAt: now });
      });
      created(res, ownerVehicle({ ...doc, id }));
    },
  });

  api.add({
    method: 'get',
    path: '/vehicles/:id',
    summary: 'Vehicle detail (owner only)',
    params: IdParams,
    response: VehicleResponse,
    handler: async (req, res) => {
      const user = requireProfile(req);
      ok(res, ownerVehicle(await getOwnedVehicle(ctx, user.id, req.params.id)));
    },
  });

  api.add({
    method: 'patch',
    path: '/vehicles/:id',
    summary: 'Edit vehicle details (mileage has its own endpoint)',
    params: IdParams,
    body: UpdateBody,
    response: VehicleResponse,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const v = await getOwnedVehicle(ctx, user.id, req.params.id);
      const b = req.body;
      const patch: Record<string, unknown> = { updatedAt: ctx.clock.now().toISOString() };
      for (const [k, val] of Object.entries(b)) if (val !== undefined) patch[k] = val;
      if (b.make) patch.makeKey = keyOf(b.make);
      if (b.model) patch.modelKey = keyOf(b.model);
      if (typeof b.plate === 'string') patch.plate = b.plate.toUpperCase();
      await ctx.store.update(C.vehicles, v.id, patch);
      ok(res, ownerVehicle((await ctx.store.get<VehicleDoc>(C.vehicles, v.id))!));
    },
  });

  api.add({
    method: 'delete',
    path: '/vehicles/:id',
    summary: 'Delete a vehicle with its maintenance records, plans and mileage history',
    description: 'Community posts keep their public vehicle snapshot (make/model/year) but lose the link to the private vehicle.',
    params: IdParams,
    status: 204,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const v = await getOwnedVehicle(ctx, user.id, req.params.id);
      const scope: Array<[string, '==', string]> = [
        ['ownerId', '==', user.id],
        ['vehicleId', '==', v.id],
      ];
      await ctx.store.deleteWhere(C.maintenanceRecords, scope);
      await ctx.store.deleteWhere(C.maintenancePlans, scope);
      await ctx.store.deleteWhere(C.mileageHistory, scope);
      await ctx.store.delete(C.vehicles, v.id);
      if (user.activeVehicleId === v.id) {
        const next = await ctx.store.query<VehicleDoc>(C.vehicles, { where: [['ownerId', '==', user.id]], orderBy: [['createdAt', 'asc']], limit: 1 });
        await ctx.store.update(C.users, user.id, { activeVehicleId: next.items[0]?.id ?? null, updatedAt: ctx.clock.now().toISOString() });
      }
      if (v.photoUrl) {
        const marker = '/uploads/';
        const idx = v.photoUrl.indexOf(marker);
        if (idx >= 0) await ctx.files.remove(v.photoUrl.slice(idx + marker.length));
      }
      noContent(res);
    },
  });

  api.add({
    method: 'post',
    path: '/vehicles/:id/mileage',
    summary: 'Record the current odometer reading',
    description: 'Values lower than the current mileage are rejected with 409 unless `correction` is true.',
    params: IdParams,
    body: z.object({ mileage: Mileage, correction: z.boolean().default(false) }).strict(),
    response: VehicleResponse,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const v = await getOwnedVehicle(ctx, user.id, req.params.id);
      const updated = await recordMileage(ctx, v, req.body.mileage, { source: 'manual', correction: req.body.correction });
      created(res, ownerVehicle(updated));
    },
  });

  api.add({
    method: 'get',
    path: '/vehicles/:id/mileage',
    summary: 'Mileage history',
    params: IdParams,
    query: PageQuery,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const v = await getOwnedVehicle(ctx, user.id, req.params.id);
      const page = await ctx.store.query<MileageEntryDoc>(C.mileageHistory, {
        where: [
          ['ownerId', '==', user.id],
          ['vehicleId', '==', v.id],
        ],
        orderBy: [['recordedAt', 'desc']],
        limit: req.query.limit,
        cursor: req.query.cursor,
      });
      ok(res, page.items.map(({ ownerId: _o, ...e }) => e), { nextCursor: page.nextCursor });
    },
  });

  api.add({
    method: 'post',
    path: '/vehicles/:id/photo',
    summary: 'Upload a vehicle photo',
    params: IdParams,
    multipart: true,
    middleware: [upload.single('file')],
    response: VehicleResponse,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const v = await getOwnedVehicle(ctx, user.id, req.params.id);
      if (!req.file) throw AppError.validation('File is required', [{ field: 'file', message: 'required' }]);
      const stored = await ctx.files.save(user.id, 'vehicle', req.file.buffer, req.file.mimetype);
      await ctx.store.update(C.vehicles, v.id, { photoUrl: stored.url, updatedAt: ctx.clock.now().toISOString() });
      ok(res, ownerVehicle({ ...v, photoUrl: stored.url }));
    },
  });

  api.add({
    method: 'post',
    path: '/vehicles/:id/activate',
    summary: 'Make this the active vehicle',
    params: IdParams,
    status: 200,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const v = await getOwnedVehicle(ctx, user.id, req.params.id);
      await ctx.store.update(C.users, user.id, { activeVehicleId: v.id, updatedAt: ctx.clock.now().toISOString() } satisfies Partial<UserDoc>);
      ok(res, { activeVehicleId: v.id });
    },
  });

  return api.router;
}
