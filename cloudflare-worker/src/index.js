/**
 * Assetly Medication Reminder Cloud Scheduler (Cloudflare Workers)
 *
 * - App syncs active medication schedules + today's check-in records via PUT /api/sync
 * - Cron Trigger (* * * * *) checks due slots every minute in the user's timezone
 * - Already taken/skipped slots are automatically skipped (no duplicate disturbance)
 * - Supports WeCom Bot, PushPlus, ServerChan / ServerChan³, WxPusher, and Custom Webhook
 *
 * Required Cloudflare bindings / secrets:
 * - KV Namespace binding: ASSETLY_KV
 * - Secret / Env var:     SYNC_SECRET
 *
 * Optional Worker-side channel secrets (used when App selects "worker_env"):
 * - WECOM_WEBHOOK
 * - WECOM_CORP_ID, WECOM_AGENT_ID, WECOM_CORP_SECRET (+ optional WECOM_TO_USER, WECOM_API_BASE)
 * - PUSHPLUS_TOKEN
 * - SERVERCHAN_KEY
 * - WXPUSHER_APP_TOKEN & WXPUSHER_UID
 * - CUSTOM_WEBHOOK_URL
 */

const SCHEDULE_KEY = 'schedule:default';
const LAST_CRON_KEY = 'meta:last_cron_at';
// Throttle cron heartbeat writes so a 1-minute cron (1,440 ticks/day) stays well
// below Cloudflare KV's 1,000 writes/day free-tier limit (max 48 writes/day).
const LAST_CRON_WRITE_INTERVAL_MS = 30 * 60 * 1000; // 30 minutes
const SENT_TTL_SECONDS = 36 * 60 * 60; // 36 hours
const STOCK_DEDUP_TTL_SECONDS = 7 * 24 * 60 * 60; // 7 days
const ALERT_MILESTONE_DAYS = new Set([30, 14, 7, 3, 1, 0, -1]);

export default {
  async fetch(request, env, ctx) {
    return handleRequest(request, env, ctx);
  },

  async scheduled(event, env, ctx) {
    const now = new Date(event?.scheduledTime || Date.now());
    ctx.waitUntil(runScheduledCheck(env, now));
  },
};

