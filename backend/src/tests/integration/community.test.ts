import { beforeEach, describe, expect, it } from 'vitest';
import { addVehicle, createHarness, setRole, signUp, type TestHarness } from '../helpers';
import { runReminderJob } from '../../services/reminder-job';

let h: TestHarness;
let aliceVehicle: { id: string };
let bobVehicle: { id: string };

const post = (vehicleId: string, over: Record<string, unknown> = {}) => ({
  vehicleId,
  type: 'issue',
  title: 'Fren yaparken direksiyonda titreşim',
  body: 'Yüksek hızdan fren yapınca direksiyon titriyor, balatalar yeni.',
  symptomCategory: 'brakes',
  tags: ['vibration'],
  conditions: ['braking'],
  ...over,
});

beforeEach(async () => {
  h = createHarness();
  await signUp(h, 'alice');
  await signUp(h, 'bob');
  await signUp(h, 'carol');
  aliceVehicle = await addVehicle(h, 'alice');
  bobVehicle = await addVehicle(h, 'bob', { mileage: 35_000 });
});

describe('posts', () => {
  it('creates a post with a public vehicle snapshot only and masks personal data', async () => {
    const res = await h.as('alice').post('/posts', post(aliceVehicle.id, { body: 'Titreşim var. Bana 0532 123 45 67 numarasından ulaşın, plakam 34 ABC 123.' }));
    expect(res.status).toBe(201);
    const d = res.body.data;
    expect(d.vehicle).toEqual({ make: 'Volkswagen', model: 'Golf', year: 2018, engine: '1.4 TSI', fuelType: 'gasoline', transmission: 'dct' });
    expect(d.body).not.toMatch(/0532|34 ABC 123/);
    expect(res.body.data.maskedPersonalData.sort()).toEqual(['phone', 'plate']);
    const { maskedPersonalData: _m, ...publicFields } = d;
    expect(JSON.stringify(publicFields)).not.toMatch(/plate|34 ABC|example\.test/);
    expect(d.mileage).toBe(28_500);
  });

  it('cannot post with someone else’s vehicle or a foreign photo URL', async () => {
    expect((await h.as('bob').post('/posts', post(aliceVehicle.id))).status).toBe(404);
    const foreign = await h.as('bob').post('/posts', post(bobVehicle.id, { photos: ['http://localhost:8081/uploads/post/alice/x.png'] }));
    expect(foreign.status).toBe(400);
  });

  it('validates tags and fields', async () => {
    const res = await h.as('alice').post('/posts', post(aliceVehicle.id, { tags: ['not_a_tag'], title: 'kısa' }));
    expect(res.status).toBe(400);
  });

  it('requires a verified e-mail and an unrestricted account to post', async () => {
    expect((await h.as('alice', { unverified: true }).post('/posts', post(aliceVehicle.id))).status).toBe(403);
    await h.store.update('users', 'alice', { status: 'restricted', restrictedUntil: null });
    const res = await h.as('alice').post('/posts', post(aliceVehicle.id));
    expect(res.status).toBe(403);
    expect(res.body.error.code).toBe('ACCOUNT_RESTRICTED');
  });

  it('hides mileage when the author disabled it', async () => {
    await h.as('alice').patch('/users/me', { privacy: { showMileageInPosts: false } });
    const created = await h.as('alice').post('/posts', post(aliceVehicle.id));
    expect(created.body.data.mileage).toBe(28_500); // owner sees it
    expect((await h.as('bob').get(`/posts/${created.body.data.id}`)).body.data.mileage).toBeNull();
  });

  it('feed: scopes, filters, search and pagination', async () => {
    await h.as('alice').post('/posts', post(aliceVehicle.id));
    await h.as('bob').post('/posts', post(bobVehicle.id, { title: 'Klima soğutmuyor yazın', body: 'Klima trafikte ılık hava veriyor.', symptomCategory: 'climate', tags: ['weak_ac'], conditions: ['ac_on'] }));
    const clio = await addVehicle(h, 'carol', { make: 'Renault', model: 'Clio' });
    await h.as('carol').post('/posts', post(clio.id, { title: 'Rölantide titreme ve tekleme', body: 'Rölantide motor titriyor.', symptomCategory: 'engine', tags: ['rough_idle'], conditions: ['idle'] }));

    expect((await h.as('alice').get('/posts')).body.data).toHaveLength(3);
    expect((await h.as('alice').get('/posts?scope=my_vehicle')).body.data).toHaveLength(2);
    expect((await h.as('alice').get('/posts?category=climate')).body.data).toHaveLength(1);
    expect((await h.as('alice').get('/posts?tag=rough_idle')).body.data).toHaveLength(1);
    expect((await h.as('alice').get('/posts?make=Renault')).body.data).toHaveLength(1);
    expect((await h.as('alice').get('/posts?scope=mine')).body.data).toHaveLength(1);
    const search = await h.as('alice').get(`/posts?q=${encodeURIComponent('KLİMA soğutmuyor')}`);
    expect(search.body.data).toHaveLength(1);
    expect(search.body.data[0].tags).toEqual(['weak_ac']);
    const p1 = await h.as('alice').get('/posts?limit=2');
    expect(p1.body.data).toHaveLength(2);
    const p2 = await h.as('alice').get(`/posts?limit=2&cursor=${p1.body.meta.nextCursor}`);
    expect(p2.body.data).toHaveLength(1);
  });

  it('only the author can edit, solve or delete', async () => {
    const id = (await h.as('alice').post('/posts', post(aliceVehicle.id))).body.data.id;
    expect((await h.as('bob').patch(`/posts/${id}`, { title: 'Ele geçirilmiş başlık' })).status).toBe(403);
    expect((await h.as('bob').post(`/posts/${id}/solve`, { solution: 'Benim çözümüm budur, kabul edin.' })).status).toBe(403);
    expect((await h.as('bob').delete(`/posts/${id}`)).status).toBe(404);
    expect((await h.as('alice').patch(`/posts/${id}`, { title: 'Fren titreşimi (güncel)' })).body.data.title).toBe('Fren titreşimi (güncel)');
  });
});

