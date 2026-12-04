import type { RequestHandler } from 'express';
import { createHash } from 'node:crypto';
import type { AppContext } from '../config/context';
import { requireProfile } from '../middleware/auth';
import { C } from '../repositories/collections';
import type { DeviceTokenDoc, NotificationDoc } from '../types/models';
import { ApiRouter, IdParams, PageQuery } from '../utils/api-router';
import { AppError } from '../utils/errors';
import { z } from '../utils/openapi';
import { created, noContent, ok } from '../utils/response';
import { getPreferences } from '../services/notifications';

const Hour = z.number().int().min(0).max(23).nullable();
const PrefsBody = z
  .object({
    maintenance: z.boolean().optional(),
    mileageReminder: z.boolean().optional(),
    replies: z.boolean().optional(),
    savedPosts: z.boolean().optional(),
    security: z.boolean().optional(),
    pushEnabled: z.boolean().optional(),
    quietHoursStart: Hour.optional(),
    quietHoursEnd: Hour.optional(),
  })
  .strict();

export const tokenDocId = (token: string) => createHash('sha256').update(token).digest('hex').slice(0, 40);

export function notificationsRouter(ctx: AppContext, auth: RequestHandler) {
  const api = new ApiRouter('Notifications', auth);

  api.add({
    method: 'get',
    path: '/notifications',
    summary: 'Notification history (newest first)',
    query: PageQuery.extend({ unreadOnly: z.enum(['true', 'false']).default('false').transform((v) => v === 'true') }),
    handler: async (req, res) => {
      const user = requireProfile(req);
      const where: Array<[string, '==', unknown]> = [['userId', '==', user.id]];
      if (req.query.unreadOnly) where.push(['read', '==', false]);
      const page = await ctx.store.query<NotificationDoc>(C.notifications, { where, orderBy: [['createdAt', 'desc']], limit: req.query.limit, cursor: req.query.cursor });
      ok(res, page.items.map(({ userId: _u, dedupeKey: _d, ...n }) => n), { nextCursor: page.nextCursor });
    },
  });

  api.add({
    method: 'get',
    path: '/notifications/unread-count',
    summary: 'Number of unread notifications',
    handler: async (req, res) => {
      const user = requireProfile(req);
      ok(res, { count: await ctx.store.count(C.notifications, [['userId', '==', user.id], ['read', '==', false]]) });
    },
  });

  api.add({
    method: 'patch',
    path: '/notifications/:id/read',
    summary: 'Mark one notification as read',
    params: IdParams,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const n = await ctx.store.get<NotificationDoc>(C.notifications, req.params.id);
      if (!n || n.userId !== user.id) throw AppError.notFound('Notification');
      if (!n.read) await ctx.store.update(C.notifications, n.id, { read: true, readAt: ctx.clock.now().toISOString() });
      ok(res, { id: n.id, read: true });
    },
  });

  api.add({
    method: 'post',
    path: '/notifications/read-all',
    summary: 'Mark all notifications as read',
    status: 200,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const now = ctx.clock.now().toISOString();
      let updated = 0;
      for (;;) {
        const { items } = await ctx.store.query<NotificationDoc>(C.notifications, { where: [['userId', '==', user.id], ['read', '==', false]], limit: 200 });
        if (items.length === 0) break;
        for (const n of items) await ctx.store.update(C.notifications, n.id, { read: true, readAt: now });
        updated += items.length;
      }
      ok(res, { updated });
    },
  });

  api.add({
    method: 'delete',
    path: '/notifications/:id',
    summary: 'Delete one notification',
    params: IdParams,
    status: 204,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const n = await ctx.store.get<NotificationDoc>(C.notifications, req.params.id);
      if (!n || n.userId !== user.id) throw AppError.notFound('Notification');
      await ctx.store.delete(C.notifications, n.id);
      noContent(res);
    },
  });

  api.add({
    method: 'get',
    path: '/notifications/preferences',
    summary: 'Notification preferences',
    handler: async (req, res) => {
      const user = requireProfile(req);
      ok(res, await getPreferences(ctx, user.id));
    },
  });

  api.add({
    method: 'put',
    path: '/notifications/preferences',
    summary: 'Update notification preferences (per type, push on/off, quiet hours in the user time zone)',
    body: PrefsBody,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const cur = await getPreferences(ctx, user.id);
      const next = { ...cur, ...Object.fromEntries(Object.entries(req.body).filter(([, v]) => v !== undefined)), updatedAt: ctx.clock.now().toISOString() };
      await ctx.store.set(C.notificationPreferences, user.id, next);
      ok(res, next);
    },
  });

  api.add({
    method: 'post',
    path: '/devices',
    summary: 'Register an FCM device token for push notifications',
    body: z.object({ token: z.string().min(20).max(4096), platform: z.enum(['android', 'ios', 'web']), locale: z.enum(['tr', 'en']).default('tr') }).strict(),
    handler: async (req, res) => {
      const user = requireProfile(req);
      const id = tokenDocId(req.body.token);
      const now = ctx.clock.now().toISOString();
      const existing = await ctx.store.get<DeviceTokenDoc>(C.deviceTokens, id);
      // A token moves to the new user when someone else signs in on the same device.
      await ctx.store.set(C.deviceTokens, id, {
        userId: user.id,
        token: req.body.token,
        platform: req.body.platform,
        locale: req.body.locale,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      } satisfies DeviceTokenDoc);
      created(res, { registered: true });
    },
  });

  api.add({
    method: 'delete',
    path: '/devices',
    summary: 'Unregister a device token (called on sign-out)',
    body: z.object({ token: z.string().min(20).max(4096) }).strict(),
    status: 204,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const id = tokenDocId(req.body.token);
      const existing = await ctx.store.get<DeviceTokenDoc>(C.deviceTokens, id);
      if (existing && existing.userId === user.id) await ctx.store.delete(C.deviceTokens, id);
      noContent(res);
    },
  });

  return api.router;
}
