import type { NextFunction, Request, RequestHandler, Response } from 'express';
import type { AppContext } from '../config/context';
import { C } from '../repositories/collections';
import type { Role, UserDoc } from '../types/models';
import { AppError } from '../utils/errors';

/**
 * Verifies the Firebase ID token in `Authorization: Bearer <token>` and loads the profile.
 * There is no bypass: in development the token comes from the Firebase Auth emulator, and
 * env validation refuses to start a production server that points at an emulator.
 */
export function authenticate(ctx: AppContext): RequestHandler {
  return async (req: Request, _res: Response, next: NextFunction) => {
    try {
      const header = req.headers.authorization ?? '';
      const match = /^Bearer\s+(.+)$/i.exec(header);
      if (!match?.[1]) throw new AppError('UNAUTHENTICATED', 'Missing bearer token');
      req.auth = await ctx.identity.verifyIdToken(match[1].trim());
      req.user = await ctx.store.get<UserDoc>(C.users, req.auth.uid);
      next();
    } catch (e) {
      next(e);
    }
  };
}

/** Requires a created profile (POST /users/me happens right after sign-up). */
export function requireProfile(req: Pick<Request, 'user'>): NonNullable<Request['user']> {
  if (!req.user) throw new AppError('PROFILE_REQUIRED', 'Complete your profile first');
  return req.user;
}

export function uid(req: Pick<Request, 'auth'>): string {
  if (!req.auth) throw new AppError('UNAUTHENTICATED', 'Not signed in');
  return req.auth.uid;
}

export function isRestricted(user: Pick<UserDoc, 'status' | 'restrictedUntil'>, now: Date): boolean {
  if (user.status !== 'restricted') return false;
  return user.restrictedUntil === null || new Date(user.restrictedUntil) > now;
}

/** Blocks community writes for restricted accounts and (optionally) unverified e-mails. */
export function requireCommunityWriter(ctx: AppContext): RequestHandler {
  return (req, _res, next) => {
    try {
      const user = requireProfile(req);
      if (isRestricted(user, ctx.clock.now())) {
        throw new AppError('ACCOUNT_RESTRICTED', 'Your account is restricted from posting');
      }
      if (ctx.env.REQUIRE_VERIFIED_EMAIL && !req.auth?.emailVerified) {
        throw new AppError('FORBIDDEN', 'Verify your e-mail address to post in the community');
      }
      next();
    } catch (e) {
      next(e);
    }
  };
}

/**
 * Role check. The role is read from the server-side `users` document, which clients can
 * never write (Firestore rules deny all client access; the API never accepts `role` from
 * a user payload). Changing the UI therefore cannot grant admin rights.
 */
export function requireRole(...roles: Role[]): RequestHandler {
  return (req, _res, next) => {
    try {
      const user = requireProfile(req);
      if (!roles.includes(user.role)) throw AppError.forbidden();
      next();
    } catch (e) {
      next(e);
    }
  };
}
