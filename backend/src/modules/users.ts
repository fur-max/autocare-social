import multer from 'multer';
import type { RequestHandler } from 'express';
import type { AppContext } from '../config/context';
import { requireProfile, uid } from '../middleware/auth';
import { C } from '../repositories/collections';
import type { IssuePostDoc, UserDoc, VehicleDoc } from '../types/models';
import { ApiRouter } from '../utils/api-router';
import { AppError } from '../utils/errors';
import { z } from '../utils/openapi';
import { created, noContent, ok } from '../utils/response';
import { deleteAccount } from '../services/account-deletion';
import { publicPost, publicVehicle } from './serializers';
import type { WithId } from '../store/types';

export const USERNAME_RE = /^[a-z0-9_.]{3,20}$/;

const Username = z
  .string()
  .trim()
  .toLowerCase()
  .regex(USERNAME_RE, 'Username must be 3–20 characters: lowercase letters, digits, "_" or "."')
  .refine((u) => !u.startsWith('.') && !u.endsWith('.'), 'Username cannot start or end with "."');

const Name = z.string().trim().min(1).max(40);

export const CreateProfileBody = z
  .object({
    firstName: Name,
    lastName: Name,
    username: Username,
    acceptTerms: z.literal(true, { errorMap: () => ({ message: 'You must accept the terms of use' }) }),
    acceptPrivacy: z.literal(true, { errorMap: () => ({ message: 'You must acknowledge the privacy notice' }) }),
    locale: z.enum(['tr', 'en']).default('tr'),
    timezone: z.string().max(64).default('Europe/Istanbul'),
  })
  .strict();

export const UpdateProfileBody = z
  .object({
    firstName: Name.optional(),
    lastName: Name.optional(),
    username: Username.optional(),
    bio: z.string().trim().max(280).nullable().optional(),
    locale: z.enum(['tr', 'en']).optional(),
    timezone: z.string().max(64).optional(),
    activeVehicleId: z.string().max(128).nullable().optional(),
    privacy: z
      .object({ showVehiclesOnProfile: z.boolean().optional(), showMileageInPosts: z.boolean().optional() })
      .strict()
      .optional(),
  })
  .strict();

const MeResponse = z.object({
  id: z.string(),
  email: z.string().nullable(),
  emailVerified: z.boolean(),
  firstName: z.string(),
  lastName: z.string(),
  username: z.string(),
  bio: z.string().nullable(),
  photoUrl: z.string().nullable(),
  role: z.enum(['user', 'moderator', 'admin']),
  status: z.enum(['active', 'restricted']),
  activeVehicleId: z.string().nullable(),
  locale: z.enum(['tr', 'en']),
  timezone: z.string(),
  privacy: z.object({ showVehiclesOnProfile: z.boolean(), showMileageInPosts: z.boolean() }),
  stats: z.object({ posts: z.number(), solved: z.number(), replies: z.number(), helpfulReceived: z.number() }),
  createdAt: z.string(),
});

function me(user: WithId<UserDoc>, auth: { email: string | null; emailVerified: boolean }) {
  return {
    id: user.id,
    email: auth.email,
    emailVerified: auth.emailVerified,
    firstName: user.firstName,
    lastName: user.lastName,
    username: user.username,
    bio: user.bio,
    photoUrl: user.photoUrl,
    role: user.role,
    status: user.status,
    restrictedUntil: user.restrictedUntil,
    activeVehicleId: user.activeVehicleId,
    locale: user.locale,
    timezone: user.timezone,
    privacy: user.privacy,
    stats: user.stats,
    createdAt: user.createdAt,
  };
}