export async function handleRequest(request, env) {
  const url = new URL(request.url);
  if (request.method === 'OPTIONS') {
    return new Response(null, { status: 204, headers: corsHeaders() });
  }

  const secret = (env?.SYNC_SECRET || '').trim();
  if (!secret) {
    return jsonResponse(
      { ok: false, error: 'Worker 尚未配置 SYNC_SECRET 环境变量' },
      500,
    );
  }

  if (!isAuthorized(request, secret)) {
    return jsonResponse({ ok: false, error: '未授权：SYNC_SECRET 不匹配' }, 401);
  }

  if (!env?.ASSETLY_KV) {
    return jsonResponse(
      { ok: false, error: 'Worker 尚未绑定 ASSETLY_KV 命名空间' },
      500,
    );
  }

  try {
    if (url.pathname === '/api/health' && request.method === 'GET') {
      const stored = await readJsonKV(env.ASSETLY_KV, SCHEDULE_KEY);
      const lastCronAt = await env.ASSETLY_KV.get(LAST_CRON_KEY);
      return jsonResponse({
        ok: true,
        plans_count: Array.isArray(stored?.plans) ? stored.plans.length : 0,
        alerts_medicines_count: Array.isArray(stored?.alerts?.medicines)
          ? stored.alerts.medicines.length
          : 0,
        alerts_items_count: Array.isArray(stored?.alerts?.items)
          ? stored.alerts.items.length
          : 0,
        digest_time: stored?.alerts?.digest_time || '09:00',
        last_synced_at: stored?.synced_at || null,
        last_cron_at: lastCronAt || null,
        provider: stored?.channel?.provider || 'worker_env',
      });
    }

    if (url.pathname === '/api/sync' && request.method === 'PUT') {
      const payload = await request.json();
      if (!payload || !Array.isArray(payload.plans)) {
        return jsonResponse({ ok: false, error: '无效的同步数据结构' }, 400);
      }
      const rawAlerts =
        payload.alerts && typeof payload.alerts === 'object' ? payload.alerts : null;
      const normalizedAlerts = rawAlerts
        ? {
            digest_time: normalizeSlot(rawAlerts.digest_time) || '09:00',
            low_stock_threshold: Math.max(
              1,
              Number(rawAlerts.low_stock_threshold) || 5,
            ),
            notify_medication: rawAlerts.notify_medication !== false,
            notify_medicine_expiry: rawAlerts.notify_medicine_expiry !== false,
            notify_medicine_low_stock: rawAlerts.notify_medicine_low_stock !== false,
            notify_item_shelf_life: rawAlerts.notify_item_shelf_life !== false,
            notify_item_warranty: rawAlerts.notify_item_warranty !== false,
            medicines: Array.isArray(rawAlerts.medicines)
              ? rawAlerts.medicines.slice(0, 200)
              : [],
            items: Array.isArray(rawAlerts.items)
              ? rawAlerts.items.slice(0, 300)
              : [],
          }
        : null;
      const normalized = {
        version: payload.version || 2,
        today: String(payload.today || ''),
        synced_at: String(payload.synced_at || new Date().toISOString()),
        timezone: String(payload.timezone || ''),
        timezone_offset_minutes: Number.isFinite(payload.timezone_offset_minutes)
          ? Number(payload.timezone_offset_minutes)
          : 480,
        plans: payload.plans.slice(0, 100),
        handled_today: Array.isArray(payload.handled_today)
          ? payload.handled_today.slice(0, 300)
          : [],
        alerts: normalizedAlerts,
        channel:
          payload.channel && typeof payload.channel === 'object'
            ? payload.channel
            : { provider: 'worker_env' },
      };
      await env.ASSETLY_KV.put(SCHEDULE_KEY, JSON.stringify(normalized));
      const lastCronAt = await env.ASSETLY_KV.get(LAST_CRON_KEY);
      return jsonResponse({
        ok: true,
        plans_count: normalized.plans.length,
        handled_today_count: normalized.handled_today.length,
        alerts_medicines_count: normalizedAlerts?.medicines?.length || 0,
        alerts_items_count: normalizedAlerts?.items?.length || 0,
        last_cron_at: lastCronAt || null,
      });
    }

    if (url.pathname === '/api/test' && request.method === 'POST') {
      const body = await request.json().catch(() => ({}));
      const stored = await readJsonKV(env.ASSETLY_KV, SCHEDULE_KEY);
      const channel = resolveChannel(body?.channel || stored?.channel, env);
      const title = String(body?.title || '物语用药提醒测试');
      const content = String(
        body?.content ||
          '这是一条来自物语 Assetly Cloudflare Worker 的测试消息，说明微信推送通道正常。',
      );
      const providerName = await sendWechatMessage(
        channel,
        {
          title,
          content,
          slot: '',
          medicine: null,
        },
        fetch,
        env.ASSETLY_KV,
      );
      return jsonResponse({ ok: true, provider: providerName });
    }

    return jsonResponse({ ok: false, error: 'Not Found' }, 404);
  } catch (error) {
    return jsonResponse(
      { ok: false, error: error instanceof Error ? error.message : String(error) },
      500,
    );
  }
}

