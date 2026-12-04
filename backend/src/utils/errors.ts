export type ErrorCode =
  | 'VALIDATION_FAILED'
  | 'UNAUTHENTICATED'
  | 'FORBIDDEN'
  | 'NOT_FOUND'
  | 'CONFLICT'
  | 'RATE_LIMITED'
  | 'PAYLOAD_TOO_LARGE'
  | 'UNSUPPORTED_MEDIA_TYPE'
  | 'ACCOUNT_RESTRICTED'
  | 'PROFILE_REQUIRED'
  | 'INTERNAL';

const STATUS: Record<ErrorCode, number> = {
  VALIDATION_FAILED: 400,
  UNAUTHENTICATED: 401,
  FORBIDDEN: 403,
  ACCOUNT_RESTRICTED: 403,
  NOT_FOUND: 404,
  PROFILE_REQUIRED: 409,
  CONFLICT: 409,
  PAYLOAD_TOO_LARGE: 413,
  UNSUPPORTED_MEDIA_TYPE: 415,
  RATE_LIMITED: 429,
  INTERNAL: 500,
};

export interface FieldIssue {
  field: string;
  message: string;
}

export class AppError extends Error {
  readonly status: number;
  constructor(
    readonly code: ErrorCode,
    message: string,
    readonly details?: FieldIssue[],
  ) {
    super(message);
    this.status = STATUS[code];
  }

  static notFound(what = 'Resource'): AppError {
    // Deliberately identical for "missing" and "owned by someone else" so that
    // object IDs belonging to other users cannot be probed (BOLA/IDOR).
    return new AppError('NOT_FOUND', `${what} not found`);
  }
  static forbidden(message = 'You are not allowed to perform this action'): AppError {
    return new AppError('FORBIDDEN', message);
  }
  static conflict(message: string): AppError {
    return new AppError('CONFLICT', message);
  }
  static validation(message: string, details?: FieldIssue[]): AppError {
    return new AppError('VALIDATION_FAILED', message, details);
  }
}