describe('replies, reactions, saves, solved', () => {
  it('reply notifies the author once; helpful and save are idempotent; solving notifies savers', async () => {
    const id = (await h.as('alice').post('/posts', post(aliceVehicle.id))).body.data.id;
    await h.as('alice').post('/devices', { token: 'alice-device-token-0123456789', platform: 'android' });

    const reply = await h.as('bob').post(`/posts/${id}/replies`, { body: 'Diskleri ölçtürün, salgı olabilir.' });
    expect(reply.status).toBe(201);
    let notes = await h.as('alice').get('/notifications');
    expect(notes.body.data).toHaveLength(1);
    expect(notes.body.data[0].type).toBe('post_reply');
    expect(notes.body.data[0].params.username).toBe('bob');
    // 09:00 UTC = 12:00 Istanbul → outside default quiet hours → push sent
    expect(h.push.sent).toHaveLength(1);
    expect(h.push.sent[0]!.message.title).toBe('Gönderine yanıt geldi');

    // helpful twice → counted once
    await h.as('carol').post(`/posts/${id}/reactions`, { active: true });
    await h.as('carol').post(`/posts/${id}/reactions`, { active: true });
    expect((await h.as('carol').get(`/posts/${id}`)).body.data.counts.helpful).toBe(1);
    expect((await h.as('carol').get(`/posts/${id}`)).body.data.viewer.helpful).toBe(true);
    expect((await h.as('alice').post(`/posts/${id}/reactions`, { active: true })).status).toBe(400); // own post
    await h.as('alice').post(`/posts/${id}/reactions`, { replyId: reply.body.data.id, active: true });
    expect((await h.store.get<{ stats: { helpfulReceived: number } }>('users', 'bob'))!.stats.helpfulReceived).toBe(1);

    await h.as('carol').post(`/posts/${id}/save`);
    await h.as('carol').post(`/posts/${id}/save`);
    expect((await h.as('carol').get('/posts?scope=saved')).body.data).toHaveLength(1);
    expect((await h.as('carol').get(`/posts/${id}`)).body.data.counts.saves).toBe(1);

    const solved = await h.as('alice').post(`/posts/${id}/solve`, { solution: 'Diskler değişti, titreşim geçti.', acceptedReplyId: reply.body.data.id });
    expect(solved.status).toBe(200);
    expect(solved.body.data.status).toBe('solved');
    const carolNotes = await h.as('carol').get('/notifications');
    expect(carolNotes.body.data.map((n: { type: string }) => n.type)).toEqual(['saved_post_solved']);
    // solving again does not notify again
    await h.as('alice').post(`/posts/${id}/solve`, { solution: 'Diskler değişti, titreşim geçti. Ek bilgi.' });
    expect((await h.as('carol').get('/notifications')).body.data).toHaveLength(1);
    expect((await h.as('alice').get('/posts?status=solved')).body.data).toHaveLength(1);

    // notifications: owner-only read, unread count, read all
    const nid = notes.body.data[0].id;
    expect((await h.as('bob').patch(`/notifications/${nid}/read`)).status).toBe(404);
    expect((await h.as('alice').get('/notifications/unread-count')).body.data.count).toBe(1);
    await h.as('alice').patch(`/notifications/${nid}/read`);
    expect((await h.as('alice').get('/notifications/unread-count')).body.data.count).toBe(0);
    notes = await h.as('alice').get('/notifications?unreadOnly=true');
    expect(notes.body.data).toHaveLength(0);
  });

  it('respects notification preferences and quiet hours', async () => {
    const id = (await h.as('alice').post('/posts', post(aliceVehicle.id))).body.data.id;
    await h.as('alice').post('/devices', { token: 'alice-device-token-0123456789', platform: 'android' });
    await h.as('alice').put('/notifications/preferences', { replies: false });
    await h.as('bob').post(`/posts/${id}/replies`, { body: 'Birinci yanıt' });
    expect((await h.as('alice').get('/notifications')).body.data).toHaveLength(0);

    await h.as('alice').put('/notifications/preferences', { replies: true });
    h.clock.set('2026-06-15T21:30:00.000Z'); // 00:30 in Istanbul → quiet hours 22–08
    await h.as('bob').post(`/posts/${id}/replies`, { body: 'İkinci yanıt' });
    expect((await h.as('alice').get('/notifications')).body.data).toHaveLength(1);
    expect(h.push.sent).toHaveLength(0);
  });

  it('removes invalid device tokens reported by FCM', async () => {
    const id = (await h.as('alice').post('/posts', post(aliceVehicle.id))).body.data.id;
    await h.as('alice').post('/devices', { token: 'stale-token-000000000000000', platform: 'android' });
    h.push.invalid.add('stale-token-000000000000000');
    await h.as('bob').post(`/posts/${id}/replies`, { body: 'Merhaba' });
    expect(await h.store.count('device_tokens')).toBe(0);
  });

  it('reports are unique per user and target', async () => {
    const id = (await h.as('alice').post('/posts', post(aliceVehicle.id))).body.data.id;
    const r1 = await h.as('bob').post(`/posts/${id}/report`, { reason: 'spam' });
    const r2 = await h.as('bob').post(`/posts/${id}/report`, { reason: 'spam' });
    expect(r1.body.data.duplicate).toBe(false);
    expect(r2.body.data.duplicate).toBe(true);
    expect(await h.store.count('reports')).toBe(1);
  });
});

