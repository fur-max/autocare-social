import { createHash } from 'node:crypto';
import type { AppContext } from '../config/context';
import { C } from '../repositories/collections';
import type {
  DeviceTokenDoc,
  Locale,
  NotificationDoc,
  NotificationPreferencesDoc,
  NotificationType,
  UserDoc,
} from '../types/models';
import { AppError } from '../utils/errors';

export const DEFAULT_PREFERENCES: Omit<NotificationPreferencesDoc, 'updatedAt'> = {
  maintenance: true,
  mileageReminder: true,
  replies: true,
  savedPosts: true,
  security: true,
  pushEnabled: true,
  quietHoursStart: 22,
  quietHoursEnd: 8,
};

const PREF_FOR_TYPE: Record<NotificationType, keyof NotificationPreferencesDoc> = {
  maintenance_upcoming: 'maintenance',
  maintenance_due: 'maintenance',
  maintenance_overdue: 'maintenance',
  mileage_reminder: 'mileageReminder',
  post_reply: 'replies',
  saved_post_solved: 'savedPosts',
  account_security: 'security',
};

type Params = Record<string, string | number | null>;

/** Server-side push texts. In-app texts are localised by the client from type + params. */
const TEMPLATES: Record<NotificationType, Record<Locale, (p: Params) => { title: string; body: string }>> = {
  maintenance_upcoming: {
    tr: (p) => ({ title: 'Yaklaşan bakım', body: `${p.vehicle}: ${p.categoryTr} yaklaşıyor.` }),
    en: (p) => ({ title: 'Upcoming maintenance', body: `${p.vehicle}: ${p.categoryEn} is coming up.` }),
  },
  maintenance_due: {
    tr: (p) => ({ title: 'Bakım zamanı geldi', body: `${p.vehicle}: ${p.categoryTr} zamanı geldi.` }),
    en: (p) => ({ title: 'Maintenance due', body: `${p.vehicle}: ${p.categoryEn} is due now.` }),
  },
  maintenance_overdue: {
    tr: (p) => ({ title: 'Gecikmiş bakım', body: `${p.vehicle}: ${p.categoryTr} gecikti.` }),
    en: (p) => ({ title: 'Overdue maintenance', body: `${p.vehicle}: ${p.categoryEn} is overdue.` }),
  },
  mileage_reminder: {
    tr: (p) => ({ title: 'Kilometre güncel mi?', body: `${p.vehicle} için kilometre ${p.days} gündür güncellenmedi.` }),
    en: (p) => ({ title: 'Is your mileage current?', body: `Mileage for ${p.vehicle} has not been updated for ${p.days} days.` }),
  },
  post_reply: {
    tr: (p) => ({ title: 'Gönderine yanıt geldi', body: `@${p.username}: “${p.postTitle}”` }),
    en: (p) => ({ title: 'New reply to your post', body: `@${p.username}: “${p.postTitle}”` }),
  },
  saved_post_solved: {
    tr: (p) => ({ title: 'Kaydettiğin sorun çözüldü', body: `“${p.postTitle}” çözüldü olarak işaretlendi.` }),
    en: (p) => ({ title: 'A saved issue was solved', body: `“${p.postTitle}” was marked as solved.` }),
  },
  account_security: {
    tr: (p) => ({ title: 'Hesap güvenliği', body: String(p.messageTr ?? 'Hesabınızda bir değişiklik yapıldı.') }),
    en: (p) => ({ title: 'Account security', body: String(p.messageEn ?? 'A change was made to your account.') }),
  },
};

export function renderPush(type: NotificationType, locale: Locale, params: Params) {
  return TEMPLATES[type][locale](params);
}

export function notificationId(userId: string, dedupeKey: string): string {
  return createHash('sha256').update(`${userId}|${dedupeKey}`).digest('hex').slice(0, 32);
}

/** Local hour in the user's time zone (falls back to UTC for unknown zones). */
export function localHour(now: Date, timeZone: string): number {
  try {
    const h = new Intl.DateTimeFormat('en-GB', { hour: 'numeric', hourCycle: 'h23', timeZone }).format(now);
    return Number.parseInt(h, 10) % 24;
  } catch {
    return now.getUTCHours();
  }
}

export function inQuietHours(hour: number, start: number | null, end: number | null): boolean {
  if (start === null || end === null || start === end) return false;
  return start < end ? hour >= start && hour < end : hour >= start || hour < end;
}

export async function getPreferences(ctx: AppContext, userId: string): Promise<NotificationPreferencesDoc> {
  const p = await ctx.store.get<NotificationPreferencesDoc>(C.notificationPreferences, userId);
  return { ...DEFAULT_PREFERENCES, updatedAt: '', ...(p ?? {}) };
}

export interface NotifyInput {
  userId: string;
  type: NotificationType;
  params: Params;
  link: string | null;
  /** Identifies the event; the same key never produces a second notification. */
  dedupeKey: string;
}

export type NotifyOutcome = 'created' | 'duplicate' | 'disabled' | 'no_user';

/**
 * Creates an in-app notification (idempotent through a deterministic document id derived
 * from the dedupe key) and, when allowed, sends a push to the user's registered devices.
 * Push is suppressed during the user's quiet hours; the in-app entry is still created.
 */
export async function notify(ctx: AppContext, input: NotifyInput): Promise<NotifyOutcome> {
  const user = await ctx.store.get<UserDoc>(C.users, input.userId);
  if (!user) return 'no_user';
  const prefs = await getPreferences(ctx, input.userId);
  if (!prefs[PREF_FOR_TYPE[input.type]]) return 'disabled';

  const id = notificationId(input.userId, input.dedupeKey);
  const now = ctx.clock.now();
  const doc: NotificationDoc = {
    userId: input.userId,
    type: input.type,
    params: input.params,
    link: input.link,
    dedupeKey: input.dedupeKey,
    read: false,
    readAt: null,
    pushed: false,
    createdAt: now.toISOString(),
  };
  try {
    await ctx.store.create(C.notifications, id, doc);
  } catch (e) {
    if (e instanceof AppError && e.code === 'CONFLICT') return 'duplicate';
    throw e;
  }

  const quiet = inQuietHours(localHour(now, user.timezone), prefs.quietHoursStart, prefs.quietHoursEnd);
  if (prefs.pushEnabled && !quiet) {
    const { items: devices } = await ctx.store.query<DeviceTokenDoc>(C.deviceTokens, { where: [['userId', '==', input.userId]], limit: 20 });
    if (devices.length > 0) {
      const text = renderPush(input.type, user.locale, input.params);
      try {
        const result = await ctx.push.send(
          devices.map((d) => d.token),
          { ...text, data: { notificationId: id, type: input.type, link: input.link ?? '' } },
        );
        for (const t of result.invalidTokens) {
          const dev = devices.find((d) => d.token === t);
          if (dev) await ctx.store.delete(C.deviceTokens, dev.id);
        }
        if (result.successCount > 0) await ctx.store.update(C.notifications, id, { pushed: true });
      } catch (err) {
        // Push failure must not fail the business operation; the in-app notification exists.
        ctx.logger.warn({ err, notificationId: id }, 'push delivery failed');
      }
    }
  }
  return 'created';
}
