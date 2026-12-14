import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../data/app_database.dart';
import '../data/models.dart';

String formatMedicationQuantity(double quantity) {
  if (!quantity.isFinite) return '0';
  if (quantity == quantity.truncateToDouble()) {
    return quantity.toStringAsFixed(0);
  }
  return quantity.toString();
}

String medicationNotificationBody(Medicine medicine) {
  final stock =
      '当前库存 ${formatMedicationQuantity(medicine.remainingQuantity)} ${medicine.unit}'
          .trimRight();
  final instructions = medicine.dosageInstructions.trim();
  return instructions.isEmpty ? stock : '$instructions · $stock';
}

/// Deterministic 32-bit FNV-1a notification ID so IDs stay stable across
/// process restarts and match the Android native scheduler.
int stableReminderNotificationId(String medicineId, int slotIndex) {
  var hash = 0x811c9dc5;
  for (final unit in medicineId.codeUnits) {
    hash ^= unit & 0xff;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  final bucket = (hash & 0x7fffffff) % 9000;
  final clampedSlot = slotIndex < 0 ? 0 : (slotIndex > 9 ? 9 : slotIndex);
  return 1000 + bucket * 10 + clampedSlot;
}

@pragma('vm:entry-point')
void handleMedicationNotification(NotificationResponse response) async {
  final medicineId = response.payload;
  if (medicineId == null || medicineId.isEmpty) return;
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase();
  await database.open();
  if (response.actionId == 'take') {
    final medicine = await database.recordDoseById(medicineId);
    if (medicine != null) {
      try {
        final notifications = NotificationService();
        await notifications.initialize();
        await notifications.syncMedicine(medicine);
      } catch (error) {
        debugPrint('服药后刷新提醒失败: $error');
      }
    }
  } else if (response.actionId == 'snooze') {
    final medicine = await database.getMedicine(medicineId);
    if (medicine != null) {
      final notifications = NotificationService();
      await notifications.initialize();
      await notifications.scheduleSnooze(medicine);
    }
  }
}

enum BackgroundBatteryStatus { restricted, exempt, optimized, unknown }

class ReminderDiagnostics {
  const ReminderDiagnostics({
    this.notificationsEnabled = true,
    this.exactAlarmAllowed = true,
    this.promotedNotificationsSupported = false,
    this.promotedNotificationsAllowed = false,
    this.overlayPermissionGranted = false,
    this.calendarPermissionGranted = false,
    this.scheduledCount = 0,
    this.calendarSyncedCount = 0,
    this.sdkInt = 0,
    this.manufacturer = '',
  });

  final bool notificationsEnabled;
  final bool exactAlarmAllowed;
  final bool promotedNotificationsSupported;
  final bool promotedNotificationsAllowed;
  final bool overlayPermissionGranted;
  final bool calendarPermissionGranted;
  final int scheduledCount;
  final int calendarSyncedCount;
  final int sdkInt;
  final String manufacturer;

  bool get fullyReady => notificationsEnabled && exactAlarmAllowed;

  factory ReminderDiagnostics.fromMap(Map<Object?, Object?> map) =>
      ReminderDiagnostics(
        notificationsEnabled: map['notificationsEnabled'] == true,
        exactAlarmAllowed: map['exactAlarmAllowed'] == true,
        promotedNotificationsSupported:
            map['promotedNotificationsSupported'] == true,
        promotedNotificationsAllowed:
            map['promotedNotificationsAllowed'] == true,
        overlayPermissionGranted: map['overlayPermissionGranted'] == true,
        calendarPermissionGranted: map['calendarPermissionGranted'] == true,
        scheduledCount: (map['scheduledCount'] as num?)?.toInt() ?? 0,
        calendarSyncedCount: (map['calendarSyncedCount'] as num?)?.toInt() ?? 0,
        sdkInt: (map['sdkInt'] as num?)?.toInt() ?? 0,
        manufacturer: '${map['manufacturer'] ?? ''}',
      );
}

class ReminderSyncResult {
  const ReminderSyncResult({
    this.scheduledCount = 0,
    this.exactAllowed = true,
    this.calendarSyncedCount = 0,
    this.nextTriggerMillis,
  });

  final int scheduledCount;
  final bool exactAllowed;
  final int calendarSyncedCount;
  final int? nextTriggerMillis;
}

class PendingNativeDose {
  const PendingNativeDose({required this.medicineId, this.slotTime = ''});

  final String medicineId;
  final String slotTime;
}

class NotificationService {
  static const _reminders = MethodChannel('com.assetly.home/reminders');
  final plugin = FlutterLocalNotificationsPlugin();
  bool _handlerAttached = false;
  void Function(String medicineId)? _onDoseRecorded;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  void setNativeCallbacks({void Function(String medicineId)? onDoseRecorded}) {
    _onDoseRecorded = onDoseRecorded;
    if (_handlerAttached) return;
    _handlerAttached = true;
    _reminders.setMethodCallHandler((call) async {
      if (call.method == 'onDoseRecorded') {
        final medicineId = '${call.arguments ?? ''}'.trim();
        if (medicineId.isNotEmpty) _onDoseRecorded?.call(medicineId);
      }
    });
  }

  Future<BackgroundBatteryStatus> getBackgroundBatteryStatus() async {
    try {
      return switch (await _reminders.invokeMethod<String>(
        'getBackgroundBatteryStatus',
      )) {
        'restricted' => BackgroundBatteryStatus.restricted,
        'exempt' => BackgroundBatteryStatus.exempt,
        'optimized' => BackgroundBatteryStatus.optimized,
        _ => BackgroundBatteryStatus.unknown,
      };
    } on PlatformException {
      return BackgroundBatteryStatus.unknown;
    } on MissingPluginException {
      return BackgroundBatteryStatus.unknown;
    }
  }

  Future<bool> openBackgroundBatterySettings() =>
      _invokeBool('openBackgroundBatterySettings');

  Future<bool> openNotificationSettings() =>
      _invokeBool('openNotificationSettings');

  Future<bool> openExactAlarmSettings() =>
      _invokeBool('openExactAlarmSettings');

  Future<bool> openPromotedNotificationSettings() =>
      _invokeBool('openPromotedNotificationSettings');

  Future<bool> openOverlayPermissionSettings() =>
      _invokeBool('openOverlayPermissionSettings');

  Future<bool> requestCalendarPermission() =>
      _invokeBool('requestCalendarPermission');

  Future<bool> _invokeBool(String method, [Object? arguments]) async {
    try {
      return await _reminders.invokeMethod<bool>(method, arguments) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<ReminderDiagnostics> getReminderDiagnostics() async {
    if (!_isAndroid) {
      return const ReminderDiagnostics();
    }
    try {
      final raw = await _reminders.invokeMethod<Map<Object?, Object?>>(
        'getReminderDiagnostics',
      );
      if (raw == null) return const ReminderDiagnostics();
      return ReminderDiagnostics.fromMap(raw);
    } on PlatformException {
      return const ReminderDiagnostics();
    } on MissingPluginException {
      return const ReminderDiagnostics();
    }
  }

  Future<List<String>> consumePendingDoses() async {
    final entries = await consumePendingDoseEntries();
    return entries.map((e) => e.medicineId).toList();
  }

  Future<List<PendingNativeDose>> consumePendingDoseEntries() async {
    if (!_isAndroid) return const [];
    try {
      final raw = await _reminders.invokeMethod<List<Object?>>(
        'consumePendingDoses',
      );
      if (raw == null) return const [];
      final entries = <PendingNativeDose>[];
      for (final item in raw) {
        if (item is Map) {
          final id = '${item['medicineId'] ?? ''}'.trim();
          final slot = '${item['slotTime'] ?? ''}'.trim();
          if (id.isNotEmpty) {
            entries.add(PendingNativeDose(medicineId: id, slotTime: slot));
          }
        } else {
          final id = '${item ?? ''}'.trim();
          if (id.isNotEmpty) {
            entries.add(PendingNativeDose(medicineId: id));
          }
        }
      }
      return entries;
    } on PlatformException {
      return const [];
    } on MissingPluginException {
      return const [];
    }
  }

  Future<void> initialize() async {
    tz.initializeTimeZones();
    await _configureLocalTimeZone();
    try {
      await plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings(
            '@drawable/ic_stat_medication',
          ),
          iOS: DarwinInitializationSettings(),
        ),
        onDidReceiveNotificationResponse: handleMedicationNotification,
        onDidReceiveBackgroundNotificationResponse:
            handleMedicationNotification,
      );
    } catch (error) {
      debugPrint('Notifications unavailable on this platform: $error');
    }
  }

  Future<void> _configureLocalTimeZone() async {
    try {
      final timezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezone.identifier));
      return;
    } catch (error) {
      debugPrint('Falling back to offset-matched timezone: $error');
    }
    // Match current device UTC offset so schedules never silently fall back to UTC.
    final targetOffset = DateTime.now().timeZoneOffset;
    for (final location in tz.timeZoneDatabase.locations.values) {
      if (location.currentTimeZone.offset == targetOffset) {
        tz.setLocalLocation(location);
        return;
      }
    }
  }

  Future<bool> requestPermissions() async {
    try {
      final android = plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final notification =
          await android?.requestNotificationsPermission() ?? true;
      var exact = true;
      if (_isAndroid) {
        final diagnostics = await getReminderDiagnostics();
        exact = diagnostics.exactAlarmAllowed;
        if (!exact) {
          exact = await android?.requestExactAlarmsPermission() ?? false;
        }
      }
      final ios =
          await plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, badge: true, sound: true) ??
          true;
      return notification && exact && ios;
    } catch (_) {
      return false;
    }
  }

  Future<ReminderSyncResult> syncAllMedicines(
    List<Medicine> medicines, {
    bool syncCalendar = false,
    bool clearCalendar = false,
  }) async {
    final active = medicines
        .where((m) => m.isTaking && m.slots.isNotEmpty)
        .toList();

    if (_isAndroid) {
      // Clear any legacy plugin-scheduled alarms so Android only fires once
      // through the native alarm-clock engine.
      try {
        await plugin.cancelAll();
      } catch (_) {}
      try {
        final plans = [
          for (final medicine in active)
            {
              'id': medicine.id,
              'name': medicine.name,
              'body': medicationNotificationBody(medicine),
              'dosageInstructions': medicine.dosageInstructions.trim(),
              'slots': medicine.slots,
              'frequencyType': medicine.frequencyType,
              'frequencyDays': medicine.frequencyDays,
              'weekDays': medicine.weekDays,
              'durationStart': medicine.durationStart,
              'durationEnd': medicine.durationEnd,
            },
        ];
        final raw = await _reminders.invokeMethod<Map<Object?, Object?>>(
          'syncReminders',
          {
            'plans': plans,
            'syncCalendar': syncCalendar,
            'clearCalendar': clearCalendar,
          },
        );
        if (raw != null) {
          return ReminderSyncResult(
            scheduledCount: (raw['scheduledCount'] as num?)?.toInt() ?? 0,
            exactAllowed: raw['exactAllowed'] != false,
            calendarSyncedCount:
                (raw['calendarSyncedCount'] as num?)?.toInt() ?? 0,
            nextTriggerMillis: (raw['nextTriggerMillis'] as num?)?.toInt(),
          );
        }
      } on PlatformException catch (error) {
        debugPrint('Native syncReminders failed: $error');
      } on MissingPluginException {
        // Non-Android / unit test fallback.
      }
    }

    var count = 0;
    for (final medicine in medicines) {
      if (medicine.isTaking && medicine.slots.isNotEmpty) {
        await scheduleMedicine(medicine);
        count += medicine.slots.length;
      } else {
        await cancelMedicine(medicine);
      }
    }
    return ReminderSyncResult(scheduledCount: count);
  }

  Future<Map<String, Object?>?> scheduleTestReminder({
    Medicine? sample,
    int delaySeconds = 5,
  }) async {
    final now = DateTime.now();
    final slotTime =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final name = sample?.name ?? '测试服药提醒';
    final body = sample != null
        ? medicationNotificationBody(sample)
        : '这是一条测试提醒，确认通知、闹钟与实况胶囊链路正常';

    if (_isAndroid) {
      try {
        final raw = await _reminders
            .invokeMethod<Map<Object?, Object?>>('scheduleTestReminder', {
              'delaySeconds': delaySeconds,
              'medicineName': name,
              'body': body,
              'slotTime': slotTime,
            });
        if (raw != null) {
          return {
            'triggerAtMillis': (raw['triggerAtMillis'] as num?)?.toInt(),
            'exactAllowed': raw['exactAllowed'] == true,
            'promotedAllowed': raw['promotedAllowed'] == true,
            'overlayAllowed': raw['overlayAllowed'] == true,
          };
        }
      } on PlatformException {
        return null;
      } on MissingPluginException {
        return null;
      }
    }

    await plugin.show(
      id: 999991,
      title: '测试提醒 · $name',
      body: body,
      notificationDetails: const NotificationDetails(
        iOS: DarwinNotificationDetails(categoryIdentifier: 'medication'),
      ),
    );
    return {'exactAllowed': true, 'promotedAllowed': false};
  }

  Future<void> cancelMedicineNotifications(String medicineId) async {
    if (_isAndroid) {
      await _invokeBool('cancelMedicineNotifications', {
        'medicineId': medicineId,
      });
    }
  }

  Future<void> scheduleMedicine(Medicine medicine) async {
    await cancelMedicine(medicine);
    if (medicine.frequencyType == 'as_needed') return;
    for (var index = 0; index < medicine.slots.length && index < 10; index++) {
      final parts = medicine.slots[index].split(':');
      if (parts.length != 2) continue;
      final hour = int.tryParse(parts[0]) ?? 8,
          minute = int.tryParse(parts[1]) ?? 0;
      final now = tz.TZDateTime.now(tz.local);
      var when = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );
      if (!when.isAfter(now)) when = when.add(const Duration(days: 1));
      final id = stableReminderNotificationId(medicine.id, index);
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'medication_exact_v2',
          '精准服药提醒',
          channelDescription: '锁屏与后台状态下的准时服药提醒',
          importance: Importance.max,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
          visibility: NotificationVisibility.public,
          actions: [
            AndroidNotificationAction('take', '已服用'),
            AndroidNotificationAction('snooze', '5分钟后'),
          ],
        ),
        iOS: DarwinNotificationDetails(categoryIdentifier: 'medication'),
      );
      try {
        await plugin.zonedSchedule(
          id: id,
          title: '用药提醒 · ${medicine.name}',
          body: medicationNotificationBody(medicine),
          scheduledDate: when,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.alarmClock,
          matchDateTimeComponents: DateTimeComponents.time,
          payload: medicine.id,
        );
      } catch (_) {
        await plugin.zonedSchedule(
          id: id,
          title: '用药提醒 · ${medicine.name}',
          body: medicationNotificationBody(medicine),
          scheduledDate: when,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
          payload: medicine.id,
        );
      }
    }
  }

  Future<void> scheduleSnooze(
    Medicine medicine, {
    String slotTime = '',
    int delayMinutes = 5,
  }) async {
    if (_isAndroid) {
      final scheduled = await _invokeBool('scheduleSnooze', {
        'medicineId': medicine.id,
        'medicineName': medicine.name,
        'body': medicationNotificationBody(medicine),
        'slotTime': slotTime,
        'delayMinutes': delayMinutes,
      });
      if (scheduled) return;
    }

    final id = 900000 + (stableReminderNotificationId(medicine.id, 0) % 90000);
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'medication_exact_v2',
        '精准服药提醒',
        importance: Importance.max,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
        visibility: NotificationVisibility.public,
        actions: [
          AndroidNotificationAction('take', '已服用'),
          AndroidNotificationAction('snooze', '再等5分钟'),
        ],
      ),
      iOS: DarwinNotificationDetails(categoryIdentifier: 'medication'),
    );
    try {
      await plugin.zonedSchedule(
        id: id,
        title: '稍后提醒 · ${medicine.name}',
        body: medicationNotificationBody(medicine),
        scheduledDate: tz.TZDateTime.now(
          tz.local,
        ).add(Duration(minutes: delayMinutes)),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.alarmClock,
        payload: medicine.id,
      );
    } catch (_) {
      await plugin.zonedSchedule(
        id: id,
        title: '稍后提醒 · ${medicine.name}',
        body: medicationNotificationBody(medicine),
        scheduledDate: tz.TZDateTime.now(
          tz.local,
        ).add(Duration(minutes: delayMinutes)),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: medicine.id,
      );
    }
  }

  Future<void> cancelMedicine(Medicine medicine) async {
    for (var i = 0; i < 10; i++) {
      await plugin.cancel(id: stableReminderNotificationId(medicine.id, i));
    }
    await plugin.cancel(
      id: 900000 + (stableReminderNotificationId(medicine.id, 0) % 90000),
    );
    await cancelMedicineNotifications(medicine.id);
  }

  Future<void> syncMedicine(Medicine medicine) async {
    if (medicine.isTaking && medicine.slots.isNotEmpty) {
      await scheduleMedicine(medicine);
    } else {
      await cancelMedicine(medicine);
    }
  }
}
