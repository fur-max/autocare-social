import type { RequestHandler } from 'express';
import multer from 'multer';
import type { AppContext } from '../config/context';
import { requireCommunityWriter, requireProfile } from '../middleware/auth';
import { C } from '../repositories/collections';
import { CONDITION_IDS, ISSUE_CONDITIONS, SYMPTOM_CATEGORIES, SYMPTOM_TAGS, SYMPTOM_TAG_IDS } from '../domain/symptoms';
import { findSimilarWithExpansion, type MatchableIssue, type MatchScope } from '../domain/matching';
import { maskPii } from '../domain/pii';
import { keyOf, normalizeText, searchTokens, stem, tokenize } from '../domain/text';
import type {
  AuthorSnapshot,
  IssuePostDoc,
  IssueReplyDoc,
  IssueTagDoc,
  ReactionDoc,
  ReportDoc,
  SavedPostDoc,
  UserDoc,
  VehicleDoc,
} from '../types/models';
import type { Where, WithId } from '../store/types';
import { inc } from '../store/types';
import { ApiRouter, IdParams, PageQuery } from '../utils/api-router';
import { AppError } from '../utils/errors';
import { newId } from '../utils/ids';
import { z } from '../utils/openapi';
import { created, noContent, ok } from '../utils/response';
import { getOwnedVehicle } from '../services/mileage';
import { notify } from '../services/notifications';
import { publicPost, publicReply } from './serializers';

const PostType = z.enum(['issue', 'solution', 'maintenance', 'question']);
const SymptomCategory = z.enum(SYMPTOM_CATEGORIES.map((c) => c.id) as [string, ...string[]]);
const TagArray = z.array(z.string().max(40)).max(8).refine((a) => a.every((t) => SYMPTOM_TAG_IDS.has(t)), 'Unknown symptom tag');
const ConditionArray = z.array(z.string().max(40)).max(6).refine((a) => a.every((t) => CONDITION_IDS.has(t)), 'Unknown condition');
const TagList = TagArray.default([]);
const ConditionList = ConditionArray.default([]);
const optText = (max: number) => z.string().trim().max(max).nullable().optional().transform((v) => (v === '' ? null : v ?? null));

export const CreatePostBody = z
  .object({
    vehicleId: z.string().min(1).max(128),
    type: PostType,
    title: z.string().trim().min(5).max(120),
    body: z.string().trim().min(10).max(5000),
    symptomCategory: SymptomCategory,
    tags: TagList,
    conditions: ConditionList,
    mileage: z.number().int().min(0).max(2_000_000).nullable().optional(),
    serviceAction: optText(1000),
    outcome: optText(1000),
    photos: z.array(z.string().url().max(1024)).max(4).default([]),
  })
  .strict();

const UpdatePostBody = z
  .object({
    title: z.string().trim().min(5).max(120).optional(),
    body: z.string().trim().min(10).max(5000).optional(),
    symptomCategory: SymptomCategory.optional(),
    tags: TagArray.optional(),
    conditions: ConditionArray.optional(),
    serviceAction: optText(1000),
    outcome: optText(1000),
    photos: z.array(z.string().url().max(1024)).max(4).optional(),
  })
  .strict();

const ListQuery = PageQuery.extend({
  scope: z.enum(['all', 'my_vehicle', 'saved', 'mine']).default('all'),
  status: z.enum(['open', 'solved']).optional(),
  type: PostType.optional(),
  make: z.string().max(40).optional(),
  model: z.string().max(60).optional(),
  category: SymptomCategory.optional(),
  tag: z.string().max(40).optional(),
  q: z.string().trim().max(80).optional(),
  sort: z.enum(['recent', 'activity', 'helpful']).default('recent'),
});

const SimilarPreviewBody = z
  .object({
    vehicleId: z.string().min(1).max(128),
    title: z.string().trim().max(120).default(''),
    body: z.string().trim().max(5000).default(''),
    tags: TagList,
    conditions: ConditionList,
    mileage: z.number().int().min(0).max(2_000_000).nullable().optional(),
    k: z.number().int().min(1).max(10).default(5),
  })
  .strict();

