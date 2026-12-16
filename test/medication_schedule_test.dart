import 'dart:io';

import 'package:assetly/src/app.dart';
import 'package:assetly/src/data/app_database.dart';
import 'package:assetly/src/data/models.dart';
import 'package:assetly/src/services/medication_schedule.dart';
import 'package:assetly/src/services/notification_service.dart';
import 'package:assetly/src/state/app_controller.dart';
import 'package:assetly/src/theme/assetly_theme.dart';
import 'package:assetly/src/ui/screens/medication_calendar_screen.dart';
import 'package:assetly/src/ui/widgets/missed_dose_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Medicine _med({
  String id = 'm1',
  String name = '布洛芬缓释胶囊',
  bool isTaking = true,
  String timeSlots = '08:00',
  String frequencyType = 'daily',
  int frequencyDays = 1,
  String weekDays = '',
  String durationStart = '',
  String durationEnd = '',
  String createdAt = '',
}) => Medicine(
  id: id,
  itemId: 'item-$id',
  name: name,
  isTaking: isTaking,
  timeSlots: timeSlots,
  frequencyType: frequencyType,
  frequencyDays: frequencyDays,
  weekDays: weekDays,
  durationStart: durationStart,
  durationEnd: durationEnd,
  createdAt: createdAt,
  remainingQuantity: 10,
  dosageInstructions: '饭后温水服用 1 粒',
);

