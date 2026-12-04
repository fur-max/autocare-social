import type { AppContext } from '../config/context';
import { C } from '../repositories/collections';
import type { IssueReplyDoc, UserDoc } from '../types/models';

export const DELETED_AUTHOR = { uid: 'deleted', username: 'deleted', displayName: 'Deleted user', photoUrl: null };

/**
 * Account deletion (right to erasure). Order matters: private data first, then community
 * content, then the profile and finally the Firebase Auth account so that a partial failure
 * can be retried by calling the endpoint again with the same token.
 *
 * - Private data (vehicles, maintenance, mileage, plans, notifications, preferences,
 *   device tokens, saved posts, reactions, custom categories, uploaded files): deleted.
 * - Own posts: deleted together with all replies under them.
 * - Replies on other people's posts: text kept for thread continuity, author anonymised.
 * - Moderation history keeps only the opaque uid for accountability.
 */
export async function deleteAccount(ctx: AppContext, uid: string): Promise<void> {
  const { store } = ctx;
  const user = await store.get<UserDoc>(C.users, uid);

  for (const col of [C.vehicles] as const) await store.deleteWhere(col, [['ownerId', '==', uid]]);
  for (const col of [C.maintenanceRecords, C.maintenancePlans, C.mileageHistory, C.maintenanceCategories] as const) {
    await store.deleteWhere(col, [['ownerId', '==', uid]]);
  }
  await store.deleteWhere(C.notifications, [['userId', '==', uid]]);
  await store.deleteWhere(C.deviceTokens, [['userId', '==', uid]]);
  await store.deleteWhere(C.savedPosts, [['userId', '==', uid]]);
  await store.deleteWhere(C.reactions, [['userId', '==', uid]]);
  await store.delete(C.notificationPreferences, uid);

  // Own posts and every reply/reaction/save that hangs off them.
  for (;;) {
    const page = await store.query<{ id: string }>(C.posts, { where: [['authorId', '==', uid]], limit: 100 });
    if (page.items.length === 0) break;
    for (const p of page.items) {
      await store.deleteWhere(C.replies, [['postId', '==', p.id]]);
      await store.deleteWhere(C.reactions, [['postId', '==', p.id]]);
      await store.deleteWhere(C.savedPosts, [['postId', '==', p.id]]);
      await store.delete(C.posts, p.id);
    }
  }

  // Replies on others' posts: anonymise.
  // Updated replies stop matching the query, so re-querying from the start terminates.
  for (;;) {
    const page = await store.query<IssueReplyDoc>(C.replies, { where: [['authorId', '==', uid]], limit: 200 });
    if (page.items.length === 0) break;
    for (const r of page.items) {
      await store.update(C.replies, r.id, { authorId: DELETED_AUTHOR.uid, author: DELETED_AUTHOR });
    }
  }

  await ctx.files.removeAllForOwner(uid);
  if (user) await store.delete(C.usernames, user.usernameLower);
  await store.delete(C.users, uid);
  await ctx.identity.deleteUser(uid);
  ctx.logger.info({ event: 'account_deleted', uid }, 'account deleted');
}