describe('similar issues', () => {
  it('returns explainable matches and never the post itself', async () => {
    const a = (await h.as('alice').post('/posts', post(aliceVehicle.id))).body.data.id;
    await h.as('bob').post('/posts', post(bobVehicle.id, { title: 'Frenlemede direksiyon sallanıyor', body: 'Fren yapınca direksiyonda sarsıntı oluyor.', tags: [] }));
    await h.as('bob').post('/posts', post(bobVehicle.id, { title: 'Klima soğutmuyor', body: 'Klima zayıf, ılık hava.', symptomCategory: 'climate', tags: ['weak_ac'], conditions: ['ac_on'] }));
    const res = await h.as('alice').get(`/posts/${a}/similar`);
    expect(res.status).toBe(200);
    const { results, disclaimer } = res.body.data;
    expect(disclaimer).toBe('similarity_is_not_diagnosis');
    expect(results).toHaveLength(1);
    expect(results[0].post.title).toBe('Frenlemede direksiyon sallanıyor');
    expect(results[0].reasons.map((r: { code: string }) => r.code)).toEqual(expect.arrayContaining(['same_make_model', 'mileage_close', 'shared_symptoms']));
    expect(results[0].details.sharedTags).toContain('vibration');
  });

  it('previews similar issues for a draft', async () => {
    await h.as('bob').post('/posts', post(bobVehicle.id));
    const res = await h.as('alice').post('/posts/similar/preview', { vehicleId: aliceVehicle.id, title: 'Direksiyon titriyor fren yapınca', body: '', tags: [], conditions: [] });
    expect(res.status).toBe(200);
    expect(res.body.data.results.length).toBe(1);
    expect((await h.as('bob').post('/posts/similar/preview', { vehicleId: aliceVehicle.id, title: 'x' })).status).toBe(404);
  });
});

