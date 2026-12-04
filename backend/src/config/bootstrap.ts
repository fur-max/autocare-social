import { initializeApp, getApps, applicationDefault, type App } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';
import { getMessaging } from 'firebase-admin/messaging';
import { getStorage } from 'firebase-admin/storage';
import path from 'node:path';
import type { Env } from './env';
import { LEGAL_VERSIONS, type AppContext } from './context';
import { FirestoreStore } from '../store/firestore';
import { MemoryStore } from '../store/memory';
import { FirebaseIdentityProvider } from '../services/identity';
import { FcmPushSender, LogPushSender } from '../services/push';
import { FirebaseFileStorage, LocalFileStorage } from '../services/storage';
import { systemClock } from '../utils/clock';
import { createLogger } from '../utils/logger';
import { DEFAULT_MATCHING_CONFIG } from '../domain/matching';
import { DEFAULT_REMINDER_CONFIG } from '../domain/reminders';

function firebaseApp(env: Env): App {
  const existing = getApps()[0];
  if (existing) return existing;
  const usingEmulators = !!(env.FIRESTORE_EMULATOR_HOST || env.FIREBASE_AUTH_EMULATOR_HOST);
  return initializeApp({
    projectId: env.FIREBASE_PROJECT_ID,
    storageBucket: env.FIREBASE_STORAGE_BUCKET ?? `${env.FIREBASE_PROJECT_ID}.appspot.com`,
    // Emulators need no credentials; production uses GOOGLE_APPLICATION_CREDENTIALS / workload identity.
    ...(usingEmulators ? {} : { credential: applicationDefault() }),
  });
}

/** Builds the production/development context from environment variables. */
export function buildContext(env: Env): AppContext {
  const logger = createLogger(env.LOG_LEVEL);
  // Firebase Auth is always required (ID token verification), so the Admin app always exists.
  const app = firebaseApp(env);
  const store = env.DATA_STORE === 'firestore' ? new FirestoreStore(getFirestore(app)) : new MemoryStore();
  if (env.DATA_STORE === 'memory') logger.warn('Using the in-memory data store: data is lost on restart (development only).');
  return {
    env,
    store,
    identity: new FirebaseIdentityProvider(getAuth(app)),
    push: env.PUSH_TRANSPORT === 'fcm' ? new FcmPushSender(getMessaging(app)) : new LogPushSender(logger),
    files:
      env.FILE_STORAGE === 'firebase'
        ? new FirebaseFileStorage(getStorage(app).bucket())
        : new LocalFileStorage(path.resolve(env.UPLOAD_DIR), env.PUBLIC_BASE_URL),
    clock: systemClock,
    logger,
    matching: DEFAULT_MATCHING_CONFIG,
    reminders: DEFAULT_REMINDER_CONFIG,
    legal: LEGAL_VERSIONS,
  };
}
