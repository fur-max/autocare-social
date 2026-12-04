import { Router, type RequestHandler, type Request, type Response } from 'express';
import type { ZodTypeAny } from 'zod';
import { z } from 'zod';
import { registry, ErrorSchema } from './openapi';
import { validate } from '../middleware/validate';
import { h } from '../middleware/errors';

type Method = 'get' | 'post' | 'patch' | 'put' | 'delete';

export interface EndpointDef<B extends ZodTypeAny, Q extends ZodTypeAny, P extends ZodTypeAny> {
  method: Method;
  path: string;
  summary: string;
  description?: string;
  body?: B;
  query?: Q;
  params?: P;
  /** Schema of `data` in the success envelope (documentation only). */
  response?: ZodTypeAny;
  status?: number;
  /** Public endpoints skip authentication. Default: authenticated. */
  public?: boolean;
  multipart?: boolean;
  middleware?: RequestHandler[];
  handler: (
    req: Omit<Request, 'body' | 'query' | 'params'> & { body: z.infer<B>; query: z.infer<Q>; params: z.infer<P> },
    res: Response,
  ) => Promise<unknown>;
}

const toOpenApiPath = (p: string) => p.replace(/:([A-Za-z0-9_]+)/g, '{$1}');

/**
 * One declaration per endpoint: registers the OpenAPI path, wires authentication,
 * validation, extra middleware and the async handler.
 */
export class ApiRouter {
  readonly router = Router();

  constructor(
    private readonly tag: string,
    private readonly authMiddleware: RequestHandler,
  ) {}

  add<B extends ZodTypeAny = ZodTypeAny, Q extends ZodTypeAny = ZodTypeAny, P extends ZodTypeAny = ZodTypeAny>(
    def: EndpointDef<B, Q, P>,
  ): this {
    const status = def.status ?? (def.method === 'post' ? 201 : 200);
    const responses: Record<string, unknown> = {
      [status]: def.response
        ? { description: 'Success', content: { 'application/json': { schema: z.object({ data: def.response }) } } }
        : { description: status === 204 ? 'No content' : 'Success' },
      400: { description: 'Validation failed', content: { 'application/json': { schema: ErrorSchema } } },
    };
    if (!def.public) {
      responses[401] = { description: 'Missing or invalid token', content: { 'application/json': { schema: ErrorSchema } } };
      responses[404] = { description: 'Not found (also returned for resources owned by other users)', content: { 'application/json': { schema: ErrorSchema } } };
    }
    registry.registerPath({
      method: def.method,
      path: toOpenApiPath(def.path),
      summary: def.summary,
      description: def.description,
      tags: [this.tag],
      security: def.public ? [] : [{ bearerAuth: [] }],
      request: {
        ...(def.params ? { params: def.params as never } : {}),
        ...(def.query ? { query: def.query as never } : {}),
        ...(def.body
          ? { body: { content: { 'application/json': { schema: def.body } } } }
          : def.multipart
            ? { body: { content: { 'multipart/form-data': { schema: z.object({ file: z.any().openapi({ type: 'string', format: 'binary' }) }) } } } }
            : {}),
      },
      responses: responses as never,
    });

    const chain: RequestHandler[] = [];
    if (!def.public) chain.push(this.authMiddleware);
    chain.push(...(def.middleware ?? []));
    chain.push(validate({ body: def.body, query: def.query, params: def.params }));
    chain.push(h((req, res) => def.handler(req as never, res)));
    this.router[def.method](def.path, ...chain);
    return this;
  }
}

export const IdParams = z.object({ id: z.string().min(1).max(128) });
export const PageQuery = z.object({
  limit: z.coerce.number().int().min(1).max(50).default(20),
  cursor: z.string().max(1024).optional(),
});