describe('moderation & roles', () => {
  it('blocks regular users from admin APIs', async () => {
    expect((await h.as('bob').get('/admin/reports')).status).toBe(403);
    expect((await h.as('bob').post('/admin/moderation-actions', { action: 'remove_post', targetId: 'x', reason: 'test' })).status).toBe(403);
    expect((await h.as('bob').get('/admin/stats')).status).toBe(403);
  });

  it('moderator removes a reported post, it disappears from feeds, and the action is logged', async () => {
    await setRole(h, 'carol', 'moderator');
    const id = (await h.as('alice').post('/posts', post(aliceVehicle.id))).body.data.id;
    await h.as('bob').post(`/posts/${id}/report`, { reason: 'abuse', details: 'Hakaret içeriyor' });
    const reports = await h.as('carol').get('/admin/reports');
    expect(reports.body.data).toHaveLength(1);
    expect(reports.body.data[0].reporterId).toBeUndefined();
    const act = await h.as('carol').post('/admin/moderation-actions', { action: 'remove_post', targetId: id, reason: 'Topluluk kuralları ihlali' });
    expect(act.status).toBe(201);
    expect((await h.as('bob').get(`/posts/${id}`)).status).toBe(404);
    expect((await h.as('bob').get('/posts')).body.data).toHaveLength(0);
    expect((await h.as('carol').get('/admin/reports')).body.data).toHaveLength(0);
    expect((await h.as('carol').get('/admin/moderation-actions')).body.data[0].action).toBe('remove_post');
  });

  it('moderator restricts a user; only admins can change roles or restrict staff', async () => {
    await setRole(h, 'carol', 'moderator');
    const r = await h.as('carol').post('/admin/moderation-actions', { action: 'restrict_user', targetId: 'bob', reason: 'Spam', durationDays: 7 });
    expect(r.status).toBe(201);
    expect(h.identity.revoked).toContain('bob');
    expect((await h.as('bob').post('/posts', post(bobVehicle.id))).status).toBe(403);
    expect((await h.as('carol').patch('/admin/users/bob/role', { role: 'admin', reason: 'deneme' })).status).toBe(403);
    await setRole(h, 'alice', 'admin');
    expect((await h.as('carol').post('/admin/moderation-actions', { action: 'restrict_user', targetId: 'alice', reason: 'deneme' })).status).toBe(403);
    expect((await h.as('alice').patch('/admin/users/carol/role', { role: 'user', reason: 'Görev değişikliği' })).status).toBe(200);
    expect((await h.as('carol').get('/admin/reports')).status).toBe(403);
  });
});

