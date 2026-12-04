import pino from 'pino';

/** Paths that may carry personal data or secrets; they are masked in every log line. */
export const REDACT_PATHS = [
  'req.headers.authorization',
  'req.headers.cookie',
  'headers.authorization',
  '*.password',
  '*.token',
  '*.idToken',
  '*.refreshToken',
  '*.email',
  '*.plate',
  '*.phone',
  'email',
  'plate',
  'token',
];

export function createLogger(level: string) {
  return pino({
    level,
    redact: { paths: REDACT_PATHS, censor: '[redacted]' },
    base: { service: 'autocare-api' },
    timestamp: pino.stdTimeFunctions.isoTime,
  });
}

export type Logger = ReturnType<typeof createLogger>;

/** Masks e-mail addresses for places where a hint is useful (e.g. audit messages). */
export function maskEmail(email: string): string {
  const [user, domain] = email.split('@');
  if (!user || !domain) return '[redacted]';
  return `${user.slice(0, 1)}***@${domain}`;
}
