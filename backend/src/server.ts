import { loadEnv } from './config/env';
import { buildContext } from './config/bootstrap';
import { createApp } from './app';
import { ensureReferenceData } from './services/reference-data';
import { runReminderJob } from './services/reminder-job';
import { seedDemoData } from './services/demo-seed';

async function main() {
  const env = loadEnv();
  const ctx = buildContext(env);
  await ensureReferenceData(ctx);
  if (env.SEED_DEMO_ON_START) {
    const r = await seedDemoData(ctx, { reset: env.DATA_STORE === 'memory' });
    ctx.logger.info(r, 'demo data seeded');
  }
  const app = createApp(ctx);
  const server = app.listen(env.PORT, env.HOST, () => {
    ctx.logger.info({ port: env.PORT, store: ctx.store.kind, push: ctx.push.transport, env: env.NODE_ENV }, 'AutoCare API listening');
  });

  let timer: NodeJS.Timeout | undefined;
  if (env.REMINDER_JOB_INTERVAL_MINUTES > 0) {
    const run = () => runReminderJob(ctx).catch((err) => ctx.logger.error({ err }, 'reminder job failed'));
    timer = setInterval(run, env.REMINDER_JOB_INTERVAL_MINUTES * 60_000);
    setTimeout(run, 10_000);
  }

  const shutdown = (signal: string) => {
    ctx.logger.info({ signal }, 'shutting down');
    if (timer) clearInterval(timer);
    server.close(() => process.exit(0));
    setTimeout(() => process.exit(1), 10_000).unref();
  };
  process.on('SIGINT', () => shutdown('SIGINT'));
  process.on('SIGTERM', () => shutdown('SIGTERM'));
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