export async function runScheduledCheck(env, now = new Date()) {
  if (!env?.ASSETLY_KV) return { sent: 0, skipped: 0, digestSent: 0 };

  await maybeRecordCronHeartbeat(env.ASSETLY_KV, now);
  const stored = await readJsonKV(env.ASSETLY_KV, SCHEDULE_KEY);
  if (!stored) {
    return { sent: 0, skipped: 0, digestSent: 0 };
  }

  const due = evaluateDueReminders(stored, now, { windowMinutes: 2 });
  const digest = evaluateDailyDigest(stored, now, { windowMinutes: 2 });
  if (due.length === 0 && !digest) {
    return { sent: 0, skipped: 0, digestSent: 0 };
  }

  let channel = null;
  const getChannel = () => {
    if (!channel) channel = resolveChannel(stored.channel, env);
    return channel;
  };

  let sent = 0;
  let skipped = 0;
  let digestSent = 0;

  for (const item of due) {
    const dedupKey = `sent:${item.date}:${item.plan.id}:${item.slot}`;
    const alreadySent = await env.ASSETLY_KV.get(dedupKey);
    if (alreadySent) {
      skipped++;
      continue;
    }

    const title = `💊 用药提醒 · ${item.plan.name}（${item.slot}）`;
    const lines = [
      `**药品名称**：${item.plan.name}`,
      `**计划时间**：${item.date} ${item.slot}`,
    ];
    if (item.plan.dosage_instructions) {
      lines.push(`**用法用量**：${item.plan.dosage_instructions}`);
    }
    if (item.plan.remaining_quantity !== undefined) {
      const qty = formatQty(item.plan.remaining_quantity);
      const unit = item.plan.unit || '';
      lines.push(`**当前库存**：${qty} ${unit}`.trim());
    }
    lines.push('\n服用后记得打开「物语」打卡，打卡后本时段将不再提醒。');

    await sendWechatMessage(
      getChannel(),
      {
        title,
        content: lines.join('\n'),
        slot: item.slot,
        medicine: item.plan,
      },
      fetch,
      env.ASSETLY_KV,
    );
    await env.ASSETLY_KV.put(dedupKey, now.toISOString(), {
      expirationTtl: SENT_TTL_SECONDS,
    });
    sent++;
  }

  if (digest) {
    const digestDedupKey = `sent_digest:${digest.date}`;
    const alreadySentDigest = await env.ASSETLY_KV.get(digestDedupKey);
    if (alreadySentDigest) {
      skipped++;
    } else {
      // Filter low-stock medicines so the exact same stock level is only notified
      // once every 7 days unless stock drops further.
      const freshLowStock = [];
      for (const med of digest.medicineLowStock) {
        const stockKey = `sent_stock:${med.id}:${formatQty(med.remainingQuantity)}`;
        const seenStock = await env.ASSETLY_KV.get(stockKey);
        if (!seenStock) {
          freshLowStock.push({ ...med, stockKey });
        }
      }

      const filteredDigest = {
        ...digest,
        medicineLowStock: freshLowStock,
      };
      const totalItems =
        filteredDigest.medicineExpiry.length +
        filteredDigest.medicineLowStock.length +
        filteredDigest.itemShelfLife.length +
        filteredDigest.itemWarranty.length;

      if (totalItems > 0) {
        const { title, content } = formatDigestMessage(filteredDigest);
        await sendWechatMessage(
          getChannel(),
          {
            title,
            content,
            slot: digest.digestTime,
            medicine: null,
          },
          fetch,
          env.ASSETLY_KV,
        );
        await env.ASSETLY_KV.put(digestDedupKey, now.toISOString(), {
          expirationTtl: SENT_TTL_SECONDS,
        });
        for (const med of freshLowStock) {
          await env.ASSETLY_KV.put(med.stockKey, now.toISOString(), {
            expirationTtl: STOCK_DEDUP_TTL_SECONDS,
          });
        }
        digestSent++;
      }
    }
  }

  return { sent, skipped, digestSent };
}

/**
 * Pure schedule evaluator: returns all `(plan, date, slot)` due within the last
 * `windowMinutes` minutes that have not already been marked taken/skipped today.
 */
export function evaluateDueReminders(stored, now = new Date(), { windowMinutes = 2 } = {}) {
  if (stored?.alerts?.notify_medication === false) return [];
  const plans = Array.isArray(stored?.plans) ? stored.plans : [];
  const handledSet = new Set(
    (Array.isArray(stored?.handled_today) ? stored.handled_today : []).map(
      (entry) => `${entry.medicine_id}|${entry.date}|${normalizeSlot(entry.slot)}`,
    ),
  );

  // Check current minute and previous (windowMinutes - 1) minutes to tolerate
  // minor Cron jitter without double-sending (dedup key prevents duplicates).
  const candidateMoments = [];
  for (let offset = 0; offset < windowMinutes; offset++) {
    const t = new Date(now.getTime() - offset * 60_000);
    candidateMoments.push(
      getLocalDateTime(t, stored?.timezone, stored?.timezone_offset_minutes),
    );
  }

  const results = [];
  const seen = new Set();

  for (const moment of candidateMoments) {
    for (const plan of plans) {
      if (!plan || !plan.id || plan.frequency_type === 'as_needed') continue;
      if (!matchesDateAndFrequency(plan, moment.date, moment.weekday)) continue;

      const slots = Array.isArray(plan.slots) ? plan.slots : [];
      for (const rawSlot of slots) {
        const slot = normalizeSlot(rawSlot);
        if (!slot || slot !== moment.clock) continue;

        const key = `${plan.id}|${moment.date}|${slot}`;
        if (seen.has(key) || handledSet.has(key)) continue;
        seen.add(key);
        results.push({ plan, date: moment.date, slot });
      }
    }
  }
  return results;
}

