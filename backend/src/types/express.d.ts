import type { VerifiedIdentity } from '../services/identity';
import type { UserDoc } from './models';
import type { WithId } from '../store/types';

declare global {
  namespace Express {
    interface Request {
      requestId?: string;
      auth?: VerifiedIdentity;
      user?: WithId<UserDoc> | null;
    }
  }
}

export {};
