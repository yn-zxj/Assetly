import 'dart:convert';

import 'package:assetly/src/app.dart';
import 'package:assetly/src/data/app_database.dart';
import 'package:assetly/src/data/models.dart';
import 'package:assetly/src/services/cloud_push_service.dart';
import 'package:assetly/src/services/notification_service.dart';
import 'package:assetly/src/state/app_controller.dart';
import 'package:assetly/src/theme/assetly_theme.dart';
import 'package:assetly/src/ui/screens/wechat_push_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('CloudPushService', () {
    test('buildSyncPayload includes active plans and handled slots', () {
      final now = DateTime(2026, 12, 14, 10, 0);
      final active = const Medicine(
        id: 'm1',
        itemId: 'i1',
        name: '维生素D',
        dosageInstructions: '早饭后 1 粒',
        remainingQuantity: 30,
        unit: '粒',
        isTaking: true,
        frequencyType: 'daily',
        timeSlots: '20:00, 08:00',
      );
      final asNeeded = const Medicine(
        id: 'm2',
        itemId: 'i2',
        name: '止痛药',
        isTaking: true,
        frequencyType: 'as_needed',
        timeSlots: '09:00',
      );
      final takenLog = MedicationLog(
        id: 'l1',
        medicineId: 'm1',
        scheduledAt: '08:00',
        takenAt: now.toIso8601String(),
        quantity: 1,
        status: 'taken',
      );

      final payload = CloudPushService.buildSyncPayload(
        medicines: [active, asNeeded],
        todayLogs: [takenLog],
        config: const CloudPushConfig(
          enabled: true,
          workerUrl: 'https://demo.workers.dev',
          syncSecret: 'secret-1',
          provider: WechatPushProvider.wecom,
          webhookUrl: 'https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=abc',
        ),
        now: now,
        timezoneName: 'Asia/Shanghai',
      );

      final plans = payload['plans'] as List;
      expect(plans.length, 1);
      final firstPlan = plans.first as Map<String, Object?>;
      expect(firstPlan['id'], 'm1');
      expect(firstPlan['slots'], ['08:00', '20:00']);

      final handled = payload['handled_today'] as List;
      expect(handled.length, 1);
      expect((handled.first as Map)['slot'], '08:00');
      expect((handled.first as Map)['status'], 'taken');

      final channel = payload['channel'] as Map<String, Object?>;
      expect(channel['provider'], 'wecom');
      expect(channel['webhook_url'], contains('qyapi.weixin.qq.com'));

      final alerts = payload['alerts'] as Map<String, Object?>;
      expect(alerts['digest_time'], '09:00');
      expect(alerts['notify_item_warranty'], isTrue);
      expect((alerts['medicines'] as List).length, 2);
    });

    test('buildSyncPayload includes only non-disposed items with expiry dates', () {
      final payload = CloudPushService.buildSyncPayload(
        medicines: const [],
        todayLogs: const [],
        items: const [
          AssetItem(
            id: 'i1',
            name: 'MacBook Pro',
            warrantyExpiry: '2027-01-10',
            status: 'active',
          ),
          AssetItem(
            id: 'i2',
            name: '防晒霜',
            shelfLifeExpiry: '2026-12-25',
            status: 'active',
          ),
          AssetItem(
            id: 'i3',
            name: '已出掉的旧手机',
            warrantyExpiry: '2027-01-01',
            status: 'disposed',
          ),
          AssetItem(
            id: 'i4',
            name: '普通书桌',
            status: 'active',
          ),
        ],
        config: const CloudPushConfig(
          enabled: true,
          workerUrl: 'https://demo.workers.dev',
          syncSecret: 's',
          digestTime: '08:30',
          notifyItemWarranty: true,
          notifyItemShelfLife: true,
        ),
        now: DateTime(2026, 12, 16, 10, 0),
        timezoneName: 'Asia/Shanghai',
      );
      final alerts = payload['alerts'] as Map<String, Object?>;
      expect(alerts['digest_time'], '08:30');
      final syncedItems = alerts['items'] as List;
      expect(syncedItems.length, 2);
      expect((syncedItems[0] as Map)['id'], 'i1');
      expect((syncedItems[1] as Map)['id'], 'i2');
    });

    test('syncSchedule sends PUT /api/sync with bearer auth', () async {
      late http.Request captured;
      final client = MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode({'ok': true, 'plans_count': 1, 'last_cron_at': '2026-12-14T02:00:00Z'}),
          200,
        );
      });

      final service = CloudPushService(client: client);
      final res = await service.syncSchedule(
        config: const CloudPushConfig(
          enabled: true,
          workerUrl: 'https://assetly.workers.dev/',
          syncSecret: 'my-secret',
          provider: WechatPushProvider.pushplus,
          token: 'pp-token',
        ),
        medicines: const [
          Medicine(
            id: 'm1',
            itemId: 'i1',
            name: '钙片',
            isTaking: true,
            timeSlots: '08:30',
          ),
        ],
        todayLogs: const [],
        now: DateTime(2026, 12, 14, 7, 0),
        timezoneName: 'Asia/Shanghai',
      );

      expect(res.ok, isTrue);
      expect(res.syncedPlanCount, 1);
      expect(captured.method, 'PUT');
      expect(captured.url.toString(), 'https://assetly.workers.dev/api/sync');
      expect(captured.headers['Authorization'], 'Bearer my-secret');
      final decoded = jsonDecode(captured.body) as Map<String, dynamic>;
      expect((decoded['channel'] as Map)['token'], 'pp-token');
    });

    test('checkHealth surfaces 401 secret mismatch clearly', () async {
      final client = MockClient(
        (_) async => http.Response('{"ok":false,"error":"unauthorized"}', 401),
      );
      final service = CloudPushService(client: client);
      await expectLater(
        service.checkHealth(
          const CloudPushConfig(
            workerUrl: 'https://assetly.workers.dev',
            syncSecret: 'wrong',
          ),
        ),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('同步密钥不正确'),
          ),
        ),
      );
    });

    test('sendTestPush sends POST /api/test and returns provider', () async {
      final client = MockClient(
        (request) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/api/test');
          return http.Response.bytes(
            utf8.encode(jsonEncode({'ok': true, 'provider': '企业微信机器人'})),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        },
      );
      final service = CloudPushService(client: client);
      final res = await service.sendTestPush(
        const CloudPushConfig(
          workerUrl: 'https://assetly.workers.dev',
          syncSecret: 'ok',
          provider: WechatPushProvider.wecom,
          webhookUrl: 'https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=1',
        ),
      );
      expect(res.ok, isTrue);
      expect(res.message, contains('企业微信机器人'));
    });

    test('CloudPushConfig serializes wecom_app channel fields accurately', () {
      const cfg = CloudPushConfig(
        enabled: true,
        workerUrl: 'https://assetly.workers.dev',
        syncSecret: 'sec',
        provider: WechatPushProvider.wecomApp,
        corpId: 'ww123456',
        agentId: '1000002',
        token: 'app-secret',
        toUser: 'ZhangSan',
        apiBase: 'https://wecom-proxy.example.com',
      );
      final channel = cfg.toChannelJson();
      expect(channel['provider'], 'wecom_app');
      expect(channel['corp_id'], 'ww123456');
      expect(channel['agent_id'], '1000002');
      expect(channel['secret'], 'app-secret');
      expect(channel['to_user'], 'ZhangSan');
      expect(channel['api_base'], 'https://wecom-proxy.example.com');
    });
  });

  testWidgets('WechatPushScreen renders cleanly on phone viewport', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(1170, 2532);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });

    final controller = AppController(AppDatabase(), NotificationService())
      ..loading = false;
    await tester.pumpWidget(
      AppScope(
        controller: controller,
        child: MaterialApp(
          theme: AssetlyTheme.light(controller.accent),
          home: const WechatPushScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('微信定时推送'), findsOneWidget);
    expect(find.text('开启微信定时推送'), findsOneWidget);
    expect(find.text('推送提醒范围'), findsOneWidget);
    expect(find.text('物品保质期到期'), findsOneWidget);
    expect(find.text('物品保修期到期'), findsOneWidget);
    expect(find.text('每日预警汇总时间'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
