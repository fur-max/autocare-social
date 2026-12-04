import type { Env } from './env';
import type { DocumentStore } from '../store/types';
import type { IdentityProvider } from '../services/identity';
import type { PushSender } from '../services/push';
import type { FileStorage } from '../services/storage';
import type { Clock } from '../utils/clock';
import type { Logger } from '../utils/logger';
import type { MatchingConfig } from '../domain/matching';
import type { ReminderConfig } from '../domain/reminders';

/** Everything a request handler needs; built once at start-up (or per test). */
export interface AppContext {
  env: Env;
  store: DocumentStore;
  identity: IdentityProvider;
  push: PushSender;
  files: FileStorage;
  clock: Clock;
  logger: Logger;
  matching: MatchingConfig;
  reminders: ReminderConfig;
  /** Current legal document versions users must accept. */
  legal: { termsVersion: string; privacyVersion: string };
}

export const LEGAL_VERSIONS = { termsVersion: '2026-11', privacyVersion: '2026-11' };
