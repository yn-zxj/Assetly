import test from 'node:test';
import assert from 'node:assert/strict';

import {
  evaluateDailyDigest,
  evaluateDueReminders,
  formatDigestMessage,
  getLocalDateTime,
  handleRequest,
  runScheduledCheck,
  sendWechatMessage,
} from '../src/index.js';

function createMemoryKV() {
  const store = new Map();
  let putCount = 0;
  return {
    store,
    get putCount() {
      return putCount;
    },
    async get(key) {
      return store.has(key) ? store.get(key) : null;
    },
    async put(key, value) {
      putCount++;
      store.set(key, String(value));
    },
  };
}

test('getLocalDateTime converts UTC timestamp to Asia/Shanghai accurately', () => {
  // 2026-12-14T00:30:00Z == 2026-12-14 08:30 Asia/Shanghai (Monday = 1)
  const dt = getLocalDateTime(
    new Date('2026-12-14T00:30:00Z'),
    'Asia/Shanghai',
    480,
  );
  assert.equal(dt.date, '2026-12-14');
  assert.equal(dt.clock, '08:30');
  assert.equal(dt.weekday, 1);
});

test('evaluateDueReminders skips slots already taken today', () => {
  const stored = {
    timezone: 'Asia/Shanghai',
    timezone_offset_minutes: 480,
    plans: [
      {
        id: 'm1',
        name: '布洛芬',
        frequency_type: 'daily',
        slots: ['08:00', '20:00'],
      },
      {
        id: 'm2',
        name: '维生素C',
        frequency_type: 'daily',
        slots: ['08:00'],
      },
    ],
    handled_today: [
      { medicine_id: 'm1', date: '2026-12-14', slot: '08:00', status: 'taken' },
    ],
  };

  const due = evaluateDueReminders(stored, new Date('2026-12-14T00:00:15Z'));
  assert.equal(due.length, 1);
  assert.equal(due[0].plan.id, 'm2');
  assert.equal(due[0].slot, '08:00');
});

test('handleRequest enforces SYNC_SECRET and persists schedule to KV', async () => {
  const kv = createMemoryKV();
  const env = { ASSETLY_KV: kv, SYNC_SECRET: 'top-secret' };

  const unauth = await handleRequest(
    new Request('https://worker.test/api/health'),
    env,
  );
  assert.equal(unauth.status, 401);

  const syncRes = await handleRequest(
    new Request('https://worker.test/api/sync', {
      method: 'PUT',
      headers: {
        Authorization: 'Bearer top-secret',
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        today: '2026-12-14',
        timezone: 'Asia/Shanghai',
        timezone_offset_minutes: 480,
        plans: [{ id: 'm1', name: '测试药', frequency_type: 'daily', slots: ['08:00'] }],
        handled_today: [],
        channel: { provider: 'wecom', webhook_url: 'https://example.test/hook' },
      }),
    }),
    env,
  );
  assert.equal(syncRes.status, 200);
  const syncBody = await syncRes.json();
  assert.equal(syncBody.plans_count, 1);

  const healthRes = await handleRequest(
    new Request('https://worker.test/api/health', {
      headers: { Authorization: 'Bearer top-secret' },
    }),
    env,
  );
  assert.equal(healthRes.status, 200);
  const healthBody = await healthRes.json();
  assert.equal(healthBody.plans_count, 1);
  assert.equal(healthBody.provider, 'wecom');
});

test('runScheduledCheck deduplicates within the 2-minute window', async () => {
  const kv = createMemoryKV();
  await kv.put(
    'schedule:default',
    JSON.stringify({
      timezone: 'Asia/Shanghai',
      timezone_offset_minutes: 480,
      plans: [{ id: 'm1', name: '钙片', frequency_type: 'daily', slots: ['08:00'] }],
      handled_today: [],
      channel: { provider: 'custom_webhook', webhook_url: 'https://hook.test/send' },
    }),
  );

  const originalFetch = globalThis.fetch;
  let callCount = 0;
  globalThis.fetch = async () => {
    callCount++;
    return new Response('{"ok":true}', { status: 200 });
  };
  try {
    const env = { ASSETLY_KV: kv, SYNC_SECRET: 's' };
    const first = await runScheduledCheck(env, new Date('2026-12-14T00:00:05Z'));
    assert.equal(first.sent, 1);
    assert.equal(callCount, 1);

    // 1 minute later (still within 2-minute window) must NOT resend!
    const second = await runScheduledCheck(env, new Date('2026-12-14T00:01:05Z'));
    assert.equal(second.sent, 0);
    assert.equal(second.skipped, 1);
    assert.equal(callCount, 1);
  } finally {
    globalThis.fetch = originalFetch;
  }
});

