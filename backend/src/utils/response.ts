import type { Response } from 'express';

export interface PageMeta {
  nextCursor: string | null;
  limit: number;
}

/** Standard success envelope: { data, meta? }. Errors use { error: { code, message, details? } }. */
export function ok<T>(res: Response, data: T, meta?: Record<string, unknown>, status = 200): Response {
  return res.status(status).json(meta ? { data, meta } : { data });
}

export function created<T>(res: Response, data: T): Response {
  return ok(res, data, undefined, 201);
}

export function noContent(res: Response): Response {
  return res.status(204).send();
}
