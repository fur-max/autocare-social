import type { AppContext } from '../config/context';
import { C } from '../repositories/collections';
import { VEHICLE_CATALOG } from '../domain/catalog';
import { SYMPTOM_TAGS, ISSUE_CONDITIONS } from '../domain/symptoms';
import type { IssueTagDoc } from '../types/models';

/** Idempotently writes reference data (vehicle catalogue, symptom vocabulary). */
export async function ensureReferenceData(ctx: AppContext): Promise<void> {
  const existing = await ctx.store.count(C.vehicleCatalog);
  if (existing < VEHICLE_CATALOG.length) {
    for (const { id, ...doc } of VEHICLE_CATALOG) await ctx.store.set(C.vehicleCatalog, id, doc);
  }
  const tagCount = await ctx.store.count(C.tags);
  if (tagCount === 0) {
    for (const t of SYMPTOM_TAGS) {
      await ctx.store.set(C.tags, t.id, { category: t.category, label: t.label, synonyms: t.synonyms, active: true, kind: 'symptom' } satisfies IssueTagDoc);
    }
    for (const c of ISSUE_CONDITIONS) {
      await ctx.store.set(C.tags, `cond_${c.id}`, { category: 'condition', label: c.label, synonyms: c.synonyms, active: true, kind: 'condition' } satisfies IssueTagDoc);
    }
  }
}
