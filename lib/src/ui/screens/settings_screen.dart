import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app.dart';
import '../../data/app_database.dart';
import '../../services/notification_service.dart';
import '../../state/app_controller.dart';
import '../../theme/assetly_theme.dart';
import '../widgets/common.dart';
import 'about_screen.dart';
import 'ai_settings_screen.dart';
import 'category_management_screen.dart';
import 'theme_screen.dart';
import 'webdav_screen.dart';
import 'wechat_push_screen.dart';

/// Settings laid out like FlClash's 工具 page: quiet labels with thin line
/// icons above white cards, one 56dp row per entry, hairlines inset to the
/// text and a chevron on anything that opens another page.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return ListView(
      padding: pagePadding,
      children: [
        BigPageHeader(
          title: '设置',
          caption:
              '物语 ${state.displayVersion} · 本地优先 · SQLite v${AppDatabase.schemaVersion}',
        ),
        StaggeredEntry(
          index: 0,
          child: SettingSection(
            icon: LucideIcons.slidersHorizontal,
            label: '常规与外观',
            children: [
              SettingRow(
                icon: LucideIcons.palette,
                title: '主题与外观',
                subtitle: '深浅模式、主题色彩与首页动态光影',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ThemeScreen()),
                ),
                trailing: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: state.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                chevron: true,
              ),
              SettingRow(
                icon: LucideIcons.tags,
                title: '分类管理',
                subtitle: '管理资产分类和药品分类',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CategoryManagementScreen(),
                  ),
                ),
                chevron: true,
              ),
              SettingRow(
                icon: LucideIcons.cloud,
                title: 'WebDAV 云同步',
                subtitle: '坚果云等兼容服务 · 账号存于系统安全区',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WebDavScreen()),
                ),
                chevron: true,
              ),
              SettingRow(
                icon: LucideIcons.archiveRestore,
                title: '备份与恢复',
                subtitle: '导入或导出 JSON 备份文件',
                onTap: () => _backupSheet(context),
                chevron: true,
              ),
            ],
          ),
        ),
        StaggeredEntry(
          index: 1,
          child: SettingSection(
            icon: LucideIcons.sparkles,
            label: 'AI 智能网关',
            children: [
              SettingRow(
                icon: LucideIcons.gitBranch,
                title: '双模型分离',
                subtitle: state.separateAiModels
                    ? '已开启：文本模型与图文模型分别配置'
                    : '关闭时文本与图片识别共用一套模型',
                trailing: Switch(
                  value: state.separateAiModels,
                  onChanged: state.setAiModelMode,
                ),
              ),
              SettingRow(
                icon: LucideIcons.bot,
                title: state.separateAiModels ? '配置文本与图文模型' : '配置大模型',
                subtitle: 'OpenAI 兼容协议 · 保存前可测试连接',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AiSettingsScreen(separate: state.separateAiModels),
                  ),
                ),
                chevron: true,
              ),
            ],
          ),
        ),
        StaggeredEntry(
          index: 2,
          child: _ReminderSettingsSection(
            notifications: state.notifications,
            calendarSyncEnabled: state.calendarSyncEnabled,
            takingCount: state.takingMedicines.length,
          ),
        ),
        StaggeredEntry(
          index: 3,
          child: SettingSection(
            icon: LucideIcons.info,
            label: '应用信息',
            children: [
              SettingRow(
                icon: LucideIcons.packageCheck,
                title: '关于物语',
                subtitle: state.availableUpdate != null
                    ? '${state.displayVersion} · 发现新版本 ${state.availableUpdate!.tagName}'
                    : '${state.displayVersion} · 检查更新与运行日志',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AboutScreen()),
                ),
                trailing: state.availableUpdate != null
                    ? AppBadge(
                        state.availableUpdate!.tagName,
                        color: context.colors.primary,
                      )
                    : null,
                chevron: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _backupSheet(BuildContext context) async {
    await showAssetlySheet(
      context,
      ListView(
        padding: sheetPadding,
        shrinkWrap: true,
        children: [
          const SheetHeader(
            title: '备份与恢复',
            subtitle: 'JSON 备份兼容旧版 /assetly-backup.json',
          ),
          SettingSection(
            icon: LucideIcons.hardDrive,
            label: '本地文件',
            children: [
              SettingRow(
                icon: LucideIcons.fileDown,
                title: '导入 JSON 备份',
                subtitle: '按 ID 合并，相同记录以文件为准',
                onTap: () {
                  Navigator.pop(context);
                  _import(context);
                },
              ),
              SettingRow(
                icon: LucideIcons.share2,
                title: '导出备份文件',
                subtitle: '生成并分享 assetly-backup.json',
                onTap: () {
                  Navigator.pop(context);
                  _export(context);
                },
              ),
            ],
          ),
        ],
      ),
      maxHeight: .62,
    );
  }

  Future<void> _export(BuildContext context) async {
    try {
      final state = AppScope.of(context);
      final json = await state.database.exportJson(
        appVersion: state.appVersion,
      );
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/assetly-backup.json');
      await file.writeAsString(json);
      await Share.shareXFiles([XFile(file.path)], text: '物语本地数据备份');
    } catch (e) {
      if (context.mounted) {
        showTopNotice(context, '导出失败：$e');
      }
    }
  }

  Future<void> _import(BuildContext context) async {
    final state = AppScope.of(context);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (result == null) return;
      final selected = result.files.single;
      final bytes = selected.bytes ?? await File(selected.path!).readAsBytes();
      final counts = await state.database.importJson(utf8.decode(bytes));
      await state.refresh();
      await state.syncAllReminders();
      if (context.mounted) {
        showTopNotice(context, '导入完成：成功 ${counts.$1}，失败 ${counts.$2}');
      }
    } catch (e) {
      if (context.mounted) {
        showTopNotice(context, '导入失败：$e');
      }
    }
  }
}

