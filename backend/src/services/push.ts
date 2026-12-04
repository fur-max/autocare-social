import type { Messaging } from 'firebase-admin/messaging';
import type { Logger } from '../utils/logger';

export interface PushMessage {
  title: string;
  body: string;
  data: Record<string, string>;
}

export interface PushResult {
  successCount: number;
  /** Tokens rejected by FCM as unregistered/invalid; callers delete them. */
  invalidTokens: string[];
}

export interface PushSender {
  readonly transport: 'fcm' | 'log' | 'memory';
  send(tokens: string[], message: PushMessage): Promise<PushResult>;
}

const INVALID_TOKEN_CODES = new Set([
  'messaging/registration-token-not-registered',
  'messaging/invalid-registration-token',
  'messaging/invalid-argument',
]);

export class FcmPushSender implements PushSender {
  readonly transport = 'fcm' as const;
  constructor(private readonly messaging: Messaging) {}

  async send(tokens: string[], message: PushMessage): Promise<PushResult> {
    if (tokens.length === 0) return { successCount: 0, invalidTokens: [] };
    const res = await this.messaging.sendEachForMulticast({
      tokens,
      notification: { title: message.title, body: message.body },
      data: message.data,
      android: { priority: 'high', notification: { channelId: 'autocare_default' } },
      apns: { payload: { aps: { sound: 'default' } } },
    });
    const invalidTokens: string[] = [];
    res.responses.forEach((r, i) => {
      if (!r.success && r.error && INVALID_TOKEN_CODES.has(r.error.code)) invalidTokens.push(tokens[i]!);
    });
    return { successCount: res.successCount, invalidTokens };
  }
}

/** Development transport: logs what would be sent; never contacts Google servers. */
export class LogPushSender implements PushSender {
  readonly transport = 'log' as const;
  constructor(private readonly logger: Logger) {}
  async send(tokens: string[], message: PushMessage): Promise<PushResult> {
    this.logger.info({ push: { tokenCount: tokens.length, title: message.title, data: message.data } }, 'push (log transport)');
    return { successCount: tokens.length, invalidTokens: [] };
  }
}

/** Test transport: records messages for assertions. */
export class MemoryPushSender implements PushSender {
  readonly transport = 'memory' as const;
  readonly sent: Array<{ tokens: string[]; message: PushMessage }> = [];
  invalid = new Set<string>();
  async send(tokens: string[], message: PushMessage): Promise<PushResult> {
    this.sent.push({ tokens, message });
    return { successCount: tokens.filter((t) => !this.invalid.has(t)).length, invalidTokens: tokens.filter((t) => this.invalid.has(t)) };
  }
}
