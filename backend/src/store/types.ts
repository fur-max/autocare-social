/**
 * Minimal document-store abstraction over Cloud Firestore.
 *
 * Repositories depend on this interface, not on the Firestore SDK, so the same business
 * code runs against Cloud Firestore / the Firestore emulator in development & production
 * and against an in-process implementation in fast automated tests.
 *
 * Conventions: timestamps are stored as ISO-8601 UTC strings (lexicographic order equals
 * chronological order, identical behaviour in both implementations); nested fields are
 * addressed with dotted paths in `update`.
 */

export type WhereOp = '==' | '!=' | '<' | '<=' | '>' | '>=' | 'array-contains' | 'array-contains-any' | 'in';
export type Where = [field: string, op: WhereOp, value: unknown];
export type OrderBy = [field: string, direction: 'asc' | 'desc'];

export interface QuerySpec {
  where?: Where[];
  orderBy?: OrderBy[];
  limit?: number;
  /** Opaque cursor returned by a previous page. */
  cursor?: string | null;
}

export interface Page<T> {
  items: T[];
  nextCursor: string | null;
}

export type WithId<T> = T & { id: string };

/** Atomic numeric increment sentinel usable in `update`. */
export class Increment {
  constructor(readonly by: number) {}
}
export const inc = (by: number) => new Increment(by);

/** Field removal sentinel usable in `update`. */
export class DeleteField {
  static readonly instance = new DeleteField();
}
export const deleteField = () => DeleteField.instance;

export type UpdateData = Record<string, unknown>;

export interface Transaction {
  get<T>(collection: string, id: string): Promise<WithId<T> | null>;
  create(collection: string, id: string, data: object): void;
  set(collection: string, id: string, data: object): void;
  update(collection: string, id: string, data: UpdateData): void;
  delete(collection: string, id: string): void;
}

export interface DocumentStore {
  readonly kind: 'firestore' | 'memory';
  get<T>(collection: string, id: string): Promise<WithId<T> | null>;
  getMany<T>(collection: string, ids: string[]): Promise<Array<WithId<T>>>;
  /** Fails with CONFLICT if the document already exists. */
  create(collection: string, id: string, data: object): Promise<void>;
  set(collection: string, id: string, data: object): Promise<void>;
  /** Fails with NOT_FOUND if the document does not exist. */
  update(collection: string, id: string, data: UpdateData): Promise<void>;
  delete(collection: string, id: string): Promise<void>;
  query<T>(collection: string, spec?: QuerySpec): Promise<Page<WithId<T>>>;
  count(collection: string, where?: Where[]): Promise<number>;
  /** Deletes every document matching `where`; returns the number removed. */
  deleteWhere(collection: string, where: Where[]): Promise<number>;
  runTransaction<R>(fn: (tx: Transaction) => Promise<R>): Promise<R>;
  /** Removes everything — test/seed helper, refuses to run in production. */
  clearAll?(): Promise<void>;
}

export function encodeCursor(values: unknown[], id: string): string {
  return Buffer.from(JSON.stringify({ v: values, id }), 'utf8').toString('base64url');
}

export function decodeCursor(cursor: string): { v: unknown[]; id: string } | null {
  try {
    const parsed = JSON.parse(Buffer.from(cursor, 'base64url').toString('utf8')) as { v: unknown[]; id: string };
    if (!Array.isArray(parsed.v) || typeof parsed.id !== 'string') return null;
    return parsed;
  } catch {
    return null;
  }
}

export function getPath(obj: unknown, path: string): unknown {
  let cur: unknown = obj;
  for (const key of path.split('.')) {
    if (cur === null || typeof cur !== 'object') return undefined;
    cur = (cur as Record<string, unknown>)[key];
  }
  return cur;
}
