import { z } from 'zod';
import dotenv from 'dotenv';

dotenv.config({ quiet: true } as dotenv.DotenvConfigOptions);

const boolish = z
  .enum(['true', 'false', '1', '0'])
  .optional()
  .transform((v) => v === 'true' || v === '1');

const EnvSchema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
  PORT: z.coerce.number().int().positive().default(8081),
  HOST: z.string().default('0.0.0.0'),
  LOG_LEVEL: z.enum(['fatal', 'error', 'warn', 'info', 'debug', 'trace', 'silent']).default('info'),
  CORS_ORIGINS: z.string().default(''),

  FIREBASE_PROJECT_ID: z.string().default('demo-autocare'),
  FIREBASE_STORAGE_BUCKET: z.string().optional(),
  GOOGLE_APPLICATION_CREDENTIALS: z.string().optional(),
  FIRESTORE_EMULATOR_HOST: z.string().optional(),
  FIREBASE_AUTH_EMULATOR_HOST: z.string().optional(),
  FIREBASE_STORAGE_EMULATOR_HOST: z.string().optional(),

  /** firestore = Cloud Firestore (or its emulator); memory = in-process store for local tests/demo. */
  DATA_STORE: z.enum(['firestore', 'memory']).default('firestore'),
  /** firebase = Firebase Storage bucket; local = files on disk served under /uploads (development only). */
  FILE_STORAGE: z.enum(['firebase', 'local']).default('local'),
  UPLOAD_DIR: z.string().default('uploads'),
  PUBLIC_BASE_URL: z.string().default('http://localhost:8081'),
  MAX_UPLOAD_BYTES: z.coerce.number().int().positive().default(5 * 1024 * 1024),

  /** fcm = deliver via Firebase Cloud Messaging; log = log payloads only (no external calls). */
  PUSH_TRANSPORT: z.enum(['fcm', 'log']).default('log'),
  REMINDER_JOB_INTERVAL_MINUTES: z.coerce.number().int().min(0).default(60),

  RATE_LIMIT_WINDOW_MS: z.coerce.number().int().positive().default(60_000),
  RATE_LIMIT_MAX: z.coerce.number().int().positive().default(300),
  RATE_LIMIT_WRITE_MAX: z.coerce.number().int().positive().default(60),

  SEED_DEMO_ON_START: boolish,
  /** Community posting requires a verified e-mail address (default on). */
  REQUIRE_VERIFIED_EMAIL: z
    .enum(['true', 'false', '1', '0'])
    .default('true')
    .transform((v) => v === 'true' || v === '1'),
});

export type Env = z.infer<typeof EnvSchema>;

export function loadEnv(source: NodeJS.ProcessEnv = process.env): Env {
  const parsed = EnvSchema.safeParse(source);
  if (!parsed.success) {
    const details = parsed.error.issues.map((i) => `${i.path.join('.')}: ${i.message}`).join('; ');
    throw new Error(`Invalid environment configuration: ${details}`);
  }
  assertProductionSafety(parsed.data);
  return parsed.data;
}

/**
 * Development conveniences must never leak into production. The server refuses to
 * start if a production build is pointed at emulators, the in-memory store, local
 * file storage or the log-only push transport.
 */
export function assertProductionSafety(env: Env): void {
  if (env.NODE_ENV !== 'production') return;
  const problems: string[] = [];
  if (env.FIREBASE_AUTH_EMULATOR_HOST) problems.push('FIREBASE_AUTH_EMULATOR_HOST is set');
  if (env.FIRESTORE_EMULATOR_HOST) problems.push('FIRESTORE_EMULATOR_HOST is set');
  if (env.FIREBASE_STORAGE_EMULATOR_HOST) problems.push('FIREBASE_STORAGE_EMULATOR_HOST is set');
  if (env.DATA_STORE !== 'firestore') problems.push('DATA_STORE must be firestore');
  if (env.FILE_STORAGE !== 'firebase') problems.push('FILE_STORAGE must be firebase');
  if (env.PUSH_TRANSPORT !== 'fcm') problems.push('PUSH_TRANSPORT must be fcm');
  if (env.SEED_DEMO_ON_START) problems.push('SEED_DEMO_ON_START must be false');
  if (env.FIREBASE_PROJECT_ID.startsWith('demo-')) problems.push('FIREBASE_PROJECT_ID must be a real project');
  if (problems.length > 0) {
    throw new Error(`Refusing to start in production: ${problems.join(', ')}`);
  }
}
