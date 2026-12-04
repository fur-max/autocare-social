import type { RequestHandler } from 'express';
import type { AppContext } from '../config/context';
import { requireProfile, requireRole } from '../middleware/auth';
import { C } from '../repositories/collections';
import { SYMPTOM_TAGS } from '../domain/symptoms';
import type { IssuePostDoc, IssueReplyDoc, IssueTagDoc, ModerationActionDoc, ModerationActionType, ReportDoc, UserDoc } from '../types/models';
import { ApiRouter, IdParams, PageQuery } from '../utils/api-router';
import { AppError } from '../utils/errors';
import { newId } from '../utils/ids';
import { z } from '../utils/openapi';
import { created, ok } from '../utils/response';
import { publicPost, publicReply } from './serializers';
import { runReminderJob } from '../services/reminder-job';
import { notify } from '../services/notifications';

const ActionBody = z
  .object({
    action: z.enum(['remove_post', 'restore_post', 'remove_reply', 'restore_reply', 'restrict_user', 'unrestrict_user', 'dismiss_report']),
    targetId: z.string().min(1).max(128),
    reason: z.string().trim().min(3).max(500),
    reportId: z.string().max(256).optional(),
    durationDays: z.number().int().min(1).max(365).optional(),
  })
  .strict();

export function adminRouter(ctx: AppContext, auth: RequestHandler) {
  const api = new ApiRouter('Admin & moderation', auth);
  const mod = requireRole('moderator', 'admin');
  const admin = requireRole('admin');

  async function log(moderatorId: string, action: ModerationActionType, targetType: ModerationActionDoc['targetType'], targetId: string, reason: string, reportId: string | null, metadata: Record<string, unknown> = {}) {
    const id = newId();
    const doc: ModerationActionDoc = { moderatorId, action, targetType, targetId, reason, reportId, metadata, createdAt: ctx.clock.now().toISOString() };
    await ctx.store.create(C.moderationActions, id, doc);
    return { id, ...doc };
  }

  async function resolveReports(targetType: 'post' | 'reply', targetId: string, moderatorId: string, status: 'resolved' | 'dismissed') {
    const { items } = await ctx.store.query<ReportDoc>(C.reports, { where: [['targetType', '==', targetType], ['targetId', '==', targetId], ['status', '==', 'open']] });
    const now = ctx.clock.now().toISOString();
    for (const r of items) await ctx.store.update(C.reports, r.id, { status, resolvedBy: moderatorId, resolvedAt: now });
    return items.length;
  }

  api.add({
    method: 'get',
    path: '/admin/reports',
    summary: 'Reported posts and replies with a preview of the content',
    middleware: [mod],
    query: PageQuery.extend({ status: z.enum(['open', 'resolved', 'dismissed']).default('open') }),
    handler: async (req, res) => {
      const page = await ctx.store.query<ReportDoc>(C.reports, { where: [['status', '==', req.query.status]], orderBy: [['createdAt', 'desc']], limit: req.query.limit, cursor: req.query.cursor });
      const posts = await ctx.store.getMany<IssuePostDoc>(C.posts, [...new Set(page.items.map((r) => r.postId))]);
      const replies = await ctx.store.getMany<IssueReplyDoc>(C.replies, page.items.filter((r) => r.targetType === 'reply').map((r) => r.targetId));
      const postById = new Map(posts.map((p) => [p.id, p]));
      const replyById = new Map(replies.map((r) => [r.id, r]));
      ok(
        res,
        page.items.map((r) => ({
          ...r,
          reporterId: undefined,
          post: postById.has(r.postId) ? publicPost(postById.get(r.postId)!, { canModerate: true }) : null,
          reply: r.targetType === 'reply' && replyById.has(r.targetId) ? { ...publicReply(replyById.get(r.targetId)!), visibility: replyById.get(r.targetId)!.visibility } : null,
        })),
        { nextCursor: page.nextCursor },
      );
    },
  });

  api.add({
    method: 'post',
    path: '/admin/moderation-actions',
    summary: 'Apply a moderation action (remove/restore content, restrict/unrestrict user, dismiss report); every action is logged',
    middleware: [mod],
    body: ActionBody,
    handler: async (req, res) => {
      const me = requireProfile(req);
      const b = req.body;
      const now = ctx.clock.now().toISOString();
      let entry;
      switch (b.action) {
        case 'remove_post':
        case 'restore_post': {
          const p = await ctx.store.get<IssuePostDoc>(C.posts, b.targetId);
          if (!p) throw AppError.notFound('Post');
          await ctx.store.update(C.posts, p.id, { visibility: b.action === 'remove_post' ? 'removed' : 'visible', updatedAt: now });
          if (b.action === 'remove_post') await resolveReports('post', p.id, me.id, 'resolved');
          entry = await log(me.id, b.action, 'post', p.id, b.reason, b.reportId ?? null);
          break;
        }
        case 'remove_reply':
        case 'restore_reply': {
          const r = await ctx.store.get<IssueReplyDoc>(C.replies, b.targetId);
          if (!r) throw AppError.notFound('Reply');
          const removing = b.action === 'remove_reply';
          if ((r.visibility === 'removed') !== removing) {
            await ctx.store.update(C.replies, r.id, { visibility: removing ? 'removed' : 'visible', updatedAt: now });
            const post = await ctx.store.get<IssuePostDoc>(C.posts, r.postId);
            if (post) await ctx.store.update(C.posts, post.id, { 'counts.replies': (post.counts.replies + (removing ? -1 : 1)) });
          }
          if (removing) await resolveReports('reply', r.id, me.id, 'resolved');
          entry = await log(me.id, b.action, 'reply', r.id, b.reason, b.reportId ?? null);
          break;
        }
        case 'restrict_user':
        case 'unrestrict_user': {
          const u = await ctx.store.get<UserDoc>(C.users, b.targetId);
          if (!u) throw AppError.notFound('User');
          if (u.role !== 'user' && me.role !== 'admin') throw AppError.forbidden('Only admins can restrict staff accounts');
          if (u.id === me.id) throw AppError.validation('You cannot restrict yourself');
          const restricting = b.action === 'restrict_user';
          const until = restricting && b.durationDays ? new Date(ctx.clock.now().getTime() + b.durationDays * 86_400_000).toISOString() : null;
          await ctx.store.update(C.users, u.id, { status: restricting ? 'restricted' : 'active', restrictedUntil: until, updatedAt: now });
          if (restricting) await ctx.identity.revokeSessions(u.id).catch(() => undefined);
          await notify(ctx, {
            userId: u.id,
            type: 'account_security',
            params: restricting
              ? { messageTr: 'Hesabınızın topluluk paylaşımları kısıtlandı.', messageEn: 'Your account has been restricted from community posting.', until }
              : { messageTr: 'Hesap kısıtlamanız kaldırıldı.', messageEn: 'Your account restriction was lifted.', until: null },
            link: '/profile',
            dedupeKey: `moderation:${b.action}:${u.id}:${now}`,
          });
          entry = await log(me.id, b.action, 'user', u.id, b.reason, b.reportId ?? null, { until });
          break;
        }
        case 'dismiss_report': {
          const r = await ctx.store.get<ReportDoc>(C.reports, b.targetId);
          if (!r) throw AppError.notFound('Report');
          await ctx.store.update(C.reports, r.id, { status: 'dismissed', resolvedBy: me.id, resolvedAt: now });
          entry = await log(me.id, 'dismiss_report', 'report', r.id, b.reason, r.id);
          break;
        }
      }
      created(res, entry);
    },
  });

  api.add({
    method: 'get',
    path: '/admin/moderation-actions',
    summary: 'Moderation audit log',
    middleware: [mod],
    query: PageQuery,
    handler: async (req, res) => {
      const page = await ctx.store.query<ModerationActionDoc>(C.moderationActions, { orderBy: [['createdAt', 'desc']], limit: req.query.limit, cursor: req.query.cursor });
      ok(res, page.items, { nextCursor: page.nextCursor });
    },
  });

  api.add({
    method: 'get',
    path: '/admin/stats',
    summary: 'Basic system statistics',
    middleware: [mod],
    handler: async (_req, res) => {
      const [users, vehicles, posts, solved, records, openReports, restricted] = await Promise.all([
        ctx.store.count(C.users),
        ctx.store.count(C.vehicles),
        ctx.store.count(C.posts, [['visibility', '==', 'visible']]),
        ctx.store.count(C.posts, [['visibility', '==', 'visible'], ['status', '==', 'solved']]),
        ctx.store.count(C.maintenanceRecords),
        ctx.store.count(C.reports, [['status', '==', 'open']]),
        ctx.store.count(C.users, [['status', '==', 'restricted']]),
      ]);
      ok(res, { users, vehicles, posts, solvedPosts: solved, maintenanceRecords: records, openReports, restrictedUsers: restricted });
    },
  });

  api.add({
    method: 'put',
    path: '/admin/tags/:id',
    summary: 'Rename or (de)activate a symptom tag',
    middleware: [mod],
    params: IdParams,
    body: z.object({ label: z.object({ tr: z.string().min(2).max(40), en: z.string().min(2).max(40) }).optional(), active: z.boolean().optional() }).strict(),
    handler: async (req, res) => {
      const me = requireProfile(req);
      const base = SYMPTOM_TAGS.find((t) => t.id === req.params.id);
      if (!base) throw AppError.notFound('Tag');
      const cur = await ctx.store.get<IssueTagDoc>(C.tags, base.id);
      const doc: IssueTagDoc = {
        category: base.category,
        label: req.body.label ?? cur?.label ?? base.label,
        synonyms: base.synonyms,
        active: req.body.active ?? cur?.active ?? true,
        kind: 'symptom',
      };
      await ctx.store.set(C.tags, base.id, doc);
      await log(me.id, 'update_tag', 'tag', base.id, 'tag updated', null, { label: doc.label, active: doc.active });
      ok(res, { id: base.id, ...doc });
    },
  });

  api.add({
    method: 'patch',
    path: '/admin/users/:id/role',
    summary: 'Change the role of a user (admin only)',
    middleware: [admin],
    params: IdParams,
    body: z.object({ role: z.enum(['user', 'moderator', 'admin']), reason: z.string().trim().min(3).max(300) }).strict(),
    handler: async (req, res) => {
      const me = requireProfile(req);
      const u = await ctx.store.get<UserDoc>(C.users, req.params.id);
      if (!u) throw AppError.notFound('User');
      if (u.id === me.id) throw AppError.validation('You cannot change your own role');
      await ctx.store.update(C.users, u.id, { role: req.body.role, updatedAt: ctx.clock.now().toISOString() });
      await log(me.id, 'set_role', 'user', u.id, req.body.reason, null, { from: u.role, to: req.body.role });
      ok(res, { id: u.id, role: req.body.role });
    },
  });

  api.add({
    method: 'post',
    path: '/admin/jobs/reminders',
    summary: 'Run the maintenance reminder notification job now (admin only)',
    middleware: [admin],
    status: 200,
    handler: async (_req, res) => {
      ok(res, await runReminderJob(ctx));
    },
  });

  return api.router;
}
