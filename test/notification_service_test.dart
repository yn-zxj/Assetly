import 'package:assetly/src/data/models.dart';
import 'package:assetly/src/services/notification_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Medicine medicine({
  String id = 'medicine-1',
  double remainingQuantity = 12,
  String dosageInstructions = '每日 2 次，每次 1 片',
  String unit = '片',
  bool isTaking = true,
  String timeSlots = '08:00,20:30',
}) => Medicine(
  id: id,
  itemId: 'item-1',
  name: '测试药品',
  remainingQuantity: remainingQuantity,
  dosageInstructions: dosageInstructions,
  unit: unit,
  isTaking: isTaking,
  timeSlots: timeSlots,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('medicationNotificationBody', () {
    test('展示当前库存和用药说明', () {
      expect(
        medicationNotificationBody(medicine()),
        '每日 2 次，每次 1 片 · 当前库存 12 片',
      );
    });

    test('小数库存不会被四舍五入', () {
      expect(
        medicationNotificationBody(medicine(remainingQuantity: 1.5)),
        contains('当前库存 1.5 片'),
      );
    });

    test('无用药说明时不会出现多余分隔符', () {
      expect(
        medicationNotificationBody(medicine(dosageInstructions: '  ')),
        '当前库存 12 片',
      );
    });
  });

  group('stableReminderNotificationId', () {
    test('同一药品与时段多次计算结果一致且不同时段不冲突', () {
      final a1 = stableReminderNotificationId('med-abc-123', 0);
      final a2 = stableReminderNotificationId('med-abc-123', 0);
      final b = stableReminderNotificationId('med-abc-123', 1);
      final other = stableReminderNotificationId('med-xyz-999', 0);
      expect(a1, a2);
      expect(a1, isNot(b));
      expect(a1, isNot(other));
      expect(a1, greaterThanOrEqualTo(1000));
    });
  });

  group('Android native reminder channel', () {
    const channel = MethodChannel('com.assetly.home/reminders');

    testWidgets(
      'syncAllMedicines 仅同步正在服用且带时段的药品并传递日历开关',
      (tester) async {
        final calls = <MethodCall>[];
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          (call) async {
            calls.add(call);
            if (call.method == 'syncReminders') {
              return {
                'scheduledCount': 2,
                'exactAllowed': true,
                'calendarSyncedCount': 2,
                'nextTriggerMillis': 1800000000000,
              };
            }
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            channel,
            null,
          ),
        );

        final service = NotificationService();
        final result = await service.syncAllMedicines([
          medicine(id: 'm-active', isTaking: true, timeSlots: '08:00,20:30'),
          medicine(id: 'm-idle', isTaking: false, timeSlots: '09:00'),
        ], syncCalendar: true);

        expect(result.scheduledCount, 2);
        expect(result.exactAllowed, isTrue);
        expect(result.calendarSyncedCount, 2);
        final syncCall = calls.singleWhere((c) => c.method == 'syncReminders');
        final args = syncCall.arguments as Map;
        expect(args['syncCalendar'], isTrue);
        final plans = args['plans'] as List;
        expect(plans.length, 1);
        expect((plans.first as Map)['id'], 'm-active');
        expect((plans.first as Map)['slots'], ['08:00', '20:30']);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );
  });
}
