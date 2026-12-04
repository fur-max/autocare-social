import { defineConfig } from 'vitest/config';

// Runs against the Firebase Emulator Suite (Auth + Firestore).
// Start emulators first:  firebase emulators:start --project demo-autocare
export default defineConfig({
  test: {
    include: ['src/tests/emulator/**/*.test.ts'],
    environment: 'node',
    testTimeout: 30000,
    hookTimeout: 30000,
    fileParallelism: false,
    env: {
      NODE_ENV: 'test',
      LOG_LEVEL: 'silent',
      FIREBASE_PROJECT_ID: 'demo-autocare',
      FIRESTORE_EMULATOR_HOST: '127.0.0.1:8080',
      FIREBASE_AUTH_EMULATOR_HOST: '127.0.0.1:9099',
    },
  },
});