/**
 * Evaluates daily non-medication alerts (medicine expiry, medicine low stock,
 * item shelf-life expiry, and item warranty expiry) at the user's configured
 * `digest_time` (default 09:00), firing only on milestone days to prevent spam.
 */
export function evaluateDailyDigest(stored, now = new Date(), { windowMinutes = 2 } = {}) {
  const alerts = stored?.alerts;
  if (!alerts || typeof alerts !== 'object') return null;

  const wantMedExpiry = alerts.notify_medicine_expiry !== false;
  const wantMedStock = alerts.notify_medicine_low_stock !== false;
  const wantItemShelf = alerts.notify_item_shelf_life !== false;
  const wantItemWarranty = alerts.notify_item_warranty !== false;
  if (!wantMedExpiry && !wantMedStock && !wantItemShelf && !wantItemWarranty) {
    return null;
  }

  const digestTime = normalizeSlot(alerts.digest_time) || '09:00';
  let matchedDate = null;
  for (let offset = 0; offset < windowMinutes; offset++) {
    const t = new Date(now.getTime() - offset * 60_000);
    const moment = getLocalDateTime(
      t,
      stored?.timezone,
      stored?.timezone_offset_minutes,
    );
    if (moment.clock === digestTime) {
      matchedDate = moment.date;
      break;
    }
  }
  if (!matchedDate) return null;

  const medicineExpiry = [];
  const medicineLowStock = [];
  const itemShelfLife = [];
  const itemWarranty = [];
  const threshold = Math.max(1, Number(alerts.low_stock_threshold) || 5);

  const medicines = Array.isArray(alerts.medicines) ? alerts.medicines : [];
  for (const m of medicines) {
    if (!m || !m.id || !m.name) continue;
    if (wantMedExpiry) {
      const exp = parseIsoDate(m.expiry_date);
      if (exp) {
        const daysLeft = daysBetween(matchedDate, exp);
        if (ALERT_MILESTONE_DAYS.has(daysLeft)) {
          medicineExpiry.push({
            id: m.id,
            name: m.name,
            expiryDate: exp,
            daysLeft,
            remainingQuantity: Number(m.remaining_quantity) || 0,
            unit: m.unit || '',
            location: m.location || '',
          });
        }
      }
    }
    if (wantMedStock && m.is_taking === true) {
      const qty = Number(m.remaining_quantity);
      const dailyDoses = Number(m.daily_doses) || 0;
      const daysSupply = dailyDoses > 0 ? qty / dailyDoses : Infinity;
      if (Number.isFinite(qty) && (qty <= threshold || daysSupply <= 3)) {
        medicineLowStock.push({
          id: m.id,
          name: m.name,
          remainingQuantity: qty,
          unit: m.unit || '',
          dailyDoses,
        });
      }
    }
  }

  const items = Array.isArray(alerts.items) ? alerts.items : [];
  for (const item of items) {
    if (!item || !item.id || !item.name) continue;
    if (wantItemShelf) {
      const shelf = parseIsoDate(item.shelf_life_expiry);
      if (shelf) {
        const daysLeft = daysBetween(matchedDate, shelf);
        if (ALERT_MILESTONE_DAYS.has(daysLeft)) {
          itemShelfLife.push({
            id: item.id,
            name: item.name,
            expiryDate: shelf,
            daysLeft,
            location: item.location || '',
            category: item.category || '',
          });
        }
      }
    }
    if (wantItemWarranty) {
      const warranty = parseIsoDate(item.warranty_expiry);
      if (warranty) {
        const daysLeft = daysBetween(matchedDate, warranty);
        if (ALERT_MILESTONE_DAYS.has(daysLeft)) {
          itemWarranty.push({
            id: item.id,
            name: item.name,
            expiryDate: warranty,
            daysLeft,
            location: item.location || '',
            category: item.category || '',
          });
        }
      }
    }
  }

  medicineExpiry.sort((a, b) => a.daysLeft - b.daysLeft);
  medicineLowStock.sort((a, b) => a.remainingQuantity - b.remainingQuantity);
  itemShelfLife.sort((a, b) => a.daysLeft - b.daysLeft);
  itemWarranty.sort((a, b) => a.daysLeft - b.daysLeft);

  if (
    medicineExpiry.length === 0 &&
    medicineLowStock.length === 0 &&
    itemShelfLife.length === 0 &&
    itemWarranty.length === 0
  ) {
    return null;
  }

  return {
    date: matchedDate,
    digestTime,
    medicineExpiry,
    medicineLowStock,
    itemShelfLife,
    itemWarranty,
  };
}

