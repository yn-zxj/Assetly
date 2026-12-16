import 'dart:convert';

import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:http/http.dart' as http;

import '../data/models.dart';
import 'medication_schedule.dart';
import 'notification_service.dart';

enum WechatPushProvider {
  wecom(
    'wecom',
    '企业微信群机器人',
    '免费不限条数 · 开启企业微信「微信插件」即可在个人微信收消息',
  ),
  wecomApp(
    'wecom_app',
    '企业微信自建应用',
    '免费私聊直达个人微信（无需拉群）· 需填写 CorpID、AgentId 与 Secret',
  ),
  pushplus(
    'pushplus',
    'PushPlus 推送加',
    '微信公众号推送 · 免费额度每日 200 条，填写 Token 即可',
  ),
  serverchan(
    'serverchan',
    'Server酱 / Server酱³',
    '微信服务号推送 · 填写 SendKey 即可',
  ),
  wxpusher(
    'wxpusher',
    'WxPusher',
    '微信服务号推送 · 填写 AppToken 与 UID',
  ),
  customWebhook(
    'custom_webhook',
    '自定义 Webhook',
    '向任意 URL 发送 JSON（兼容飞书 / 钉钉 / Bark / 自建服务）',
  ),
  workerEnv(
    'worker_env',
    '仅使用 Worker 环境变量',
    '推送密钥仅存于 Cloudflare Secrets，App 不上传通道凭据',
  );

  const WechatPushProvider(this.id, this.label, this.description);
  final String id;
  final String label;
  final String description;

  static WechatPushProvider fromId(String? id) =>
      WechatPushProvider.values.firstWhere(
        (p) => p.id == id,
        orElse: () => WechatPushProvider.wecom,
      );
}

class CloudPushConfig {
  const CloudPushConfig({
    this.enabled = false,
    this.workerUrl = '',
    this.syncSecret = '',
    this.provider = WechatPushProvider.wecom,
    this.webhookUrl = '',
    this.token = '',
    this.uid = '',
    this.corpId = '',
    this.agentId = '',
    this.toUser = '@all',
    this.apiBase = '',
    this.notifyMedication = true,
    this.notifyMedicineExpiry = true,
    this.notifyMedicineLowStock = true,
    this.notifyItemShelfLife = true,
    this.notifyItemWarranty = true,
    this.digestTime = '09:00',
    this.lowStockThreshold = 5,
  });

  final bool enabled;
  final String workerUrl;
  final String syncSecret;
  final WechatPushProvider provider;
  final String webhookUrl;
  final String token;
  final String uid;
  final String corpId;
  final String agentId;
  final String toUser;
  final String apiBase;
  final bool notifyMedication;
  final bool notifyMedicineExpiry;
  final bool notifyMedicineLowStock;
  final bool notifyItemShelfLife;
  final bool notifyItemWarranty;
  final String digestTime;
  final int lowStockThreshold;

  bool get hasEndpoint =>
      workerUrl.trim().isNotEmpty && syncSecret.trim().isNotEmpty;

  bool get isReady => enabled && hasEndpoint;

  bool get hasDigestEnabled =>
      notifyMedicineExpiry ||
      notifyMedicineLowStock ||
      notifyItemShelfLife ||
      notifyItemWarranty;

  int get enabledCategoryCount =>
      (notifyMedication ? 1 : 0) +
      (notifyMedicineExpiry ? 1 : 0) +
      (notifyMedicineLowStock ? 1 : 0) +
      (notifyItemShelfLife ? 1 : 0) +
      (notifyItemWarranty ? 1 : 0);

  Map<String, Object?> toChannelJson() => switch (provider) {
    WechatPushProvider.workerEnv => {'provider': provider.id},
    WechatPushProvider.wecom || WechatPushProvider.customWebhook => {
      'provider': provider.id,
      'webhook_url': webhookUrl.trim(),
    },
    WechatPushProvider.wecomApp => {
      'provider': provider.id,
      'corp_id': corpId.trim(),
      'agent_id': agentId.trim(),
      'secret': token.trim(),
      'to_user': toUser.trim().isEmpty ? '@all' : toUser.trim(),
      if (apiBase.trim().isNotEmpty) 'api_base': apiBase.trim(),
    },
    WechatPushProvider.pushplus || WechatPushProvider.serverchan => {
      'provider': provider.id,
      'token': token.trim(),
    },
    WechatPushProvider.wxpusher => {
      'provider': provider.id,
      'token': token.trim(),
      'uid': uid.trim(),
    },
  };

