import type { IssuePostDoc, IssueReplyDoc, VehicleDoc } from '../types/models';
import type { WithId } from '../store/types';

/** Full vehicle for its owner (includes private plate and notes). */
export function ownerVehicle(v: WithId<VehicleDoc>) {
  return {
    id: v.id,
    catalogModelId: v.catalogModelId,
    make: v.make,
    model: v.model,
    year: v.year,
    trim: v.trim,
    engine: v.engine,
    fuelType: v.fuelType,
    transmission: v.transmission,
    color: v.color,
    mileage: v.mileage,
    mileageUpdatedAt: v.mileageUpdatedAt,
    photoUrl: v.photoUrl,
    plate: v.plate,
    notes: v.notes,
    createdAt: v.createdAt,
    updatedAt: v.updatedAt,
  };
}

/** Vehicle as other users may see it: no plate, notes, mileage or internal ids. */
export function publicVehicle(v: WithId<VehicleDoc>) {
  return { make: v.make, model: v.model, year: v.year, engine: v.engine, fuelType: v.fuelType, transmission: v.transmission, color: v.color, photoUrl: v.photoUrl };
}

export interface ViewerState {
  helpful?: boolean;
  saved?: boolean;
  isOwner?: boolean;
  canModerate?: boolean;
}

export function publicPost(p: WithId<IssuePostDoc>, viewer: ViewerState = {}) {
  return {
    id: p.id,
    author: p.author,
    vehicle: p.vehicle,
    type: p.type,
    title: p.title,
    body: p.body,
    symptomCategory: p.symptomCategory,
    tags: p.tags,
    conditions: p.conditions,
    mileage: p.mileagePublic || viewer.isOwner ? p.mileage : null,
    serviceAction: p.serviceAction,
    outcome: p.outcome,
    photos: p.photos,
    status: p.status,
    solution: p.solution,
    solvedAt: p.solvedAt,
    acceptedReplyId: p.acceptedReplyId,
    counts: p.counts,
    isDemo: p.isDemo,
    ...(viewer.canModerate ? { visibility: p.visibility, reportCount: p.reportCount } : {}),
    createdAt: p.createdAt,
    updatedAt: p.updatedAt,
    lastActivityAt: p.lastActivityAt,
    viewer: {
      helpful: viewer.helpful ?? false,
      saved: viewer.saved ?? false,
      isOwner: viewer.isOwner ?? false,
    },
  };
}

export function publicReply(r: WithId<IssueReplyDoc>, viewer: { helpful?: boolean; uid?: string } = {}) {
  return {
    id: r.id,
    postId: r.postId,
    author: r.author,
    body: r.body,
    helpfulCount: r.helpfulCount,
    isDemo: r.isDemo,
    createdAt: r.createdAt,
    viewer: { helpful: viewer.helpful ?? false, isOwner: viewer.uid === r.authorId },
  };
}
