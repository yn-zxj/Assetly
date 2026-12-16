import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/app_database.dart';
import '../data/models.dart';
import '../services/cloud_push_service.dart';
import '../services/medication_schedule.dart';
import '../services/notification_service.dart';
import '../services/update_service.dart';

class AppController extends ChangeNotifier {
  AppController(
    this.database,
    this.notifications, {
    UpdateService? updateService,
    CloudPushService? cloudPushService,
    FlutterSecureStorage? secureStorage,
  }) : updateService = updateService ?? UpdateService(),
       cloudPushService = cloudPushService ?? CloudPushService(),
       _secureStorage = secureStorage ?? const FlutterSecureStorage();
  final AppDatabase database;
  final NotificationService notifications;
  final UpdateService updateService;
  final CloudPushService cloudPushService;
  final FlutterSecureStorage _secureStorage;
  List<AssetItem> items = [];
  List<Medicine> medicines = [];
  List<StorageLocation> locations = [];
  List<Category> categories = [];
  List<Category> medicineCategories = [];
  Set<String> takenMedicineIdsToday = {};
  List<MedicationLog> todayMedicationLogs = [];
  List<DoseSlotStatus> missedDoses = [];
  final Set<String> _acknowledgedMissedKeys = {};
  final Map<String, DateTime> _snoozedMissedUntil = {};
  ThemeMode themeMode = ThemeMode.system;
  Color accent = const Color(0xFF10B981);
  bool _heroMotionEnabled = true;
  bool separateAiModels = false;
  bool calendarSyncEnabled = false;
  bool loading = true;

  bool get heroMotionEnabled => _heroMotionEnabled;
  ReminderSyncResult? lastReminderSync;
  CloudPushConfig cloudPushConfig = const CloudPushConfig();
  CloudPushSyncResult? lastCloudPushSync;
  String? lastCloudPushError;
  bool syncingCloudPush = false;
  String appVersion = '';
  String buildNumber = '';
  AppRelease? availableUpdate;
  String? updateError;
  DateTime? lastUpdateCheck;
  bool checkingForUpdates = false;
  bool checkedForUpdates = false;
  Future<AppRelease?>? _activeUpdateCheck;

  static const updateCheckInterval = Duration(hours: 12);

  String get displayVersion => appVersion.isEmpty ? '开发版' : 'v$appVersion';

  Future<void> initialize() async {
    try {
      final package = await PackageInfo.fromPlatform();
      appVersion = package.version;
      buildNumber = package.buildNumber;
    } catch (_) {
      // Version information is cosmetic and must not block app startup.
    }
    final prefs = await SharedPreferences.getInstance();
    themeMode = ThemeMode.values.firstWhere(
      (x) => x.name == prefs.getString('theme_mode'),
      orElse: () => ThemeMode.system,
    );
    accent = _accentFor(prefs.getString('accent') ?? 'emerald');
    _heroMotionEnabled = prefs.getBool('hero_motion_enabled') ?? true;
    calendarSyncEnabled = prefs.getBool('calendar_reminder_sync') ?? false;
    separateAiModels = await database.getSetting('ai_model_mode') == 'separate';
    await _loadCloudPushConfig();
    notifications.setNativeCallbacks(
      onDoseRecorded: (_) => consumePendingNativeDoses(),
    );
    await consumePendingNativeDoses();
    await refresh();
    await syncAllReminders();
    unawaited(syncCloudPush());
  }

  Future<void> refresh({DateTime? now}) async {
    loading = true;
    notifyListeners();
    final result = await (
      database.getItems(),
      database.getMedicines(),
      database.getLocations(),
      database.getCategories(),
      database.getCategories(kind: CategoryKind.medicine),
      database.getTakenMedicineIdsToday(),
      database.getTodayMedicationLogs(now: now),
    ).wait;
    items = result.$1;
    medicines = result.$2;
    locations = result.$3;
    categories = result.$4;
    medicineCategories = result.$5;
    takenMedicineIdsToday = result.$6;
    todayMedicationLogs = result.$7;
    missedDoses = computeMissedDoses(medicines, todayMedicationLogs, now: now);
    loading = false;
    notifyListeners();
  }

