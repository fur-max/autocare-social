import type { AppContext } from '../config/context';
import { C } from '../repositories/collections';
import { DEMO_PASSWORD, DEMO_POSTS, DEMO_USERS, DEMO_VEHICLES } from '../domain/demo-data';
import { SYMPTOM_TAGS } from '../domain/symptoms';
import { keyOf, searchTokens } from '../domain/text';
import type {
  AuthorSnapshot,
  IssuePostDoc,
  IssueReplyDoc,
  MaintenancePlanDoc,
  MaintenanceRecordDoc,
  MileageEntryDoc,
  ReactionDoc,
  SavedPostDoc,
  UserDoc,
  VehicleDoc,
} from '../types/models';
import { DEFAULT_PREFERENCES } from './notifications';
import { ensureReferenceData } from './reference-data';

export interface SeedReport {
  users: number;
  vehicles: number;
  records: number;
  posts: number;
  replies: number;
  authUsersCreated: boolean;
}

/**
 * Writes the synthetic demo dataset with deterministic ids, so running it again simply
 * refreshes the demo documents (dates are re-anchored to "now"). Refuses to run in production.
 */
export async function seedDemoData(ctx: AppContext, opts: { reset?: boolean } = {}): Promise<SeedReport> {
  if (ctx.env.NODE_ENV === 'production') throw new Error('Demo seeding is disabled in production');
  if (opts.reset && ctx.store.clearAll) await ctx.store.clearAll();
  await ensureReferenceData(ctx);

  const now = ctx.clock.now();
  const ago = (days: number) => new Date(now.getTime() - days * 86_400_000).toISOString();
  const dayAgo = (days: number) => `${ago(days).slice(0, 10)}T00:00:00.000Z`;

  let authUsersCreated = false;
  if (ctx.identity.upsertDemoUser && ctx.env.FIREBASE_AUTH_EMULATOR_HOST) {
    for (const u of DEMO_USERS) {
      await ctx.identity.upsertDemoUser({ uid: u.uid, email: u.email, password: DEMO_PASSWORD, displayName: `${u.firstName} ${u.lastName}` });
    }
    authUsersCreated = true;
  }

  const authors = new Map<string, AuthorSnapshot>();
  const stats = new Map<string, UserDoc['stats']>();
  for (const u of DEMO_USERS) {
    authors.set(u.uid, { uid: u.uid, username: u.username, displayName: `${u.firstName} ${u.lastName.slice(0, 1)}.`, photoUrl: null });
    stats.set(u.uid, { posts: 0, solved: 0, replies: 0, helpfulReceived: 0 });
  }

  // ---- vehicles, maintenance, mileage ----
  const vehicleIds = new Map<string, string>();
  const vehicles = new Map<string, VehicleDoc>();
  let recordCount = 0;
  for (const v of DEMO_VEHICLES) {
    const id = `demo_vehicle_${v.key}`;
    vehicleIds.set(v.key, id);
    const doc: VehicleDoc = {
      ownerId: v.ownerUid,
      catalogModelId: `${keyOf(v.make)}_${keyOf(v.model)}`,
      make: v.make,
      model: v.model,
      makeKey: keyOf(v.make),
      modelKey: keyOf(v.model),
      year: v.year,
      trim: v.trim,
      engine: v.engine,
      fuelType: v.fuelType,
      transmission: v.transmission,
      color: v.color,
      mileage: v.mileage,
      mileageUpdatedAt: ago(v.mileageDaysAgo),
      photoUrl: null,
      plate: v.plate,
      notes: null,
      createdAt: ago(420),
      updatedAt: ago(v.mileageDaysAgo),
    };
    vehicles.set(v.key, doc);
    await ctx.store.set(C.vehicles, id, doc);
    await ctx.store.deleteWhere(C.maintenanceRecords, [['vehicleId', '==', id]]);
    await ctx.store.deleteWhere(C.mileageHistory, [['vehicleId', '==', id]]);
    await ctx.store.deleteWhere(C.maintenancePlans, [['vehicleId', '==', id]]);
    for (const [i, [days, km]] of v.mileageHistory.entries()) {
      await ctx.store.set(C.mileageHistory, `${id}_m${i}`, { ownerId: v.ownerUid, vehicleId: id, mileage: km, recordedAt: ago(days), source: 'demo' } satisfies MileageEntryDoc);
    }
    for (const [i, r] of v.records.entries()) {
      const rec: MaintenanceRecordDoc = {
        ownerId: v.ownerUid,
        vehicleId: id,
        categoryId: `sys_${r.category}`,
        date: dayAgo(r.daysAgo),
        mileage: r.mileage,
        serviceName: r.service,
        cost: r.cost,
        currency: 'TRY',
        notes: r.notes ?? null,
        documentUrl: null,
        nextDueDate: null,
        nextDueMileage: null,
        source: 'demo',
        createdAt: ago(r.daysAgo),
        updatedAt: ago(r.daysAgo),
      };
      await ctx.store.set(C.maintenanceRecords, `${id}_r${i}`, rec);
      recordCount++;
    }
    for (const p of v.plans) {
      await ctx.store.set(C.maintenancePlans, `${id}_sys_${p.category}`, {
        ownerId: v.ownerUid,
        vehicleId: id,
        categoryId: `sys_${p.category}`,
        intervalKm: p.intervalKm,
        intervalMonths: p.intervalMonths,
        enabled: true,
        createdAt: ago(400),
        updatedAt: ago(400),
      } satisfies MaintenancePlanDoc);
    }
  }

  // ---- posts, replies, reactions, saves ----
  let replyCount = 0;
  for (const p of DEMO_POSTS) {
    const id = `demo_post_${p.key}`;
    const v = vehicles.get(p.vehicleKey)!;
    const solved = p.type === 'solution' || !!p.solution;
    const lastReply = p.replies.length ? Math.min(...p.replies.map((r) => r.daysAgo)) : p.daysAgo;
    const helpful = p.helpfulFrom ?? [];
    const savers = p.savedBy ?? [];
    const doc: IssuePostDoc = {
      authorId: p.authorUid,
      author: authors.get(p.authorUid)!,
      vehicleId: vehicleIds.get(p.vehicleKey)!,
      vehicle: { make: v.make, model: v.model, year: v.year, engine: v.engine, fuelType: v.fuelType, transmission: v.transmission },
      makeKey: v.makeKey,
      modelKey: v.modelKey,
      type: p.type,
      title: p.title,
      body: p.body,
      symptomCategory: p.category,
      tags: p.tags,
      conditions: p.conditions,
      mileage: p.mileage,
      mileagePublic: true,
      serviceAction: p.serviceAction ?? null,
      outcome: p.outcome ?? null,
      photos: [],
      status: solved ? 'solved' : 'open',
      solution: p.solution ?? (p.type === 'solution' ? p.outcome ?? null : null),
      solvedAt: solved ? ago(Math.max(lastReply - 1, 0)) : null,
      acceptedReplyId: null,
      counts: { replies: p.replies.length, helpful: helpful.length, saves: savers.length },
      searchTokens: searchTokens(p.title, p.body, v.make, v.model, ...p.tags.map((t) => SYMPTOM_TAGS.find((x) => x.id === t)?.label.tr)),
      visibility: 'visible',
      reportCount: 0,
      isDemo: true,
      createdAt: ago(p.daysAgo),
      updatedAt: ago(p.daysAgo),
      lastActivityAt: ago(lastReply),
    };
    await ctx.store.set(C.posts, id, doc);
    const st = stats.get(p.authorUid)!;
    st.posts++;
    if (solved) st.solved++;
    st.helpfulReceived += helpful.length;
    for (const uid of helpful) {
      await ctx.store.set(C.reactions, `post_${id}_${uid}`, { userId: uid, targetType: 'post', targetId: id, postId: id, kind: 'helpful', createdAt: ago(p.daysAgo - 1) } satisfies ReactionDoc);
    }
    for (const uid of savers) {
      await ctx.store.set(C.savedPosts, `${uid}_${id}`, { userId: uid, postId: id, createdAt: ago(p.daysAgo - 1) } satisfies SavedPostDoc);
    }
    for (const [i, r] of p.replies.entries()) {
      const rid = `${id}_reply${i}`;
      const rh = r.helpfulFrom ?? [];
      await ctx.store.set(C.replies, rid, {
        postId: id,
        authorId: r.authorUid,
        author: authors.get(r.authorUid)!,
        body: r.body,
        helpfulCount: rh.length,
        visibility: 'visible',
        isDemo: true,
        createdAt: ago(r.daysAgo),
        updatedAt: ago(r.daysAgo),
      } satisfies IssueReplyDoc);
      for (const uid of rh) {
        await ctx.store.set(C.reactions, `reply_${rid}_${uid}`, { userId: uid, targetType: 'reply', targetId: rid, postId: id, kind: 'helpful', createdAt: ago(r.daysAgo) } satisfies ReactionDoc);
      }
      const rs = stats.get(r.authorUid)!;
      rs.replies++;
      rs.helpfulReceived += rh.length;
      replyCount++;
    }
  }

  // ---- users (written last so stats are complete) ----
  for (const u of DEMO_USERS) {
    const firstVehicle = DEMO_VEHICLES.find((v) => v.ownerUid === u.uid);
    const doc: UserDoc = {
      firstName: u.firstName,
      lastName: u.lastName,
      username: u.username,
      usernameLower: u.username.toLowerCase(),
      bio: u.bio,
      photoUrl: null,
      role: u.role,
      status: 'active',
      restrictedUntil: null,
      activeVehicleId: firstVehicle ? vehicleIds.get(firstVehicle.key)! : null,
      locale: 'tr',
      timezone: 'Europe/Istanbul',
      acceptedTermsVersion: ctx.legal.termsVersion,
      acceptedPrivacyVersion: ctx.legal.privacyVersion,
      privacy: { showVehiclesOnProfile: true, showMileageInPosts: true },
      stats: stats.get(u.uid)!,
      createdAt: ago(430),
      updatedAt: ago(1),
    };
    await ctx.store.set(C.users, u.uid, doc);
    await ctx.store.set(C.usernames, doc.usernameLower, { uid: u.uid, createdAt: doc.createdAt });
    await ctx.store.set(C.notificationPreferences, u.uid, { ...DEFAULT_PREFERENCES, updatedAt: doc.createdAt });
  }

  return { users: DEMO_USERS.length, vehicles: DEMO_VEHICLES.length, records: recordCount, posts: DEMO_POSTS.length, replies: replyCount, authUsersCreated };
}
