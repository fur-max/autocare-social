import request from 'supertest';
import { beforeEach, describe, expect, it } from 'vitest';
import { addVehicle, createHarness, signUp, type TestHarness } from '../helpers';

let h: TestHarness;
beforeEach(async () => {
  h = createHarness();
  await signUp(h, 'alice');
  await signUp(h, 'bob');
});

describe('vehicles', () => {
  it('adds a vehicle, makes it active and keeps the plate private to the owner', async () => {
    const v = await addVehicle(h, 'alice');
    expect(v.plate).toBe('34 ABC 123');
    expect((await h.as('alice').get('/users/me')).body.data.activeVehicleId).toBe(v.id);
    const list = await h.as('alice').get('/vehicles');
    expect(list.body.data).toHaveLength(1);
  });

  it('hides other users’ vehicles (BOLA/IDOR): read, edit, delete, mileage all 404', async () => {
    const v = await addVehicle(h, 'alice');
    const bob = h.as('bob');
    expect((await bob.get(`/vehicles/${v.id}`)).status).toBe(404);
    expect((await bob.patch(`/vehicles/${v.id}`, { color: 'Kırmızı' })).status).toBe(404);
    expect((await bob.post(`/vehicles/${v.id}/mileage`, { mileage: 99_999 })).status).toBe(404);
    expect((await bob.delete(`/vehicles/${v.id}`)).status).toBe(404);
    expect((await bob.get(`/vehicles/${v.id}/plans`)).status).toBe(404);
    expect((await bob.get(`/reminders?vehicleId=${v.id}`)).status).toBe(404);
    expect((await bob.patch('/users/me', { activeVehicleId: v.id })).status).toBe(404);
    expect((await bob.get('/vehicles')).body.data).toHaveLength(0);
  });

  it('validates input', async () => {
    const res = await h.as('alice').post('/vehicles', { make: '', model: 'X', year: 1800, fuelType: 'steam', transmission: 'manual', mileage: -5 });
    expect(res.status).toBe(400);
    const fields = res.body.error.details.map((d: { field: string }) => d.field);
    expect(fields).toEqual(expect.arrayContaining(['body.make', 'body.year', 'body.fuelType', 'body.mileage']));
  });

  it('rejects lower mileage unless it is an explicit correction', async () => {
    const v = await addVehicle(h, 'alice');
    const lower = await h.as('alice').post(`/vehicles/${v.id}/mileage`, { mileage: 20_000 });
    expect(lower.status).toBe(409);
    expect(lower.body.error.details[0].message).toBe('MILEAGE_DECREASE:28500');
    h.clock.set('2026-06-16T09:00:00.000Z');
    const fix = await h.as('alice').post(`/vehicles/${v.id}/mileage`, { mileage: 28_000, correction: true });
    expect(fix.status).toBe(201);
    const hist = await h.as('alice').get(`/vehicles/${v.id}/mileage`);
    expect(hist.body.data[0].source).toBe('correction');
  });

  it('deletes a vehicle with its maintenance data and moves the active vehicle', async () => {
    const v1 = await addVehicle(h, 'alice');
    const v2 = await addVehicle(h, 'alice', { make: 'Toyota', model: 'Corolla' });
    await h.as('alice').post('/maintenance', { vehicleId: v1.id, categoryId: 'sys_engine_oil', date: '2026-05-01', mileage: 20_000 });
    await h.as('alice').put(`/vehicles/${v1.id}/plans/sys_engine_oil`, { intervalKm: 10_000, intervalMonths: 12 });
    expect((await h.as('alice').delete(`/vehicles/${v1.id}`)).status).toBe(204);
    expect(await h.store.count('maintenance_records', [['vehicleId', '==', v1.id]])).toBe(0);
    expect(await h.store.count('maintenance_plans', [['vehicleId', '==', v1.id]])).toBe(0);
    expect(await h.store.count('mileage_history', [['vehicleId', '==', v1.id]])).toBe(0);
    expect((await h.as('alice').get('/users/me')).body.data.activeVehicleId).toBe(v2.id);
  });

  it('serves the catalogue with its scope note', async () => {
    const { ensureReferenceData } = await import('../../services/reference-data');
    await ensureReferenceData(h.ctx);
    const makes = await h.as('alice').get('/catalog/makes');
    expect(makes.body.data.length).toBeGreaterThan(10);
    expect(makes.body.meta.scope).toMatch(/not verified manufacturer data/);
    const models = await h.as('alice').get('/catalog/models?make=volkswagen&q=gol');
    expect(models.body.data.map((m: { model: string }) => m.model)).toEqual(['Golf']);
  });
});

