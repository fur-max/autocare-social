/**
 * End-to-end test against the Firebase Emulator Suite (real Auth + Firestore emulators).
 * Covers the critical user journey from the test plan and verifies that direct client access
 * to Firestore is denied by the security rules.
 *
 *   firebase emulators:start --only auth,firestore --project demo-autocare
 *   npm run test:emulator
 */
import request from 'supertest';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import type { Express } from 'express';
import { loadEnv } from '../../config/env';
import { buildContext } from '../../config/bootstrap';
import { createApp } from '../../app';
import { ensureReferenceData } from '../../services/reference-data';
import { runReminderJob } from '../../services/reminder-job';
import type { AppContext } from '../../config/context';

const AUTH = 'http://127.0.0.1:9099';
const FIRESTORE = 'http://127.0.0.1:8080';
const PROJECT = 'demo-autocare';

async function emulatorSignUp(email: string, password: string): Promise<{ idToken: string; localId: string }> {
  const res = await fetch(`${AUTH}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=fake-api-key`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ email, password, returnSecureToken: true }),
  });
  if (!res.ok) throw new Error(`signUp failed ${res.status}: ${await res.text()}`);
  return (await res.json()) as { idToken: string; localId: string };
}

async function verifyEmail(idToken: string): Promise<string> {
  // Emulator-only: mark the e-mail as verified, then refresh to get a token with email_verified=true.
  const lookup = (await (await fetch(`${AUTH}/identitytoolkit.googleapis.com/v1/accounts:lookup?key=fake-api-key`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ idToken }) })).json()) as { users: Array<{ localId: string; email: string }> };
  const user = lookup.users[0]!;
  await fetch(`${AUTH}/emulator/v1/projects/${PROJECT}/accounts/${user.localId}`, { method: 'PATCH' }).catch(() => undefined);
  await fetch(`${AUTH}/identitytoolkit.googleapis.com/v1/projects/${PROJECT}/accounts:update`, {
    method: 'POST',
    headers: { 'content-type': 'application/json', authorization: 'Bearer owner' },
    body: JSON.stringify({ localId: user.localId, emailVerified: true }),
  });
  const signIn = (await (await fetch(`${AUTH}/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=fake-api-key`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ email: user.email, password: 'Sifre-1234!', returnSecureToken: true }) })).json()) as { idToken: string };
  return signIn.idToken;
}

let app: Express;
let ctx: AppContext;
let tokenA: string;
let tokenB: string;
const stamp = Date.now();

beforeAll(async () => {
  const health = await fetch(`${AUTH}/`).catch(() => null);
  if (!health) throw new Error('Firebase Auth emulator is not running on 127.0.0.1:9099');
  await fetch(`${FIRESTORE}/emulator/v1/projects/${PROJECT}/databases/(default)/documents`, { method: 'DELETE' });
  await fetch(`${AUTH}/emulator/v1/projects/${PROJECT}/accounts`, { method: 'DELETE' });
  ctx = buildContext(loadEnv({ ...process.env, DATA_STORE: 'firestore', FILE_STORAGE: 'local', PUSH_TRANSPORT: 'log', LOG_LEVEL: 'silent', RATE_LIMIT_MAX: '100000', RATE_LIMIT_WRITE_MAX: '100000' }));
  await ensureReferenceData(ctx);
  app = createApp(ctx);
  const a = await emulatorSignUp(`a${stamp}@example.test`, 'Sifre-1234!');
  const b = await emulatorSignUp(`b${stamp}@example.test`, 'Sifre-1234!');
  tokenA = await verifyEmail(a.idToken);
  tokenB = await verifyEmail(b.idToken);
});

afterAll(async () => {
  // nothing — emulator data is wiped at the start of each run
});

const api = (token: string) => ({
  get: (u: string) => request(app).get(`/api/v1${u}`).set('Authorization', `Bearer ${token}`),
  post: (u: string, b: object = {}) => request(app).post(`/api/v1${u}`).set('Authorization', `Bearer ${token}`).send(b),
  put: (u: string, b: object = {}) => request(app).put(`/api/v1${u}`).set('Authorization', `Bearer ${token}`).send(b),
  patch: (u: string, b: object = {}) => request(app).patch(`/api/v1${u}`).set('Authorization', `Bearer ${token}`).send(b),
  delete: (u: string, b: object = {}) => request(app).delete(`/api/v1${u}`).set('Authorization', `Bearer ${token}`).send(b),
});

