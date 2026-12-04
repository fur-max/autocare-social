import { mkdtempSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import request from 'supertest';
import type { Express } from 'express';
import { createApp } from '../app';
import { LEGAL_VERSIONS, type AppContext } from '../config/context';
import { loadEnv } from '../config/env';
import { DEFAULT_MATCHING_CONFIG } from '../domain/matching';
import { DEFAULT_REMINDER_CONFIG } from '../domain/reminders';
import { MemoryStore } from '../store/memory';
import type { IdentityProvider, VerifiedIdentity } from '../services/identity';
import { MemoryPushSender } from '../services/push';
import { LocalFileStorage } from '../services/storage';
import { fixedClock } from '../utils/clock';
import { createLogger } from '../utils/logger';
import { AppError } from '../utils/errors';

/** Test identity provider: token format "test:<uid>[:unverified]". */
export class FakeIdentity implements IdentityProvider {
  deleted: string[] = [];
  revoked: string[] = [];
  async verifyIdToken(token: string): Promise<VerifiedIdentity> {
    const m = /^test:([A-Za-z0-9_-]+)(:unverified)?$/.exec(token);
    if (!m || this.deleted.includes(m[1]!)) throw new AppError('UNAUTHENTICATED', 'Invalid or expired session');
    return { uid: m[1]!, email: `${m[1]}@example.test`, emailVerified: !m[2] };
  }
  async deleteUser(uid: string) {
    this.deleted.push(uid);
  }
  async revokeSessions(uid: string) {
    this.revoked.push(uid);
  }
}

export interface TestHarness {
  app: Express;
  ctx: AppContext;
  store: MemoryStore;
  push: MemoryPushSender;
  identity: FakeIdentity;
  clock: ReturnType<typeof fixedClock>;
  as(uid: string, opts?: { unverified?: boolean }): Client;
}

export interface Client {
  get(url: string): request.Test;
  post(url: string, body?: object): request.Test;
  patch(url: string, body?: object): request.Test;
  put(url: string, body?: object): request.Test;
  delete(url: string, body?: object): request.Test;
}

export function createHarness(overrides: Record<string, string> = {}): TestHarness {
  const env = loadEnv({ NODE_ENV: 'test', LOG_LEVEL: 'silent', DATA_STORE: 'memory', FILE_STORAGE: 'local', RATE_LIMIT_MAX: '100000', RATE_LIMIT_WRITE_MAX: '100000', ...overrides });
  const store = new MemoryStore();
  const push = new MemoryPushSender();
  const identity = new FakeIdentity();
  const clock = fixedClock('2026-06-15T09:00:00.000Z');
  const ctx: AppContext = {
    env,
    store,
    identity,
    push,
    files: new LocalFileStorage(mkdtempSync(path.join(tmpdir(), 'autocare-')), 'http://localhost:8081'),
    clock,
    logger: createLogger('silent'),
    matching: DEFAULT_MATCHING_CONFIG,
    reminders: DEFAULT_REMINDER_CONFIG,
    legal: LEGAL_VERSIONS,
  };
  const app = createApp(ctx);
  const as = (uid: string, opts: { unverified?: boolean } = {}): Client => {
    const token = `Bearer test:${uid}${opts.unverified ? ':unverified' : ''}`;
    const r = request(app);
    return {
      get: (url) => r.get(`/api/v1${url}`).set('Authorization', token),
      post: (url, body) => r.post(`/api/v1${url}`).set('Authorization', token).send(body ?? {}),
      patch: (url, body) => r.patch(`/api/v1${url}`).set('Authorization', token).send(body ?? {}),
      put: (url, body) => r.put(`/api/v1${url}`).set('Authorization', token).send(body ?? {}),
      delete: (url, body) => r.delete(`/api/v1${url}`).set('Authorization', token).send(body ?? {}),
    };
  };
  return { app, ctx, store, push, identity, clock, as };
}

export async function signUp(h: TestHarness, uid: string, username = uid.replace(/-/g, '_')) {
  const res = await h.as(uid).post('/users/me', { firstName: 'Test', lastName: 'User', username, acceptTerms: true, acceptPrivacy: true });
  if (res.status !== 201) throw new Error(`signUp failed: ${res.status} ${JSON.stringify(res.body)}`);
  return res.body.data;
}

export async function addVehicle(h: TestHarness, uid: string, over: Record<string, unknown> = {}) {
  const res = await h.as(uid).post('/vehicles', { make: 'Volkswagen', model: 'Golf', year: 2018, fuelType: 'gasoline', transmission: 'dct', mileage: 28_500, engine: '1.4 TSI', plate: '34 ABC 123', ...over });
  if (res.status !== 201) throw new Error(`addVehicle failed: ${res.status} ${JSON.stringify(res.body)}`);
  return res.body.data;
}

export async function setRole(h: TestHarness, uid: string, role: 'moderator' | 'admin') {
  await h.store.update('users', uid, { role });
}