class _ReminderSettingsSection extends StatefulWidget {
  const _ReminderSettingsSection({
    required this.notifications,
    required this.calendarSyncEnabled,
    required this.takingCount,
  });

  final NotificationService notifications;
  final bool calendarSyncEnabled;
  final int takingCount;

  @override
  State<_ReminderSettingsSection> createState() =>
      _ReminderSettingsSectionState();
}

class _ReminderSettingsSectionState extends State<_ReminderSettingsSection> {
  late final AppLifecycleListener _lifecycle;
  BackgroundBatteryStatus _batteryStatus = BackgroundBatteryStatus.unknown;
  ReminderDiagnostics _diagnostics = const ReminderDiagnostics();
  bool _openingSettings = false;
  bool _togglingCalendar = false;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refreshStatus);
    _refreshStatus();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _refreshStatus() async {
    if (!_isAndroid) return;
    final (battery, diagnostics) = await (
      widget.notifications.getBackgroundBatteryStatus(),
      widget.notifications.getReminderDiagnostics(),
    ).wait;
    if (!mounted) return;
    setState(() {
      _batteryStatus = battery;
      _diagnostics = diagnostics;
    });
  }

  Future<void> _authorizeReminders() async {
    final state = AppScope.of(context);
    final ok = await state.enableReminders();
    await _refreshStatus();
    if (!mounted) return;
    if (ok) {
      final count =
          state.lastReminderSync?.scheduledCount ?? _diagnostics.scheduledCount;
      showTopNotice(
        context,
        count > 0 ? '精准提醒已就绪，已排程 $count 个服药时段' : '精准提醒权限已开启',
      );
      return;
    }
    if (_isAndroid && !_diagnostics.notificationsEnabled) {
      await widget.notifications.openNotificationSettings();
    } else if (_isAndroid && !_diagnostics.exactAlarmAllowed) {
      await widget.notifications.openExactAlarmSettings();
    }
    if (mounted) {
      showTopNotice(context, '请在系统设置中允许通知与精确闹钟，返回后会自动生效');
    }
  }

  Future<void> _openBatterySettings() async {
    if (_openingSettings) return;
    _openingSettings = true;
    final opened = await widget.notifications.openBackgroundBatterySettings();
    _openingSettings = false;
    if (mounted && !opened) {
      showTopNotice(context, '请手动打开系统设置，在物语的应用信息中查找耗电行为控制');
    }
  }

  Future<void> _openPromotedSettings() async {
    final opened = await widget.notifications
        .openPromotedNotificationSettings();
    if (mounted && !opened) {
      showTopNotice(context, '请在系统应用通知设置中开启「实时更新 / 实况通知」');
    }
  }

  Future<void> _openOverlaySettings() async {
    final opened = await widget.notifications.openOverlayPermissionSettings();
    if (mounted && !opened) {
      showTopNotice(context, '请在系统设置中允许物语「显示在其他应用的上层」');
    }
  }

  Future<void> _toggleCalendarSync(bool enabled) async {
    if (_togglingCalendar) return;
    setState(() => _togglingCalendar = true);
    final state = AppScope.of(context);
    final ok = await state.setCalendarSyncEnabled(enabled);
    await _refreshStatus();
    if (!mounted) return;
    setState(() => _togglingCalendar = false);
    if (!ok) {
      showTopNotice(context, '未获得系统日历权限，无法同步到系统日历');
      return;
    }
    if (enabled) {
      final synced = state.lastReminderSync?.calendarSyncedCount ?? 0;
      showTopNotice(
        context,
        synced > 0
            ? '已同步 $synced 条服药日程到系统日历'
            : '已开启系统日历同步，新增或开启服药提醒时将自动同步',
      );
    } else {
      showTopNotice(context, '已关闭系统日历同步并清理物语创建的日程');
    }
  }

  Future<void> _sendTestReminder() async {
    final state = AppScope.of(context);
    final sample = state.takingMedicines.firstOrNull;
    final res = await widget.notifications.scheduleTestReminder(
      sample: sample,
      delaySeconds: 5,
    );
    if (!mounted) return;
    if (res == null) {
      showTopNotice(context, '测试提醒调度失败，请先检查通知与闹钟权限');
      return;
    }
    final exact = res['exactAllowed'] == true;
    final overlay = res['overlayAllowed'] == true;
    final message = overlay
        ? (exact
              ? '已安排 5 秒后的测试提醒，退到桌面或其他应用可见全局提醒卡片'
              : '已安排 5 秒后的测试提醒（精确闹钟未开，可能稍有延迟）')
        : '已安排 5 秒后的系统通知提醒；开启上方「全局提醒悬浮卡片」可全局弹卡';
    showTopNotice(context, message);
  }

  String _permissionSubtitle(AppController state) {
    if (!_isAndroid) return '后台与锁屏状态下准时唤醒';
    if (!_diagnostics.notificationsEnabled) return '系统通知未开启，将无法收到服药提醒';
    if (!_diagnostics.exactAlarmAllowed) return '精确闹钟未授权，提醒可能延迟，请点击开启';
    final count =
        state.lastReminderSync?.scheduledCount ?? _diagnostics.scheduledCount;
    if (count > 0) return '已就绪 · 已生效 $count 个服药时段';
    if (widget.takingCount > 0) return '已就绪 · 将按计划准时提醒';
    return '已就绪 · 后台与锁屏状态下准时唤醒';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return SettingSection(
      icon: LucideIcons.bellRing,
      label: '服药提醒',
      children: [
        SettingRow(
          icon: LucideIcons.alarmClock,
          title: '精确闹钟与通知权限',
          subtitle: _permissionSubtitle(state),
          trailing: FilledButton(
            onPressed: _authorizeReminders,
            style: AppButtonStyles.compactFilled,
            child: Text(_isAndroid && _diagnostics.fullyReady ? '刷新' : '授权'),
          ),
        ),
        if (_isAndroid)
          SettingRow(
            icon: LucideIcons.layers,
            title: '全局提醒悬浮卡片',
            subtitle: _diagnostics.overlayPermissionGranted
                ? '已开启 · 到点在桌面与其他应用顶部弹出卡片'
                : '授权悬浮窗权限后，到点在其他应用上方弹出提醒卡片',
            onTap: _openOverlaySettings,
            trailing: _diagnostics.overlayPermissionGranted
                ? const AppBadge('已开启', color: Color(0xFF10B981))
                : null,
            chevron: true,
          ),
        if (_isAndroid && _diagnostics.promotedNotificationsSupported)
          SettingRow(
            icon: LucideIcons.sparkles,
            title: '实况通知与状态栏胶囊',
            subtitle: _diagnostics.promotedNotificationsAllowed
                ? '已开启 Android 16 实况通知，到点自动上胶囊'
                : '开启后支持 Android 16 原生实时更新与超级岛兼容',
            onTap: _openPromotedSettings,
            trailing: _diagnostics.promotedNotificationsAllowed
                ? const AppBadge('已开启', color: Color(0xFF10B981))
                : null,
            chevron: true,
          ),
        if (_isAndroid)
          SettingRow(
            icon: LucideIcons.calendarClock,
            title: '同步到系统日历',
            subtitle:
                widget.calendarSyncEnabled &&
                    _diagnostics.calendarSyncedCount > 0
                ? '已同步 ${_diagnostics.calendarSyncedCount} 条服药日程 · 防杀后台兜底'
                : '写入系统日历日程，国产系统杀后台也可准时响',
            onTap: () => _toggleCalendarSync(!widget.calendarSyncEnabled),
            trailing: Switch(
              value: widget.calendarSyncEnabled,
              onChanged: _togglingCalendar ? null : _toggleCalendarSync,
            ),
          ),
        SettingRow(
          icon: LucideIcons.messageCircle,
          title: '微信定时推送（全场景提醒）',
          subtitle: state.cloudPushConfig.isReady
              ? (state.lastCloudPushError != null
                    ? '已开启 · 上次同步失败，点击查看'
                    : '已开启 · ${state.cloudPushConfig.provider.label} · ${state.cloudPushConfig.enabledCategoryCount} 类提醒')
              : '接入免费 Cloudflare Worker，用药、临期与质保到期自动推微信',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const WechatPushScreen()),
          ),
          trailing: state.cloudPushConfig.isReady
              ? AppBadge(
                  state.lastCloudPushError != null ? '待重试' : '已开启',
                  color: state.lastCloudPushError != null
                      ? const Color(0xFFD97706)
                      : const Color(0xFF10B981),
                )
              : null,
          chevron: true,
        ),
        if (_isAndroid)
          SettingRow(
            icon: LucideIcons.batteryCharging,
            title: '后台运行与电池优化',
            subtitle: switch (_batteryStatus) {
              BackgroundBatteryStatus.restricted => '系统已限制后台运行，点击调整',
              BackgroundBatteryStatus.exempt => '已排除系统电池优化',
              BackgroundBatteryStatus.optimized ||
              BackgroundBatteryStatus.unknown => '在耗电行为控制里选择不受限制',
            },
            onTap: _openBatterySettings,
            chevron: true,
          ),
        SettingRow(
          icon: LucideIcons.send,
          title: '测试服药提醒',
          subtitle: '5 秒后发出真实全局悬浮卡片与系统通知',
          onTap: _sendTestReminder,
          chevron: true,
        ),
      ],
    );
  }
}
