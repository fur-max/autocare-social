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

type Doc = Record<string, unknown>;

function clone<T>(v: T): T {
  return structuredClone(v);
}

function compare(a: unknown, b: unknown): number {
  if (a === b) return 0;
  if (a === undefined || a === null) return -1;
  if (b === undefined || b === null) return 1;
  if (typeof a === 'number' && typeof b === 'number') return a - b;
  if (typeof a === 'boolean' && typeof b === 'boolean') return Number(a) - Number(b);
  return String(a) < String(b) ? -1 : 1;
}

function matches(doc: Doc, [field, op, value]: Where): boolean {
  const v = field === '__id__' ? doc.__id__ : getPath(doc, field);
  switch (op) {
    case '==':
      return v === value;
    case '!=':
      return v !== undefined && v !== value;
    case '<':
      return v !== undefined && compare(v, value) < 0;
    case '<=':
      return v !== undefined && compare(v, value) <= 0;
    case '>':
      return v !== undefined && compare(v, value) > 0;
    case '>=':
      return v !== undefined && compare(v, value) >= 0;
    case 'array-contains':
      return Array.isArray(v) && v.includes(value);
    case 'array-contains-any':
      return Array.isArray(v) && Array.isArray(value) && value.some((x) => v.includes(x));
    case 'in':
      return Array.isArray(value) && value.includes(v);
  }
}

function applyUpdate(target: Doc, data: UpdateData): Doc {
  const out = clone(target);
  for (const [path, value] of Object.entries(data)) {
    const keys = path.split('.');
    let cur: Doc = out;
    for (let i = 0; i < keys.length - 1; i++) {
      const k = keys[i]!;
      if (typeof cur[k] !== 'object' || cur[k] === null) cur[k] = {};
      cur = cur[k] as Doc;
    }
    const last = keys[keys.length - 1]!;
    if (value instanceof DeleteField) delete cur[last];
    else if (value instanceof Increment) cur[last] = (typeof cur[last] === 'number' ? (cur[last] as number) : 0) + value.by;
    else cur[last] = clone(value);
  }
  return out;
}

function stripSentinels(data: object): Doc {
  const out: Doc = {};
  for (const [k, v] of Object.entries(data)) {
    if (v instanceof DeleteField || v === undefined) continue;
    out[k] = v instanceof Increment ? v.by : clone(v);
  }
  return out;
}

/** In-process implementation with Firestore-compatible query semantics (tests & offline demo). */
export class MemoryStore implements DocumentStore {
  readonly kind = 'memory' as const;
  private readonly collections = new Map<string, Map<string, Doc>>();
  private lock: Promise<unknown> = Promise.resolve();

  private col(name: string): Map<string, Doc> {
    let c = this.collections.get(name);
    if (!c) {
      c = new Map();
      this.collections.set(name, c);
    }
    return c;
  }

  async get<T>(collection: string, id: string): Promise<WithId<T> | null> {
    const d = this.col(collection).get(id);
    return d ? ({ ...clone(d), id } as WithId<T>) : null;
  }

  async getMany<T>(collection: string, ids: string[]): Promise<Array<WithId<T>>> {
    const out: Array<WithId<T>> = [];
    for (const id of ids) {
      const d = await this.get<T>(collection, id);
      if (d) out.push(d);
    }
    return out;
  }

  async create(collection: string, id: string, data: object): Promise<void> {
    if (this.col(collection).has(id)) throw AppError.conflict('Document already exists');
    this.col(collection).set(id, stripSentinels(data));
  }

  async set(collection: string, id: string, data: object): Promise<void> {
    this.col(collection).set(id, stripSentinels(data));
  }

  async update(collection: string, id: string, data: UpdateData): Promise<void> {
    const cur = this.col(collection).get(id);
    if (!cur) throw AppError.notFound();
    this.col(collection).set(id, applyUpdate(cur, data));
  }

