import { FieldPath, FieldValue, type Firestore, type Query } from 'firebase-admin/firestore';
import { AppError } from '../utils/errors';
import {
  DeleteField,
  Increment,
  decodeCursor,
  encodeCursor,
  getPath,
  type DocumentStore,
  type Page,
  type QuerySpec,
  type Transaction,
  type UpdateData,
  type Where,
  type WithId,
} from './types';

function toFirestore(data: Record<string, unknown>): Record<string, unknown> {
  const out: Record<string, unknown> = {};
  for (const [k, v] of Object.entries(data)) {
    if (v === undefined) continue;
    if (v instanceof Increment) out[k] = FieldValue.increment(v.by);
    else if (v instanceof DeleteField) out[k] = FieldValue.delete();
    else out[k] = v;
  }
  return out;
}

function isGrpcCode(e: unknown, code: number): boolean {
  return typeof e === 'object' && e !== null && (e as { code?: unknown }).code === code;
}

/** Cloud Firestore (or Firestore emulator) implementation. */
export class FirestoreStore implements DocumentStore {
  readonly kind = 'firestore' as const;
  constructor(private readonly db: Firestore) {}

  private applyWhere(q: Query, where: Where[]): Query {
    for (const [field, op, value] of where) {
      q = field === '__id__' ? q.where(FieldPath.documentId(), op, value) : q.where(field, op, value);
    }
    return q;
  }

  async get<T>(collection: string, id: string): Promise<WithId<T> | null> {
    const snap = await this.db.collection(collection).doc(id).get();
    return snap.exists ? ({ ...(snap.data() as T), id: snap.id } as WithId<T>) : null;
  }

  async getMany<T>(collection: string, ids: string[]): Promise<Array<WithId<T>>> {
    if (ids.length === 0) return [];
    const refs = ids.map((id) => this.db.collection(collection).doc(id));
    const snaps = await this.db.getAll(...refs);
    return snaps.filter((s) => s.exists).map((s) => ({ ...(s.data() as T), id: s.id }) as WithId<T>);
  }

  async create(collection: string, id: string, data: object): Promise<void> {
    try {
      await this.db.collection(collection).doc(id).create(toFirestore(data as Record<string, unknown>));
    } catch (e) {
      if (isGrpcCode(e, 6)) throw AppError.conflict('Document already exists');
      throw e;
    }
  }

  async set(collection: string, id: string, data: object): Promise<void> {
    await this.db.collection(collection).doc(id).set(toFirestore(data as Record<string, unknown>));
  }

  async update(collection: string, id: string, data: UpdateData): Promise<void> {
    try {
      await this.db.collection(collection).doc(id).update(toFirestore(data));
    } catch (e) {
      if (isGrpcCode(e, 5)) throw AppError.notFound();
      throw e;
    }
  }

  async delete(collection: string, id: string): Promise<void> {
    await this.db.collection(collection).doc(id).delete();
  }

  async query<T>(collection: string, spec: QuerySpec = {}): Promise<Page<WithId<T>>> {
    let q: Query = this.applyWhere(this.db.collection(collection), spec.where ?? []);
    const order = spec.orderBy ?? [];
    for (const [field, dir] of order) q = q.orderBy(field, dir);
    if (order.length > 0) q = q.orderBy(FieldPath.documentId(), order[0]![1]);
    if (spec.cursor) {
      const cur = decodeCursor(spec.cursor);
      if (cur) q = order.length > 0 ? q.startAfter(...cur.v, cur.id) : q.orderBy(FieldPath.documentId()).startAfter(cur.id);
    }
    const limit = spec.limit;
    if (limit) q = q.limit(limit + 1);
    const snap = await q.get();
    const docs = snap.docs;
    const page = limit ? docs.slice(0, limit) : docs;
    const items = page.map((d) => ({ ...(d.data() as T), id: d.id }) as WithId<T>);
    const last = page[page.length - 1];
    const nextCursor =
      limit && docs.length > limit && last
        ? encodeCursor(order.map(([f]) => getPath(last.data(), f)), last.id)
        : null;
    return { items, nextCursor };
  }

  async count(collection: string, where: Where[] = []): Promise<number> {
    const q = this.applyWhere(this.db.collection(collection), where);
    const snap = await q.count().get();
    return snap.data().count;
  }

  async deleteWhere(collection: string, where: Where[]): Promise<number> {
    let removed = 0;
    // Batches of ≤ 400 to stay below the 500-writes-per-batch limit.
    for (;;) {
      const snap = await this.applyWhere(this.db.collection(collection), where).limit(400).get();
      if (snap.empty) return removed;
      const batch = this.db.batch();
      for (const d of snap.docs) batch.delete(d.ref);
      await batch.commit();
      removed += snap.size;
    }
  }

  async runTransaction<R>(fn: (tx: Transaction) => Promise<R>): Promise<R> {
    return this.db.runTransaction(async (t) => {
      const tx: Transaction = {
        get: async <T>(c: string, id: string) => {
          const snap = await t.get(this.db.collection(c).doc(id));
          return snap.exists ? ({ ...(snap.data() as T), id: snap.id } as WithId<T>) : null;
        },
        create: (c, id, data) => {
          t.create(this.db.collection(c).doc(id), toFirestore(data as Record<string, unknown>));
        },
        set: (c, id, data) => {
          t.set(this.db.collection(c).doc(id), toFirestore(data as Record<string, unknown>));
        },
        update: (c, id, data) => {
          t.update(this.db.collection(c).doc(id), toFirestore(data));
        },
        delete: (c, id) => {
          t.delete(this.db.collection(c).doc(id));
        },
      };
      return fn(tx);
    });
  }

  async clearAll(): Promise<void> {
    if (process.env.NODE_ENV === 'production') throw new Error('clearAll is disabled in production');
    for (const col of await this.db.listCollections()) await this.db.recursiveDelete(col);
  }
}