  CloudPushConfig copyWith({
    bool? enabled,
    String? workerUrl,
    String? syncSecret,
    WechatPushProvider? provider,
    String? webhookUrl,
    String? token,
    String? uid,
    String? corpId,
    String? agentId,
    String? toUser,
    String? apiBase,
    bool? notifyMedication,
    bool? notifyMedicineExpiry,
    bool? notifyMedicineLowStock,
    bool? notifyItemShelfLife,
    bool? notifyItemWarranty,
    String? digestTime,
    int? lowStockThreshold,
  }) => CloudPushConfig(
    enabled: enabled ?? this.enabled,
    workerUrl: workerUrl ?? this.workerUrl,
    syncSecret: syncSecret ?? this.syncSecret,
    provider: provider ?? this.provider,
    webhookUrl: webhookUrl ?? this.webhookUrl,
    token: token ?? this.token,
    uid: uid ?? this.uid,
    corpId: corpId ?? this.corpId,
    agentId: agentId ?? this.agentId,
    toUser: toUser ?? this.toUser,
    apiBase: apiBase ?? this.apiBase,
    notifyMedication: notifyMedication ?? this.notifyMedication,
    notifyMedicineExpiry: notifyMedicineExpiry ?? this.notifyMedicineExpiry,
    notifyMedicineLowStock:
        notifyMedicineLowStock ?? this.notifyMedicineLowStock,
    notifyItemShelfLife: notifyItemShelfLife ?? this.notifyItemShelfLife,
    notifyItemWarranty: notifyItemWarranty ?? this.notifyItemWarranty,
    digestTime: digestTime ?? this.digestTime,
    lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
  );
}

class CloudPushSyncResult {
  const CloudPushSyncResult({
    required this.ok,
    required this.message,
    this.syncedPlanCount = 0,
    this.syncedAt,
    this.lastCronAt,
  });

  final bool ok;
  final String message;
  final int syncedPlanCount;
  final DateTime? syncedAt;
  final String? lastCronAt;
}

Uri buildCloudPushUri(String workerUrl, String path) {
  final raw = workerUrl.trim();
  if (raw.isEmpty) {
    throw Exception('请填写 Cloudflare Worker 地址');
  }
  final parsed = Uri.tryParse(raw);
  if (parsed == null ||
      !parsed.hasAuthority ||
      parsed.host.isEmpty ||
      (parsed.scheme != 'https' && parsed.scheme != 'http')) {
    throw Exception('Worker 地址无效，请填写完整的 https:// 地址');
  }
  final normalizedBase = raw.replaceAll(RegExp(r'/+$'), '');
  final normalizedPath = path.startsWith('/') ? path : '/$path';
  return Uri.parse('$normalizedBase$normalizedPath');
}

String friendlyCloudPushError(Object error) {
  final message = '$error';
  if (message.contains('HandshakeException') ||
      message.contains('HandshakeConnection')) {
    return 'TLS 安全连接失败，请检查 Worker 域名与 HTTPS 证书';
  }
  if (message.contains('Failed host lookup') ||
      message.contains('No address associated')) {
    return '无法解析 Worker 域名，请检查网络或地址拼写';
  }
  if (message.contains('TimeoutException')) {
    return '请求超时，请稍后重试或检查网络连通性';
  }
  return message.replaceFirst('Exception: ', '');
}

class CloudPushService {
  CloudPushService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Map<String, String> _headers(String syncSecret) => {
    'Authorization': 'Bearer ${syncSecret.trim()}',
    'Content-Type': 'application/json; charset=utf-8',
    'Accept': 'application/json',
  };