export function usersRouter(ctx: AppContext, auth: RequestHandler) {
  const api = new ApiRouter('Users', auth);
  const upload = multer({ storage: multer.memoryStorage(), limits: { fileSize: ctx.env.MAX_UPLOAD_BYTES, files: 1 } });

  api.add({
    method: 'post',
    path: '/users/me',
    summary: 'Create the profile of the signed-in Firebase user',
    description: 'Called once after sign-up. Username uniqueness is enforced transactionally. Passwords are never sent to or stored by this API.',
    body: CreateProfileBody,
    response: MeResponse,
    handler: async (req, res) => {
      const id = uid(req);
      const now = ctx.clock.now().toISOString();
      const b = req.body;
      const doc: UserDoc = {
        firstName: b.firstName,
        lastName: b.lastName,
        username: b.username,
        usernameLower: b.username.toLowerCase(),
        bio: null,
        photoUrl: null,
        role: 'user',
        status: 'active',
        restrictedUntil: null,
        activeVehicleId: null,
        locale: b.locale,
        timezone: b.timezone,
        acceptedTermsVersion: ctx.legal.termsVersion,
        acceptedPrivacyVersion: ctx.legal.privacyVersion,
        privacy: { showVehiclesOnProfile: true, showMileageInPosts: true },
        stats: { posts: 0, solved: 0, replies: 0, helpfulReceived: 0 },
        createdAt: now,
        updatedAt: now,
      };
      await ctx.store.runTransaction(async (tx) => {
        if (await tx.get(C.users, id)) throw AppError.conflict('Profile already exists');
        const taken = await tx.get<{ uid: string }>(C.usernames, doc.usernameLower);
        if (taken) throw new AppError('CONFLICT', 'Username is already taken', [{ field: 'body.username', message: 'taken' }]);
        tx.create(C.usernames, doc.usernameLower, { uid: id, createdAt: now });
        tx.create(C.users, id, doc);
      });
      await ctx.store.set(C.notificationPreferences, id, {
        maintenance: true,
        mileageReminder: true,
        replies: true,
        savedPosts: true,
        security: true,
        pushEnabled: true,
        quietHoursStart: 22,
        quietHoursEnd: 8,
        updatedAt: now,
      });
      created(res, me({ ...doc, id }, req.auth!));
    },
  });

  api.add({
    method: 'get',
    path: '/users/me',
    summary: 'Current user profile and private settings',
    response: MeResponse,
    handler: async (req, res) => {
      ok(res, me(requireProfile(req), req.auth!));
    },
  });

  api.add({
    method: 'get',
    path: '/users/username-available',
    summary: 'Check whether a username is free',
    query: z.object({ username: Username }),
    response: z.object({ available: z.boolean() }),
    handler: async (req, res) => {
      const taken = await ctx.store.get<{ uid: string }>(C.usernames, req.query.username);
      ok(res, { available: !taken || taken.uid === req.auth?.uid });
    },
  });

  api.add({
    method: 'patch',
    path: '/users/me',
    summary: 'Update profile, preferences and privacy options',
    body: UpdateProfileBody,
    response: MeResponse,
    handler: async (req, res) => {
      const user = requireProfile(req);
      const b = req.body;
      const now = ctx.clock.now().toISOString();
      if (b.activeVehicleId) {
        const v = await ctx.store.get<VehicleDoc>(C.vehicles, b.activeVehicleId);
        if (!v || v.ownerId !== user.id) throw AppError.notFound('Vehicle');
      }
      const patch: Record<string, unknown> = { updatedAt: now };
      for (const key of ['firstName', 'lastName', 'bio', 'locale', 'timezone', 'activeVehicleId'] as const) {
        if (b[key] !== undefined) patch[key] = b[key];
      }
      if (b.privacy?.showVehiclesOnProfile !== undefined) patch['privacy.showVehiclesOnProfile'] = b.privacy.showVehiclesOnProfile;
      if (b.privacy?.showMileageInPosts !== undefined) patch['privacy.showMileageInPosts'] = b.privacy.showMileageInPosts;

      if (b.username && b.username !== user.usernameLower) {
        const newName = b.username;
        await ctx.store.runTransaction(async (tx) => {
          const taken = await tx.get<{ uid: string }>(C.usernames, newName);
          if (taken && taken.uid !== user.id) {
            throw new AppError('CONFLICT', 'Username is already taken', [{ field: 'body.username', message: 'taken' }]);
          }
          tx.delete(C.usernames, user.usernameLower);
          tx.set(C.usernames, newName, { uid: user.id, createdAt: now });
          tx.update(C.users, user.id, { ...patch, username: newName, usernameLower: newName });
        });
      } else {
        await ctx.store.update(C.users, user.id, patch);
      }
      const fresh = (await ctx.store.get<UserDoc>(C.users, user.id))!;
      ok(res, me(fresh, req.auth!));
    },
  });

  api.add({
    method: 'post',
    path: '/users/me/photo',
    summary: 'Upload a profile photo (JPEG/PNG/WebP/HEIC, size-limited, type checked by content)',
    multipart: true,
    middleware: [upload.single('file')],
    response: z.object({ photoUrl: z.string() }),
    handler: async (req, res) => {
      const user = requireProfile(req);
      if (!req.file) throw AppError.validation('File is required', [{ field: 'file', message: 'required' }]);
      const stored = await ctx.files.save(user.id, 'avatar', req.file.buffer, req.file.mimetype);
      await ctx.store.update(C.users, user.id, { photoUrl: stored.url, updatedAt: ctx.clock.now().toISOString() });
      ok(res, { photoUrl: stored.url });
    },
  });

  api.add({
    method: 'delete',
    path: '/users/me',
    summary: 'Delete the account and personal data',
    description:
      'Deletes vehicles, maintenance data, mileage history, notifications, device tokens, saved posts, reactions and the user’s own posts; ' +
      'replies on other people’s posts are anonymised; finally the Firebase Auth account is deleted.',
    status: 204,
    body: z.object({ confirm: z.literal('DELETE') }).strict(),
    handler: async (req, res) => {
      await deleteAccount(ctx, uid(req));
      noContent(res);
    },
  });

  api.add({
    method: 'get',
    path: '/users/:id/profile',
    summary: 'Public profile of a community member',
    params: z.object({ id: z.string().min(1).max(128) }),
    handler: async (req, res) => {
      const user = await ctx.store.get<UserDoc>(C.users, req.params.id);
      if (!user) throw AppError.notFound('User');
      const vehicles = user.privacy.showVehiclesOnProfile
        ? (await ctx.store.query<VehicleDoc>(C.vehicles, { where: [['ownerId', '==', user.id]], limit: 10 })).items.map(publicVehicle)
        : [];
      const posts = await ctx.store.query<IssuePostDoc>(C.posts, {
        where: [
          ['authorId', '==', user.id],
          ['visibility', '==', 'visible'],
        ],
        orderBy: [['createdAt', 'desc']],
        limit: 20,
      });
      ok(res, {
        id: user.id,
        username: user.username,
        displayName: `${user.firstName} ${user.lastName.slice(0, 1)}.`,
        photoUrl: user.photoUrl,
        bio: user.bio,
        role: user.role,
        stats: user.stats,
        memberSince: user.createdAt,
        vehicles,
        posts: posts.items.map((p) => publicPost(p)),
      });
    },
  });

  return api.router;
}