test('sendWechatMessage wecom_app caches access_token and refreshes on 42001', async () => {
  const kv = createMemoryKV();
  const requests = [];
  let tokenCounter = 0;

  const mockFetch = async (url, options) => {
    requests.push({ url, options });
    if (url.includes('/cgi-bin/gettoken')) {
      tokenCounter++;
      return new Response(
        JSON.stringify({
          errcode: 0,
          access_token: `tok-${tokenCounter}`,
          expires_in: 7200,
        }),
        { status: 200 },
      );
    }
    if (url.includes('/cgi-bin/message/send')) {
      if (url.includes('access_token=tok-1') && requests.filter((r) => r.url.includes('message/send')).length === 2) {
        return new Response(
          JSON.stringify({ errcode: 42001, errmsg: 'access_token expired' }),
          { status: 200 },
        );
      }
      return new Response(JSON.stringify({ errcode: 0, errmsg: 'ok' }), {
        status: 200,
      });
    }
    throw new Error(`Unexpected URL: ${url}`);
  };

  const channel = {
    provider: 'wecom_app',
    corp_id: 'ww-test',
    agent_id: '1000002',
    secret: 'my-secret',
    to_user: '@all',
    api_base: 'https://proxy.example.com/',
  };

  // First call fetches tok-1 and caches it in KV.
  const p1 = await sendWechatMessage(
    channel,
    { title: '💊 用药提醒', content: '**药品名称**：钙片', slot: '08:00', medicine: null },
    mockFetch,
    kv,
  );
  assert.equal(p1, '企业微信自建应用');
  assert.equal(tokenCounter, 1);
  assert.equal(kv.store.get('wecom_token:ww-test:1000002'), 'tok-1');

  // Verify personal-WeChat-safe text payload (no markdown asterisks).
  const firstSendBody = JSON.parse(requests[1].options.body);
  assert.equal(firstSendBody.msgtype, 'text');
  assert.equal(firstSendBody.agentid, 1000002);
  assert.ok(!firstSendBody.text.content.includes('**'));

  // Second call reuses cached tok-1 -> gets 42001 -> auto-refreshes tok-2 -> succeeds!
  const p2 = await sendWechatMessage(
    channel,
    { title: '💊 用药提醒', content: '测试', slot: '20:00', medicine: null },
    mockFetch,
    kv,
  );
  assert.equal(p2, '企业微信自建应用');
  assert.equal(tokenCounter, 2);
  assert.equal(kv.store.get('wecom_token:ww-test:1000002'), 'tok-2');
});

test('sendWechatMessage wecom_app surfaces clear Chinese hint for errcode 60020', async () => {
  const mockFetch = async () =>
    new Response(
      JSON.stringify({ errcode: 60020, errmsg: 'not allow to access from your ip' }),
      { status: 200 },
    );

  await assert.rejects(
    () =>
      sendWechatMessage(
        {
          provider: 'wecom_app',
          corp_id: 'ww-test',
          agent_id: '1000002',
          secret: 'sec',
        },
        { title: '测试', content: '内容', slot: '', medicine: null },
        mockFetch,
      ),
    /60020/,
  );
});