  async delete(collection: string, id: string): Promise<void> {
    this.col(collection).delete(id);
  }

  async query<T>(collection: string, spec: QuerySpec = {}): Promise<Page<WithId<T>>> {
    let docs = [...this.col(collection).entries()].map(([id, d]) => ({ ...d, __id__: id }) as Doc);
    for (const w of spec.where ?? []) docs = docs.filter((d) => matches(d, w));
    const order = spec.orderBy ?? [];
    for (const [field] of order) docs = docs.filter((d) => getPath(d, field) !== undefined);
    docs.sort((a, b) => {
      for (const [field, dir] of order) {
        const c = compare(getPath(a, field), getPath(b, field));
        if (c !== 0) return dir === 'asc' ? c : -c;
      }
      const dir = order[0]?.[1] ?? 'asc';
      const c = compare(a.__id__, b.__id__);
      return dir === 'asc' ? c : -c;
    });
    if (spec.cursor) {
      const cur = decodeCursor(spec.cursor);
      if (cur) {
        const idx = docs.findIndex((d) => {
          for (let i = 0; i < order.length; i++) {
            const [field, dir] = order[i]!;
            const c = compare(getPath(d, field), cur.v[i]);
            if (c !== 0) return dir === 'asc' ? c > 0 : c < 0;
          }
          const dir = order[0]?.[1] ?? 'asc';
          const c = compare(d.__id__, cur.id);
          return dir === 'asc' ? c > 0 : c < 0;
        });
        docs = idx === -1 ? [] : docs.slice(idx);
      }
    }
    const limit = spec.limit ?? docs.length;
    const page = docs.slice(0, limit);
    const hasMore = docs.length > limit;
    const items = page.map((d) => {
      const { __id__, ...rest } = d;
      return { ...clone(rest), id: __id__ as string } as WithId<T>;
    });
    const lastDoc = page[page.length - 1];
    const nextCursor =
      hasMore && lastDoc ? encodeCursor(order.map(([f]) => getPath(lastDoc, f)), lastDoc.__id__ as string) : null;
    return { items, nextCursor };
  }

  async count(collection: string, where: Where[] = []): Promise<number> {
    return (await this.query(collection, { where })).items.length;
  }

  async deleteWhere(collection: string, where: Where[]): Promise<number> {
    const { items } = await this.query<Doc>(collection, { where });
    for (const d of items) this.col(collection).delete(d.id);
    return items.length;
  }

  async runTransaction<R>(fn: (tx: Transaction) => Promise<R>): Promise<R> {
    const run = async (): Promise<R> => {
      const writes: Array<() => void> = [];
      const tx: Transaction = {
        get: (c, id) => this.get(c, id),
        create: (c, id, data) =>
          writes.push(() => {
            if (this.col(c).has(id)) throw AppError.conflict('Document already exists');
            this.col(c).set(id, stripSentinels(data));
          }),
        set: (c, id, data) => writes.push(() => this.col(c).set(id, stripSentinels(data))),
        update: (c, id, data) =>
          writes.push(() => {
            const cur = this.col(c).get(id);
            if (!cur) throw AppError.notFound();
            this.col(c).set(id, applyUpdate(cur, data));
          }),
        delete: (c, id) => writes.push(() => this.col(c).delete(id)),
      };
      const result = await fn(tx);
      // Validate all writes against a snapshot so a failing write leaves no partial state.
      const snapshot = new Map([...this.collections].map(([k, v]) => [k, new Map(v)]));
      try {
        for (const w of writes) w();
      } catch (e) {
        this.collections.clear();
        for (const [k, v] of snapshot) this.collections.set(k, v);
        throw e;
      }
      return result;
    };
    const next = this.lock.then(run, run);
    this.lock = next.catch(() => undefined);
    return next;
  }

  async clearAll(): Promise<void> {
    if (process.env.NODE_ENV === 'production') throw new Error('clearAll is disabled in production');
    this.collections.clear();
  }
}