const ReportBody = z
  .object({
    reason: z.enum(['spam', 'abuse', 'personal_data', 'dangerous_advice', 'off_topic', 'other']),
    details: optText(500),
    replyId: z.string().max(128).optional(),
  })
  .strict();

const SORT_FIELD = { recent: 'createdAt', activity: 'lastActivityAt', helpful: 'counts.helpful' } as const;

function authorOf(user: WithId<UserDoc>): AuthorSnapshot {
  return { uid: user.id, username: user.username, displayName: `${user.firstName} ${user.lastName.slice(0, 1)}.`, photoUrl: user.photoUrl };
}

export function toMatchable(p: WithId<IssuePostDoc>): MatchableIssue {
  return {
    id: p.id,
    make: p.vehicle.make,
    model: p.vehicle.model,
    year: p.vehicle.year,
    engine: p.vehicle.engine,
    fuelType: p.vehicle.fuelType,
    mileage: p.mileage,
    tags: p.tags,
    conditions: p.conditions,
    title: p.title,
    body: p.body,
    status: p.status,
  };
}

export function postsRouter(ctx: AppContext, auth: RequestHandler) {
  const api = new ApiRouter('Community', auth);
  const writer = requireCommunityWriter(ctx);
  const upload = multer({ storage: multer.memoryStorage(), limits: { fileSize: ctx.env.MAX_UPLOAD_BYTES, files: 1 } });

  /** Uploaded photo URLs must point to this user's own uploads — no hot-linking of foreign files. */
  function assertOwnPhotos(uid: string, photos: string[]) {
    for (const url of photos) {
      if (!url.includes(`/post/${uid}/`) && !url.includes(`post%2F${uid}%2F`)) {
        throw AppError.validation('Photos must be uploaded through the API', [{ field: 'body.photos', message: 'foreign_url' }]);
      }
    }
  }

  async function getVisiblePost(id: string, viewer?: WithId<UserDoc> | null): Promise<WithId<IssuePostDoc>> {
    const p = await ctx.store.get<IssuePostDoc>(C.posts, id);
    const canModerate = viewer?.role === 'moderator' || viewer?.role === 'admin';
    if (!p || (p.visibility !== 'visible' && !canModerate && p.authorId !== viewer?.id)) throw AppError.notFound('Post');
    return p;
  }

  async function viewerStates(uid: string, posts: Array<WithId<IssuePostDoc>>) {
    const ids = posts.map((p) => p.id);
    const [reactions, saves] = await Promise.all([
      ctx.store.getMany<ReactionDoc>(C.reactions, ids.map((id) => `post_${id}_${uid}`)),
      ctx.store.getMany<SavedPostDoc>(C.savedPosts, ids.map((id) => `${uid}_${id}`)),
    ]);
    const helpful = new Set(reactions.map((r) => r.targetId));
    const saved = new Set(saves.map((s) => s.postId));
    return (p: WithId<IssuePostDoc>) => ({ helpful: helpful.has(p.id), saved: saved.has(p.id), isOwner: p.authorId === uid });
  }

  async function fetchScope(query: MatchableIssue, scope: MatchScope): Promise<MatchableIssue[]> {
    const where: Where[] = [['visibility', '==', 'visible']];
    if (scope !== 'all') where.push(['makeKey', '==', keyOf(query.make)]);
    if (scope === 'make_model') where.push(['modelKey', '==', keyOf(query.model)]);
    const { items } = await ctx.store.query<IssuePostDoc>(C.posts, { where, orderBy: [['createdAt', 'desc']], limit: scope === 'all' ? 400 : 250 });
    return items.filter((p) => p.type !== 'question' || p.tags.length > 0).map(toMatchable);
  }

  async function similarFor(query: MatchableIssue, k: number) {
    const { results, scopesSearched } = await findSimilarWithExpansion(query, (s) => fetchScope(query, s), ctx.matching, k);
    const posts = await ctx.store.getMany<IssuePostDoc>(C.posts, results.map((r) => r.postId));
    const byId = new Map(posts.map((p) => [p.id, p]));
    return {
      results: results
        .filter((r) => byId.has(r.postId))
        .map((r) => {
          const p = byId.get(r.postId)!;
          // Hide exact mileage gaps when the author keeps mileage private.
          const reasons = p.mileagePublic ? r.reasons : r.reasons.map((x) => (x.code === 'mileage_close' ? { ...x, deltaKm: Math.round(x.deltaKm / 5000) * 5000 } : x));
          return { ...r, reasons, post: publicPost(p) };
        }),
      scopesSearched,
      disclaimer: 'similarity_is_not_diagnosis',
    };
  }

  // ---------------- vocabulary ----------------
  api.add({
    method: 'get',
    path: '/tags',
    summary: 'Symptom categories, symptom tags and conditions',
    handler: async (_req, res) => {
      const stored = await ctx.store.query<IssueTagDoc>(C.tags, {});
      const overrides = new Map(stored.items.map((t) => [t.id, t]));
      const tags = SYMPTOM_TAGS.map((t) => {
        const o = overrides.get(t.id);
        return { id: t.id, category: t.category, label: o?.label ?? t.label, active: o?.active ?? true };
      }).filter((t) => t.active);
      ok(res, {
        categories: SYMPTOM_CATEGORIES,
        tags,
        conditions: ISSUE_CONDITIONS.map(({ id, label }) => ({ id, label })),
      });
    },
  });

  // ---------------- posts ----------------
  api.add({
    method: 'get',
    path: '/posts',
    summary: 'Community feed with scope, filters, search and sorting',
    query: ListQuery,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const q = req.query;
      let items: Array<WithId<IssuePostDoc>>;
      let nextCursor: string | null = null;

      if (q.scope === 'saved') {
        const saved = await ctx.store.query<SavedPostDoc>(C.savedPosts, {
          where: [['userId', '==', user.id]],
          orderBy: [['createdAt', 'desc']],
          limit: q.limit,
          cursor: q.cursor,
        });
        nextCursor = saved.nextCursor;
        const posts = await ctx.store.getMany<IssuePostDoc>(C.posts, saved.items.map((s) => s.postId));
        items = posts.filter((p) => p.visibility === 'visible');
      } else {
        const where: Where[] = [];
        if (q.scope === 'mine') where.push(['authorId', '==', user.id]);
        else where.push(['visibility', '==', 'visible']);
        if (q.scope === 'my_vehicle') {
          if (!user.activeVehicleId) return ok(res, [], { nextCursor: null, reason: 'no_active_vehicle' });
          const v = await ctx.store.get<VehicleDoc>(C.vehicles, user.activeVehicleId);
          if (!v) return ok(res, [], { nextCursor: null, reason: 'no_active_vehicle' });
          where.push(['makeKey', '==', v.makeKey], ['modelKey', '==', v.modelKey]);
        } else {
          if (q.make) where.push(['makeKey', '==', keyOf(q.make)]);
          if (q.model) where.push(['modelKey', '==', keyOf(q.model)]);
        }
        if (q.status) where.push(['status', '==', q.status]);
        if (q.type) where.push(['type', '==', q.type]);
        if (q.category) where.push(['symptomCategory', '==', q.category]);
        // Firestore permits one array filter per query: search wins, tag is then filtered in memory.
        const tokens = q.q ? [...new Set(tokenize(q.q).map((t) => stem(t)))].slice(0, 10) : [];
        if (tokens.length > 0) where.push(['searchTokens', 'array-contains-any', tokens]);
        else if (q.tag) where.push(['tags', 'array-contains', q.tag]);
        const page = await ctx.store.query<IssuePostDoc>(C.posts, {
          where,
          orderBy: [[SORT_FIELD[q.sort], 'desc']],
          limit: q.limit,
          cursor: q.cursor,
        });
        nextCursor = page.nextCursor;
        items = page.items;
        if (tokens.length > 0 && q.tag) items = items.filter((p) => p.tags.includes(q.tag!));
        if (tokens.length > 1) {
          // Rank by number of matched search stems (array-contains-any is an OR).
          const score = (p: IssuePostDoc) => tokens.filter((t) => p.searchTokens.includes(t)).length;
          items = [...items].sort((a, b) => score(b) - score(a));
        }
      }
      const state = await viewerStates(user.id, items);
      ok(res, items.map((p) => publicPost(p, state(p))), { nextCursor });
    },
  });

  api.add({
    method: 'post',
    path: '/posts',
    summary: 'Share an issue, solution, maintenance experience or question',
    description:
      'Only make, model, year, engine, fuel and transmission of the chosen vehicle are shared. E-mail addresses, phone numbers, plates and VINs in the text are masked automatically.',
    body: CreatePostBody,
    middleware: [writer],
    handler: async (req, res) => {
      const user = requireProfile(req);
      const b = req.body;
      const vehicle = await getOwnedVehicle(ctx, user.id, b.vehicleId);
      assertOwnPhotos(user.id, b.photos);
      const title = maskPii(b.title);
      const body = maskPii(b.body);
      const serviceAction = b.serviceAction ? maskPii(b.serviceAction) : null;
      const outcome = b.outcome ? maskPii(b.outcome) : null;
      const masked = [...new Set([...title.found, ...body.found, ...(serviceAction?.found ?? []), ...(outcome?.found ?? [])])];
      const now = ctx.clock.now().toISOString();
      const id = newId();
      const doc: IssuePostDoc = {
        authorId: user.id,
        author: authorOf(user),
        vehicleId: vehicle.id,
        vehicle: { make: vehicle.make, model: vehicle.model, year: vehicle.year, engine: vehicle.engine, fuelType: vehicle.fuelType, transmission: vehicle.transmission },
        makeKey: vehicle.makeKey,
        modelKey: vehicle.modelKey,
        type: b.type,
        title: title.text,
        body: body.text,
        symptomCategory: b.symptomCategory,
        tags: [...new Set(b.tags)],
        conditions: [...new Set(b.conditions)],
        mileage: b.mileage === undefined ? vehicle.mileage : b.mileage,
        mileagePublic: user.privacy.showMileageInPosts,
        serviceAction: serviceAction?.text ?? null,
        outcome: outcome?.text ?? null,
        photos: b.photos,
        status: b.type === 'solution' ? 'solved' : 'open',
        solution: b.type === 'solution' ? (outcome?.text ?? null) : null,
        solvedAt: b.type === 'solution' ? now : null,
        acceptedReplyId: null,
        counts: { replies: 0, helpful: 0, saves: 0 },
        searchTokens: searchTokens(title.text, body.text, vehicle.make, vehicle.model, ...b.tags.map((t) => SYMPTOM_TAGS.find((x) => x.id === t)?.label.tr)),
        visibility: 'visible',
        reportCount: 0,
        isDemo: false,
        createdAt: now,
        updatedAt: now,
        lastActivityAt: now,
      };
      await ctx.store.runTransaction(async (tx) => {
        tx.create(C.posts, id, doc);
        tx.update(C.users, user.id, { 'stats.posts': inc(1), ...(doc.status === 'solved' ? { 'stats.solved': inc(1) } : {}) });
      });
      created(res, { ...publicPost({ ...doc, id }, { isOwner: true }), maskedPersonalData: masked });
    },
  });

  api.add({
    method: 'post',
    path: '/posts/photos',
    summary: 'Upload a photo for a post (returns a URL to include in `photos`)',
    multipart: true,
    middleware: [writer, upload.single('file')],
    handler: async (req, res) => {
      const user = requireProfile(req);
      if (!req.file) throw AppError.validation('File is required', [{ field: 'file', message: 'required' }]);
      const stored = await ctx.files.save(user.id, 'post', req.file.buffer, req.file.mimetype);
      created(res, { url: stored.url });
    },
  });

  api.add({
    method: 'post',
    path: '/posts/similar/preview',
    summary: 'Similar issues for a draft before it is published',
    body: SimilarPreviewBody,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const b = req.body;
      const v = await getOwnedVehicle(ctx, user.id, b.vehicleId);
      const query: MatchableIssue = {
        id: '__draft__',
        make: v.make,
        model: v.model,
        year: v.year,
        engine: v.engine,
        fuelType: v.fuelType,
        mileage: b.mileage === undefined ? v.mileage : b.mileage,
        tags: b.tags,
        conditions: b.conditions,
        title: b.title,
        body: b.body,
      };
      ok(res, await similarFor(query, b.k));
    },
  });

  api.add({
    method: 'get',
    path: '/posts/:id',
    summary: 'Post detail with viewer state',
    params: IdParams,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const p = await getVisiblePost(req.params.id, user);
      const state = await viewerStates(user.id, [p]);
      const canModerate = user.role !== 'user';
      ok(res, publicPost(p, { ...state(p), canModerate }));
    },
  });

  api.add({
    method: 'patch',
    path: '/posts/:id',
    summary: 'Edit own post',
    params: IdParams,
    body: UpdatePostBody,
    middleware: [writer],
    handler: async (req, res) => {
      const user = requireProfile(req);
      const p = await getVisiblePost(req.params.id, user);
      if (p.authorId !== user.id) throw AppError.forbidden();
      const b = req.body;
      if (b.photos) assertOwnPhotos(user.id, b.photos);
      const patch: Record<string, unknown> = { updatedAt: ctx.clock.now().toISOString() };
      for (const k of ['title', 'body', 'serviceAction', 'outcome'] as const) {
        const val = b[k];
        if (val !== undefined) patch[k] = val === null ? null : maskPii(val).text;
      }
      for (const k of ['symptomCategory', 'tags', 'conditions', 'photos'] as const) if (b[k] !== undefined) patch[k] = b[k];
      const merged = { ...p, ...patch } as IssuePostDoc;
      patch.searchTokens = searchTokens(merged.title, merged.body, p.vehicle.make, p.vehicle.model, ...merged.tags.map((t) => SYMPTOM_TAGS.find((x) => x.id === t)?.label.tr));
      await ctx.store.update(C.posts, p.id, patch);
      const fresh = (await ctx.store.get<IssuePostDoc>(C.posts, p.id))!;
      ok(res, publicPost(fresh, { isOwner: true }));
    },
  });

  api.add({
    method: 'delete',
    path: '/posts/:id',
    summary: 'Delete own post with its replies (moderators use /admin/moderation-actions)',
    params: IdParams,
    status: 204,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const p = await ctx.store.get<IssuePostDoc>(C.posts, req.params.id);
      if (!p || p.authorId !== user.id) throw AppError.notFound('Post');
      await ctx.store.deleteWhere(C.replies, [['postId', '==', p.id]]);
      await ctx.store.deleteWhere(C.reactions, [['postId', '==', p.id]]);
      await ctx.store.deleteWhere(C.savedPosts, [['postId', '==', p.id]]);
      await ctx.store.delete(C.posts, p.id);
      await ctx.store.update(C.users, user.id, { 'stats.posts': inc(-1), ...(p.status === 'solved' ? { 'stats.solved': inc(-1) } : {}) });
      noContent(res);
    },
  });

  api.add({
    method: 'post',
    path: '/posts/:id/solve',
    summary: 'Mark own post as solved and describe the solution',
    params: IdParams,
    body: z.object({ solution: z.string().trim().min(10).max(2000), acceptedReplyId: z.string().max(128).nullable().optional() }).strict(),
    status: 200,
    middleware: [writer],
    handler: async (req, res) => {
      const user = requireProfile(req);
      const p = await getVisiblePost(req.params.id, user);
      if (p.authorId !== user.id) throw AppError.forbidden('Only the author can mark the post as solved');
      if (req.body.acceptedReplyId) {
        const r = await ctx.store.get<IssueReplyDoc>(C.replies, req.body.acceptedReplyId);
        if (!r || r.postId !== p.id) throw AppError.validation('Reply does not belong to this post');
      }
      const now = ctx.clock.now().toISOString();
      const wasSolved = p.status === 'solved';
      await ctx.store.update(C.posts, p.id, {
        status: 'solved',
        solution: maskPii(req.body.solution).text,
        acceptedReplyId: req.body.acceptedReplyId ?? null,
        solvedAt: now,
        updatedAt: now,
        lastActivityAt: now,
      });
      if (!wasSolved) {
        await ctx.store.update(C.users, user.id, { 'stats.solved': inc(1) });
        // Tell users who saved the post — once per user and post.
        let cursor: string | null = null;
        do {
          const page: { items: Array<WithId<SavedPostDoc>>; nextCursor: string | null } = await ctx.store.query<SavedPostDoc>(C.savedPosts, {
            where: [['postId', '==', p.id]],
            orderBy: [['createdAt', 'asc']],
            limit: 200,
            cursor,
          });
          for (const s of page.items) {
            if (s.userId === user.id) continue;
            await notify(ctx, {
              userId: s.userId,
              type: 'saved_post_solved',
              params: { postId: p.id, postTitle: p.title.slice(0, 80) },
              link: `/community/posts/${p.id}`,
              dedupeKey: `solved:${p.id}`,
            });
          }
          cursor = page.nextCursor;
        } while (cursor);
      }
      const fresh = (await ctx.store.get<IssuePostDoc>(C.posts, p.id))!;
      ok(res, publicPost(fresh, { isOwner: true }));
    },
  });

  api.add({
    method: 'post',
    path: '/posts/:id/reopen',
    summary: 'Reopen own solved post',
    params: IdParams,
    status: 200,
    middleware: [writer],
    handler: async (req, res) => {
      const user = requireProfile(req);
      const p = await getVisiblePost(req.params.id, user);
      if (p.authorId !== user.id) throw AppError.forbidden();
      if (p.status === 'solved') {
        await ctx.store.update(C.posts, p.id, { status: 'open', solvedAt: null, acceptedReplyId: null, updatedAt: ctx.clock.now().toISOString() });
        await ctx.store.update(C.users, user.id, { 'stats.solved': inc(-1) });
      }
      const fresh = (await ctx.store.get<IssuePostDoc>(C.posts, p.id))!;
      ok(res, publicPost(fresh, { isOwner: true }));
    },
  });

  // ---------------- replies ----------------
  api.add({
    method: 'get',
    path: '/posts/:id/replies',
    summary: 'Replies of a post (oldest first)',
    params: IdParams,
    query: PageQuery,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const p = await getVisiblePost(req.params.id, user);
      const page = await ctx.store.query<IssueReplyDoc>(C.replies, {
        where: [
          ['postId', '==', p.id],
          ['visibility', '==', 'visible'],
        ],
        orderBy: [['createdAt', 'asc']],
        limit: req.query.limit,
        cursor: req.query.cursor,
      });
      const reactions = await ctx.store.getMany<ReactionDoc>(C.reactions, page.items.map((r) => `reply_${r.id}_${user.id}`));
      const helpful = new Set(reactions.map((r) => r.targetId));
      ok(res, page.items.map((r) => publicReply(r, { helpful: helpful.has(r.id), uid: user.id })), { nextCursor: page.nextCursor });
    },
  });

  api.add({
    method: 'post',
    path: '/posts/:id/replies',
    summary: 'Reply to a post (notifies the author)',
    params: IdParams,
    body: z.object({ body: z.string().trim().min(2).max(3000) }).strict(),
    middleware: [writer],
    handler: async (req, res) => {
      const user = requireProfile(req);
      const p = await getVisiblePost(req.params.id, user);
      if (p.visibility !== 'visible') throw AppError.notFound('Post');
      const now = ctx.clock.now().toISOString();
      const id = newId();
      const doc: IssueReplyDoc = {
        postId: p.id,
        authorId: user.id,
        author: authorOf(user),
        body: maskPii(req.body.body).text,
        helpfulCount: 0,
        visibility: 'visible',
        isDemo: false,
        createdAt: now,
        updatedAt: now,
      };
      await ctx.store.runTransaction(async (tx) => {
        tx.create(C.replies, id, doc);
        tx.update(C.posts, p.id, { 'counts.replies': inc(1), lastActivityAt: now });
        tx.update(C.users, user.id, { 'stats.replies': inc(1) });
      });
      if (p.authorId !== user.id) {
        await notify(ctx, {
          userId: p.authorId,
          type: 'post_reply',
          params: { postId: p.id, postTitle: p.title.slice(0, 80), username: user.username },
          link: `/community/posts/${p.id}`,
          dedupeKey: `reply:${id}`,
        });
      }
      created(res, publicReply({ ...doc, id }, { uid: user.id }));
    },
  });

  api.add({
    method: 'delete',
    path: '/posts/:id/replies/:replyId',
    summary: 'Delete own reply',
    params: z.object({ id: z.string().min(1).max(128), replyId: z.string().min(1).max(128) }),
    status: 204,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const r = await ctx.store.get<IssueReplyDoc>(C.replies, req.params.replyId);
      if (!r || r.postId !== req.params.id || r.authorId !== user.id) throw AppError.notFound('Reply');
      await ctx.store.delete(C.replies, r.id);
      await ctx.store.deleteWhere(C.reactions, [
        ['targetType', '==', 'reply'],
        ['targetId', '==', r.id],
      ]);
      const post = await ctx.store.get<IssuePostDoc>(C.posts, r.postId);
      if (post) await ctx.store.update(C.posts, post.id, { 'counts.replies': inc(-1), ...(post.acceptedReplyId === r.id ? { acceptedReplyId: null } : {}) });
      await ctx.store.update(C.users, user.id, { 'stats.replies': inc(-1) });
      noContent(res);
    },
  });

  // ---------------- reactions / saves / reports ----------------
  api.add({
    method: 'post',
    path: '/posts/:id/reactions',
    summary: 'Mark a post or one of its replies as helpful (active=false removes it)',
    params: IdParams,
    body: z.object({ replyId: z.string().max(128).optional(), active: z.boolean() }).strict(),
    status: 200,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const p = await getVisiblePost(req.params.id, user);
      const targetType = req.body.replyId ? 'reply' : 'post';
      const targetId = req.body.replyId ?? p.id;
      let target: { authorId: string } = p;
      if (req.body.replyId) {
        const r = await ctx.store.get<IssueReplyDoc>(C.replies, req.body.replyId);
        if (!r || r.postId !== p.id || r.visibility !== 'visible') throw AppError.notFound('Reply');
        target = r;
      }
      if (target.authorId === user.id) throw AppError.validation('You cannot mark your own content as helpful');
      const id = `${targetType}_${targetId}_${user.id}`;
      const counter = targetType === 'post' ? 'counts.helpful' : 'helpfulCount';
      const col = targetType === 'post' ? C.posts : C.replies;
      const result = await ctx.store.runTransaction(async (tx) => {
        const existing = await tx.get<ReactionDoc>(C.reactions, id);
        if (req.body.active && !existing) {
          tx.create(C.reactions, id, { userId: user.id, targetType, targetId, postId: p.id, kind: 'helpful', createdAt: ctx.clock.now().toISOString() } satisfies ReactionDoc);
          tx.update(col, targetId, { [counter]: inc(1) });
          if (target.authorId !== 'deleted') tx.update(C.users, target.authorId, { 'stats.helpfulReceived': inc(1) });
          return 1;
        }
        if (!req.body.active && existing) {
          tx.delete(C.reactions, id);
          tx.update(col, targetId, { [counter]: inc(-1) });
          if (target.authorId !== 'deleted') tx.update(C.users, target.authorId, { 'stats.helpfulReceived': inc(-1) });
          return -1;
        }
        return 0;
      });
      ok(res, { active: req.body.active, changed: result !== 0 });
    },
  });

  api.add({
    method: 'post',
    path: '/posts/:id/save',
    summary: 'Save a post',
    params: IdParams,
    status: 200,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const p = await getVisiblePost(req.params.id, user);
      const id = `${user.id}_${p.id}`;
      await ctx.store.runTransaction(async (tx) => {
        if (await tx.get(C.savedPosts, id)) return;
        tx.create(C.savedPosts, id, { userId: user.id, postId: p.id, createdAt: ctx.clock.now().toISOString() } satisfies SavedPostDoc);
        tx.update(C.posts, p.id, { 'counts.saves': inc(1) });
      });
      ok(res, { saved: true });
    },
  });

  api.add({
    method: 'delete',
    path: '/posts/:id/save',
    summary: 'Remove a post from saved posts',
    params: IdParams,
    status: 200,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const id = `${user.id}_${req.params.id}`;
      await ctx.store.runTransaction(async (tx) => {
        const saved = await tx.get(C.savedPosts, id);
        const post = await tx.get(C.posts, req.params.id);
        if (!saved) return;
        tx.delete(C.savedPosts, id);
        if (post) tx.update(C.posts, req.params.id, { 'counts.saves': inc(-1) });
      });
      ok(res, { saved: false });
    },
  });

  api.add({
    method: 'post',
    path: '/posts/:id/report',
    summary: 'Report a post or reply to moderators (one report per user and target)',
    params: IdParams,
    body: ReportBody,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const p = await getVisiblePost(req.params.id, user);
      const targetType = req.body.replyId ? 'reply' : 'post';
      const targetId = req.body.replyId ?? p.id;
      if (req.body.replyId) {
        const r = await ctx.store.get<IssueReplyDoc>(C.replies, req.body.replyId);
        if (!r || r.postId !== p.id) throw AppError.notFound('Reply');
      }
      const id = `${user.id}_${targetType}_${targetId}`;
      const doc: ReportDoc = {
        reporterId: user.id,
        targetType,
        targetId,
        postId: p.id,
        reason: req.body.reason,
        details: req.body.details ?? null,
        status: 'open',
        resolvedBy: null,
        resolvedAt: null,
        createdAt: ctx.clock.now().toISOString(),
      };
      const isNew = await ctx.store.runTransaction(async (tx) => {
        if (await tx.get(C.reports, id)) return false;
        tx.create(C.reports, id, doc);
        if (targetType === 'post') tx.update(C.posts, p.id, { reportCount: inc(1) });
        return true;
      });
      created(res, { reported: true, duplicate: !isNew });
    },
  });

  api.add({
    method: 'get',
    path: '/posts/:id/similar',
    summary: 'Explainable similar-issue suggestions for a post',
    description:
      'Scores combine make, model, mileage proximity and symptom similarity with configurable weights. The score ranks suggestions only; it is not a diagnosis or a probability that a solution will work.',
    params: IdParams,
    query: z.object({ k: z.coerce.number().int().min(1).max(10).default(5) }),
    handler: async (req, res) => {
      const user = requireProfile(req);
      const p = await getVisiblePost(req.params.id, user);
      ok(res, await similarFor(toMatchable(p), req.query.k));
    },
  });

  return api.router;
}

/** Exposed for tests: the normalised search input used by the feed. */
export const feedSearchTokens = (q: string) => [...new Set(tokenize(normalizeText(q)).map((t) => stem(t)))];
