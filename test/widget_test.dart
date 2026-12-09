import 'package:assetly/src/data/models.dart';
import 'package:assetly/src/app.dart';
import 'package:assetly/src/data/app_database.dart';
import 'package:assetly/src/services/notification_service.dart';
import 'package:assetly/src/services/update_service.dart';
import 'package:assetly/src/state/app_controller.dart';
import 'package:assetly/src/theme/assetly_theme.dart';
import 'package:assetly/src/ui/screens/settings_screen.dart';
import 'package:assetly/src/ui/screens/smart_entry_screen.dart';
import 'package:assetly/src/ui/widgets/common.dart';
import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TestAppDatabase extends AppDatabase {
  final Map<String, String> settings = {};

  @override
  Future<String?> getSetting(String key) async => settings[key];

  @override
  Future<void> setSetting(String key, String value, {dynamic database}) async {
    settings[key] = value;
  }
}

class TestUpdateService extends UpdateService {
  @override
  Future<AppRelease> getLatestRelease() async => const AppRelease(
    tagName: 'v1.3.3',
    version: '1.3.3',
    releaseUrl: 'https://example.com/release',
    notes: '',
    publishedAt: null,
  );
}

void main() {
  test('cost per day uses the full service period', () {
    final item = AssetItem(
      id: '1',
      name: 'Test asset',
      purchaseDate: DateTime.now()
          .subtract(const Duration(days: 9))
          .toIso8601String(),
      purchasePrice: 100,
    );
    expect(item.daysInService, 10);
    expect(item.dailyCost, closeTo(10, .01));
  });

  testWidgets('five primary screens fit a phone viewport', (tester) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({'ai_api_key': 'sk-test'});
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(1170, 2532);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    final controller = AppController(
      TestAppDatabase(),
      NotificationService(),
      updateService: TestUpdateService(),
    );
    controller.appVersion = '1.3.3';
    controller.items = [
      AssetItem(
        id: '1',
        name: 'MacBook Pro 16"',
        categoryName: '数码家电',
        locationPath: '主卧 > 升降工作台',
        purchaseDate: '2025-06-30',
        purchasePrice: 24999,
        barcode: '195949102431',
        icon: '💻',
      ),
      AssetItem(
        id: '2',
        name: '本月新增物品',
        categoryName: '生活日用',
        locationPath: '主卧',
        purchaseDate:
            '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-01',
        purchasePrice: 100,
        icon: '📦',
      ),
    ];
    controller.medicines = const [
      Medicine(
        id: 'm1',
        itemId: 'mi1',
        name: '布洛芬缓释胶囊',
        expiryDate: '2027-11-20',
        dosageInstructions: '饭后温水服用 1 粒',
        remainingQuantity: 14,
        isTaking: true,
        timeSlots: '08:00',
        locationPath: '客厅 > 家庭常备药箱',
      ),
    ];
    controller.categories = const [
      Category(id: 'c1', name: '数码家电', icon: '💻', color: '#18181B'),
    ];
    controller.medicineCategories = const [
      Category(id: 'internal', name: '内服', icon: '', color: '#71717A'),
      Category(id: 'travel', name: '旅行常备', icon: '', color: '#71717A'),
    ];
    controller.locations = const [
      StorageLocation(id: 'l1', name: '主卧', fullPath: '主卧'),
    ];
    controller.loading = false;

    await tester.pumpWidget(AssetlyApp(controller: controller));
    expect(find.text('物语'), findsOneWidget);
    expect(find.textContaining('星期'), findsOneWidget);
    expect(find.text('本月新增资产金额'), findsOneWidget);
    expect(find.text('¥ 100.00'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('提醒'));
    await tester.pumpAndSettle();
    expect(find.text('提醒与预警'), findsOneWidget);
    expect(find.text('目前没有提醒'), findsOneWidget);
    expect(tester.getSize(find.byType(BottomSheet)).width, 390);
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();

    expect(find.text('点击查看完整统计'), findsNothing);
    await tester.tap(find.text('本月新增资产金额'));
    await tester.pumpAndSettle();
    expect(find.text('完整数据统计'), findsNothing);
    await tester.tap(find.text('近 6 个月'));
    await tester.pumpAndSettle();
    expect(find.text('完整数据统计'), findsOneWidget);
    expect(find.text('全部月份'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();

    for (final label in ['物品', '药箱', '空间', '设置']) {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: '$label screen overflowed',
      );
      if (label == '物品') {
        await tester.tap(find.byTooltip('管理资产分类'));
        await tester.pumpAndSettle();
        expect(find.text('分类管理'), findsOneWidget);
        expect(find.text('数码家电'), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('添加物品'));
        await tester.pumpAndSettle();
        expect(find.text('添加新物品'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tapAt(const Offset(8, 8));
        await tester.pumpAndSettle();
        await tester.tap(find.text('MacBook Pro 16"'));
        await tester.pumpAndSettle();
        expect(find.byIcon(LucideIcons.moreHorizontal), findsNothing);
        expect(find.text('删除资产'), findsOneWidget);
        await tester.tap(find.text('编辑资产'));
        await tester.pumpAndSettle();
        expect(find.text('编辑资产属性'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(ScrollEdgeFade),
          ),
          findsWidgets,
        );
        expect(tester.takeException(), isNull);
        await tester.tapAt(const Offset(8, 8));
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(8, 8));
        await tester.pumpAndSettle();
      }
      if (label == '药箱') {
        await tester.tap(find.byTooltip('管理药品分类'));
        await tester.pumpAndSettle();
        expect(find.text('分类管理'), findsOneWidget);
        expect(find.text('旅行常备'), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byIcon(LucideIcons.moreVertical), findsNothing);
        await tester.tap(find.text('布洛芬缓释胶囊').first);
        await tester.pumpAndSettle();
        expect(find.text('药品完整详情'), findsOneWidget);
        expect(find.text('编辑药品'), findsOneWidget);
        expect(find.text('删除药品'), findsOneWidget);
        await tester.tapAt(const Offset(8, 8));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('添加药品'));
        await tester.pumpAndSettle();
        expect(find.text('添加药品'), findsWidgets);
        final categoryField = find.ancestor(
          of: find.text('药品分类'),
          matching: find.byType(AppSelectField<String>),
        );
        await tester.tap(categoryField);
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(BottomSheet).last,
            matching: find.text('旅行常备'),
          ),
          findsOneWidget,
        );
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
        expect(tester.takeException(), isNull);
        await tester.tapAt(const Offset(8, 8));
        await tester.pumpAndSettle();
      }
      if (label == '空间') {
        expect(find.byTooltip('添加空间'), findsOneWidget);
        await tester.tap(find.byTooltip('添加空间'));
        await tester.pumpAndSettle();
        expect(find.text('添加收纳空间'), findsOneWidget);
        expect(find.text('空间图标'), findsOneWidget);
        await tester.tapAt(const Offset(8, 8));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('管理主卧'));
        await tester.pumpAndSettle();
        expect(find.text('修改空间'), findsOneWidget);
        expect(find.text('添加子空间'), findsOneWidget);
        expect(find.text('删除空间'), findsOneWidget);
        await tester.tapAt(const Offset(8, 8));
        await tester.pumpAndSettle();
      }
      if (label == '设置') {
        expect(find.textContaining('v1.3.3'), findsWidgets);
        await tester.tap(find.text('备份与恢复'));
        await tester.pumpAndSettle();
        expect(find.text('导入 JSON 备份'), findsOneWidget);
        final backupSheet = find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(Scrollable),
        );
        expect(
          tester.state<ScrollableState>(backupSheet).position.maxScrollExtent,
          0,
        );
        expect(
          find.descendant(
            of: backupSheet,
            matching: find.byType(ScrollEdgeFade),
          ),
          findsOneWidget,
        );
        await tester.tapAt(const Offset(8, 8));
        await tester.pumpAndSettle();
        final settingsList = find.descendant(
          of: find.byType(SettingsScreen),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          find.text('关于物语'),
          200,
          scrollable: settingsList,
        );
        await tester.pumpAndSettle();
        expect(find.text('关于物语'), findsOneWidget);

        await tester.tap(find.text('关于物语'));
        await tester.pumpAndSettle();
        expect(find.text('检查更新'), findsOneWidget);
        expect(find.text('当前已是最新版本'), findsOneWidget);
        expect(find.text('运行日志'), findsOneWidget);
        expect(
          find.ancestor(
            of: find.text('运行日志'),
            matching: find.byType(ScrollEdgeFade),
          ),
          findsOneWidget,
        );
        LicenseRegistry.reset();
        addTearDown(LicenseRegistry.reset);
        LicenseRegistry.addLicense(() async* {
          yield const LicenseEntryWithLineBreaks([
            'sample-package',
          ], 'First license text.');
          yield const LicenseEntryWithLineBreaks([
            'sample-package',
            'shared-package',
          ], 'Shared license text.');
        });
        await tester.tap(find.text('开源许可'));
        await tester.pumpAndSettle();
        final package = find.text('sample-package');
        final count = find.text('2 份许可');
        expect(package, findsOneWidget);
        expect(count, findsOneWidget);
        expect(
          tester.getCenter(count).dy,
          closeTo(tester.getCenter(package).dy, 1),
        );
        expect(
          tester.getTopLeft(count).dx,
          greaterThan(tester.getTopRight(package).dx),
        );
        expect(
          find.ancestor(of: package, matching: find.byType(ScrollEdgeFade)),
          findsOneWidget,
        );
        await tester.tap(package);
        await tester.pumpAndSettle();
        expect(find.text('First license text.'), findsOneWidget);
        final sharedLicense = find.text('Shared license text.');
        expect(sharedLicense, findsOneWidget);
        expect(
          find.ancestor(
            of: sharedLicense,
            matching: find.byType(ScrollEdgeFade),
          ),
          findsOneWidget,
        );
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(8, 8));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('配置大模型'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('配置大模型'));
        await tester.pumpAndSettle();
        final apiKeyField = find.byWidgetPredicate(
          (widget) =>
              widget is TextField && widget.decoration?.labelText == 'API Key',
        );
        expect(tester.widget<TextField>(apiKeyField).obscureText, isTrue);
        await tester.tap(find.byTooltip('显示 API Key'));
        await tester.pump();
        expect(tester.widget<TextField>(apiKeyField).obscureText, isFalse);
        await tester.tapAt(const Offset(8, 8));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('WebDAV 云同步'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('WebDAV 云同步'));
        await tester.pumpAndSettle();
        expect(find.text('下载恢复'), findsOneWidget);
        expect(find.text('上传备份'), findsOneWidget);
        await tester.tapAt(const Offset(8, 8));
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets(
    'opens Android battery settings and refreshes status on return',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      const channel = MethodChannel('com.assetly.home/reminders');
      final messenger = tester.binding.defaultBinaryMessenger;
      var status = 'restricted';
      var settingsAvailable = true;
      var settingsOpens = 0;
      messenger.setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'getBackgroundBatteryStatus':
            return status;
          case 'openBackgroundBatterySettings':
            settingsOpens++;
            return settingsAvailable;
          default:
            throw MissingPluginException();
        }
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final controller = AppController(
        TestAppDatabase(),
        NotificationService(),
        updateService: TestUpdateService(),
      )..appVersion = '1.3.3';
      addTearDown(controller.dispose);
      await tester.pumpWidget(AssetlyApp(controller: controller));
      await tester.pumpAndSettle();
      await tester.tap(find.text('设置').last);
      await tester.pumpAndSettle();

      final settingsRow = find.text('后台运行与电池优化');
      final settingsList = find.descendant(
        of: find.byType(SettingsScreen),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        settingsRow,
        220,
        scrollable: settingsList,
      );
      await tester.pumpAndSettle();
      expect(find.text('系统已限制后台运行，点击调整'), findsOneWidget);
      await tester.tap(settingsRow);
      await tester.pumpAndSettle();
      expect(settingsOpens, 1);

      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      status = 'exempt';
      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      expect(find.text('已排除系统电池优化'), findsOneWidget);

      settingsAvailable = false;
      await tester.tap(settingsRow);
      await tester.pump(const Duration(milliseconds: 260));
      expect(settingsOpens, 2);
      expect(find.textContaining('请手动打开系统设置'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.textContaining('请手动打开系统设置'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'shows Android global overlay, live update, and calendar island sync settings',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      const channel = MethodChannel('com.assetly.home/reminders');
      final messenger = tester.binding.defaultBinaryMessenger;
      var calendarRequested = 0;
      var promotedOpened = 0;
      var overlayOpened = 0;
      var testScheduled = 0;
      var syncedCalendar = false;
      messenger.setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'getBackgroundBatteryStatus':
            return 'exempt';
          case 'getReminderDiagnostics':
            return {
              'notificationsEnabled': true,
              'exactAlarmAllowed': true,
              'promotedNotificationsSupported': true,
              'promotedNotificationsAllowed': false,
              'overlayPermissionGranted': false,
              'calendarPermissionGranted': syncedCalendar,
              'scheduledCount': 1,
              'calendarSyncedCount': syncedCalendar ? 1 : 0,
              'sdkInt': 36,
              'manufacturer': 'Xiaomi',
            };
          case 'openOverlayPermissionSettings':
            overlayOpened++;
            return true;
          case 'openPromotedNotificationSettings':
            promotedOpened++;
            return true;
          case 'requestCalendarPermission':
            calendarRequested++;
            return true;
          case 'syncReminders':
            final args = call.arguments as Map;
            syncedCalendar = args['syncCalendar'] == true;
            return {
              'scheduledCount': 1,
              'exactAllowed': true,
              'calendarSyncedCount': syncedCalendar ? 1 : 0,
            };
          case 'scheduleTestReminder':
            testScheduled++;
            return {
              'triggerAtMillis': 1800000000000,
              'exactAllowed': true,
              'promotedAllowed': false,
              'overlayAllowed': true,
            };
          case 'consumePendingDoses':
            return <String>[];
          default:
            return null;
        }
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      final controller =
          AppController(
              TestAppDatabase(),
              NotificationService(),
              updateService: TestUpdateService(),
            )
            ..appVersion = '1.5.0'
            ..loading = false
            ..medicines = const [
              Medicine(
                id: 'med-1',
                itemId: 'item-1',
                name: '草酸艾司西酞普兰片',
                dosageInstructions: '晚饭后服用 1 片',
                remainingQuantity: 10,
                isTaking: true,
                timeSlots: '20:30',
              ),
            ];
      addTearDown(controller.dispose);

      await tester.pumpWidget(AssetlyApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.text('设置').last);
      await tester.pumpAndSettle();

      final settingsList = find.descendant(
        of: find.byType(SettingsScreen),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('测试服药提醒'),
        200,
        scrollable: settingsList,
      );
      await tester.pumpAndSettle();

      expect(find.text('全局提醒悬浮卡片'), findsOneWidget);
      await tester.tap(find.text('全局提醒悬浮卡片'));
      await tester.pumpAndSettle();
      expect(overlayOpened, 1);

      expect(find.text('实况通知与状态栏胶囊'), findsOneWidget);
      await tester.tap(find.text('实况通知与状态栏胶囊'));
      await tester.pumpAndSettle();
      expect(promotedOpened, 1);

      final refreshButton = find.ancestor(
        of: find.text('刷新'),
        matching: find.byType(FilledButton),
      );
      expect(refreshButton, findsOneWidget);
      expect(tester.getSize(refreshButton).height, lessThanOrEqualTo(34));

      expect(find.text('同步到系统日历'), findsOneWidget);
      expect(find.textContaining('上岛'), findsNothing);
      expect(find.textContaining('通过系统日历触发小米超级岛'), findsNothing);
      await tester.tap(find.text('同步到系统日历'));
      await tester.pumpAndSettle();
      expect(calendarRequested, 1);
      expect(controller.calendarSyncEnabled, isTrue);
      expect(find.textContaining('小米超级岛'), findsNothing);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      await tester.tap(find.text('测试服药提醒'));
      await tester.pumpAndSettle();
      expect(testScheduled, 1);
      // Confirm no in-app floating reminder card is rendered inside the app.
      expect(find.text('稍后提醒'), findsNothing);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('AnimatedMoney scales down without ellipsis on narrow widths', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AssetlyTheme.light(AssetlyTheme.emerald),
        home: Scaffold(
          body: SizedBox(
            width: 190,
            child: Builder(
              builder: (context) => AnimatedMoney(
                value: 52387.0,
                style: Theme.of(context).textTheme.displaySmall,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final textFinder = find.text('¥ 52,387.00');
    expect(textFinder, findsOneWidget);
    final textWidget = tester.widget<Text>(textFinder);
    expect(textWidget.overflow, isNot(TextOverflow.ellipsis));
    expect(find.byType(FittedBox), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('SmartEntryScreen supports gallery barcode and AI photo picking', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(1170, 2532);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    final controller = AppController(
      TestAppDatabase(),
      NotificationService(),
      updateService: TestUpdateService(),
    );
    final pickedSources = <ImageSource>[];

    await tester.pumpWidget(
      AppScope(
        controller: controller,
        child: MaterialApp(
          theme: AssetlyTheme.light(AssetlyTheme.emerald),
          home: SmartEntryScreen(
            initialMode: EntryMode.barcode,
            pickImage: (source) async {
              pickedSources.add(source);
              return XFile('/tmp/sample_barcode.jpg');
            },
            analyzeBarcodeImage: (path) async {
              expect(path, '/tmp/sample_barcode.jpg');
              return '6901234567890';
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('从相册选择'), findsOneWidget);
    await tester.tap(find.text('从相册选择'));
    await tester.pumpAndSettle();

    expect(pickedSources, [ImageSource.gallery]);
    expect(find.text('识别成功'), findsOneWidget);
    expect(find.text('条码：6901234567890'), findsOneWidget);
    expect(find.text('继续填写物品信息'), findsOneWidget);
    expect(find.text('重新扫码'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Switch to AI mode and verify gallery option is also present.
    await tester.tap(find.text('多模态 AI 拍照'));
    await tester.pumpAndSettle();
    expect(find.text('拍照并智能识别'), findsOneWidget);
    expect(find.text('从相册选择并识别'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'landscape side dock keeps all labels visible without clipping and scrolls on ultra-short screens',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.devicePixelRatio = 3;
      tester.view.physicalSize = const Size(844 * 3, 390 * 3);
      tester.view.padding = const FakeViewPadding(top: 28 * 3, bottom: 16 * 3);
      tester.view.viewPadding = const FakeViewPadding(
        top: 28 * 3,
        bottom: 16 * 3,
      );
      addTearDown(() {
        tester.view.resetDevicePixelRatio();
        tester.view.resetPhysicalSize();
        tester.view.resetPadding();
        tester.view.resetViewPadding();
      });

      final controller =
          AppController(
              TestAppDatabase(),
              NotificationService(),
              updateService: TestUpdateService(),
            )
            ..appVersion = '1.6.2'
            ..loading = false;
      addTearDown(controller.dispose);

      await tester.pumpWidget(AssetlyApp(controller: controller));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      for (final label in ['首页', '物品', '药箱', '空间', '设置']) {
        final labelFinder = find.text(label);
        expect(labelFinder, findsWidgets);
        final rect = tester.getRect(labelFinder.first);
        expect(rect.top, greaterThanOrEqualTo(28));
        expect(
          rect.bottom,
          lessThanOrEqualTo(390 - 16),
          reason: '$label label should not be clipped by bottom edge',
        );
      }

      await tester.tap(find.text('设置').first);
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Even on an ultra-short split-screen landscape viewport, side dock must not overflow.
      tester.view.physicalSize = const Size(844 * 3, 240 * 3);
      tester.view.padding = const FakeViewPadding(top: 24 * 3, bottom: 0);
      tester.view.viewPadding = const FakeViewPadding(top: 24 * 3, bottom: 0);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