void main() {
  group('medication_schedule missed dose detection', () {
    test('detects overdue slot when time passed without log', () {
      final now = DateTime(2026, 12, 14, 9, 35);
      final missed = computeMissedDoses(
        [_med(timeSlots: '08:00')],
        const [],
        now: now,
      );
      expect(missed.length, 1);
      expect(missed.first.slotTime, '08:00');
      expect(missed.first.overdueLabel, '已超时 1 小时 35 分钟');
    });

    test('multi-slot medicine tracks each slot independently', () {
      final med = _med(timeSlots: '08:00,20:00');
      final log08 = MedicationLog(
        id: 'l1',
        medicineId: 'm1',
        scheduledAt: '08:00',
        takenAt: DateTime(2026, 12, 14, 8, 5).toIso8601String(),
        quantity: 1,
        status: 'taken',
      );

      // At 15:00: 08:00 is taken, 20:00 is upcoming -> no missed doses yet.
      final afternoon = DateTime(2026, 12, 14, 15, 0);
      expect(computeMissedDoses([med], [log08], now: afternoon), isEmpty);
      expect(isMedicineCompletedToday(med, [log08], now: afternoon), isFalse);
      expect(
        nextActionableSlot(med, [log08], now: afternoon)?.slotTime,
        '20:00',
      );

      // At 21:15: 20:00 is now overdue!
      final evening = DateTime(2026, 12, 14, 21, 15);
      final missed = computeMissedDoses([med], [log08], now: evening);
      expect(missed.length, 1);
      expect(missed.first.slotTime, '20:00');
      expect(missed.first.overdueLabel, '已超时 1 小时 15 分钟');
    });

    test('legacy unscoped log satisfies earliest slot', () {
      final med = _med(timeSlots: '08:00,20:00');
      final legacyLog = MedicationLog(
        id: 'l1',
        medicineId: 'm1',
        scheduledAt: '',
        takenAt: DateTime(2026, 12, 14, 8, 10).toIso8601String(),
        quantity: 1,
        status: 'taken',
      );
      final statuses = resolveMedicineSlotStatuses(
        med,
        [legacyLog],
        now: DateTime(2026, 12, 14, 12, 0),
      );
      expect(statuses[0].state, DoseSlotState.taken);
      expect(statuses[1].state, DoseSlotState.upcoming);
    });

    test('skipped slot is treated as handled and not missed', () {
      final med = _med(timeSlots: '08:00');
      final skipped = MedicationLog(
        id: 'l1',
        medicineId: 'm1',
        scheduledAt: '08:00',
        takenAt: DateTime(2026, 12, 14, 9, 0).toIso8601String(),
        quantity: 0,
        status: 'skipped',
      );
      final now = DateTime(2026, 12, 14, 10, 0);
      expect(computeMissedDoses([med], [skipped], now: now), isEmpty);
      expect(isMedicineCompletedToday(med, [skipped], now: now), isTrue);
    });

    test('does not flag slots earlier than medicine creation time', () {
      final med = _med(
        timeSlots: '08:00,20:00',
        createdAt: DateTime(2026, 12, 14, 14, 0).toIso8601String(),
      );
      final missed = computeMissedDoses(
        [med],
        const [],
        now: DateTime(2026, 12, 14, 15, 0),
      );
      expect(missed, isEmpty);
    });

    test('respects weekly, interval, duration bounds and as_needed', () {
      // 2026-12-14 is Monday (weekday == 1).
      final monday = DateTime(2026, 12, 14, 12, 0);
      expect(
        isMedicineScheduledOnDate(
          _med(frequencyType: 'weekly', weekDays: '1,3,5'),
          monday,
        ),
        isTrue,
      );
      expect(
        isMedicineScheduledOnDate(
          _med(frequencyType: 'weekly', weekDays: '2,4'),
          monday,
        ),
        isFalse,
      );
      expect(
        isMedicineScheduledOnDate(
          _med(
            frequencyType: 'interval',
            frequencyDays: 2,
            durationStart: '2026-12-12',
          ),
          monday,
        ),
        isTrue,
      );
      expect(
        isMedicineScheduledOnDate(
          _med(
            frequencyType: 'interval',
            frequencyDays: 2,
            durationStart: '2026-12-13',
          ),
          monday,
        ),
        isFalse,
      );
      expect(
        isMedicineScheduledOnDate(_med(frequencyType: 'as_needed'), monday),
        isFalse,
      );
      expect(
        isMedicineScheduledOnDate(
          _med(durationEnd: '2026-12-13'),
          monday,
        ),
        isFalse,
      );
    });

    test('ignores stale logs from yesterday when app stays open across midnight', () {
      final med = _med(timeSlots: '20:30');
      final yesterdayLog = MedicationLog(
        id: 'l-yesterday',
        medicineId: 'm1',
        scheduledAt: '20:30',
        takenAt: DateTime(2026, 12, 14, 20, 35).toIso8601String(),
        quantity: 1,
        status: 'taken',
      );

      // Next day at 12:39 noon: yesterday's log must NOT mark today's 20:30 as taken!
      final todayNoon = DateTime(2026, 12, 15, 12, 39);
      final statuses = resolveMedicineSlotStatuses(
        med,
        [yesterdayLog],
        now: todayNoon,
      );
      expect(statuses.length, 1);
      expect(statuses.first.state, DoseSlotState.upcoming);
      expect(isMedicineCompletedToday(med, [yesterdayLog], now: todayNoon), isFalse);

      // Next day at 21:00: must be detected as overdue!
      final missed = computeMissedDoses(
        [med],
        [yesterdayLog],
        now: DateTime(2026, 12, 15, 21, 0),
      );
      expect(missed.length, 1);
      expect(missed.first.slotTime, '20:30');
    });

    test('does not match a log for an edited-away old slot onto a new slot', () {
      final med = _med(timeSlots: '20:30');
      final morningLog = MedicationLog(
        id: 'l-old-slot',
        medicineId: 'm1',
        scheduledAt: '08:00',
        takenAt: DateTime(2026, 12, 15, 8, 5).toIso8601String(),
        quantity: 1,
        status: 'taken',
      );
      final statuses = resolveMedicineSlotStatuses(
        med,
        [morningLog],
        now: DateTime(2026, 12, 15, 12, 39),
      );
      expect(statuses.first.state, DoseSlotState.upcoming);
    });
  });

  group('MissedDoseSheet widget & SQLite integration', () {
    setUpAll(() {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    test('SQLite recordDose and skipDose track slot-scoped logs accurately', () async {
      final dir = await Directory.systemTemp.createTemp('assetly-med-test');
      await databaseFactory.setDatabasesPath(dir.path);
      final db = AppDatabase();
      await db.open();
      addTearDown(() async {
        if (db.db.isOpen) await db.db.close();
        await dir.delete(recursive: true);
      });

      await db.saveMedicine(
        {'name': '阿莫西林胶囊', 'description': '饭后服', 'icon': 'asset:medicine_pill'},
        {
          'medicine_type': 'internal',
          'expiry_date': '2028-01-01',
          'dosage_instructions': '每次 1 粒',
          'remaining_quantity': 10,
          'unit': '粒',
          'is_taking': 1,
          'frequency_type': 'daily',
          'time_slots': '08:00,20:00',
        },
      );
      await db.db.rawUpdate(
        "UPDATE medicines SET created_at = '2026-01-01T00:00:00.000'",
      );

      final medicines = await db.getMedicines();
      final med = medicines.firstWhere((m) => m.name == '阿莫西林胶囊');

      await db.skipDose(med, scheduledAt: '08:00');
      var updated = await db.getMedicine(med.id);
      expect(updated!.remainingQuantity, 10);

      await db.recordDose(med, scheduledAt: '20:00');
      updated = await db.getMedicine(med.id);
      expect(updated!.remainingQuantity, 9);

      final logs = await db.getTodayMedicationLogs();
      final medLogs = logs.where((l) => l.medicineId == med.id).toList();
      expect(medLogs.length, 2);
      expect(
        medLogs.any((l) => l.scheduledAt == '08:00' && l.status == 'skipped'),
        isTrue,
      );
      expect(
        medLogs.any((l) => l.scheduledAt == '20:00' && l.status == 'taken'),
        isTrue,
      );
    });

    testWidgets('shows missed dose sheet and allows check-in and skip', (
      tester,
    ) async {
      final db = _FakeMedicationDatabase();
      final controller = AppController(db, NotificationService());
      await controller.refresh();
      controller.refreshMissedDoses(
        now: DateTime(
          DateTime.now().year,
          DateTime.now().month,
          DateTime.now().day,
          23,
          59,
        ),
      );
      expect(controller.missedDoses.length, 2);

      await tester.pumpWidget(
        AppScope(
          controller: controller,
          child: MaterialApp(
            theme: AssetlyTheme.light(controller.accent),
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: FilledButton(
                    onPressed: () =>
                        showMissedDoseSheet(context, controller: controller),
                    child: const Text('打开补提醒'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('打开补提醒'));
      await tester.pumpAndSettle();

      expect(find.text('漏服补提醒'), findsOneWidget);
      expect(find.text('阿莫西林胶囊'), findsNWidgets(2));
      expect(find.text('全部补服'), findsOneWidget);

      // Skip first missed slot (00:01) -> stock stays 10.
      await tester.tap(find.text('忽略本次').first);
      await tester.pumpAndSettle();
      expect(controller.medicines.first.remainingQuantity, 10);
      expect(controller.missedDoses.length, 1);

      // Take second missed slot (00:02) -> stock drops to 9 and sheet closes.
      await tester.tap(find.text('已补服').first);
      await tester.pumpAndSettle();
      expect(controller.medicines.first.remainingQuantity, 9);
      expect(controller.missedDoses, isEmpty);
      expect(find.text('漏服补提醒'), findsNothing);
    });

    test('SQLite manual backfill and undo log restore stock accurately', () async {
      final dir = await Directory.systemTemp.createTemp('assetly-cal-test');
      await databaseFactory.setDatabasesPath(dir.path);
      final db = AppDatabase();
      await db.open();
      addTearDown(() async {
        if (db.db.isOpen) await db.db.close();
        await dir.delete(recursive: true);
      });

      await db.saveMedicine(
        {'name': '草酸艾司西酞普兰片', 'icon': 'asset:medicine_pill'},
        {
          'medicine_type': 'internal',
          'expiry_date': '2028-01-01',
          'remaining_quantity': 20,
          'unit': '片',
          'is_taking': 1,
          'frequency_type': 'daily',
          'time_slots': '20:30',
        },
      );
      final med = (await db.getMedicines()).first;

      // Backfill 1 pill with stock deduction -> 19
      await db.recordManualDose(
        medicine: med,
        takenAt: DateTime(2026, 12, 15, 20, 34, 59),
        quantity: 1,
        scheduledAt: '20:30',
        deductStock: true,
      );
      expect((await db.getMedicine(med.id))!.remainingQuantity, 19);

      // Backfill 0.5 pill without stock deduction -> still 19
      await db.recordManualDose(
        medicine: med,
        takenAt: DateTime(2026, 12, 14, 20, 30, 0),
        quantity: 0.5,
        scheduledAt: '20:30',
        deductStock: false,
      );
      expect((await db.getMedicine(med.id))!.remainingQuantity, 19);

      final decLogs = await db.getMedicationLogs(
        medicineId: med.id,
        start: DateTime(2026, 12, 1),
        end: DateTime(2027, 1, 1),
      );
      expect(decLogs.length, 2);

      // Undo the 1-pill log with restoreStock: true -> 20
      await db.deleteMedicationLog(decLogs.first, restoreStock: true);
      expect((await db.getMedicine(med.id))!.remainingQuantity, 20);

      // Undo the 0.5-pill log with restoreStock: false -> stays 20
      await db.deleteMedicationLog(decLogs.last, restoreStock: false);
      expect((await db.getMedicine(med.id))!.remainingQuantity, 20);

      final remainingLogs = await db.getMedicationLogs(medicineId: med.id);
      expect(remainingLogs, isEmpty);
    });

    testWidgets('MedicationCalendarScreen renders monthly calendar & trace logs', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 3;
      tester.view.physicalSize = const Size(1170, 2532);
      addTearDown(() {
        tester.view.resetDevicePixelRatio();
        tester.view.resetPhysicalSize();
      });

      final now = DateTime.now();
      final db = _FakeMedicationDatabase();
      await db.recordDose(
        db._currentMed,
        quantity: 1,
        scheduledAt: '20:30',
      );
      final controller = AppController(db, NotificationService());
      await controller.refresh();

      await tester.pumpWidget(
        AppScope(
          controller: controller,
          child: MaterialApp(
            theme: AssetlyTheme.light(controller.accent),
            home: const MedicationCalendarScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('服药打卡日历'), findsOneWidget);
      expect(find.text('${now.year}年${now.month}月'), findsOneWidget);
      expect(find.text('1 次'), findsOneWidget);
      expect(find.text('1 天'), findsOneWidget);
      expect(find.text('阿莫西林胶囊'), findsOneWidget);
      expect(find.text('已服 -1粒'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

class _FakeMedicationDatabase extends AppDatabase {
  double _qty = 10;
  final List<MedicationLog> _logs = [];

  Medicine get _currentMed => Medicine(
    id: 'm-fake',
    itemId: 'i-fake',
    name: '阿莫西林胶囊',
    dosageInstructions: '每次 1 粒',
    remainingQuantity: _qty,
    unit: '粒',
    isTaking: true,
    frequencyType: 'daily',
    timeSlots: '00:01,00:02',
    createdAt: '2026-01-01T00:00:00.000',
  );

  @override
  Future<List<AssetItem>> getItems() async => const [];

  @override
  Future<List<Medicine>> getMedicines() async => [_currentMed];

  @override
  Future<List<StorageLocation>> getLocations() async => const [];

  @override
  Future<List<Category>> getCategories({
    CategoryKind kind = CategoryKind.asset,
  }) async => const [];

  @override
  Future<Set<String>> getTakenMedicineIdsToday() async => _logs
      .where((l) => l.status == 'taken')
      .map((l) => l.medicineId)
      .toSet();

  @override
  Future<List<MedicationLog>> getTodayMedicationLogs({DateTime? now}) async =>
      List.of(_logs);

  @override
  Future<List<MedicationLog>> getMedicationLogs({
    String? medicineId,
    DateTime? start,
    DateTime? end,
  }) async => List.of(_logs);

  @override
  Future<Medicine?> recordDose(
    Medicine medicine, {
    double quantity = 1,
    String scheduledAt = '',
  }) async {
    _qty = (_qty - quantity).clamp(0, double.infinity);
    _logs.add(
      MedicationLog(
        id: 'log-${_logs.length}',
        medicineId: medicine.id,
        scheduledAt: scheduledAt,
        takenAt: DateTime.now().toIso8601String(),
        quantity: quantity,
        status: 'taken',
      ),
    );
    return _currentMed;
  }

  @override
  Future<void> skipDose(
    Medicine medicine, {
    required String scheduledAt,
  }) async {
    _logs.add(
      MedicationLog(
        id: 'log-${_logs.length}',
        medicineId: medicine.id,
        scheduledAt: scheduledAt,
        takenAt: DateTime.now().toIso8601String(),
        quantity: 0,
        status: 'skipped',
      ),
    );
  }
}
