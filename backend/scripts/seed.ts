/**
 * Seeds the SYNTHETIC demo dataset into the configured store (Firestore emulator by default)
 * and creates the demo accounts in the Auth emulator.
 *   npm run seed            # refresh demo documents
 *   npm run seed -- --reset # wipe the emulator database first
 */
import { loadEnv } from '../src/config/env';
import { buildContext } from '../src/config/bootstrap';
import { seedDemoData } from '../src/services/demo-seed';
import { DEMO_PASSWORD, DEMO_USERS } from '../src/domain/demo-data';

async function main() {
  const env = loadEnv();
  if (env.DATA_STORE === 'firestore' && !env.FIRESTORE_EMULATOR_HOST) {
    throw new Error('Refusing to seed demo data into a non-emulator Firestore. Set FIRESTORE_EMULATOR_HOST.');
  }
  const ctx = buildContext(env);
  const report = await seedDemoData(ctx, { reset: process.argv.includes('--reset') });
  console.log('Seeded synthetic demo data:', report);
  if (report.authUsersCreated) {
    console.log(`\nDemo accounts (password for all: ${DEMO_PASSWORD}):`);
    for (const u of DEMO_USERS) console.log(`  ${u.role.padEnd(9)} ${u.email}`);
  } else {
    console.log('Auth emulator not configured: demo accounts were not created.');
  }
  process.exit(0);
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