  /// Builds the JSON payload uploaded to Cloudflare Worker KV.
  static Map<String, Object?> buildSyncPayload({
    required List<Medicine> medicines,
    required List<MedicationLog> todayLogs,
    required CloudPushConfig config,
    List<AssetItem> items = const [],
    DateTime? now,
    String timezoneName = '',
  }) {
    final ref = now ?? DateTime.now();
    final today = formatIsoDate(ref);
    final active = medicines
        .where(
          (m) =>
              m.isTaking && m.slots.isNotEmpty && m.frequencyType != 'as_needed',
        )
        .toList();

    final handledToday = <Map<String, Object?>>[];
    for (final medicine in active) {
      final statuses = resolveMedicineSlotStatuses(
        medicine,
        todayLogs,
        now: ref,
      );
      for (final status in statuses) {
        if (!status.isHandled) continue;
        handledToday.add({
          'medicine_id': medicine.id,
          'date': today,
          'slot': status.slotTime,
          'status': status.state == DoseSlotState.skipped ? 'skipped' : 'taken',
        });
      }
    }

    final trackedMedicines = medicines
        .where((m) => m.expiryDate.trim().isNotEmpty || m.isTaking)
        .toList();
    final trackedItems = items
        .where(
          (item) =>
              item.status != 'disposed' &&
              (item.warrantyExpiry.trim().isNotEmpty ||
                  item.shelfLifeExpiry.trim().isNotEmpty),
        )
        .toList();
    final normalizedDigest = normalizeClockSlot(config.digestTime) ?? '09:00';
    final threshold = config.lowStockThreshold < 1
        ? 5
        : config.lowStockThreshold;

    return {
      'version': 2,
      'today': today,
      'synced_at': ref.toIso8601String(),
      'timezone': timezoneName,
      'timezone_offset_minutes': ref.timeZoneOffset.inMinutes,
      'plans': [
        for (final m in active)
          {
            'id': m.id,
            'name': m.name,
            'body': medicationNotificationBody(m),
            'dosage_instructions': m.dosageInstructions.trim(),
            'remaining_quantity': m.remainingQuantity,
            'unit': m.unit,
            'frequency_type': m.frequencyType,
            'frequency_days': m.frequencyDays,
            'week_days': parseWeekDays(m.weekDays),
            'slots': m.slots
                .map(normalizeClockSlot)
                .whereType<String>()
                .toSet()
                .toList()
              ..sort(),
            'duration_start': m.durationStart.trim(),
            'duration_end': m.durationEnd.trim(),
          },
      ],
      'handled_today': handledToday,
      'alerts': {
        'digest_time': normalizedDigest,
        'low_stock_threshold': threshold,
        'notify_medication': config.notifyMedication,
        'notify_medicine_expiry': config.notifyMedicineExpiry,
        'notify_medicine_low_stock': config.notifyMedicineLowStock,
        'notify_item_shelf_life': config.notifyItemShelfLife,
        'notify_item_warranty': config.notifyItemWarranty,
        'medicines': [
          for (final m in trackedMedicines)
            {
              'id': m.id,
              'name': m.name,
              'expiry_date': m.expiryDate.trim(),
              'remaining_quantity': m.remainingQuantity,
              'unit': m.unit,
              'is_taking': m.isTaking,
              'daily_doses': m.frequencyType == 'daily' ? m.slots.length : 0,
              'location': m.locationPath.trim(),
            },
        ],
        'items': [
          for (final item in trackedItems)
            {
              'id': item.id,
              'name': item.name,
              'warranty_expiry': item.warrantyExpiry.trim(),
              'shelf_life_expiry': item.shelfLifeExpiry.trim(),
              'location': item.locationPath.trim(),
              'category': item.categoryName.trim(),
            },
        ],
      },
      'channel': config.toChannelJson(),
    };
  }

  Future<String> _resolveTimezoneName() async {
    try {
      final tz = await FlutterTimezone.getLocalTimezone();
      return tz.identifier;
    } catch (_) {
      return '';
    }
  }