export function formatDigestMessage(digest) {
  const title = `📋 物语每日提醒汇总（${digest.date}）`;
  const sections = [];

  if (digest.medicineExpiry.length > 0) {
    const lines = ['**🧪 药品临期与过期**'];
    for (const m of digest.medicineExpiry) {
      lines.push(
        `• ${m.name}：${formatDaysLeft(m.daysLeft, '到期')}（${m.expiryDate}）`,
      );
    }
    sections.push(lines.join('\n'));
  }

  if (digest.medicineLowStock.length > 0) {
    const lines = ['**📦 在服药品低库存**'];
    for (const m of digest.medicineLowStock) {
      lines.push(
        `• ${m.name}：仅剩 ${formatQty(m.remainingQuantity)} ${m.unit}，建议及时补货`.trim(),
      );
    }
    sections.push(lines.join('\n'));
  }

  if (digest.itemShelfLife.length > 0) {
    const lines = ['**🗓️ 物品保质期到期**'];
    for (const item of digest.itemShelfLife) {
      const loc = item.location ? ` · ${item.location}` : '';
      lines.push(
        `• ${item.name}：${formatDaysLeft(item.daysLeft, '过期')}（${item.expiryDate}${loc}）`,
      );
    }
    sections.push(lines.join('\n'));
  }

  if (digest.itemWarranty.length > 0) {
    const lines = ['**🛡️ 物品保修期到期**'];
    for (const item of digest.itemWarranty) {
      lines.push(
        `• ${item.name}：${formatDaysLeft(item.daysLeft, '过保')}（${item.expiryDate}）`,
      );
    }
    sections.push(lines.join('\n'));
  }

  sections.push('打开「物语」首页铃铛可查看全部预警详情。');
  return { title, content: sections.join('\n\n') };
}

function formatDaysLeft(days, verb) {
  if (days < 0) return `已${verb} ${Math.abs(days)} 天`;
  if (days === 0) return `今日${verb}`;
  return `剩余 ${days} 天${verb}`;
}

export function getLocalDateTime(date, ianaTimezone, offsetMinutes) {
  if (ianaTimezone) {
    try {
      const formatter = new Intl.DateTimeFormat('en-GB', {
        timeZone: ianaTimezone,
        year: 'numeric',
        month: '2-digit',
        day: '2-digit',
        hour: '2-digit',
        minute: '2-digit',
        weekday: 'short',
        hourCycle: 'h23',
      });
      const parts = Object.fromEntries(
        formatter.formatToParts(date).map((p) => [p.type, p.value]),
      );
      const weekdayMap = { Mon: 1, Tue: 2, Wed: 3, Thu: 4, Fri: 5, Sat: 6, Sun: 7 };
      const hour = parts.hour === '24' ? '00' : parts.hour;
      return {
        date: `${parts.year}-${parts.month}-${parts.day}`,
        clock: `${hour}:${parts.minute}`,
        weekday: weekdayMap[parts.weekday] || 1,
      };
    } catch {
      // Fall back to fixed UTC offset below.
    }
  }

  const offset = Number.isFinite(offsetMinutes) ? Number(offsetMinutes) : 480;
  const shifted = new Date(date.getTime() + offset * 60_000);
  const year = shifted.getUTCFullYear();
  const month = String(shifted.getUTCMonth() + 1).padStart(2, '0');
  const day = String(shifted.getUTCDate()).padStart(2, '0');
  const hour = String(shifted.getUTCHours()).padStart(2, '0');
  const minute = String(shifted.getUTCMinutes()).padStart(2, '0');
  const jsDow = shifted.getUTCDay(); // 0=Sun..6=Sat
  return {
    date: `${year}-${month}-${day}`,
    clock: `${hour}:${minute}`,
    weekday: jsDow === 0 ? 7 : jsDow,
  };
}

