import { OpenAPIRegistry, OpenApiGeneratorV3, extendZodWithOpenApi } from '@asteasolutions/zod-to-openapi';
import { z } from 'zod';

extendZodWithOpenApi(z);

export const registry = new OpenAPIRegistry();

registry.registerComponent('securitySchemes', 'bearerAuth', {
  type: 'http',
  scheme: 'bearer',
  bearerFormat: 'Firebase ID token',
  description: 'Firebase Authentication ID token (Auth emulator token in development).',
});

export const ErrorSchema = registry.register(
  'Error',
  z.object({
    error: z.object({
      code: z.string().openapi({ example: 'VALIDATION_FAILED' }),
      message: z.string(),
      details: z.array(z.object({ field: z.string(), message: z.string() })).optional(),
      requestId: z.string().optional(),
    }),
  }),
);

export function generateOpenApiDocument() {
  const generator = new OpenApiGeneratorV3(registry.definitions);
  return generator.generateDocument({
    openapi: '3.0.3',
    info: {
      title: 'AutoCare Social API',
      version: '1.0.0',
      description:
        'REST API of AutoCare Social. All /api/v1 endpoints except /health require a Firebase ID token. ' +
        'Responses use the envelope { data, meta? }; errors use { error: { code, message, details? } }.',
    },
    servers: [{ url: '/api/v1' }],
  });
}

export { z };