  Future<CloudPushSyncResult> checkHealth(CloudPushConfig config) async {
    if (config.syncSecret.trim().isEmpty) {
      throw Exception('请填写同步密钥 (SYNC_SECRET)');
    }
    final uri = buildCloudPushUri(config.workerUrl, '/api/health');
    try {
      final response = await _client
          .get(uri, headers: _headers(config.syncSecret))
          .timeout(const Duration(seconds: 12));
      final body = _tryDecodeMap(response.bodyBytes);
      if (response.statusCode == 401 || response.statusCode == 403) {
        throw Exception('同步密钥不正确（HTTP ${response.statusCode}）');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          body?['error']?.toString() ?? '服务异常（HTTP ${response.statusCode}）',
        );
      }
      final plansCount = (body?['plans_count'] as num?)?.toInt() ?? 0;
      final lastCronAt = body?['last_cron_at']?.toString();
      return CloudPushSyncResult(
        ok: true,
        syncedPlanCount: plansCount,
        lastCronAt: lastCronAt,
        message: lastCronAt != null && lastCronAt.isNotEmpty
            ? 'Worker 连接正常 · 云端已存 $plansCount 项计划 · 定时任务运行中'
            : 'Worker 连接正常 · 云端已存 $plansCount 项计划',
      );
    } catch (error) {
      throw Exception(friendlyCloudPushError(error));
    }
  }

  Future<CloudPushSyncResult> syncSchedule({
    required CloudPushConfig config,
    required List<Medicine> medicines,
    required List<MedicationLog> todayLogs,
    List<AssetItem> items = const [],
    DateTime? now,
    String? timezoneName,
  }) async {
    if (config.syncSecret.trim().isEmpty) {
      throw Exception('请填写同步密钥 (SYNC_SECRET)');
    }
    final uri = buildCloudPushUri(config.workerUrl, '/api/sync');
    final resolvedTz = timezoneName ?? await _resolveTimezoneName();
    final payload = buildSyncPayload(
      medicines: medicines,
      todayLogs: todayLogs,
      config: config,
      items: items,
      now: now,
      timezoneName: resolvedTz,
    );
    try {
      final response = await _client
          .put(
            uri,
            headers: _headers(config.syncSecret),
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 12));
      final body = _tryDecodeMap(response.bodyBytes);
      if (response.statusCode == 401 || response.statusCode == 403) {
        throw Exception('同步密钥不正确（HTTP ${response.statusCode}）');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          body?['error']?.toString() ?? '同步失败（HTTP ${response.statusCode}）',
        );
      }
      final count = (payload['plans'] as List).length;
      final alertsMap = payload['alerts'] as Map<String, Object?>;
      final alertItemCount =
          (alertsMap['medicines'] as List).length +
          (alertsMap['items'] as List).length;
      return CloudPushSyncResult(
        ok: true,
        syncedPlanCount: count,
        syncedAt: DateTime.now(),
        lastCronAt: body?['last_cron_at']?.toString(),
        message: alertItemCount > 0
            ? '已同步 $count 项用药计划与 $alertItemCount 项预警监测到云端'
            : '已同步 $count 项服药计划到云端微信定时推送',
      );
    } catch (error) {
      throw Exception(friendlyCloudPushError(error));
    }
  }

  Future<CloudPushSyncResult> sendTestPush(
    CloudPushConfig config, {
    Medicine? sample,
  }) async {
    if (config.syncSecret.trim().isEmpty) {
      throw Exception('请填写同步密钥 (SYNC_SECRET)');
    }
    final uri = buildCloudPushUri(config.workerUrl, '/api/test');
    final name = sample?.name ?? '测试药品';
    final detail = sample != null
        ? medicationNotificationBody(sample)
        : '这是一条来自物语 Assetly 的测试消息，说明微信定时推送通道已配置成功。';
    try {
      final response = await _client
          .post(
            uri,
            headers: _headers(config.syncSecret),
            body: jsonEncode({
              'channel': config.toChannelJson(),
              'title': '物语用药提醒测试 · $name',
              'content': detail,
            }),
          )
          .timeout(const Duration(seconds: 15));
      final body = _tryDecodeMap(response.bodyBytes);
      if (response.statusCode == 401 || response.statusCode == 403) {
        throw Exception('同步密钥不正确（HTTP ${response.statusCode}）');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          body?['error']?.toString() ?? '推送失败（HTTP ${response.statusCode}）',
        );
      }
      final provider = body?['provider']?.toString() ?? config.provider.label;
      return CloudPushSyncResult(
        ok: true,
        message: '测试消息已通过 $provider 发出，请查看微信',
      );
    } catch (error) {
      throw Exception(friendlyCloudPushError(error));
    }
  }

  Map<String, Object?>? _tryDecodeMap(List<int> rawBytes) {
    try {
      final decoded = jsonDecode(utf8.decode(rawBytes, allowMalformed: true));
      if (decoded is Map) {
        return Map<String, Object?>.from(decoded);
      }
    } catch (_) {}
    return null;
  }
}