test('evaluateDailyDigest triggers on milestone days and skips non-milestone days', () => {
  const stored = {
    timezone: 'Asia/Shanghai',
    timezone_offset_minutes: 480,
    plans: [],
    handled_today: [],
    alerts: {
      digest_time: '09:00',
      low_stock_threshold: 5,
      notify_medicine_expiry: true,
      notify_medicine_low_stock: true,
      notify_item_shelf_life: true,
      notify_item_warranty: true,
      medicines: [
        {
          id: 'm1',
          name: '布洛芬',
          expiry_date: '2026-12-23', // 7 days from 2026-12-16 -> milestone!
          remaining_quantity: 3,
          unit: '粒',
          is_taking: true,
          daily_doses: 1,
        },
        {
          id: 'm2',
          name: '维生素C',
          expiry_date: '2027-01-10', // 25 days left -> NOT a milestone
          remaining_quantity: 30,
          unit: '片',
          is_taking: false,
          daily_doses: 0,
        },
      ],
      items: [
        {
          id: 'i1',
          name: '防晒霜',
          shelf_life_expiry: '2026-12-16', // 0 days (today) -> milestone!
          warranty_expiry: '',
          location: '卫生间',
        },
        {
          id: 'i2',
          name: 'MacBook Pro',
          shelf_life_expiry: '',
          warranty_expiry: '2027-01-15', // 30 days -> milestone!
        },
      ],
    },
  };

  // At 08:55 CST (00:55Z) -> not digest_time yet
  assert.equal(
    evaluateDailyDigest(stored, new Date('2026-12-16T00:55:00Z')),
    null,
  );

  // At 09:00 CST (01:00Z) -> matches all 4 categories!
  const digest = evaluateDailyDigest(stored, new Date('2026-12-16T01:00:10Z'));
  assert.ok(digest);
  assert.equal(digest.medicineExpiry.length, 1);
  assert.equal(digest.medicineLowStock.length, 1);
  assert.equal(digest.itemShelfLife.length, 1);
  assert.equal(digest.itemWarranty.length, 1);

  const msg = formatDigestMessage(digest);
  assert.ok(msg.title.includes('2026-12-16'));
  assert.ok(msg.content.includes('布洛芬'));
  assert.ok(msg.content.includes('防晒霜'));
  assert.ok(msg.content.includes('MacBook Pro'));
  assert.ok(!msg.content.includes('维生素C'));
});

test('runScheduledCheck sends daily digest once and deduplicates unchanged low stock', async () => {
  const kv = createMemoryKV();
  await kv.put(
    'schedule:default',
    JSON.stringify({
      timezone: 'Asia/Shanghai',
      timezone_offset_minutes: 480,
      plans: [],
      handled_today: [],
      alerts: {
        digest_time: '09:00',
        low_stock_threshold: 5,
        notify_medicine_expiry: false,
        notify_medicine_low_stock: true,
        notify_item_shelf_life: false,
        notify_item_warranty: false,
        medicines: [
          {
            id: 'm-low',
            name: '降压药',
            expiry_date: '',
            remaining_quantity: 4,
            unit: '片',
            is_taking: true,
            daily_doses: 1,
          },
        ],
        items: [],
      },
      channel: { provider: 'custom_webhook', webhook_url: 'https://hook.test/digest' },
    }),
  );

  const originalFetch = globalThis.fetch;
  let calls = 0;
  globalThis.fetch = async () => {
    calls++;
    return new Response('{"ok":true}', { status: 200 });
  };
  try {
    const env = { ASSETLY_KV: kv, SYNC_SECRET: 's' };

    // Day 1 at 09:00 CST -> sends digest once
    const r1 = await runScheduledCheck(env, new Date('2026-12-16T01:00:05Z'));
    assert.equal(r1.digestSent, 1);
    assert.equal(calls, 1);

    // Day 1 at 09:01 CST -> deduplicated by sent_digest:2026-12-16
    const r2 = await runScheduledCheck(env, new Date('2026-12-16T01:01:05Z'));
    assert.equal(r2.digestSent, 0);
    assert.equal(calls, 1);

    // Day 2 at 09:00 CST with SAME stock (4) -> deduplicated by sent_stock:m-low:4 (no daily spam!)
    const r3 = await runScheduledCheck(env, new Date('2026-12-17T01:00:05Z'));
    assert.equal(r3.digestSent, 0);
    assert.equal(calls, 1);
  } finally {
    globalThis.fetch = originalFetch;
  }
});

test('runScheduledCheck throttles meta:last_cron_at KV writes to every 30 minutes', async () => {
  const kv = createMemoryKV();
  const env = { ASSETLY_KV: kv, SYNC_SECRET: 's' };

  await runScheduledCheck(env, new Date('2026-12-15T00:00:00Z'));
  assert.equal(kv.putCount, 1);
  assert.equal(kv.store.get('meta:last_cron_at'), '2026-12-15T00:00:00.000Z');

  // 1 minute and 29 minutes later should NOT write to KV again.
  await runScheduledCheck(env, new Date('2026-12-15T00:01:00Z'));
  await runScheduledCheck(env, new Date('2026-12-15T00:29:59Z'));
  assert.equal(kv.putCount, 1);

  // At 30 minutes elapsed, heartbeat writes once again.
  await runScheduledCheck(env, new Date('2026-12-15T00:30:00Z'));
  assert.equal(kv.putCount, 2);
  assert.equal(kv.store.get('meta:last_cron_at'), '2026-12-15T00:30:00.000Z');
});