export function matchesDateAndFrequency(plan, dateStr, weekday) {
  const start = parseIsoDate(plan.duration_start);
  const end = parseIsoDate(plan.duration_end);
  if (start && dateStr < start) return false;
  if (end && dateStr > end) return false;

  const freq = plan.frequency_type || 'daily';
  if (freq === 'as_needed') return false;
  if (freq === 'weekly') {
    const days = Array.isArray(plan.week_days)
      ? plan.week_days.map((d) => Number(d)).filter(Number.isFinite)
      : [];
    if (days.length === 0) return true;
    return days.includes(weekday) || (weekday === 7 && days.includes(0));
  }
  if (freq === 'interval') {
    const step = Math.max(1, Number(plan.frequency_days) || 1);
    if (!start || step === 1) return true;
    const diffDays = daysBetween(start, dateStr);
    return diffDays >= 0 && diffDays % step === 0;
  }
  return true;
}

export function resolveChannel(rawChannel, env) {
  const provider = rawChannel?.provider || 'worker_env';
  if (provider !== 'worker_env') {
    return {
      provider,
      webhook_url: String(rawChannel?.webhook_url || '').trim(),
      token: String(rawChannel?.token || '').trim(),
      uid: String(rawChannel?.uid || '').trim(),
      corp_id: String(rawChannel?.corp_id || '').trim(),
      agent_id: String(rawChannel?.agent_id || '').trim(),
      secret: String(rawChannel?.secret || rawChannel?.token || '').trim(),
      to_user: String(rawChannel?.to_user || '@all').trim() || '@all',
      api_base: String(rawChannel?.api_base || '').trim(),
    };
  }
  if (env?.WECOM_CORP_ID && env?.WECOM_AGENT_ID && env?.WECOM_CORP_SECRET) {
    return {
      provider: 'wecom_app',
      corp_id: env.WECOM_CORP_ID.trim(),
      agent_id: String(env.WECOM_AGENT_ID).trim(),
      secret: env.WECOM_CORP_SECRET.trim(),
      to_user: (env.WECOM_TO_USER || '@all').trim() || '@all',
      api_base: (env.WECOM_API_BASE || '').trim(),
    };
  }
  if (env?.WECOM_WEBHOOK) {
    return { provider: 'wecom', webhook_url: env.WECOM_WEBHOOK.trim() };
  }
  if (env?.PUSHPLUS_TOKEN) {
    return { provider: 'pushplus', token: env.PUSHPLUS_TOKEN.trim() };
  }
  if (env?.SERVERCHAN_KEY) {
    return { provider: 'serverchan', token: env.SERVERCHAN_KEY.trim() };
  }
  if (env?.WXPUSHER_APP_TOKEN && env?.WXPUSHER_UID) {
    return {
      provider: 'wxpusher',
      token: env.WXPUSHER_APP_TOKEN.trim(),
      uid: env.WXPUSHER_UID.trim(),
    };
  }
  if (env?.CUSTOM_WEBHOOK_URL) {
    return { provider: 'custom_webhook', webhook_url: env.CUSTOM_WEBHOOK_URL.trim() };
  }
  throw new Error('未配置微信推送通道（请在 App 中填写，或在 Worker 中设置环境变量）');
}

