import express, { type Express } from 'express';
import cors from 'cors';
import helmet from 'helmet';
import { rateLimit, ipKeyGenerator } from 'express-rate-limit';
import pinoHttp from 'pino-http';
import swaggerUi from 'swagger-ui-express';
import path from 'node:path';
import { randomUUID } from 'node:crypto';
import type { AppContext } from './config/context';
import { authenticate } from './middleware/auth';
import { errorHandler, notFoundHandler } from './middleware/errors';
import { usersRouter } from './modules/users';
import { vehiclesRouter } from './modules/vehicles';
import { maintenanceRouter } from './modules/maintenance';
import { postsRouter } from './modules/posts';
import { notificationsRouter } from './modules/notifications';
import { adminRouter } from './modules/admin';
import { dashboardRouter } from './modules/dashboard';
import { generateOpenApiDocument } from './utils/openapi';
import { ok } from './utils/response';

export function createApp(ctx: AppContext): Express {
  const app = express();
  app.disable('x-powered-by');
  app.set('trust proxy', 1);

  app.use((req, res, next) => {
    const incoming = req.header('x-request-id');
    req.requestId = incoming && /^[\w-]{8,64}$/.test(incoming) ? incoming : randomUUID();
    res.setHeader('x-request-id', req.requestId);
    next();
  });
  app.use(helmet());
  const origins = ctx.env.CORS_ORIGINS.split(',').map((s) => s.trim()).filter(Boolean);
  app.use(cors({ origin: origins.length ? origins : false }));
  app.use(express.json({ limit: '200kb' }));
  if (ctx.env.LOG_LEVEL !== 'silent') {
    app.use(
      pinoHttp({
        logger: ctx.logger,
        genReqId: (req) => (req as express.Request).requestId ?? randomUUID(),
        customProps: (req) => ({ uid: (req as express.Request).auth?.uid }),
        serializers: { req: (r) => ({ method: r.method, url: r.url }), res: (r) => ({ statusCode: r.statusCode }) },
      }),
    );
  }

  // Rate limiting: a global limit per client, a stricter one for writes. Signed-in users are
  // keyed by uid (set after authentication), anonymous traffic by IP.
  const keyGenerator = (req: express.Request) => req.auth?.uid ?? ipKeyGenerator(req.ip ?? '0.0.0.0');
  const limiterOpts = {
    windowMs: ctx.env.RATE_LIMIT_WINDOW_MS,
    standardHeaders: 'draft-7' as const,
    legacyHeaders: false,
    handler: (_req: express.Request, res: express.Response) =>
      res.status(429).json({ error: { code: 'RATE_LIMITED', message: 'Too many requests, slow down' } }),
  };
  const globalLimiter = rateLimit({ ...limiterOpts, limit: ctx.env.RATE_LIMIT_MAX, keyGenerator: (req) => ipKeyGenerator(req.ip ?? '0.0.0.0') });
  const writeLimiter = rateLimit({ ...limiterOpts, limit: ctx.env.RATE_LIMIT_WRITE_MAX, keyGenerator, skip: (req) => req.method === 'GET' });

  const api = express.Router();
  api.use(globalLimiter);
  api.get('/health', (_req, res) => ok(res, { status: 'ok', store: ctx.store.kind, push: ctx.push.transport, time: ctx.clock.now().toISOString() }));

  // Authentication runs inside each router; the write limiter keys on uid, so it is
  // attached after authentication by wrapping the auth middleware.
  const auth = authenticate(ctx);
  const authThenLimit: express.RequestHandler = (req, res, next) => auth(req, res, (err?: unknown) => (err ? next(err) : writeLimiter(req, res, next)));

  for (const r of [usersRouter, vehiclesRouter, maintenanceRouter, postsRouter, notificationsRouter, adminRouter, dashboardRouter]) {
    api.use(r(ctx, authThenLimit));
  }

  const openapi = generateOpenApiDocument();
  app.get('/api/v1/openapi.json', (_req, res) => res.json(openapi));
  if (ctx.env.NODE_ENV !== 'production') app.use('/docs', swaggerUi.serve, swaggerUi.setup(openapi));
  if (ctx.env.FILE_STORAGE === 'local') {
    app.use('/uploads', express.static(path.resolve(ctx.env.UPLOAD_DIR), { index: false, dotfiles: 'deny', maxAge: '7d' }));
  }

  app.use('/api/v1', api);
  app.use(notFoundHandler);
  app.use(errorHandler(ctx.logger));
  return app;
}