  /// Reloads today's medication logs from SQLite and recomputes missed slots.
  /// Must be used on app resume so staying alive across midnight never carries
  /// yesterday's logs into today's UI or cloud push sync.
  Future<void> refreshTodayMedicationState({DateTime? now}) async {
    try {
      final result = await (
        database.getTakenMedicineIdsToday(),
        database.getTodayMedicationLogs(now: now),
      ).wait;
      takenMedicineIdsToday = result.$1;
      todayMedicationLogs = result.$2;
    } catch (_) {
      // Fall back to date-filtered in-memory logs if DB is mocked/unavailable.
    }
    missedDoses = computeMissedDoses(medicines, todayMedicationLogs, now: now);
    notifyListeners();
  }

  /// Re-evaluates missed medication slots against current wall-clock time
  /// (for example when returning to the app after a scheduled slot has passed).
  void refreshMissedDoses({DateTime? now}) {
    final next = computeMissedDoses(medicines, todayMedicationLogs, now: now);
    missedDoses = next;
    notifyListeners();
  }

  List<DoseSlotStatus> get unpromptedMissedDoses {
    final now = DateTime.now();
    return missedDoses.where((dose) {
      if (_acknowledgedMissedKeys.contains(dose.dailyKey)) return false;
      final snoozeUntil = _snoozedMissedUntil[dose.dailyKey];
      if (snoozeUntil != null && now.isBefore(snoozeUntil)) return false;
      return true;
    }).toList();
  }

  List<DoseSlotStatus> slotStatusesFor(Medicine medicine, {DateTime? now}) =>
      resolveMedicineSlotStatuses(medicine, todayMedicationLogs, now: now);

  DoseSlotStatus? nextSlotFor(Medicine medicine, {DateTime? now}) =>
      nextActionableSlot(medicine, todayMedicationLogs, now: now);

  List<DoseSlotStatus> missedDosesFor(Medicine medicine) =>
      missedDoses.where((dose) => dose.medicine.id == medicine.id).toList();

  void acknowledgeMissedDoses(Iterable<DoseSlotStatus> doses) {
    var changed = false;
    for (final dose in doses) {
      if (_acknowledgedMissedKeys.add(dose.dailyKey)) changed = true;
    }
    if (changed) notifyListeners();
  }

  Future<void> snoozeMissedDose(
    DoseSlotStatus dose, {
    int delayMinutes = 5,
  }) async {
    _snoozedMissedUntil[dose.dailyKey] = DateTime.now().add(
      Duration(minutes: delayMinutes),
    );
    try {
      await notifications.scheduleSnooze(
        dose.medicine,
        slotTime: dose.slotTime,
        delayMinutes: delayMinutes,
      );
    } catch (_) {
      // Snooze suppression still applies in-app if local alarms are unavailable.
    }
    notifyListeners();
  }

  Future<void> skipMissedDose(DoseSlotStatus dose) async {
    await database.skipDose(dose.medicine, scheduledAt: dose.slotTime);
    _acknowledgedMissedKeys.add(dose.dailyKey);
    await refresh();
    await syncAllReminders();
    unawaited(syncCloudPush());
  }