describe('reminder notification job', () => {
  it('notifies once per status and cycle (no duplicates on repeated runs)', async () => {
    await h.as('alice').post('/maintenance', { vehicleId: aliceVehicle.id, categoryId: 'sys_engine_oil', date: '2026-01-10', mileage: 20_000 });
    await h.as('alice').put(`/vehicles/${aliceVehicle.id}/plans/sys_engine_oil`, { intervalKm: 10_000, intervalMonths: 12 });
    await h.as('alice').post(`/vehicles/${aliceVehicle.id}/mileage`, { mileage: 29_300 }); // upcoming
    const r1 = await runReminderJob(h.ctx);
    const r2 = await runReminderJob(h.ctx);
    expect(r1.outcomes.created).toBe(1);
    expect(r2.outcomes.created).toBe(0);
    expect(r2.outcomes.duplicate).toBe(1);
    h.clock.set('2026-06-16T09:00:00.000Z');
    await h.as('alice').post(`/vehicles/${aliceVehicle.id}/mileage`, { mileage: 31_000 }); // overdue → new state
    const r3 = await runReminderJob(h.ctx);
    expect(r3.outcomes.created).toBe(1);
    const types = (await h.as('alice').get('/notifications')).body.data.map((n: { type: string }) => n.type);
    expect(types).toEqual(['maintenance_overdue', 'maintenance_upcoming']);
  });

  it('sends a stale-mileage reminder once per 30-day period', async () => {
    h.clock.set('2026-08-01T09:00:00.000Z');
    const r1 = await runReminderJob(h.ctx);
    const r2 = await runReminderJob(h.ctx);
    expect(r1.outcomes.created).toBe(2); // alice and bob vehicles
    expect(r2.outcomes.created).toBe(0);
  });
});

describe('account deletion', () => {
  it('deletes private data and own posts, anonymises replies, removes the auth account', async () => {
    const bobPost = (await h.as('bob').post('/posts', post(bobVehicle.id))).body.data.id;
    const alicePost = (await h.as('alice').post('/posts', post(aliceVehicle.id))).body.data.id;
    await h.as('alice').post(`/posts/${bobPost}/replies`, { body: 'Alice yanıtı' });
    await h.as('bob').post(`/posts/${alicePost}/replies`, { body: 'Bob yanıtı' });
    await h.as('alice').post('/maintenance', { vehicleId: aliceVehicle.id, categoryId: 'sys_engine_oil', date: '2026-01-10', mileage: 20_000 });
    await h.as('alice').post(`/posts/${bobPost}/save`);

    expect((await h.as('alice').delete('/users/me', { confirm: 'NOPE' })).status).toBe(400);
    expect((await h.as('alice').delete('/users/me', { confirm: 'DELETE' })).status).toBe(204);

    expect(await h.store.get('users', 'alice')).toBeNull();
    expect(await h.store.count('vehicles', [['ownerId', '==', 'alice']])).toBe(0);
    expect(await h.store.count('maintenance_records', [['ownerId', '==', 'alice']])).toBe(0);
    expect(await h.store.count('saved_posts', [['userId', '==', 'alice']])).toBe(0);
    expect(await h.store.get('issue_posts', alicePost)).toBeNull();
    expect(await h.store.count('issue_replies', [['postId', '==', alicePost]])).toBe(0);
    const replies = (await h.as('bob').get(`/posts/${bobPost}/replies`)).body.data;
    expect(replies[0].author.username).toBe('deleted');
    expect(replies[0].body).toBe('Alice yanıtı');
    expect(h.identity.deleted).toContain('alice');
    expect((await h.as('alice').get('/users/me')).status).toBe(401);
    expect(await h.store.get('usernames', 'alice')).toBeNull();
  });
});
