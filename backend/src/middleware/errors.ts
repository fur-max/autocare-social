import type { ErrorRequestHandler, RequestHandler } from 'express';
import { MulterError } from 'multer';
import { AppError } from '../utils/errors';
import type { Logger } from '../utils/logger';

export const notFoundHandler: RequestHandler = (req, res) => {
  res.status(404).json({ error: { code: 'NOT_FOUND', message: `Route ${req.method} ${req.path} not found` } });
};

export function errorHandler(logger: Logger): ErrorRequestHandler {
  return (err, req, res, _next) => {
    let appErr: AppError;
    if (err instanceof AppError) appErr = err;
    else if (err instanceof MulterError) {
      appErr = err.code === 'LIMIT_FILE_SIZE' ? new AppError('PAYLOAD_TOO_LARGE', 'File is too large') : AppError.validation(err.message);
    } else if (err?.type === 'entity.too.large') appErr = new AppError('PAYLOAD_TOO_LARGE', 'Request body is too large');
    else if (err?.type === 'entity.parse.failed') appErr = AppError.validation('Malformed JSON body');
    else {
      logger.error({ err, requestId: req.requestId, path: req.path }, 'unhandled error');
      appErr = new AppError('INTERNAL', 'Something went wrong');
    }
    if (appErr.status >= 500) logger.error({ err, requestId: req.requestId }, appErr.message);
    res.status(appErr.status).json({
      error: { code: appErr.code, message: appErr.message, ...(appErr.details ? { details: appErr.details } : {}), requestId: req.requestId },
    });
  };
}

/** Wraps async route handlers so rejections reach the error handler. */
export function h(fn: (...args: Parameters<RequestHandler>) => Promise<unknown>): RequestHandler {
  return (req, res, next) => {
    fn(req, res, next).catch(next);
  };
}
