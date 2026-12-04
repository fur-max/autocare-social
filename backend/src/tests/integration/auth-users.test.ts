import request from 'supertest';
import { beforeEach, describe, expect, it } from 'vitest';
import { assertProductionSafety, loadEnv } from '../../config/env';
import { createHarness, signUp, type TestHarness } from '../helpers';

let h: TestHarness;
beforeEach(() => {
  h = createHarness();
});

describe('authentication', () => {
  it('rejects requests without a token', async () => {
    const res = await request(h.app).get('/api/v1/users/me');
    expect(res.status).toBe(401);
    expect(res.body.error.code).toBe('UNAUTHENTICATED');
  });
  it('rejects an invalid token', async () => {
    const res = await request(h.app).get('/api/v1/users/me').set('Authorization', 'Bearer forged.jwt.token');
    expect(res.status).toBe(401);
  });
  it('health is public and reports the store', async () => {
    const res = await request(h.app).get('/api/v1/health');
    expect(res.status).toBe(200);
    expect(res.body.data.store).toBe('memory');
  });
  it('requires a profile before using the API', async () => {
    const res = await h.as('nobody').get('/users/me');
    expect(res.status).toBe(409);
    expect(res.body.error.code).toBe('PROFILE_REQUIRED');
  });
});

describe('profile', () => {
  it('creates a profile with required consents and never stores the e-mail in the profile', async () => {
    const me = await signUp(h, 'u1', 'furkan');
    expect(me.username).toBe('furkan');
    expect(me.role).toBe('user');
    const stored = await h.store.get<Record<string, unknown>>('users', 'u1');
    expect(stored).not.toHaveProperty('email');
    expect(stored).not.toHaveProperty('password');
  });

  it('requires consents', async () => {
    const res = await h.as('u1').post('/users/me', { firstName: 'A', lastName: 'B', username: 'abc', acceptTerms: false, acceptPrivacy: true });
    expect(res.status).toBe(400);
    expect(res.body.error.details[0].field).toBe('body.acceptTerms');
  });

  it('enforces unique usernames (case-insensitive)', async () => {
    await signUp(h, 'u1', 'furkan');
    const res = await h.as('u2').post('/users/me', { firstName: 'A', lastName: 'B', username: 'FURKAN', acceptTerms: true, acceptPrivacy: true });
    expect(res.status).toBe(409);
    expect((await h.as('u2').get('/users/username-available?username=furkan')).body.data.available).toBe(false);
  });

  it('rejects mass assignment of role (privilege escalation through the payload)', async () => {
    const res = await h.as('u1').post('/users/me', { firstName: 'A', lastName: 'B', username: 'abc', acceptTerms: true, acceptPrivacy: true, role: 'admin' });
    expect(res.status).toBe(400);
    await signUp(h, 'u1', 'abc');
    const patch = await h.as('u1').patch('/users/me', { role: 'admin' });
    expect(patch.status).toBe(400);
    expect((await h.store.get<{ role: string }>('users', 'u1'))!.role).toBe('user');
  });

  it('updates profile, username and privacy settings', async () => {
    await signUp(h, 'u1', 'oldname');
    const res = await h.as('u1').patch('/users/me', { bio: 'Merhaba', username: 'newname', privacy: { showMileageInPosts: false } });
    expect(res.status).toBe(200);
    expect(res.body.data.username).toBe('newname');
    expect(res.body.data.privacy.showMileageInPosts).toBe(false);
    expect(await h.store.get('usernames', 'oldname')).toBeNull();
    expect(await h.store.get('usernames', 'newname')).not.toBeNull();
  });

  it('public profile hides private data', async () => {
    await signUp(h, 'u1', 'owner');
    await signUp(h, 'u2', 'viewer');
    await h.as('u1').post('/vehicles', { make: 'Renault', model: 'Clio', year: 2019, fuelType: 'diesel', transmission: 'manual', mileage: 1000, plate: '34 XYZ 99', notes: 'gizli not' });
    const res = await h.as('u2').get('/users/u1/profile');
    expect(res.status).toBe(200);
    expect(JSON.stringify(res.body)).not.toMatch(/34 XYZ 99|gizli not|example\.test/);
    expect(res.body.data.displayName).toBe('Test U.');
  });
});

describe('environment safety', () => {
  it('refuses production with emulator or development settings', () => {
    expect(() => loadEnv({ NODE_ENV: 'production', FIREBASE_PROJECT_ID: 'real-proj', DATA_STORE: 'firestore', FILE_STORAGE: 'firebase', PUSH_TRANSPORT: 'fcm', FIREBASE_AUTH_EMULATOR_HOST: 'localhost:9099' })).toThrow(/FIREBASE_AUTH_EMULATOR_HOST/);
    expect(() => loadEnv({ NODE_ENV: 'production', FIREBASE_PROJECT_ID: 'demo-autocare' })).toThrow(/Refusing to start/);
    const okEnv = loadEnv({ NODE_ENV: 'production', FIREBASE_PROJECT_ID: 'real-proj', DATA_STORE: 'firestore', FILE_STORAGE: 'firebase', PUSH_TRANSPORT: 'fcm' });
    expect(() => assertProductionSafety(okEnv)).not.toThrow();
  });
});