describe('maintenance records and reminders', () => {
  it('computes the reminder from the specification example end-to-end', async () => {
    const v = await addVehicle(h, 'alice');
    const rec = await h.as('alice').post('/maintenance', { vehicleId: v.id, categoryId: 'sys_engine_oil', date: '2026-01-10', mileage: 20_000, cost: 2500, serviceName: 'Servis' });
    expect(rec.status).toBe(201);
    await h.as('alice').put(`/vehicles/${v.id}/plans/sys_engine_oil`, { intervalKm: 10_000, intervalMonths: 12 });
    const r = await h.as('alice').get('/reminders');
    const oil = r.body.data.reminders.find((x: { categoryId: string }) => x.categoryId === 'sys_engine_oil');
    expect(oil.result.remainingKm).toBe(1_500);
    expect(oil.result.nextDueMileage).toBe(30_000);
    expect(oil.result.nextDueDate.slice(0, 10)).toBe('2027-01-10');
    expect(r.body.data.score.score).toBe(100);
  });

  it('becomes overdue after a mileage update and recovers after a new service', async () => {
    const v = await addVehicle(h, 'alice');
    await h.as('alice').post('/maintenance', { vehicleId: v.id, categoryId: 'sys_engine_oil', date: '2026-01-10', mileage: 20_000 });
    await h.as('alice').put(`/vehicles/${v.id}/plans/sys_engine_oil`, { intervalKm: 10_000, intervalMonths: null });
    await h.as('alice').post(`/vehicles/${v.id}/mileage`, { mileage: 31_000 });
    let r = await h.as('alice').get('/reminders');
    expect(r.body.data.reminders[0].result.status).toBe('overdue');
    expect(r.body.data.score.score).toBe(0);
    const newer = await h.as('alice').post('/maintenance', { vehicleId: v.id, categoryId: 'sys_engine_oil', date: '2026-06-14', mileage: 31_000 });
    r = await h.as('alice').get('/reminders');
    expect(r.body.data.reminders[0].result.status).toBe('ok');
    // Deleting the newer record brings the overdue state back (no cached due values).
    await h.as('alice').delete(`/maintenance/${newer.body.data.id}`);
    r = await h.as('alice').get('/reminders');
    expect(r.body.data.reminders[0].result.status).toBe('overdue');
  });

  it('rejects future dates, duplicates and contradicting mileages', async () => {
    const v = await addVehicle(h, 'alice');
    const future = await h.as('alice').post('/maintenance', { vehicleId: v.id, categoryId: 'sys_tires', date: '2026-07-01', mileage: 20_000 });
    expect(future.status).toBe(400);
    expect(future.body.error.details[0].message).toBe('FUTURE_DATE');

    const body = { vehicleId: v.id, categoryId: 'sys_tires', date: '2026-03-01', mileage: 20_000 };
    expect((await h.as('alice').post('/maintenance', body)).status).toBe(201);
    const dup = await h.as('alice').post('/maintenance', body);
    expect(dup.status).toBe(409);
    expect(dup.body.error.details[0].message).toBe('DUPLICATE_RECORD');
    expect((await h.as('alice').post('/maintenance', { ...body, force: true })).status).toBe(201);

    // Vehicle mileage (28 500) was recorded today; a past record with more km is impossible.
    const contra = await h.as('alice').post('/maintenance', { ...body, date: '2026-04-01', mileage: 40_000 });
    expect(contra.status).toBe(400);
    expect(contra.body.error.details[0].message).toBe('MILEAGE_INCONSISTENT:28500');
  });

  it('a record dated today with a higher mileage updates the vehicle mileage', async () => {
    const v = await addVehicle(h, 'alice');
    const res = await h.as('alice').post('/maintenance', { vehicleId: v.id, categoryId: 'sys_periodic', date: '2026-06-15', mileage: 29_100 });
    expect(res.status).toBe(201);
    expect(res.body.data.warnings).toContain('VEHICLE_MILEAGE_UPDATED');
    expect((await h.as('alice').get(`/vehicles/${v.id}`)).body.data.mileage).toBe(29_100);
  });

  it('validates next-due values and owner-only access to records', async () => {
    const v = await addVehicle(h, 'alice');
    const bad = await h.as('alice').post('/maintenance', { vehicleId: v.id, categoryId: 'sys_engine_oil', date: '2026-01-10', mileage: 20_000, nextDueMileage: 15_000 });
    expect(bad.status).toBe(400);
    const ok = await h.as('alice').post('/maintenance', { vehicleId: v.id, categoryId: 'sys_engine_oil', date: '2026-01-10', mileage: 20_000, nextDueMileage: 32_000 });
    const id = ok.body.data.id;
    expect((await h.as('bob').get(`/maintenance/${id}`)).status).toBe(404);
    expect((await h.as('bob').patch(`/maintenance/${id}`, { cost: 1 })).status).toBe(404);
    expect((await h.as('bob').delete(`/maintenance/${id}`)).status).toBe(404);
    expect((await h.as('bob').post('/maintenance', { vehicleId: v.id, categoryId: 'sys_engine_oil', date: '2026-01-10', mileage: 1 })).status).toBe(404);
    expect((await h.as('bob').get('/maintenance')).body.data).toHaveLength(0);
    // explicit next-due mileage is used by reminders even without a plan
    const r = await h.as('alice').get('/reminders');
    expect(r.body.data.reminders[0].result.nextDueMileage).toBe(32_000);
  });

  it('filters the history and computes cost statistics', async () => {
    const v = await addVehicle(h, 'alice');
    await h.as('alice').post('/maintenance', { vehicleId: v.id, categoryId: 'sys_engine_oil', date: '2026-01-10', mileage: 20_000, cost: 2000 });
    await h.as('alice').post('/maintenance', { vehicleId: v.id, categoryId: 'sys_tires', date: '2026-05-10', mileage: 27_000, cost: 8000 });
    await h.as('alice').post('/maintenance', { vehicleId: v.id, categoryId: 'sys_tires', date: '2025-05-10', mileage: 10_000 });
    expect((await h.as('alice').get('/maintenance?categoryId=sys_tires')).body.data).toHaveLength(2);
    expect((await h.as('alice').get('/maintenance?from=2026-01-01')).body.data).toHaveLength(2);
    expect((await h.as('alice').get('/maintenance?minMileage=25000')).body.data).toHaveLength(1);
    const page1 = await h.as('alice').get('/maintenance?limit=2');
    expect(page1.body.data).toHaveLength(2);
    const page2 = await h.as('alice').get(`/maintenance?limit=2&cursor=${page1.body.meta.nextCursor}`);
    expect(page2.body.data).toHaveLength(1);
    const stats = await h.as('alice').get(`/maintenance/stats?vehicleId=${v.id}`);
    expect(stats.body.data.total).toBe(10_000);
    expect(stats.body.data.recordsWithCost).toBe(2);
    expect(stats.body.data.byCategory.sys_tires).toBe(8000);
  });

  it('supports custom categories', async () => {
    const v = await addVehicle(h, 'alice');
    const c = await h.as('alice').post('/maintenance/categories', { label: 'Seramik kaplama', suggestedIntervalMonths: 12 });
    expect(c.status).toBe(201);
    expect((await h.as('alice').post('/maintenance', { vehicleId: v.id, categoryId: c.body.data.id, date: '2026-02-01', mileage: 22_000 })).status).toBe(201);
    expect((await h.as('bob').get('/maintenance/categories')).body.data.some((x: { id: string }) => x.id === c.body.data.id)).toBe(false);
    expect((await h.as('alice').delete(`/maintenance/categories/${c.body.data.id}`)).status).toBe(409);
  });
});

