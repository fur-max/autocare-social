/** Persistent document shapes. Timestamps are ISO-8601 UTC strings. */

export type Role = 'user' | 'moderator' | 'admin';
export type AccountStatus = 'active' | 'restricted';
export type Locale = 'tr' | 'en';

export interface UserDoc {
  firstName: string;
  lastName: string;
  username: string;
  usernameLower: string;
  bio: string | null;
  photoUrl: string | null;
  role: Role;
  status: AccountStatus;
  restrictedUntil: string | null;
  activeVehicleId: string | null;
  locale: Locale;
  timezone: string;
  acceptedTermsVersion: string;
  acceptedPrivacyVersion: string;
  privacy: {
    showVehiclesOnProfile: boolean;
    showMileageInPosts: boolean;
  };
  stats: { posts: number; solved: number; replies: number; helpfulReceived: number };
  createdAt: string;
  updatedAt: string;
}

export type FuelType = 'gasoline' | 'diesel' | 'lpg' | 'hybrid' | 'electric' | 'other';
export type Transmission = 'manual' | 'automatic' | 'dct' | 'cvt' | 'other';

export interface VehicleDoc {
  ownerId: string;
  catalogModelId: string | null;
  make: string;
  model: string;
  makeKey: string;
  modelKey: string;
  year: number;
  trim: string | null;
  engine: string | null;
  fuelType: FuelType;
  transmission: Transmission;
  color: string | null;
  mileage: number;
  mileageUpdatedAt: string;
  photoUrl: string | null;
  /** Private: never exposed outside the owner's own API responses. */
  plate: string | null;
  /** Private. */
  notes: string | null;
  createdAt: string;
  updatedAt: string;
}

export interface CatalogModelDoc {
  make: string;
  makeKey: string;
  model: string;
  modelKey: string;
  yearFrom: number;
  yearTo: number | null;
  engines: string[];
  fuelTypes: FuelType[];
  transmissions: Transmission[];
  bodyType: string;
}

export interface MaintenanceCategoryDoc {
  key: string;
  label: { tr: string; en: string };
  icon: string;
  system: boolean;
  ownerId: string | null;
  /** General guidance shown as a starting point; never presented as a manufacturer value. */
  suggestedIntervalKm: number | null;
  suggestedIntervalMonths: number | null;
  createdAt: string;
}

export type RecordSource = 'manual' | 'demo' | 'import';

export interface MaintenanceRecordDoc {
  ownerId: string;
  vehicleId: string;
  categoryId: string;
  date: string;
  mileage: number;
  serviceName: string | null;
  cost: number | null;
  currency: string;
  notes: string | null;
  documentUrl: string | null;
  nextDueDate: string | null;
  nextDueMileage: number | null;
  source: RecordSource;
  createdAt: string;
  updatedAt: string;
}

export interface MaintenancePlanDoc {
  ownerId: string;
  vehicleId: string;
  categoryId: string;
  intervalKm: number | null;
  intervalMonths: number | null;
  enabled: boolean;
  createdAt: string;
  updatedAt: string;
}

export type MileageSource = 'manual' | 'maintenance' | 'correction' | 'initial' | 'demo';

export interface MileageEntryDoc {
  ownerId: string;
  vehicleId: string;
  mileage: number;
  recordedAt: string;
  source: MileageSource;
}

export type PostType = 'issue' | 'solution' | 'maintenance' | 'question';
export type PostStatus = 'open' | 'solved';
export type Visibility = 'visible' | 'removed';

export interface AuthorSnapshot {
  uid: string;
  username: string;
  displayName: string;
  photoUrl: string | null;
}

/** Only the vehicle fields a user agreed to share publicly. Plate/notes never appear here. */
export interface PublicVehicleSnapshot {
  make: string;
  model: string;
  year: number;
  engine: string | null;
  fuelType: FuelType;
  transmission: Transmission;
}

export interface IssuePostDoc {
  authorId: string;
  author: AuthorSnapshot;
  vehicleId: string;
  vehicle: PublicVehicleSnapshot;
  makeKey: string;
  modelKey: string;
  type: PostType;
  title: string;
  body: string;
  symptomCategory: string;
  tags: string[];
  conditions: string[];
  mileage: number | null;
  /** When false the mileage is used for matching but hidden from other users. */
  mileagePublic: boolean;
  serviceAction: string | null;
  outcome: string | null;
  photos: string[];
  status: PostStatus;
  solution: string | null;
  solvedAt: string | null;
  acceptedReplyId: string | null;
  counts: { replies: number; helpful: number; saves: number };
  searchTokens: string[];
  visibility: Visibility;
  reportCount: number;
  isDemo: boolean;
  createdAt: string;
  updatedAt: string;
  lastActivityAt: string;
}

export interface IssueReplyDoc {
  postId: string;
  authorId: string;
  author: AuthorSnapshot;
  body: string;
  helpfulCount: number;
  visibility: Visibility;
  isDemo: boolean;
  createdAt: string;
  updatedAt: string;
}

export interface IssueTagDoc {
  category: string;
  label: { tr: string; en: string };
  synonyms: string[];
  active: boolean;
  kind: 'symptom' | 'condition';
}

export interface ReactionDoc {
  userId: string;
  targetType: 'post' | 'reply';
  targetId: string;
  postId: string;
  kind: 'helpful';
  createdAt: string;
}

export interface SavedPostDoc {
  userId: string;
  postId: string;
  createdAt: string;
}

export type NotificationType =
  | 'maintenance_upcoming'
  | 'maintenance_due'
  | 'maintenance_overdue'
  | 'mileage_reminder'
  | 'post_reply'
  | 'saved_post_solved'
  | 'account_security';

export interface NotificationDoc {
  userId: string;
  type: NotificationType;
  /** Localised on the client from `type` + `params`. */
  params: Record<string, string | number | null>;
  /** Route the app should open, e.g. /posts/abc. */
  link: string | null;
  dedupeKey: string;
  read: boolean;
  readAt: string | null;
  pushed: boolean;
  createdAt: string;
}

export interface NotificationPreferencesDoc {
  maintenance: boolean;
  mileageReminder: boolean;
  replies: boolean;
  savedPosts: boolean;
  security: boolean;
  pushEnabled: boolean;
  quietHoursStart: number | null;
  quietHoursEnd: number | null;
  updatedAt: string;
}

export type ReportReason = 'spam' | 'abuse' | 'personal_data' | 'dangerous_advice' | 'off_topic' | 'other';

export interface ReportDoc {
  reporterId: string;
  targetType: 'post' | 'reply';
  targetId: string;
  postId: string;
  reason: ReportReason;
  details: string | null;
  status: 'open' | 'resolved' | 'dismissed';
  resolvedBy: string | null;
  resolvedAt: string | null;
  createdAt: string;
}

export type ModerationActionType =
  | 'remove_post'
  | 'restore_post'
  | 'remove_reply'
  | 'restore_reply'
  | 'restrict_user'
  | 'unrestrict_user'
  | 'dismiss_report'
  | 'set_role'
  | 'update_tag';

export interface ModerationActionDoc {
  moderatorId: string;
  action: ModerationActionType;
  targetType: 'post' | 'reply' | 'user' | 'report' | 'tag';
  targetId: string;
  reason: string;
  reportId: string | null;
  metadata: Record<string, unknown>;
  createdAt: string;
}

export interface DeviceTokenDoc {
  userId: string;
  token: string;
  platform: 'android' | 'ios' | 'web';
  locale: Locale;
  createdAt: string;
  updatedAt: string;
}