describe('critical journey on Firebase emulators', () => {
  let vehicleId = '';
  let postId = '';

  it('rejects a forged token (real Firebase token verification)', async () => {
    const res = await request(app).get('/api/v1/users/me').set('Authorization', 'Bearer eyJhbGciOiJub25lIn0.eyJzdWIiOiJ4In0.');
    expect(res.status).toBe(401);
  });

  it('1–2. registers (profile) and signs in', async () => {
    expect((await api(tokenA).post('/users/me', { firstName: 'Ayla', lastName: 'Test', username: `ayla${stamp % 100000}`, acceptTerms: true, acceptPrivacy: true })).status).toBe(201);
    expect((await api(tokenB).post('/users/me', { firstName: 'Berk', lastName: 'Test', username: `berk${stamp % 100000}`, acceptTerms: true, acceptPrivacy: true })).status).toBe(201);
    const me = await api(tokenA).get('/users/me');
    expect(me.status).toBe(200);
    expect(me.body.data.emailVerified).toBe(true);
  });

  it('3–6. adds a vehicle, maintenance, mileage and sees the upcoming reminder', async () => {
    const v = await api(tokenA).post('/vehicles', { make: 'Volkswagen', model: 'Golf', year: 2018, fuelType: 'gasoline', transmission: 'dct', mileage: 28_000 });
    expect(v.status).toBe(201);
    vehicleId = v.body.data.id;
    expect((await api(tokenA).post('/maintenance', { vehicleId, categoryId: 'sys_engine_oil', date: '2026-01-10', mileage: 20_000 })).status).toBe(201);
    expect((await api(tokenA).put(`/vehicles/${vehicleId}/plans/sys_engine_oil`, { intervalKm: 10_000, intervalMonths: 12 })).status).toBe(201);
    expect((await api(tokenA).post(`/vehicles/${vehicleId}/mileage`, { mileage: 29_400 })).status).toBe(201);
    const r = await api(tokenA).get('/reminders');
    expect(r.body.data.reminders[0].result.status).toBe('upcoming');
    expect(r.body.data.reminders[0].result.remainingKm).toBe(600);
    const history = await api(tokenA).get(`/maintenance?vehicleId=${vehicleId}&categoryId=sys_engine_oil`);
    expect(history.body.data).toHaveLength(1);
  });

  it('blocks access to another user’s private records', async () => {
    expect((await api(tokenB).get(`/vehicles/${vehicleId}`)).status).toBe(404);
    expect((await api(tokenB).get(`/reminders?vehicleId=${vehicleId}`)).status).toBe(404);
  });

  it('7–9. shares an issue, gets similar suggestions, another user replies', async () => {
    const vb = await api(tokenB).post('/vehicles', { make: 'Volkswagen', model: 'Golf', year: 2017, fuelType: 'gasoline', transmission: 'dct', mileage: 31_000 });
    await api(tokenB).post('/posts', { vehicleId: vb.body.data.id, type: 'issue', title: 'Frenlemede direksiyon sallanıyor', body: 'Otoyolda fren yapınca direksiyon titriyor.', symptomCategory: 'brakes', tags: ['vibration'], conditions: ['braking'] });
    const p = await api(tokenA).post('/posts', { vehicleId, type: 'issue', title: 'Fren yaparken titreşim', body: 'Fren yapınca direksiyonda titreşim var.', symptomCategory: 'brakes', tags: ['vibration'], conditions: ['braking'] });
    expect(p.status).toBe(201);
    postId = p.body.data.id;
    const sim = await api(tokenA).get(`/posts/${postId}/similar`);
    expect(sim.status).toBe(200);
    expect(sim.body.data.results.length).toBeGreaterThanOrEqual(1);
    expect(sim.body.data.results[0].reasons.map((x: { code: string }) => x.code)).toContain('same_make_model');
    const feed = await api(tokenA).get('/posts?scope=my_vehicle&sort=activity');
    expect(feed.status).toBe(200);
    expect(feed.body.data.length).toBe(2);
    expect((await api(tokenB).post(`/posts/${postId}/replies`, { body: 'Diskleri kontrol ettirin.' })).status).toBe(201);
  });

  it('10. manages notifications', async () => {
    const n = await api(tokenA).get('/notifications');
    expect(n.body.data.map((x: { type: string }) => x.type)).toContain('post_reply');
    await runReminderJob(ctx);
    await runReminderJob(ctx);
    const after = await api(tokenA).get('/notifications');
    expect(after.body.data.filter((x: { type: string }) => x.type === 'maintenance_upcoming')).toHaveLength(1);
    expect((await api(tokenA).put('/notifications/preferences', { maintenance: false })).body.data.maintenance).toBe(false);
    expect((await api(tokenA).post('/notifications/read-all')).status).toBe(200);
    expect((await api(tokenA).get('/notifications/unread-count')).body.data.count).toBe(0);
  });

  it('11. updates the profile', async () => {
    expect((await api(tokenA).patch('/users/me', { bio: 'Emülatör testi' })).body.data.bio).toBe('Emülatör testi');
  });

  it('denies direct client access to Firestore (security rules)', async () => {
    const res = await fetch(`${FIRESTORE}/v1/projects/${PROJECT}/databases/(default)/documents/vehicles/${vehicleId}`, { headers: { authorization: `Bearer ${tokenA}` } });
    expect(res.status).toBe(403);
    const write = await fetch(`${FIRESTORE}/v1/projects/${PROJECT}/databases/(default)/documents/users?documentId=hacker`, {
      method: 'POST', headers: { authorization: `Bearer ${tokenB}`, 'content-type': 'application/json' }, body: JSON.stringify({ fields: { role: { stringValue: 'admin' } } }),
    });
    expect(write.status).toBe(403);
  });

  it('12. deletes the account and the Firebase Auth user', async () => {
    expect((await api(tokenA).delete('/users/me', { confirm: 'DELETE' })).status).toBe(204);
    expect((await api(tokenA).get('/users/me')).status).toBe(401);
    expect((await api(tokenB).get(`/posts/${postId}`)).status).toBe(404);
  });
});