describe('uploads', () => {
  const png = Buffer.from('89504e470d0a1a0a0000000d49484452000000010000000108060000001f15c4890000000d4944415478da63f8ffff3f0005fe02fea7d6a0a10000000049454e44ae426082', 'hex');

  it('accepts a real image and rejects a disguised file', async () => {
    const v = await addVehicle(h, 'alice');
    const good = await request(h.app).post(`/api/v1/vehicles/${v.id}/photo`).set('Authorization', 'Bearer test:alice').attach('file', png, { filename: 'car.png', contentType: 'image/png' });
    expect(good.status).toBe(200);
    expect(good.body.data.photoUrl).toMatch(/\/uploads\/vehicle\/alice\/.+\.png$/);
    const fake = await request(h.app).post(`/api/v1/vehicles/${v.id}/photo`).set('Authorization', 'Bearer test:alice').attach('file', Buffer.from('<script>alert(1)</script>'), { filename: 'car.jpg', contentType: 'image/jpeg' });
    expect(fake.status).toBe(415);
  });

  it('enforces the size limit', async () => {
    const small = createHarness({ MAX_UPLOAD_BYTES: '100' });
    await signUp(small, 'alice');
    const big = Buffer.concat([png, Buffer.alloc(500)]);
    const res = await request(small.app).post('/api/v1/users/me/photo').set('Authorization', 'Bearer test:alice').attach('file', big, 'a.png');
    expect(res.status).toBe(413);
  });
});
