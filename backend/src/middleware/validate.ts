import type { RequestHandler } from 'express';
import type { ZodTypeAny, z } from 'zod';
import { AppError } from '../utils/errors';

interface Schemas {
  body?: ZodTypeAny;
  query?: ZodTypeAny;
  params?: ZodTypeAny;
}

/** Central validation: parses and replaces body/query/params with the typed, stripped result. */
export function validate(schemas: Schemas): RequestHandler {
  return (req, _res, next) => {
    for (const key of ['params', 'query', 'body'] as const) {
      const schema = schemas[key];
      if (!schema) continue;
      const result = schema.safeParse(req[key] ?? {});
      if (!result.success) {
        const details = result.error.issues.map((i) => ({ field: [key, ...i.path].join('.'), message: i.message }));
        return next(AppError.validation('Request validation failed', details));
      }
      if (key === 'query') {
        Object.defineProperty(req, 'query', { value: result.data, writable: true, configurable: true });
      } else {
        (req as unknown as Record<string, unknown>)[key] = result.data;
      }
    }
    next();
  };
}

export type Infer<T extends ZodTypeAny> = z.infer<T>;