  Future<List<MedicationLog>> getMedicationLogsForMonth(
    DateTime month, {
    String? medicineId,
  }) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);
    return database.getMedicationLogs(
      medicineId: medicineId,
      start: start,
      end: end,
    );
  }

  Future<void> recordManualDose({
    required Medicine medicine,
    required DateTime takenAt,
    double quantity = 1,
    String scheduledAt = '',
    bool deductStock = true,
  }) async {
    await database.recordManualDose(
      medicine: medicine,
      takenAt: takenAt,
      quantity: quantity,
      scheduledAt: scheduledAt,
      deductStock: deductStock,
    );
    await refresh();
    await syncAllReminders();
    unawaited(syncCloudPush());
  }

  Future<void> deleteMedicationLog(
    MedicationLog log, {
    bool restoreStock = true,
  }) async {
    await database.deleteMedicationLog(log, restoreStock: restoreStock);
    await refresh();
    await syncAllReminders();
    unawaited(syncCloudPush());
  }

  Category? categoryForMedicine(Medicine medicine) => medicineCategories
      .where(
        (category) =>
            category.id == medicine.medicineType ||
            category.name == medicine.categoryName,
      )
      .firstOrNull;

  Future<void> saveCategory(
    CategoryKind kind,
    String name, {
    String? id,
  }) async {
    await database.saveCategory(kind, name, id: id);
    await refresh();
  }

  Future<void> deleteCategory(CategoryKind kind, String id) async {
    await database.deleteCategory(kind, id);
    await refresh();
  }

  double get totalValue => items
      .where((x) => x.status != 'disposed')
      .fold(0, (a, b) => a + b.purchasePrice);
  double get totalDailyCost => items
      .where((x) => x.status == 'active')
      .fold(0, (a, b) => a + b.dailyCost);
  int get activeCount => items.where((x) => x.status == 'active').length;
  List<Medicine> get takingMedicines =>
      medicines.where((x) => x.isTaking).toList();
  List<Medicine> get expiringMedicines =>
      medicines.where((x) => x.daysUntilExpiry <= 30).toList();
  List<Medicine> get lowStockMedicines {
    final threshold = cloudPushConfig.lowStockThreshold < 1
        ? 5
        : cloudPushConfig.lowStockThreshold;
    return medicines
        .where((m) => m.isTaking && m.remainingQuantity <= threshold)
        .toList()
      ..sort((a, b) => a.remainingQuantity.compareTo(b.remainingQuantity));
  }

  List<AssetItem> get expiringShelfLifeItems =>
      items
          .where(
            (x) =>
                x.status != 'disposed' &&
                x.daysUntilShelfLifeExpiry <= 30,
          )
          .toList()
        ..sort(
          (a, b) => a.daysUntilShelfLifeExpiry.compareTo(
            b.daysUntilShelfLifeExpiry,
          ),
        );

  List<AssetItem> get expiringWarrantyItems =>
      items
          .where(
            (x) =>
                x.status != 'disposed' &&
                x.daysUntilWarrantyExpiry <= 30 &&
                x.daysUntilWarrantyExpiry >= -7,
          )
          .toList()
        ..sort(
          (a, b) => a.daysUntilWarrantyExpiry.compareTo(
            b.daysUntilWarrantyExpiry,
          ),
        );

  bool get hasAnyAlert =>
      missedDoses.isNotEmpty ||
      expiringMedicines.isNotEmpty ||
      lowStockMedicines.isNotEmpty ||
      expiringShelfLifeItems.isNotEmpty ||
      expiringWarrantyItems.isNotEmpty;

  Future<void> setTheme(ThemeMode value) async {
    themeMode = value;
    (await SharedPreferences.getInstance()).setString('theme_mode', value.name);
    notifyListeners();
  }

  static const accentPresets = <String, Color>{
    'blue': Color(0xFF2E7CF6),
    'violet': Color(0xFF7C3AED),
    'rose': Color(0xFFE11D48),
    'amber': Color(0xFFD97706),
    'emerald': Color(0xFF10B981),
    'zinc': Color(0xFF52525B),
    'slate': Color(0xFF475569),
  };

  Future<void> setAccent(String name) async {
    accent = _accentFor(name);
    (await SharedPreferences.getInstance()).setString('accent', name);
    notifyListeners();
  }

  Future<void> setAccentColor(Color color) => setAccent(accentHex(color));

  Future<void> setHeroMotionEnabled(bool enabled) async {
    if (_heroMotionEnabled == enabled) return;
    _heroMotionEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hero_motion_enabled', enabled);
  }

  static String accentHex(Color color) =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  Future<void> setAiModelMode(bool separate) async {
    separateAiModels = separate;
    notifyListeners();
    await database.setSetting(
      'ai_model_mode',
      separate ? 'separate' : 'shared',
    );
  }

  Color _accentFor(String name) {
    if (name.startsWith('#')) {
      final value = int.tryParse(name.substring(1), radix: 16);
      if (value != null) return Color(0xFF000000 | value);
    }
    return accentPresets[name] ?? accentPresets['emerald']!;
  }

  Future<void> saveItem(Map<String, Object?> values, {String? id}) async {
    await database.saveItem(values, id: id);
    await refresh();
    unawaited(syncCloudPush());
  }

  Future<void> deleteItem(String id) async {
    await database.deleteItem(id);
    await refresh();
    unawaited(syncCloudPush());
  }

  bool wasTakenToday(Medicine medicine) {
    if (todayMedicationLogs.isNotEmpty) {
      return isMedicineCompletedToday(medicine, todayMedicationLogs);
    }
    return takenMedicineIdsToday.contains(medicine.id);
  }

  Future<void> takeDose(
    Medicine medicine, {
    double quantity = 1,
    String? slotTime,
  }) async {
    final resolvedSlot =
        slotTime?.trim() ?? nextSlotFor(medicine)?.slotTime ?? '';
    final updated = await database.recordDose(
      medicine,
      quantity: quantity,
      scheduledAt: resolvedSlot,
    );
    await refresh();
    if (updated != null) {
      try {
        if (missedDosesFor(updated).isEmpty) {
          await notifications.cancelMedicineNotifications(updated.id);
        }
        await syncAllReminders();
      } catch (_) {
        // Recording a dose must still succeed when notifications are unavailable.
      }
      unawaited(syncCloudPush());
    }
  }

  Future<void> saveMedicine(
    Map<String, Object?> item,
    Map<String, Object?> medicine, {
    Medicine? existing,
  }) async {
    await database.saveMedicine(
      item,
      medicine,
      itemId: existing?.itemId,
      medicineId: existing?.id,
    );
    await refresh();
    await syncAllReminders();
    unawaited(syncCloudPush());
  }

  Future<void> deleteMedicine(Medicine medicine) async {
    await notifications.cancelMedicine(medicine);
    await database.deleteMedicine(medicine);
    await refresh();
    await syncAllReminders();
    unawaited(syncCloudPush());
  }

  Future<void> addLocation(
    String name, {
    String icon = '📍',
    String? parentId,
  }) async {
    await database.saveLocation(name, icon: icon, parentId: parentId);
    await refresh();
  }

  Future<void> updateLocation(
    String id, {
    required String name,
    required String icon,
    String? parentId,
  }) async {
    await database.updateLocation(
      id,
      name: name,
      icon: icon,
      parentId: parentId,
    );
    await refresh();
  }

  Future<void> deleteLocation(String id) async {
    await database.deleteLocation(id);
    await refresh();
  }

  Future<AppRelease?> checkForUpdates({bool force = false}) async {
    final active = _activeUpdateCheck;
    if (active != null) return active;
    final task = _checkForUpdates(force: force);
    _activeUpdateCheck = task;
    try {
      return await task;
    } finally {
      _activeUpdateCheck = null;
    }
  }

  Future<AppRelease?> _checkForUpdates({required bool force}) async {
    final prefs = await SharedPreferences.getInstance();
    final savedCheck = DateTime.tryParse(
      prefs.getString('last_update_check_at') ?? '',
    );
    lastUpdateCheck = savedCheck;
    if (!force &&
        savedCheck != null &&
        DateTime.now().difference(savedCheck) < updateCheckInterval) {
      return availableUpdate;
    }

    checkingForUpdates = true;
    updateError = null;
    notifyListeners();
    try {
      if (appVersion.isEmpty) throw Exception('无法读取当前应用版本');
      final release = await updateService.getLatestRelease();
      availableUpdate =
          UpdateService.isNewerVersion(release.version, appVersion)
          ? release
          : null;
      checkedForUpdates = true;
      return availableUpdate;
    } catch (error) {
      updateError = '$error'.replaceFirst('Exception: ', '');
      checkedForUpdates = true;
      return null;
    } finally {
      checkingForUpdates = false;
      lastUpdateCheck = DateTime.now();
      await prefs.setString(
        'last_update_check_at',
        lastUpdateCheck!.toIso8601String(),
      );
      notifyListeners();
    }
  }

  Future<ReminderSyncResult> syncAllReminders({
    bool clearCalendar = false,
  }) async {
    try {
      final result = await notifications.syncAllMedicines(
        medicines,
        syncCalendar: calendarSyncEnabled,
        clearCalendar: clearCalendar,
      );
      lastReminderSync = result;
      notifyListeners();
      return result;
    } catch (_) {
      return const ReminderSyncResult();
    }
  }

  Future<bool> setCalendarSyncEnabled(bool enabled) async {
    if (enabled) {
      final granted = await notifications.requestCalendarPermission();
      if (!granted) return false;
    }
    calendarSyncEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('calendar_reminder_sync', enabled);
    await syncAllReminders(clearCalendar: !enabled);
    notifyListeners();
    return true;
  }

  Future<void> consumePendingNativeDoses() async {
    final entries = await notifications.consumePendingDoseEntries();
    if (entries.isEmpty) return;
    var changed = false;
    for (final entry in entries) {
      final recorded = await database.recordDoseById(
        entry.medicineId,
        scheduledAt: entry.slotTime,
      );
      if (recorded != null) {
        changed = true;
      }
    }
    if (changed) {
      await refresh();
      await syncAllReminders();
      unawaited(syncCloudPush());
    }
  }

  Future<void> _loadCloudPushConfig() async {
    try {
      final enabled = await database.getSetting('cloud_push_enabled') == 'true';
      final workerUrl = await database.getSetting('cloud_push_worker_url') ?? '';
      final provider = WechatPushProvider.fromId(
        await database.getSetting('cloud_push_provider'),
      );
      final uid = await database.getSetting('cloud_push_uid') ?? '';
      final corpId = await database.getSetting('cloud_push_corp_id') ?? '';
      final agentId = await database.getSetting('cloud_push_agent_id') ?? '';
      final toUser = await database.getSetting('cloud_push_to_user') ?? '@all';
      final apiBase = await database.getSetting('cloud_push_api_base') ?? '';
      final notifyMedication =
          (await database.getSetting('cloud_push_notify_medication')) !=
          'false';
      final notifyMedicineExpiry =
          (await database.getSetting('cloud_push_notify_medicine_expiry')) !=
          'false';
      final notifyMedicineLowStock =
          (await database.getSetting('cloud_push_notify_medicine_low_stock')) !=
          'false';
      final notifyItemShelfLife =
          (await database.getSetting('cloud_push_notify_item_shelf_life')) !=
          'false';
      final notifyItemWarranty =
          (await database.getSetting('cloud_push_notify_item_warranty')) !=
          'false';
      final digestTime =
          await database.getSetting('cloud_push_digest_time') ?? '09:00';
      final lowStockThreshold =
          int.tryParse(
            await database.getSetting('cloud_push_low_stock_threshold') ?? '',
          ) ??
          5;
      var syncSecret = '';
      var webhookUrl = '';
      var token = '';
      try {
        syncSecret = await _secureStorage.read(key: 'cloud_push_sync_secret') ?? '';
        webhookUrl = await _secureStorage.read(key: 'cloud_push_webhook_url') ?? '';
        token = await _secureStorage.read(key: 'cloud_push_token') ?? '';
      } catch (_) {
        // Secure storage may be unavailable in headless tests.
      }
      cloudPushConfig = CloudPushConfig(
        enabled: enabled,
        workerUrl: workerUrl,
        syncSecret: syncSecret,
        provider: provider,
        webhookUrl: webhookUrl,
        token: token,
        uid: uid,
        corpId: corpId,
        agentId: agentId,
        toUser: toUser.isEmpty ? '@all' : toUser,
        apiBase: apiBase,
        notifyMedication: notifyMedication,
        notifyMedicineExpiry: notifyMedicineExpiry,
        notifyMedicineLowStock: notifyMedicineLowStock,
        notifyItemShelfLife: notifyItemShelfLife,
        notifyItemWarranty: notifyItemWarranty,
        digestTime: digestTime.isEmpty ? '09:00' : digestTime,
        lowStockThreshold: lowStockThreshold < 1 ? 5 : lowStockThreshold,
      );
    } catch (_) {
      // Cloud push config is optional and must never block startup.
    }
  }

  Future<void> saveCloudPushConfig(CloudPushConfig config) async {
    cloudPushConfig = config;
    lastCloudPushError = null;
    await database.setSetting(
      'cloud_push_enabled',
      config.enabled ? 'true' : 'false',
    );
    await database.setSetting('cloud_push_worker_url', config.workerUrl.trim());
    await database.setSetting('cloud_push_provider', config.provider.id);
    await database.setSetting('cloud_push_uid', config.uid.trim());
    await database.setSetting('cloud_push_corp_id', config.corpId.trim());
    await database.setSetting('cloud_push_agent_id', config.agentId.trim());
    await database.setSetting(
      'cloud_push_to_user',
      config.toUser.trim().isEmpty ? '@all' : config.toUser.trim(),
    );
    await database.setSetting('cloud_push_api_base', config.apiBase.trim());
    await database.setSetting(
      'cloud_push_notify_medication',
      config.notifyMedication ? 'true' : 'false',
    );
    await database.setSetting(
      'cloud_push_notify_medicine_expiry',
      config.notifyMedicineExpiry ? 'true' : 'false',
    );
    await database.setSetting(
      'cloud_push_notify_medicine_low_stock',
      config.notifyMedicineLowStock ? 'true' : 'false',
    );
    await database.setSetting(
      'cloud_push_notify_item_shelf_life',
      config.notifyItemShelfLife ? 'true' : 'false',
    );
    await database.setSetting(
      'cloud_push_notify_item_warranty',
      config.notifyItemWarranty ? 'true' : 'false',
    );
    await database.setSetting(
      'cloud_push_digest_time',
      normalizeClockSlot(config.digestTime) ?? '09:00',
    );
    await database.setSetting(
      'cloud_push_low_stock_threshold',
      '${config.lowStockThreshold < 1 ? 5 : config.lowStockThreshold}',
    );
    try {
      await _secureStorage.write(
        key: 'cloud_push_sync_secret',
        value: config.syncSecret.trim(),
      );
      await _secureStorage.write(
        key: 'cloud_push_webhook_url',
        value: config.webhookUrl.trim(),
      );
      await _secureStorage.write(
        key: 'cloud_push_token',
        value: config.token.trim(),
      );
    } catch (_) {}
    notifyListeners();
    if (config.isReady) {
      unawaited(syncCloudPush());
    }
  }

  Future<CloudPushSyncResult?> syncCloudPush({bool throwOnError = false}) async {
    if (!cloudPushConfig.isReady) return null;
    if (syncingCloudPush) return lastCloudPushSync;
    syncingCloudPush = true;
    notifyListeners();
    try {
      final result = await cloudPushService.syncSchedule(
        config: cloudPushConfig,
        medicines: medicines,
        todayLogs: todayMedicationLogs,
        items: items,
      );
      lastCloudPushSync = result;
      lastCloudPushError = null;
      return result;
    } catch (error) {
      lastCloudPushError = friendlyCloudPushError(error);
      if (throwOnError) rethrow;
      return null;
    } finally {
      syncingCloudPush = false;
      notifyListeners();
    }
  }

  Future<bool> enableReminders() async {
    final granted = await notifications.requestPermissions();
    await syncAllReminders();
    return granted;
  }
}
