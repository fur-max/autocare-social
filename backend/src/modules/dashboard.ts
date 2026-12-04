import type { RequestHandler } from 'express';
import type { AppContext } from '../config/context';
import { requireProfile } from '../middleware/auth';
import { C } from '../repositories/collections';
import { SYSTEM_CATEGORIES } from '../domain/maintenance-categories';
import type { IssuePostDoc, MaintenanceRecordDoc, VehicleDoc } from '../types/models';
import { ApiRouter } from '../utils/api-router';
import { ok } from '../utils/response';
import { computeVehicleReminders } from '../services/reminders';
import { ownerVehicle, publicPost } from './serializers';

/** One round-trip for the home screen: active vehicle, reminder summary, activity, feed, unread count. */
export function dashboardRouter(ctx: AppContext, auth: RequestHandler) {
  const api = new ApiRouter('Dashboard', auth);
  api.add({
    method: 'get',
    path: '/dashboard',
    summary: 'Home screen aggregate for the signed-in user',
    handler: async (req, res) => {
      const user = requireProfile(req);
      const vehicles = await ctx.store.query<VehicleDoc>(C.vehicles, { where: [['ownerId', '==', user.id]], orderBy: [['createdAt', 'asc']] });
      const active = vehicles.items.find((v) => v.id === user.activeVehicleId) ?? vehicles.items[0] ?? null;
      const unread = await ctx.store.count(C.notifications, [['userId', '==', user.id], ['read', '==', false]]);
      if (!active) {
        return ok(res, { user: { firstName: user.firstName, username: user.username, photoUrl: user.photoUrl }, vehicleCount: 0, activeVehicle: null, reminders: null, recentRecords: [], relevantPosts: [], unreadNotifications: unread });
      }
      const [reminders, recent, posts] = await Promise.all([
        computeVehicleReminders(ctx, active),
        ctx.store.query<MaintenanceRecordDoc>(C.maintenanceRecords, {
          where: [['ownerId', '==', user.id], ['vehicleId', '==', active.id]],
          orderBy: [['date', 'desc']],
          limit: 5,
        }),
        ctx.store.query<IssuePostDoc>(C.posts, {
          where: [['visibility', '==', 'visible'], ['makeKey', '==', active.makeKey], ['modelKey', '==', active.modelKey]],
          orderBy: [['lastActivityAt', 'desc']],
          limit: 6,
        }),
      ]);
      const catLabel = new Map(SYSTEM_CATEGORIES.map((c) => [c.id, c]));
      ok(res, {
        user: { firstName: user.firstName, username: user.username, photoUrl: user.photoUrl },
        vehicleCount: vehicles.items.length,
        activeVehicle: ownerVehicle(active),
        reminders,
        recentRecords: recent.items.map(({ ownerId: _o, ...r }) => ({ ...r, categoryKey: catLabel.get(r.categoryId)?.key ?? 'custom' })),
        relevantPosts: posts.items.filter((p) => p.authorId !== user.id).slice(0, 4).map((p) => publicPost(p)),
        unreadNotifications: unread,
      });
    },
  });
  return api.router;
}