export async function sendWechatMessage(
  channel,
  { title, content, slot, medicine },
  fetchImpl = fetch,
  kv = null,
) {
  switch (channel.provider) {
    case 'wecom': {
      if (!channel.webhook_url) throw new Error('缺少企业微信 Webhook URL');
      const res = await fetchImpl(channel.webhook_url, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          msgtype: 'markdown',
          markdown: { content: `### ${title}\n${content}` },
        }),
      });
      const data = await res.json().catch(() => ({}));
      if (!res.ok || (data.errcode !== undefined && data.errcode !== 0)) {
        throw new Error(`企业微信推送失败：${data.errmsg || `HTTP ${res.status}`}`);
      }
      return '企业微信群机器人';
    }

    case 'wecom_app': {
      const corpId = (channel.corp_id || '').trim();
      const agentId = Number(channel.agent_id);
      const secret = (channel.secret || channel.token || '').trim();
      const toUser = (channel.to_user || '@all').trim() || '@all';
      if (!corpId || !Number.isInteger(agentId) || !secret) {
        throw new Error('缺少企业微信自建应用的 CorpID、AgentId 或 Secret');
      }
      const apiBase = ((channel.api_base || 'https://qyapi.weixin.qq.com').trim())
        .replace(/\/+$/, '');
      // Personal WeChat (via WeCom 微信插件) renders `text` natively, whereas
      // `markdown` is hidden in personal WeChat. Strip simple bold markers cleanly.
      const plainBody = `${title}\n\n${content.replace(/\*\*/g, '')}`.trim();

      const postOnce = async (forceRefreshToken) => {
        const accessToken = await getWecomAppAccessToken(
          { corpId, agentId, secret, apiBase },
          fetchImpl,
          kv,
          forceRefreshToken,
        );
        const sendUrl = `${apiBase}/cgi-bin/message/send?access_token=${encodeURIComponent(accessToken)}`;
        const res = await fetchImpl(sendUrl, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            touser: toUser,
            msgtype: 'text',
            agentid: agentId,
            text: { content: plainBody },
            enable_duplicate_check: 0,
          }),
        });
        const data = await res.json().catch(() => ({}));
        return { res, data };
      };

      let { res, data } = await postOnce(false);
      // Retry once with a fresh token if cached access_token expired (40014 / 42001).
      if (data.errcode === 40014 || data.errcode === 42001) {
        ({ res, data } = await postOnce(true));
      }
      if (!res.ok || (data.errcode !== undefined && data.errcode !== 0)) {
        if (data.errcode === 60020) {
          throw new Error(
            '企业微信自建应用拒绝了当前出口 IP（errcode 60020）。因 Cloudflare 出口 IP 动态变化，请在配置页填入固定 IP 的反代地址，或改用免可信 IP 的「企业微信群机器人」。',
          );
        }
        throw new Error(
          `企业微信应用推送失败（${data.errcode ?? res.status}）：${data.errmsg || `HTTP ${res.status}`}`,
        );
      }
      return '企业微信自建应用';
    }

    case 'pushplus': {
      if (!channel.token) throw new Error('缺少 PushPlus Token');
      const res = await fetchImpl('https://www.pushplus.plus/send', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          token: channel.token,
          title,
          content,
          template: 'markdown',
        }),
      });
      const data = await res.json().catch(() => ({}));
      if (!res.ok || (data.code !== undefined && data.code !== 200)) {
        throw new Error(`PushPlus 推送失败：${data.msg || `HTTP ${res.status}`}`);
      }
      return 'PushPlus';
    }

    case 'serverchan': {
      if (!channel.token) throw new Error('缺少 Server酱 SendKey');
      const sc3Match = channel.token.match(/^sctp(\d+)t/i);
      const endpoint = sc3Match
        ? `https://${sc3Match[1]}.push.ft07.com/send/${channel.token}.send`
        : `https://sctapi.ftqq.com/${channel.token}.send`;
      const res = await fetchImpl(endpoint, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ title, desp: content }),
      });
      const data = await res.json().catch(() => ({}));
      if (!res.ok || (data.code !== undefined && data.code !== 0)) {
        throw new Error(`Server酱推送失败：${data.message || data.info || `HTTP ${res.status}`}`);
      }
      return sc3Match ? 'Server酱³' : 'Server酱';
    }

    case 'wxpusher': {
      if (!channel.token || !channel.uid) {
        throw new Error('缺少 WxPusher AppToken 或 UID');
      }
      const res = await fetchImpl('https://wxpusher.zjiecode.com/api/send/message', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          appToken: channel.token,
          summary: title.slice(0, 96),
          content: `### ${title}\n\n${content}`,
          contentType: 3,
          uids: [channel.uid],
        }),
      });
      const data = await res.json().catch(() => ({}));
      if (!res.ok || data.success === false) {
        throw new Error(`WxPusher 推送失败：${data.msg || `HTTP ${res.status}`}`);
      }
      return 'WxPusher';
    }

    case 'custom_webhook': {
      if (!channel.webhook_url) throw new Error('缺少自定义 Webhook URL');
      const res = await fetchImpl(channel.webhook_url, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ title, content, slot, medicine }),
      });
      if (!res.ok) {
        throw new Error(`自定义 Webhook 推送失败：HTTP ${res.status}`);
      }
      return '自定义 Webhook';
    }

    default:
      throw new Error(`不支持的推送通道：${channel.provider}`);
  }
}

