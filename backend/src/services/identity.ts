import type { Auth } from 'firebase-admin/auth';
import { AppError } from '../utils/errors';

export interface VerifiedIdentity {
  uid: string;
  email: string | null;
  emailVerified: boolean;
}

/** Wraps Firebase Authentication so the API can be tested without network access. */
export interface IdentityProvider {
  verifyIdToken(token: string): Promise<VerifiedIdentity>;
  /** Deletes the Firebase Auth account (used by account deletion). */
  deleteUser(uid: string): Promise<void>;
  /** Invalidates all refresh tokens, signing the user out on every device. */
  revokeSessions(uid: string): Promise<void>;
  /** Development/demo only: creates or updates an account (refuses in production). */
  upsertDemoUser?(user: { uid: string; email: string; password: string; displayName: string }): Promise<void>;
}

export class FirebaseIdentityProvider implements IdentityProvider {
  constructor(private readonly auth: Auth) {}

  async verifyIdToken(token: string): Promise<VerifiedIdentity> {
    try {
      // checkRevoked=true rejects tokens issued before a revokeRefreshTokens() call.
      const decoded = await this.auth.verifyIdToken(token, true);
      return { uid: decoded.uid, email: decoded.email ?? null, emailVerified: decoded.email_verified === true };
    } catch {
      throw new AppError('UNAUTHENTICATED', 'Invalid or expired session');
    }
  }

  async deleteUser(uid: string): Promise<void> {
    try {
      await this.auth.deleteUser(uid);
    } catch (e) {
      if ((e as { code?: string }).code !== 'auth/user-not-found') throw e;
    }
  }

  async revokeSessions(uid: string): Promise<void> {
    await this.auth.revokeRefreshTokens(uid);
  }

  async upsertDemoUser(user: { uid: string; email: string; password: string; displayName: string }): Promise<void> {
    if (process.env.NODE_ENV === 'production' || !process.env.FIREBASE_AUTH_EMULATOR_HOST) {
      throw new Error('Demo users can only be created against the Firebase Auth emulator');
    }
    const props = { email: user.email, password: user.password, displayName: user.displayName, emailVerified: true };
    try {
      await this.auth.updateUser(user.uid, props);
    } catch {
      await this.auth.createUser({ uid: user.uid, ...props });
    }
  }
}
