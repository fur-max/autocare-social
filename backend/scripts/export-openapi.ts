/** Writes the OpenAPI document to docs/openapi.json (npm run openapi). */
import { writeFileSync } from 'node:fs';
import path from 'node:path';
import { loadEnv } from '../src/config/env';
import { createApp } from '../src/app';
import { generateOpenApiDocument } from '../src/utils/openapi';
import { MemoryStore } from '../src/store/memory';
import { LogPushSender } from '../src/services/push';
import { LocalFileStorage } from '../src/services/storage';
import { createLogger } from '../src/utils/logger';
import { systemClock } from '../src/utils/clock';
import { DEFAULT_MATCHING_CONFIG } from '../src/domain/matching';
import { DEFAULT_REMINDER_CONFIG } from '../src/domain/reminders';
import { LEGAL_VERSIONS } from '../src/config/context';

// Building the app registers every route in the OpenAPI registry.
const logger = createLogger('silent');
createApp({
  env: loadEnv({ NODE_ENV: 'development', DATA_STORE: 'memory', LOG_LEVEL: 'silent' }),
  store: new MemoryStore(),
  identity: { verifyIdToken: async () => { throw new Error('unused'); }, deleteUser: async () => {}, revokeSessions: async () => {} },
  push: new LogPushSender(logger),
  files: new LocalFileStorage('uploads', 'http://localhost'),
  clock: systemClock,
  logger,
  matching: DEFAULT_MATCHING_CONFIG,
  reminders: DEFAULT_REMINDER_CONFIG,
  legal: LEGAL_VERSIONS,
});
const doc = generateOpenApiDocument();
const out = path.resolve(__dirname, '../../docs/openapi.json');
writeFileSync(out, JSON.stringify(doc, null, 2));
console.log(`OpenAPI written to ${out} (${Object.keys(doc.paths ?? {}).length} paths)`);