function normalizeSlot(raw) {
  const parts = String(raw || '').trim().split(':');
  if (parts.length !== 2) return null;
  const h = Number(parts[0]);
  const m = Number(parts[1]);
  if (!Number.isInteger(h) || !Number.isInteger(m)) return null;
  if (h < 0 || h > 23 || m < 0 || m > 59) return null;
  return `${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}`;
}

function parseIsoDate(raw) {
  const text = String(raw || '').trim();
  if (text.length < 10) return null;
  const candidate = text.slice(0, 10);
  return /^\d{4}-\d{2}-\d{2}$/.test(candidate) ? candidate : null;
}

function daysBetween(startIso, endIso) {
  const s = Date.parse(`${startIso}T00:00:00Z`);
  const e = Date.parse(`${endIso}T00:00:00Z`);
  return Math.round((e - s) / 86_400_000);
}

function formatQty(value) {
  const num = Number(value);
  if (!Number.isFinite(num)) return '0';
  return Number.isInteger(num) ? String(num) : String(num);
}

async function getWecomAppAccessToken(
  { corpId, agentId, secret, apiBase },
  fetchImpl,
  kv,
  forceRefresh = false,
) {
  const cacheKey = `wecom_token:${corpId}:${agentId}`;
  if (!forceRefresh && kv) {
    const cached = await kv.get(cacheKey);
    if (cached) return cached;
  }
  const tokenUrl =
    `${apiBase}/cgi-bin/gettoken?corpid=${encodeURIComponent(corpId)}` +
    `&corpsecret=${encodeURIComponent(secret)}`;
  const res = await fetchImpl(tokenUrl, { method: 'GET' });
  const data = await res.json().catch(() => ({}));
  if (!res.ok || (data.errcode !== undefined && data.errcode !== 0) || !data.access_token) {
    if (data.errcode === 60020) {
      throw new Error(
        '企业微信获取 access_token 被拒（errcode 60020：IP 不在企业可信名单）。请填写固定 IP 反代地址，或改用免可信 IP 的「企业微信群机器人」。',
      );
    }
    throw new Error(
      `获取企业微信 access_token 失败（${data.errcode ?? res.status}）：${data.errmsg || `HTTP ${res.status}`}`,
    );
  }
  if (kv) {
    const ttl = Math.max(300, Math.min(6600, Number(data.expires_in || 7200) - 600));
    await kv.put(cacheKey, data.access_token, { expirationTtl: ttl });
  }
  return data.access_token;
}

function isAuthorized(request, expectedSecret) {
  const auth = request.headers.get('Authorization') || '';
  const prefix = 'Bearer ';
  if (!auth.startsWith(prefix)) return false;
  const token = auth.slice(prefix.length).trim();
  if (token.length !== expectedSecret.length) return false;
  let diff = 0;
  for (let i = 0; i < token.length; i++) {
    diff |= token.charCodeAt(i) ^ expectedSecret.charCodeAt(i);
  }
  return diff === 0;
}

async function maybeRecordCronHeartbeat(kv, now) {
  const prev = await kv.get(LAST_CRON_KEY);
  const prevMs = prev ? Date.parse(prev) : NaN;
  if (
    !Number.isFinite(prevMs) ||
    now.getTime() - prevMs >= LAST_CRON_WRITE_INTERVAL_MS
  ) {
    await kv.put(LAST_CRON_KEY, now.toISOString());
  }
}

async function readJsonKV(kv, key) {
  const raw = await kv.get(key);
  if (!raw) return null;
  try {
    return JSON.parse(raw);
  } catch {
    return null;
  }
}

function corsHeaders() {
  return {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, PUT, POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Authorization, Content-Type',
  };
}

function jsonResponse(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      'Content-Type': 'application/json; charset=utf-8',
      ...corsHeaders(),
    },
  });
}
